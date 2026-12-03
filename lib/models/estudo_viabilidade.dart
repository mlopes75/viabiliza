import 'dart:convert';

enum PilarEconomico {
  comercio,
  servicos,
  industria,
  agronegocio,
}

enum CenarioSimulacao {
  pessimista,
  realista,
  otimista,
}

/// Representa uma rubrica dinâmica (Investimento, Custo Fixo, Insumo ou Taxa %)
class ItemFinanceiro {
  final String id;
  final String nome;
  final double valor;
  final bool isPercentual;
  final bool isNaoDesembolsavel;

  ItemFinanceiro({
    required this.id,
    required this.nome,
    required this.valor,
    this.isPercentual = false,
    this.isNaoDesembolsavel = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'nome': nome,
    'valor': valor,
    'isPercentual': isPercentual,
    'isNaoDesembolsavel': isNaoDesembolsavel,
  };

  factory ItemFinanceiro.fromMap(Map<String, dynamic> map) => ItemFinanceiro(
    id: map['id'] ?? '',
    nome: map['nome'] ?? '',
    valor: (map['valor'] ?? 0).toDouble(),
    isPercentual: map['isPercentual'] ?? false,
    isNaoDesembolsavel: map['isNaoDesembolsavel'] ?? false,
  );
}

/// Parâmetros específicos que adaptam o cálculo ao Pilar escolhido
class ConfiguracaoSetorial {
  final double percentualPerdaQuebra;
  final double capacidadeMaximaMensal;
  final double horasProdutivasMesPorProfissional;
  final int numeroProfissionais;
  final int mesesCarenciaReceita;
  final List<int> mesesColheitaOuPico;

  const ConfiguracaoSetorial({
    this.percentualPerdaQuebra = 0.0,
    this.capacidadeMaximaMensal = 0.0,
    this.horasProdutivasMesPorProfissional = 160.0,
    this.numeroProfissionais = 1,
    this.mesesCarenciaReceita = 0,
    this.mesesColheitaOuPico = const [],
  });

  Map<String, dynamic> toMap() => {
    'percentualPerdaQuebra': percentualPerdaQuebra,
    'capacidadeMaximaMensal': capacidadeMaximaMensal,
    'horasProdutivasMesPorProfissional': horasProdutivasMesPorProfissional,
    'numeroProfissionais': numeroProfissionais,
    'mesesCarenciaReceita': mesesCarenciaReceita,
    'mesesColheitaOuPico': mesesColheitaOuPico,
  };

  factory ConfiguracaoSetorial.fromMap(Map<String, dynamic> map) =>
      ConfiguracaoSetorial(
        percentualPerdaQuebra: (map['percentualPerdaQuebra'] ?? 0).toDouble(),
        capacidadeMaximaMensal: (map['capacidadeMaximaMensal'] ?? 0).toDouble(),
        horasProdutivasMesPorProfissional:
        (map['horasProdutivasMesPorProfissional'] ?? 160).toDouble(),
        numeroProfissionais: map['numeroProfissionais'] ?? 1,
        mesesCarenciaReceita: map['mesesCarenciaReceita'] ?? 0,
        mesesColheitaOuPico:
        List<int>.from(map['mesesColheitaOuPico'] ?? const []),
      );
}

/// Dados do Financiamento Bancário (Tabela Price)
class FinanciamentoBancario {
  final double valorFinanciado;
  final double taxaJurosAnualPct;
  final int prazoMeses;
  final int carenciaMeses;
  final double capitalProprioDisponivel;

  const FinanciamentoBancario({
    this.valorFinanciado = 0.0,
    this.taxaJurosAnualPct = 12.0,
    this.prazoMeses = 36,
    this.carenciaMeses = 0,
    this.capitalProprioDisponivel = 0.0,
  });

  Map<String, dynamic> toMap() => {
    'valorFinanciado': valorFinanciado,
    'taxaJurosAnualPct': taxaJurosAnualPct,
    'prazoMeses': prazoMeses,
    'carenciaMeses': carenciaMeses,
    'capitalProprioDisponivel': capitalProprioDisponivel,

  };

