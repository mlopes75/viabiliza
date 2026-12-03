import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/estudo_viabilidade.dart';

enum ProvedorIa {
  gemini,
  groq,
}

class ImportadorIaService {
  static const String _prefProvedor = 'viabiliza_ia_provedor';
  static const String _prefKeyGemini = 'viabiliza_ia_key_gemini';
  static const String _prefKeyGroq = 'viabiliza_ia_key_groq';

  /// Guarda a escolha de provedor e a respetiva API Key localmente
  static Future<void> salvarConfiguracao({
    required ProvedorIa provedor,
    String? apiKey,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefProvedor, provedor.name);
    if (apiKey != null) {
      if (provedor == ProvedorIa.gemini) {
        await prefs.setString(_prefKeyGemini, apiKey.trim());
      } else {
        await prefs.setString(_prefKeyGroq, apiKey.trim());
      }
    }
  }

  /// Recupera o provedor ativo e a chave guardada
  static Future<(ProvedorIa, String)> carregarConfiguracao() async {
    final prefs = await SharedPreferences.getInstance();
    final provStr = prefs.getString(_prefProvedor) ?? ProvedorIa.gemini.name;
    final provedor = ProvedorIa.values.firstWhere(
          (e) => e.name == provStr,
      orElse: () => ProvedorIa.gemini,
    );
    final key = provedor == ProvedorIa.gemini
        ? (prefs.getString(_prefKeyGemini) ?? '')
        : (prefs.getString(_prefKeyGroq) ?? '');
    return (provedor, key);
  }

