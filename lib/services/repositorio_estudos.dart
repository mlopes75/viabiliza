import 'dart:convert';
import 'dart:typed_data';
import 'package:file_saver/file_saver.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/estudo_viabilidade.dart';


class RepositorioEstudos {
  static const String _chaveLista = 'viabiliza_estudos_v1';

  static Future<List<EstudoViabilidade>> listarTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> listaJson = prefs.getStringList(_chaveLista) ?? [];

    final estudos = listaJson
        .map((str) => EstudoViabilidade.fromJson(str))
        .toList()
      ..sort((a, b) => b.dataCriacao.compareTo(a.dataCriacao));

    return estudos;
  }

  static Future<void> guardar(EstudoViabilidade estudo) async {
    final prefs = await SharedPreferences.getInstance();
    final estudos = await listarTodos();

    final index = estudos.indexWhere((e) => e.id == estudo.id);
    if (index >= 0) {
      estudos[index] = estudo;
    } else {
      estudos.insert(0, estudo);
    }

    await _persistirLista(prefs, estudos);
  }

  /// Faz o download real do estudo em ficheiro .json para o dispositivo/PC
  static Future<void> exportarArquivoJson(EstudoViabilidade estudo) async {
    final nomeLimpo = estudo.tituloProjeto
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .trim()
        .replaceAll(' ', '_');
    final bytes = Uint8List.fromList(utf8.encode(estudo.toJson()));

    await FileSaver.instance.saveFile(
      name: 'Viabiliza_${nomeLimpo.isEmpty ? "Estudo" : nomeLimpo}',
      bytes: bytes,
      ext: 'json',
      mimeType: MimeType.json,
    );
  }

  static Future<void> eliminar(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final estudos = await listarTodos();
    estudos.removeWhere((e) => e.id == id);
    await _persistirLista(prefs, estudos);
  }

  static Future<EstudoViabilidade> duplicar(
      EstudoViabilidade original,
      String sufixoCopia,
      ) async {
    final copia = EstudoViabilidade(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      tituloProjeto: '${original.tituloProjeto} ($sufixoCopia)',
      pilar: original.pilar,
      dataCriacao: DateTime.now(),
      precoVendaUnitario: original.precoVendaUnitario,
      volumeVendasMensalPrevisto: original.volumeVendasMensalPrevisto,
      horizonteAnaliseMeses: original.horizonteAnaliseMeses,
      tmaAnualPercentual: original.tmaAnualPercentual,
      lucroDesejadoPercentual: original.lucroDesejadoPercentual,
      aliquotaImpostoLucroPct: original.aliquotaImpostoLucroPct,
      prazoMedioEstocagemDias: original.prazoMedioEstocagemDias,
      prazoMedioRecebimentoDias: original.prazoMedioRecebimentoDias,
      prazoMedioPagamentoDias: original.prazoMedioPagamentoDias,
      investimentoMarketingMensal: original.investimentoMarketingMensal,
      novosClientesMes: original.novosClientesMes,
      tempoRetencaoClienteMeses: original.tempoRetencaoClienteMeses,
      investimentosIniciais: List<ItemFinanceiro>.from(original.investimentosIniciais),
      custosFixosMensais: List<ItemFinanceiro>.from(original.custosFixosMensais),
      custosDiretosUnitarios: List<ItemFinanceiro>.from(original.custosDiretosUnitarios),
      despesasVariaveisVenda: List<ItemFinanceiro>.from(original.despesasVariaveisVenda),
      configSetorial: original.configSetorial,
      financiamento: original.financiamento,
      mixProdutos: List<ProdutoMix>.from(original.mixProdutos),
    );

    await guardar(copia);
    return copia;
  }

  static Future<void> _persistirLista(
      SharedPreferences prefs,
      List<EstudoViabilidade> estudos,
      ) async {
    final listaJson = estudos.map((e) => e.toJson()).toList();
    await prefs.setStringList(_chaveLista, listaJson);
  }
}