  factory FinanciamentoBancario.fromMap(Map<String, dynamic> map) =>
      FinanciamentoBancario(
        valorFinanciado: (map['valorFinanciado'] ?? 0).toDouble(),
        taxaJurosAnualPct: (map['taxaJurosAnualPct'] ?? 12.0).toDouble(),
        prazoMeses: map['prazoMeses'] ?? 36,
        carenciaMeses: map['carenciaMeses'] ?? 0,
        capitalProprioDisponivel: (map['capitalProprioDisponivel'] ?? 0).toDouble(),
      );
}

/// Item de um Mix Multiproduto ou Multisserviço
class ProdutoMix {
  final String id;
  final String nome;
  final double precoVenda;
  final double custoDiretoUnitario;
  final double participacaoVendasPct;

  ProdutoMix({
    required this.id,
    required this.nome,
    required this.precoVenda,
    required this.custoDiretoUnitario,
    required this.participacaoVendasPct,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'nome': nome,
    'precoVenda': precoVenda,
    'custoDiretoUnitario': custoDiretoUnitario,
    'participacaoVendasPct': participacaoVendasPct,
  };

  factory ProdutoMix.fromMap(Map<String, dynamic> map) => ProdutoMix(
    id: map['id'] ?? '',
    nome: map['nome'] ?? '',
    precoVenda: (map['precoVenda'] ?? 0).toDouble(),
    custoDiretoUnitario: (map['custoDiretoUnitario'] ?? 0).toDouble(),
    participacaoVendasPct: (map['participacaoVendasPct'] ?? 0).toDouble(),
  );
}

/// Entidade Principal do Estudo no Viabiliza
class EstudoViabilidade {
  final String id;
  final String tituloProjeto;
  final PilarEconomico pilar;
  final DateTime dataCriacao;

  final double precoVendaUnitario;
  final double volumeVendasMensalPrevisto;
  final int horizonteAnaliseMeses;
  final double tmaAnualPercentual;
  final double lucroDesejadoPercentual;
  final double aliquotaImpostoLucroPct;

  final int prazoMedioEstocagemDias;
  final int prazoMedioRecebimentoDias;
  final int prazoMedioPagamentoDias;

  final double investimentoMarketingMensal;
  final int novosClientesMes;
  final double tempoRetencaoClienteMeses;

  final List<ItemFinanceiro> investimentosIniciais;
  final List<ItemFinanceiro> custosFixosMensais;
  final List<ItemFinanceiro> custosDiretosUnitarios;
  final List<ItemFinanceiro> despesasVariaveisVenda;

  final ConfiguracaoSetorial configSetorial;
  final FinanciamentoBancario financiamento;
  final List<ProdutoMix> mixProdutos;

  EstudoViabilidade({
    required this.id,
    required this.tituloProjeto,
    required this.pilar,
    required this.dataCriacao,
    required this.precoVendaUnitario,
    required this.volumeVendasMensalPrevisto,
    this.horizonteAnaliseMeses = 36,
    this.tmaAnualPercentual = 12.0,
    this.lucroDesejadoPercentual = 15.0,
    this.aliquotaImpostoLucroPct = 0.0,
    this.prazoMedioEstocagemDias = 15,
    this.prazoMedioRecebimentoDias = 15,
    this.prazoMedioPagamentoDias = 15,
    this.investimentoMarketingMensal = 0.0,
    this.novosClientesMes = 0,
    this.tempoRetencaoClienteMeses = 12.0,
    required this.investimentosIniciais,
    required this.custosFixosMensais,
    required this.custosDiretosUnitarios,
    required this.despesasVariaveisVenda,
    this.configSetorial = const ConfiguracaoSetorial(),
    this.financiamento = const FinanciamentoBancario(),
    List<ProdutoMix>? mixProdutos,
  }) : mixProdutos = mixProdutos ?? [];