  /// Faz a pesquisa diretamente na API escolhida (Gemini 3.5 ou Groq) e devolve o estudo
  static Future<EstudoViabilidade> gerarEstudoViaApi({
    required ProvedorIa provedor,
    required String apiKey,
    required String descricaoNegocio,
    required String moeda,
    required String paisRegiao,
  }) async {
    final chaveLimpa = apiKey.trim();
    if (chaveLimpa.isEmpty) {
      throw Exception('Introduza uma API Key válida antes de gerar.');
    }

    final prompt = gerarPromptPesquisa(
      descricaoNegocio: descricaoNegocio,
      moeda: moeda,
      paisRegiao: paisRegiao,
    );

    String textoResposta;

    if (provedor == ProvedorIa.gemini) {
      final hostGemini = '://googleapis.com';
      final caminhoGemini = '/v1beta/models/gemini-3.5-flash-lite:generateContent';
      final url = Uri.https(hostGemini, caminhoGemini, {'key': chaveLimpa});

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'responseMimeType': 'application/json',
          },
        }),
      );

      if (response.statusCode != 200) {
        final erroJson = json.decode(response.body);
        final msg = erroJson['error']?['message'] ?? 'Erro HTTP ${response.statusCode}';
        throw Exception('Gemini: $msg');
      }

      final data = json.decode(response.body);
      textoResposta = data['candidates'][0]['content']['parts'][0]['text'];
    } else {
      // Groq (Plano gratuito sem cartão, compatível com formato OpenAI)
      final hostGroq = '://groq.com';
      final caminhoGroq = '/openai/v1/chat/completions';
      final url = Uri.https(hostGroq, caminhoGroq);

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $chaveLimpa',
        },
        body: json.encode({
          'model': 'llama-3.3-70b-versatile',
          'response_format': {'type': 'json_object'},
          'temperature': 0.3,
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
        }),
      );

      if (response.statusCode != 200) {
        final erroJson = json.decode(response.body);
        final msg = erroJson['error']?['message'] ?? 'Erro HTTP ${response.statusCode}';
        throw Exception('Groq: $msg');
      }

      final data = json.decode(response.body);
      textoResposta = data['choices'][0]['message']['content'];
    }

    return parseRespostaIa(textoResposta);
  }

  /// Gera o prompt estruturado (usado tanto pela API direta como pelo modo copiar/colar)
  static String gerarPromptPesquisa({
    required String descricaoNegocio,
    required String moeda,
    required String paisRegiao,
  }) {
    return '''
Atua como um consultor financeiro especialista em planos de negócios (metodologia Sebrae e finanças corporativas).
Faz uma pesquisa realista de mercado para o seguinte projeto em $paisRegiao (valores em $moeda):
"$descricaoNegocio"

Estima investimentos iniciais (CAPEX), custos fixos mensais, custos diretos unitários, impostos/taxas variáveis, preço de venda e volume mensal conservador.
Devolve APENAS um objeto JSON válido (sem texto adicional antes ou depois) seguindo exatamente esta estrutura:

{
  "tituloProjeto": "Nome do Projeto",
  "pilar": "comercio",
  "precoVendaUnitario": 50.0,
  "volumeVendasMensalPrevisto": 500,
  "horizonteAnaliseMeses": 36,
  "tmaAnualPercentual": 12.0,
  "lucroDesejadoPercentual": 15.0,
  "prazoMedioEstocagemDias": 15,
  "prazoMedioRecebimentoDias": 15,
  "prazoMedioPagamentoDias": 30,
  "investimentosIniciais": [
    {"nome": "Equipamentos e Mobiliário", "valor": 15000.0},
    {"nome": "Obras e Licenças", "valor": 8000.0}
  ],
  "custosFixosMensais": [
    {"nome": "Renda / Aluguer", "valor": 1200.0, "isNaoDesembolsavel": false},
    {"nome": "Salários e Encargos", "valor": 3500.0, "isNaoDesembolsavel": false},
    {"nome": "Depreciação Mensal", "valor": 200.0, "isNaoDesembolsavel": true}
  ],
  "custosDiretosUnitarios": [
    {"nome": "Matéria-Prima / Mercadoria", "valor": 20.0}
  ],
  "despesasVariaveisVenda": [
    {"nome": "Impostos sobre Venda (%)", "valor": 12.0, "isPercentual": true},
    {"nome": "Taxas de Cartão/Comissões (%)", "valor": 2.5, "isPercentual": true}
  ],
  "configSetorial": {
    "percentualPerdaQuebra": 2.0,
    "capacidadeMaximaMensal": 800.0,
    "horasProdutivasMesPorProfissional": 160.0,
    "numeroProfissionais": 1,
    "mesesCarenciaReceita": 0,
    "mesesColheitaOuPico": []
  }
}

Notas importantes:
- O campo "pilar" deve ser estritamente um destes 4 valores: "comercio", "servicos", "industria" ou "agronegocio".
- Usa valores numéricos realistas para $paisRegiao em $moeda.
''';
  }

  /// Extrai e valida o JSON devolvido pela IA, convertendo em EstudoViabilidade
  static EstudoViabilidade parseRespostaIa(String textoBruto) {
    String limpo = textoBruto.trim();
    final inicioJson = limpo.indexOf('{');
    final fimJson = limpo.lastIndexOf('}');
    if (inicioJson == -1 || fimJson == -1 || fimJson <= inicioJson) {
      throw const FormatException('Nenhum JSON válido encontrado na resposta.');
    }
    limpo = limpo.substring(inicioJson, fimJson + 1);

    final Map<String, dynamic> map = json.decode(limpo);

    List<ItemFinanceiro> parseItens(dynamic lista, {bool forcarPercentual = false}) {
      if (lista is! List) return [];
      int seq = 1;
      return lista.map((e) {
        return ItemFinanceiro(
          id: '${DateTime.now().millisecondsSinceEpoch}_${seq++}',
          nome: (e['nome'] ?? 'Item').toString(),
          valor: (e['valor'] ?? 0).toDouble(),
          isPercentual: forcarPercentual ? true : (e['isPercentual'] ?? false),
          isNaoDesembolsavel: e['isNaoDesembolsavel'] ?? false,
        );
      }).toList();
    }

    final pilarStr = (map['pilar'] ?? 'comercio').toString().toLowerCase();
    final pilar = PilarEconomico.values.firstWhere(
          (p) => p.name == pilarStr,
      orElse: () => PilarEconomico.comercio,
    );

    return EstudoViabilidade(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      tituloProjeto: (map['tituloProjeto'] ?? 'Estudo Gerado por IA').toString(),
      pilar: pilar,
      dataCriacao: DateTime.now(),
      precoVendaUnitario: (map['precoVendaUnitario'] ?? 50.0).toDouble(),
      volumeVendasMensalPrevisto: (map['volumeVendasMensalPrevisto'] ?? 100.0).toDouble(),
      horizonteAnaliseMeses: (map['horizonteAnaliseMeses'] ?? 36).toInt(),
      tmaAnualPercentual: (map['tmaAnualPercentual'] ?? 12.0).toDouble(),
      lucroDesejadoPercentual: (map['lucroDesejadoPercentual'] ?? 15.0).toDouble(),
      prazoMedioEstocagemDias: (map['prazoMedioEstocagemDias'] ?? 15).toInt(),
      prazoMedioRecebimentoDias: (map['prazoMedioRecebimentoDias'] ?? 15).toInt(),
      prazoMedioPagamentoDias: (map['prazoMedioPagamentoDias'] ?? 30).toInt(),
      investimentosIniciais: parseItens(map['investimentosIniciais']),
      custosFixosMensais: parseItens(map['custosFixosMensais']),
      custosDiretosUnitarios: parseItens(map['custosDiretosUnitarios']),
      despesasVariaveisVenda: parseItens(map['despesasVariaveisVenda'], forcarPercentual: true),
      configSetorial: ConfiguracaoSetorial.fromMap(map['configSetorial'] ?? {}),
    );
  }
}
