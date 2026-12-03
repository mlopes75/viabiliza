import 'dart:math';
import '../models/estudo_viabilidade.dart';

class ResultadoViabilidade {
  // 1. Custos e Formação de Preço
  final double custoDiretoUnitarioAjustado;
  final double despesaVariavelUnitaria;
  final double margemContribuicaoUnitaria; // MCU
  final double indiceMargemContribuicao; // IMC (0.0 a 1.0)
  final double markupDivisor;
  final double markupMultiplicador;
  final double precoVendaSugerido;

  // 2. Pontos de Equilíbrio (PE)
  final double pontoEquilibrioContabilValor; // PEC ($)
  final double pontoEquilibrioContabilUnidades; // PEC (qtd)
  final double pontoEquilibrioFinanceiroValor; // PEF ($)
  final double pontoEquilibrioEconomicoValor; // PEE ($)
  final double margemSegurancaOperacionalPct; // MSO (%)
  final Map<String, double> pontoEquilibrioPorProdutoUnidades; // Mix Multiproduto

  // 3. Capital de Giro e Financiamento
  final int cicloOperacionalDias;
  final int cicloFinanceiroDias;
  final double necessidadeCapitalGiro; // NCG ($)
  final double investimentoTotalComGiro; // CAPEX + NCG
  final double parcelaMensalPrice;
  final double capitalProprioNecessario; // Investimento Total - Valor Financiado

  // 4. Lucratividade, Rentabilidade e Caixa Mensal Médio
  final double faturamentoMensalPrevisto;
  final double ebitdaMensal;
  final double margemEbitdaPct;
  final double lucroLiquidoMensal;
  final double lucratividadePct;
  final double rentabilidadeAnualPct; // ROI anual

  // 5. Viabilidade no Tempo (Fluxo de Caixa Descontado)
  final double vpl; // Valor Presente Líquido
  final double? tirAnualPct; // Taxa Interna de Retorno (% a.a.)
  final double? paybackSimplesMeses;
  final double? paybackDescontadoMeses;
  final double indiceLucratividadeLiquida; // ILL (Benefício/Custo)
  final List<double> fluxoCaixaAcumulado; // Para desenhar o gráfico na UI

  // 6. Indicadores Setoriais e Unit Economics
  final double taxaOcupacaoCapacidadePct;
  final double custoHoraProdutiva; // Relevante para Serviços
  final double? cac;
  final double? ltv;
  final double? relacaoLtvCac;

  ResultadoViabilidade({
    required this.custoDiretoUnitarioAjustado,
    required this.despesaVariavelUnitaria,
    required this.margemContribuicaoUnitaria,
    required this.indiceMargemContribuicao,
    required this.markupDivisor,
    required this.markupMultiplicador,
    required this.precoVendaSugerido,
    required this.pontoEquilibrioContabilValor,
    required this.pontoEquilibrioContabilUnidades,
    required this.pontoEquilibrioFinanceiroValor,
    required this.pontoEquilibrioEconomicoValor,
    required this.margemSegurancaOperacionalPct,
    required this.pontoEquilibrioPorProdutoUnidades,
    required this.cicloOperacionalDias,
    required this.cicloFinanceiroDias,
    required this.necessidadeCapitalGiro,
    required this.investimentoTotalComGiro,
    required this.parcelaMensalPrice,
    required this.capitalProprioNecessario,
    required this.faturamentoMensalPrevisto,
    required this.ebitdaMensal,
    required this.margemEbitdaPct,
    required this.lucroLiquidoMensal,
    required this.lucratividadePct,
    required this.rentabilidadeAnualPct,
    required this.vpl,
    required this.tirAnualPct,
    required this.paybackSimplesMeses,
    required this.paybackDescontadoMeses,
    required this.indiceLucratividadeLiquida,
    required this.fluxoCaixaAcumulado,
    required this.taxaOcupacaoCapacidadePct,
    required this.custoHoraProdutiva,
    this.cac,
    this.ltv,
    this.relacaoLtvCac,
  });
}