  String toJson() => json.encode({
    'id': id,
    'tituloProjeto': tituloProjeto,
    'pilar': pilar.name,
    'dataCriacao': dataCriacao.toIso8601String(),
    'precoVendaUnitario': precoVendaUnitario,
    'volumeVendasMensalPrevisto': volumeVendasMensalPrevisto,
    'horizonteAnaliseMeses': horizonteAnaliseMeses,
    'tmaAnualPercentual': tmaAnualPercentual,
    'lucroDesejadoPercentual': lucroDesejadoPercentual,
    'aliquotaImpostoLucroPct': aliquotaImpostoLucroPct,
    'prazoMedioEstocagemDias': prazoMedioEstocagemDias,
    'prazoMedioRecebimentoDias': prazoMedioRecebimentoDias,
    'prazoMedioPagamentoDias': prazoMedioPagamentoDias,
    'investimentoMarketingMensal': investimentoMarketingMensal,
    'novosClientesMes': novosClientesMes,
    'tempoRetencaoClienteMeses': tempoRetencaoClienteMeses,
    'investimentosIniciais': investimentosIniciais.map((e) => e.toMap()).toList(),
    'custosFixosMensais': custosFixosMensais.map((e) => e.toMap()).toList(),
    'custosDiretosUnitarios': custosDiretosUnitarios.map((e) => e.toMap()).toList(),
    'despesasVariaveisVenda': despesasVariaveisVenda.map((e) => e.toMap()).toList(),
    'configSetorial': configSetorial.toMap(),
    'financiamento': financiamento.toMap(),
    'mixProdutos': mixProdutos.map((e) => e.toMap()).toList(),
  });

  factory EstudoViabilidade.fromJson(String source) {
    final map = json.decode(source);
    return EstudoViabilidade(
      id: map['id'],
      tituloProjeto: map['tituloProjeto'],
      pilar: PilarEconomico.values.firstWhere((e) => e.name == map['pilar']),
      dataCriacao: DateTime.parse(map['dataCriacao']),
      precoVendaUnitario: (map['precoVendaUnitario'] ?? 0).toDouble(),
      volumeVendasMensalPrevisto: (map['volumeVendasMensalPrevisto'] ?? 0).toDouble(),
      horizonteAnaliseMeses: map['horizonteAnaliseMeses'] ?? 36,
      tmaAnualPercentual: (map['tmaAnualPercentual'] ?? 12.0).toDouble(),
      lucroDesejadoPercentual: (map['lucroDesejadoPercentual'] ?? 15.0).toDouble(),
      aliquotaImpostoLucroPct: (map['aliquotaImpostoLucroPct'] ?? 0.0).toDouble(),
      prazoMedioEstocagemDias: map['prazoMedioEstocagemDias'] ?? 15,
      prazoMedioRecebimentoDias: map['prazoMedioRecebimentoDias'] ?? 15,
      prazoMedioPagamentoDias: map['prazoMedioPagamentoDias'] ?? 15,
      investimentoMarketingMensal: (map['investimentoMarketingMensal'] ?? 0).toDouble(),
      novosClientesMes: map['novosClientesMes'] ?? 0,
      tempoRetencaoClienteMeses: (map['tempoRetencaoClienteMeses'] ?? 12.0).toDouble(),
      investimentosIniciais: (map['investimentosIniciais'] as List? ?? [])
          .map((e) => ItemFinanceiro.fromMap(e))
          .toList(),
      custosFixosMensais: (map['custosFixosMensais'] as List? ?? [])
          .map((e) => ItemFinanceiro.fromMap(e))
          .toList(),
      custosDiretosUnitarios: (map['custosDiretosUnitarios'] as List? ?? [])
          .map((e) => ItemFinanceiro.fromMap(e))
          .toList(),
      despesasVariaveisVenda: (map['despesasVariaveisVenda'] as List? ?? [])
          .map((e) => ItemFinanceiro.fromMap(e))
          .toList(),
      configSetorial: ConfiguracaoSetorial.fromMap(map['configSetorial'] ?? {}),
      financiamento: FinanciamentoBancario.fromMap(map['financiamento'] ?? {}),
      mixProdutos: (map['mixProdutos'] as List? ?? [])
          .map((e) => ProdutoMix.fromMap(e))
          .toList(),
    );
  }
}