class MotorFinanceiro {
  static ResultadoViabilidade calcular(
      EstudoViabilidade estudo, {
        CenarioSimulacao cenario = CenarioSimulacao.realista,
      }) {
// Fatores de ajuste para Análise de Sensibilidade (Cenários Sebrae)
    double fatorVendas = 1.0;
    double fatorCustos = 1.0;
    if (cenario == CenarioSimulacao.pessimista) {
      fatorVendas = 0.80; // -20% nas vendas
      fatorCustos = 1.10; // +10% nos custos variáveis
    } else if (cenario == CenarioSimulacao.otimista) {
      fatorVendas = 1.20; // +20% nas vendas
      fatorCustos = 0.95; // -5% nos custos por ganho de escala
    }

// --- SUPORTE A MIX MULTIPRODUTO (Ponderado pela % de participação) ---
    double preco = estudo.precoVendaUnitario;
    double somaCustosDiretosBase = estudo.custosDiretosUnitarios
        .fold(0.0, (sum, item) => sum + item.valor);

    if (estudo.mixProdutos.isNotEmpty) {
      double somaPesos =
      estudo.mixProdutos.fold(0.0, (s, p) => s + p.participacaoVendasPct);
      if (somaPesos > 0) {
        preco = estudo.mixProdutos.fold(
            0.0, (s, p) => s + (p.precoVenda * (p.participacaoVendasPct / somaPesos)));
        somaCustosDiretosBase = estudo.mixProdutos.fold(
            0.0, (s, p) => s + (p.custoDiretoUnitario * (p.participacaoVendasPct / somaPesos)));
      }
    }
    somaCustosDiretosBase *= fatorCustos;

    final double volume = estudo.volumeVendasMensalPrevisto * fatorVendas;
    final double faturamentoMensal = preco * volume;

// 1. Custos Diretos (ajustados por eventual quebra/perda industrial ou de estoque)
    final double fatorPerda =
        1 + (estudo.configSetorial.percentualPerdaQuebra / 100.0);
    final double custoDiretoUnitario = somaCustosDiretosBase * fatorPerda;

// Despesas Variáveis sobre venda (% impostos, comissões, taxas)
    final double somaPercentuaisVenda = estudo.despesasVariaveisVenda
        .where((e) => e.isPercentual)
        .fold(0.0, (sum, item) => sum + item.valor);
    final double somaFixosPorVenda = estudo.despesasVariaveisVenda
        .where((e) => !e.isPercentual)
        .fold(0.0, (sum, item) => sum + item.valor);

    final double despesaVariavelUnitaria =
        (preco * (somaPercentuaisVenda / 100.0)) + somaFixosPorVenda;

// MCU e IMC
    final double mcu = preco - (custoDiretoUnitario + despesaVariavelUnitaria);
    final double imc = preco > 0 ? (mcu / preco) : 0.0;

// Markup Divisor e Multiplicador
    final double somaTaxasEMargem =
        somaPercentuaisVenda + estudo.lucroDesejadoPercentual;
    final double mkd = somaTaxasEMargem < 100
        ? (100.0 - somaTaxasEMargem) / 100.0
        : 0.01;
    final double mkm = 1.0 / mkd;
    final double precoSugerido = custoDiretoUnitario * mkm;

// 2. Custos Fixos e Depreciação
    final double custosFixosTotais =
    estudo.custosFixosMensais.fold(0.0, (sum, item) => sum + item.valor);
    final double depreciacaoMensal = estudo.custosFixosMensais
        .where((e) => e.isNaoDesembolsavel)
        .fold(0.0, (sum, item) => sum + item.valor);

// Pontos de Equilíbrio (PEC, PEF, PEE)
    final double pecValor = imc > 0 ? (custosFixosTotais / imc) : 0.0;
    final double pecUnidades = mcu > 0 ? (custosFixosTotais / mcu) : 0.0;
    final double pefValor =
    imc > 0 ? max(0.0, (custosFixosTotais - depreciacaoMensal) / imc) : 0.0;

// Ponto de Equilíbrio por Produto do Mix
    final Map<String, double> pePorProduto = {};
    if (estudo.mixProdutos.isNotEmpty && pecUnidades > 0) {
      double somaPesos =
      estudo.mixProdutos.fold(0.0, (s, p) => s + p.participacaoVendasPct);
      for (final prod in estudo.mixProdutos) {
        double peso =
        somaPesos > 0 ? (prod.participacaoVendasPct / somaPesos) : 0.0;
        pePorProduto[prod.nome] = pecUnidades * peso;
      }
    }

// Custo de oportunidade mensal baseado na TMA e no CAPEX
    final double capexTotal =
    estudo.investimentosIniciais.fold(0.0, (sum, item) => sum + item.valor);
    final double tmaMensal =
        pow(1 + (estudo.tmaAnualPercentual / 100.0), 1 / 12) - 1;
    final double custoOportunidadeMensal = capexTotal * tmaMensal;
    final double peeValor =
    imc > 0 ? ((custosFixosTotais + custoOportunidadeMensal) / imc) : 0.0;

// Margem de Segurança Operacional (MSO)
    final double msoPct = faturamentoMensal > 0
        ? ((faturamentoMensal - pecValor) / faturamentoMensal) * 100.0
        : 0.0;

// 3. Capital de Giro (Ciclo Operacional e Financeiro)
    final int cicloOperacional =
        estudo.prazoMedioEstocagemDias + estudo.prazoMedioRecebimentoDias;
    final int cicloFinanceiro =
    max(0, cicloOperacional - estudo.prazoMedioPagamentoDias);

    final double custoTotalMensalOperacao = custosFixosTotais +
        ((custoDiretoUnitario + despesaVariavelUnitaria) * volume);
    final double ncg = (custoTotalMensalOperacao / 30.0) * cicloFinanceiro;
    final double investimentoTotal = capexTotal + ncg;

// --- TABELA PRICE (FINANCIAMENTO BANCÁRIO) ---
    final fin = estudo.financiamento;
    double parcelaPrice = 0.0;
    double jurosMensalFin = 0.0;

    if (fin.valorFinanciado > 0 && fin.prazoMeses > 0) {
      jurosMensalFin = pow(1 + (fin.taxaJurosAnualPct / 100.0), 1 / 12) - 1;
      if (jurosMensalFin > 0) {
        double fator = pow(1 + jurosMensalFin, fin.prazoMeses).toDouble();
        parcelaPrice =
            fin.valorFinanciado * ((jurosMensalFin * fator) / (fator - 1));
      } else {
        parcelaPrice = fin.valorFinanciado / fin.prazoMeses;
      }
    }

// O desembolso inicial real do sócio é apenas o que o banco não financia
    final double capitalProprio =
    max(0.0, investimentoTotal - fin.valorFinanciado);

// 4. Resultados Mensais (EBITDA, LAIR e Lucro Líquido após IRC/IRPJ)
    final double margemContribuicaoTotal = mcu * volume;
    final double lucroAntesImposto =
        margemContribuicaoTotal - custosFixosTotais;
    final double impostoLucroMensal = lucroAntesImposto > 0
        ? lucroAntesImposto * (estudo.aliquotaImpostoLucroPct / 100.0)
        : 0.0;
    final double lucroLiquidoMensal = lucroAntesImposto - impostoLucroMensal;
    final double ebitdaMensal = lucroAntesImposto + depreciacaoMensal;

    final double margemEbitdaPct =
    faturamentoMensal > 0 ? (ebitdaMensal / faturamentoMensal) * 100.0 : 0.0;
    final double lucratividadePct = faturamentoMensal > 0
        ? (lucroLiquidoMensal / faturamentoMensal) * 100.0
        : 0.0;
    final double rentabilidadeAnualPct = investimentoTotal > 0
        ? ((lucroLiquidoMensal * 12) / investimentoTotal) * 100.0
        : 0.0;
// 5. Projeção de Fluxo de Caixa (VPL, TIR, Payback Simples e Descontado)
    final List<double> fluxosMensais = [];
    final List<double> fluxoAcumulado = [-capitalProprio];
    double saldoSimples = -capitalProprio;
    double saldoDescontado = -capitalProprio;
    double somaValorPresenteFluxos = 0.0;
    double? paybackSimples;
    double? paybackDescontado;
    for (int mes = 1; mes <= estudo.horizonteAnaliseMeses; mes++) {
// Verifica carência ou sazonalidade (ex: Agronegócio / Safra)
      bool temReceitaNoMes = mes > estudo.configSetorial.mesesCarenciaReceita;
      if (temReceitaNoMes &&
          estudo.configSetorial.mesesColheitaOuPico.isNotEmpty) {
        int mesDoAno = ((mes - 1) % 12) + 1;
        temReceitaNoMes =
            estudo.configSetorial.mesesColheitaOuPico.contains(mesDoAno);
      }
// Geração de Caixa Operacional (Lucro + Depreciação)
      double fluxoDoMes;
      if (temReceitaNoMes) {
        double multiplicadorSazonal = 1.0;
        if (estudo.configSetorial.mesesColheitaOuPico.isNotEmpty) {
          multiplicadorSazonal =
              12.0 / estudo.configSetorial.mesesColheitaOuPico.length;
        }
        final double lairMes =
            (margemContribuicaoTotal * multiplicadorSazonal) - custosFixosTotais;
        final double irMes = lairMes > 0
            ? lairMes * (estudo.aliquotaImpostoLucroPct / 100.0)
            : 0.0;
        fluxoDoMes = (lairMes - irMes) + depreciacaoMensal;
      } else {
        fluxoDoMes = -(custosFixosTotais - depreciacaoMensal);
      }
// Desconta prestação do financiamento (Tabela Price / Carência)
      if (fin.valorFinanciado > 0) {
        if (mes <= fin.carenciaMeses) {
          fluxoDoMes -= (fin.valorFinanciado * jurosMensalFin);
        } else if (mes <= (fin.carenciaMeses + fin.prazoMeses)) {
          fluxoDoMes -= parcelaPrice;
        }
      }
      fluxosMensais.add(fluxoDoMes);
// Payback Simples
      double saldoAnteriorSimples = saldoSimples;
      saldoSimples += fluxoDoMes;
      fluxoAcumulado.add(saldoSimples);
      if (paybackSimples == null && saldoSimples >= 0 && fluxoDoMes > 0) {
        paybackSimples =
            (mes - 1) + (saldoAnteriorSimples.abs() / fluxoDoMes);
      }
// Valor Presente e Payback Descontado
      double fluxoDescontado = fluxoDoMes / pow(1 + tmaMensal, mes);
      somaValorPresenteFluxos += fluxoDescontado;
      double saldoAnteriorDesc = saldoDescontado;
      saldoDescontado += fluxoDescontado;
      if (paybackDescontado == null &&
          saldoDescontado >= 0 &&
          fluxoDescontado > 0) {
        paybackDescontado =
            (mes - 1) + (saldoAnteriorDesc.abs() / fluxoDescontado);
      }
    }
    final double vpl = somaValorPresenteFluxos - capitalProprio;
    final double ill =
    capitalProprio > 0 ? (somaValorPresenteFluxos / capitalProprio) : 0.0;
    final double? tirAnual = _calcularTIRAnual(capitalProprio, fluxosMensais);
// 6. Indicadores Setoriais e Unit Economics
    final double capMax = estudo.configSetorial.capacidadeMaximaMensal;
    final double taxaOcupacao = capMax > 0 ? (volume / capMax) * 100.0 : 0.0;
    final double totalHorasServicos =
        estudo.configSetorial.horasProdutivasMesPorProfissional *
            estudo.configSetorial.numeroProfissionais;
    final double chp =
    totalHorasServicos > 0 ? (custosFixosTotais / totalHorasServicos) : 0.0;
    double? cac;
    double? ltv;
    double? relacaoLtvCac;
    if (estudo.investimentoMarketingMensal > 0 && estudo.novosClientesMes > 0) {
      cac = estudo.investimentoMarketingMensal / estudo.novosClientesMes;
      ltv = mcu * estudo.tempoRetencaoClienteMeses;
      relacaoLtvCac = cac > 0 ? (ltv / cac) : null;
    }
    return ResultadoViabilidade(
      custoDiretoUnitarioAjustado: custoDiretoUnitario,
      despesaVariavelUnitaria: despesaVariavelUnitaria,
      margemContribuicaoUnitaria: mcu,
      indiceMargemContribuicao: imc,
      markupDivisor: mkd,
      markupMultiplicador: mkm,
      precoVendaSugerido: precoSugerido,
      pontoEquilibrioContabilValor: pecValor,
      pontoEquilibrioContabilUnidades: pecUnidades,
      pontoEquilibrioFinanceiroValor: pefValor,
      pontoEquilibrioEconomicoValor: peeValor,
      margemSegurancaOperacionalPct: msoPct,
      pontoEquilibrioPorProdutoUnidades: pePorProduto,
      cicloOperacionalDias: cicloOperacional,
      cicloFinanceiroDias: cicloFinanceiro,
      necessidadeCapitalGiro: ncg,
      investimentoTotalComGiro: investimentoTotal,
      parcelaMensalPrice: parcelaPrice,
      capitalProprioNecessario: capitalProprio,
      faturamentoMensalPrevisto: faturamentoMensal,
      ebitdaMensal: ebitdaMensal,
      margemEbitdaPct: margemEbitdaPct,
      lucroLiquidoMensal: lucroLiquidoMensal,
      lucratividadePct: lucratividadePct,
      rentabilidadeAnualPct: rentabilidadeAnualPct,
      vpl: vpl,
      tirAnualPct: tirAnual,
      paybackSimplesMeses: paybackSimples,
      paybackDescontadoMeses: paybackDescontado,
      indiceLucratividadeLiquida: ill,
      fluxoCaixaAcumulado: fluxoAcumulado,
      taxaOcupacaoCapacidadePct: taxaOcupacao,
      custoHoraProdutiva: chp,
      cac: cac,
      ltv: ltv,
      relacaoLtvCac: relacaoLtvCac,
    );
  }
  /// Calcula a TIR pelo método numérico de Newton-Raphson e converte para taxa anual
  static double? _calcularTIRAnual(
      double investimentoInicial, List fluxos) {
    if (investimentoInicial <= 0 || fluxos.isEmpty) return null;
    double somaFluxos = fluxos.fold(0.0, (a, b) => a + b);
    if (somaFluxos <= 0) return null;
    double taxaMensal = 0.02;
    const int maxIteracoes = 100;
    const double precisao = 1e-7;
    for (int i = 0; i < maxIteracoes; i++) {
      double f = -investimentoInicial;
      double df = 0.0;
      for (int t = 0; t < fluxos.length; t++) {
        int periodo = t + 1;
        double fator = pow(1 + taxaMensal, periodo).toDouble();
        if (fator == 0) break;
        f += fluxos[t] / fator;
        df -= (periodo * fluxos[t]) / (fator * (1 + taxaMensal));
      }
      if (f.abs() < precisao) {
        double tirAnual = (pow(1 + taxaMensal, 12) - 1) * 100.0;
        return tirAnual.isFinite ? tirAnual : null;
      }
      if (df.abs() < 1e-10) break;
      taxaMensal = taxaMensal - (f / df);
      if (taxaMensal <= -0.99 || taxaMensal > 10.0) return null;
    }
    return null;
  }
}