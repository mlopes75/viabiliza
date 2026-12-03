import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_saver/file_saver.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/estudo_viabilidade.dart';
import 'moeda_service.dart';
import 'motor_financeiro.dart';

class GeradorPdfViabilidade {
  /// Força o download direto do PDF no Web e Mobile/Desktop
  static Future<void> _descarregarPdf(Uint8List bytes, String nomeBase) async {
    final nomeLimpo = nomeBase
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .trim()
        .replaceAll(' ', '_');

    await FileSaver.instance.saveFile(
      name: nomeLimpo.isEmpty ? 'Viabiliza_Relatorio' : nomeLimpo,
      bytes: bytes,
      ext: 'pdf',
      mimeType: MimeType.pdf,
    );
  }

  /// 1. RELATÓRIO DETALHADO DE UM ESTUDO
  static Future<void> exportarRelatorio(
      BuildContext context,
      EstudoViabilidade estudo,
      ) async {
    final simbolo = MoedaService.simbolo;
    final appName = context.tr('app_name');
    final dataFormatada = DateFormat('dd/MM/yyyy').format(DateTime.now());
    final unSufixo = context.tr('comp_sufixo_un');
    final mesLabel = context.tr('label_mes');
    final mesesLabel = context.tr('pdf_unidade_meses');

    final resPessimista = MotorFinanceiro.calcular(estudo, cenario: CenarioSimulacao.pessimista);
    final resRealista = MotorFinanceiro.calcular(estudo, cenario: CenarioSimulacao.realista);
    final resOtimista = MotorFinanceiro.calcular(estudo, cenario: CenarioSimulacao.otimista);

    final bool isViavel = resRealista.vpl > 0 &&
        (resRealista.tirAnualPct ?? 0) > estudo.tmaAnualPercentual;

    String fmtMoeda(double v) => '$simbolo ${v.toStringAsFixed(2)}';

    final pdf = pw.Document(
      title: '${estudo.tituloProjeto} - $appName',
      author: appName,
    );
    final fontRegular = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    final corPrimaria = PdfColor.fromHex('#1B4965');
    final corSecundaria = PdfColor.fromHex('#F4F6F8');
    final corVeredito = isViavel ? PdfColor.fromHex('#1E7E34') : PdfColor.fromHex('#C82333');

    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (ctx) => _buildHeader(
          appName: appName,
          subtitulo: context.tr('pdf_titulo_relatorio'),
          titulo: estudo.tituloProjeto,
          data: dataFormatada,
          corPrimaria: corPrimaria,
        ),
        footer: (ctx) => _buildFooter(ctx, appName, context.tr('disclaimer_texto_curto')),
        build: (ctx) => [
// Parecer Técnico
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: corSecundaria,
              border: pw.Border(left: pw.BorderSide(color: corVeredito, width: 4)),
            ),
            child: pw.Text(
              isViavel ? context.tr('pdf_veredito_viavel') : context.tr('pdf_veredito_inviavel'),
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: corVeredito),
            ),
          ),
          pw.SizedBox(height: 14),

// 1. Premissas Operacionais e Setoriais
          _buildSecaoTitulo(context.tr('pdf_sec_1'), corPrimaria),
          _buildTabelaDuasColunas([
            [context.tr('pdf_lbl_pilar'), estudo.pilar.name.toUpperCase()],
            [context.tr('pdf_lbl_preco_unit'), fmtMoeda(estudo.precoVendaUnitario)],
            [context.tr('pdf_lbl_volume_mensal'), '${estudo.volumeVendasMensalPrevisto.toStringAsFixed(0)}$unSufixo'],
            if (estudo.configSetorial.capacidadeMaximaMensal > 0)
              [
                context.tr('pdf_lbl_capacidade'),
                '${estudo.configSetorial.capacidadeMaximaMensal.toStringAsFixed(0)}$unSufixo (${resRealista.taxaOcupacaoCapacidadePct.toStringAsFixed(1)}%)',
              ],
            [context.tr('pdf_lbl_perda_quebra'), '${estudo.configSetorial.percentualPerdaQuebra.toStringAsFixed(1)}%'],
            [
              context.tr('pdf_lbl_ciclos'),
              '${resRealista.cicloOperacionalDias} ${context.tr('pdf_lbl_dias')} / ${resRealista.cicloFinanceiroDias} ${context.tr('pdf_lbl_dias')}',
            ],
            [
              context.tr('pdf_lbl_horizonte_tma'),
              '${estudo.horizonteAnaliseMeses} $mesesLabel / ${estudo.tmaAnualPercentual.toStringAsFixed(1)}% a.a.',
            ],
            if (estudo.aliquotaImpostoLucroPct > 0)
              [context.tr('pdf_lbl_imposto_lucro'), '${estudo.aliquotaImpostoLucroPct.toStringAsFixed(1)}%'],
          ]),
          pw.SizedBox(height: 14),

// 2. Discriminação de Investimentos (CAPEX)
          _buildSecaoTitulo(context.tr('pdf_sec_2'), corPrimaria),
          _buildTabelaDuasColunas([
            ...estudo.investimentosIniciais.map((i) => [i.nome, fmtMoeda(i.valor)]),
            [context.tr('pdf_lbl_ncg'), fmtMoeda(resRealista.necessidadeCapitalGiro)],
            [context.tr('pdf_lbl_inv_total'), fmtMoeda(resRealista.investimentoTotalComGiro)],
          ]),
          pw.SizedBox(height: 14),

// 3. Discriminação de Custos Fixos e Variáveis
          _buildSecaoTitulo(context.tr('pdf_sec_3'), corPrimaria),
          _buildTabelaDuasColunas([
            ...estudo.custosFixosMensais.map((c) => [
              '${c.nome} (${c.isNaoDesembolsavel ? context.tr('pdf_tag_nao_desemb') : context.tr('pdf_tag_fixo')})',
              fmtMoeda(c.valor),
            ]),
            ...estudo.custosDiretosUnitarios.map((d) => ['${d.nome} (${context.tr('pdf_tag_direto')})', fmtMoeda(d.valor)]),
            ...estudo.despesasVariaveisVenda.map((v) => [
              '${v.nome} (${context.tr('pdf_tag_variavel')})',
              v.isPercentual ? '${v.valor.toStringAsFixed(1)}%' : fmtMoeda(v.valor),
            ]),
            [context.tr('pdf_lbl_custo_dir_ajust'), fmtMoeda(resRealista.custoDiretoUnitarioAjustado)],
            [context.tr('pdf_lbl_mcu'), fmtMoeda(resRealista.margemContribuicaoUnitaria)],
          ]),
          pw.SizedBox(height: 14),

// 4. Financiamento (se aplicável)
          if (estudo.financiamento.valorFinanciado > 0 || estudo.financiamento.capitalProprioDisponivel > 0) ...[
            _buildSecaoTitulo(context.tr('pdf_sec_4'), corPrimaria),
            _buildTabelaDuasColunas([
              if (estudo.financiamento.capitalProprioDisponivel > 0)
                [context.tr('pdf_lbl_cap_disp'), fmtMoeda(estudo.financiamento.capitalProprioDisponivel)],
              [context.tr('pdf_lbl_val_fin'), fmtMoeda(estudo.financiamento.valorFinanciado)],
              [context.tr('pdf_lbl_cap_proprio'), fmtMoeda(resRealista.capitalProprioNecessario)],
              if (estudo.financiamento.valorFinanciado > 0) ...[
                [
                  context.tr('pdf_lbl_cond_fin'),
                  '${estudo.financiamento.taxaJurosAnualPct}% a.a. • ${estudo.financiamento.prazoMeses}m • ${estudo.financiamento.carenciaMeses}m',
                ],
                [context.tr('pdf_lbl_prestacao'), fmtMoeda(resRealista.parcelaMensalPrice)],
              ],
            ]),
            pw.SizedBox(height: 14),
          ],

// 5. Resumo de Resultados e Equilíbrio
          _buildSecaoTitulo(context.tr('pdf_sec_5'), corPrimaria),
          _buildTabelaDuasColunas([
            [context.tr('pdf_lbl_faturacao'), fmtMoeda(resRealista.faturamentoMensalPrevisto)],
            [
              context.tr('pdf_lbl_ebitda'),
              '${fmtMoeda(resRealista.ebitdaMensal)} (${resRealista.margemEbitdaPct.toStringAsFixed(1)}%)',
            ],
            [
              context.tr('pdf_lbl_lucro_liq'),
              '${fmtMoeda(resRealista.lucroLiquidoMensal)} (${resRealista.lucratividadePct.toStringAsFixed(1)}%)',
            ],
            [context.tr('pdf_lbl_roi'), '${resRealista.rentabilidadeAnualPct.toStringAsFixed(1)}% a.a.'],
            [
              context.tr('pdf_lbl_pec'),
              '${fmtMoeda(resRealista.pontoEquilibrioContabilValor)} (${resRealista.pontoEquilibrioContabilUnidades.ceil()}$unSufixo)',
            ],
            [context.tr('pdf_lbl_pef'), fmtMoeda(resRealista.pontoEquilibrioFinanceiroValor)],
            [context.tr('pdf_lbl_pee'), fmtMoeda(resRealista.pontoEquilibrioEconomicoValor)],
            [context.tr('pdf_lbl_mso'), '${resRealista.margemSegurancaOperacionalPct.toStringAsFixed(1)}%'],
          ]),
          pw.SizedBox(height: 14),

// 6. Análise de Sensibilidade
          _buildSecaoTitulo(context.tr('pdf_sec_6'), corPrimaria),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 9.5),
            headerDecoration: pw.BoxDecoration(color: corPrimaria),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            headers: [
              context.tr('comp_col_indicador'),
              context.tr('cenario_pessimista'),
              context.tr('cenario_realista'),
              context.tr('cenario_otimista'),
            ],
            data: [
              [context.tr('comp_ind_vpl'), fmtMoeda(resPessimista.vpl), fmtMoeda(resRealista.vpl), fmtMoeda(resOtimista.vpl)],
              [
                context.tr('comp_ind_tir'),
                resPessimista.tirAnualPct != null ? '${resPessimista.tirAnualPct!.toStringAsFixed(1)}%' : '--',
                resRealista.tirAnualPct != null ? '${resRealista.tirAnualPct!.toStringAsFixed(1)}%' : '--',
                resOtimista.tirAnualPct != null ? '${resOtimista.tirAnualPct!.toStringAsFixed(1)}%' : '--',
              ],
              [
                context.tr('comp_ind_payback'),
                resPessimista.paybackSimplesMeses != null ? '${resPessimista.paybackSimplesMeses!.toStringAsFixed(1)} m' : '--',
                resRealista.paybackSimplesMeses != null ? '${resRealista.paybackSimplesMeses!.toStringAsFixed(1)} m' : '--',
                resOtimista.paybackSimplesMeses != null ? '${resOtimista.paybackSimplesMeses!.toStringAsFixed(1)} m' : '--',
              ],
              [
                context.tr('kpi_payback_descontado'),
                resPessimista.paybackDescontadoMeses != null ? '${resPessimista.paybackDescontadoMeses!.toStringAsFixed(1)} m' : '--',
                resRealista.paybackDescontadoMeses != null ? '${resRealista.paybackDescontadoMeses!.toStringAsFixed(1)} m' : '--',
                resOtimista.paybackDescontadoMeses != null ? '${resOtimista.paybackDescontadoMeses!.toStringAsFixed(1)} m' : '--',
              ],
            ],
          ),
          pw.SizedBox(height: 14),
// 7. Evolução Trimestral do Fluxo de Caixa Acumulado
          _buildSecaoTitulo(context.tr('pdf_sec_7'), corPrimaria),
          _buildTabelaFluxoTrimestral(
            resRealista.fluxoCaixaAcumulado,
            fmtMoeda,
            corPrimaria,
            mesLabel: mesLabel,
            colPeriodo: context.tr('pdf_col_periodo'),
            colSaldo: context.tr('pdf_col_saldo_acum'),
          ),
        ],
      ),
    );
    final bytes = await pdf.save();
    await _descarregarPdf(bytes, 'Viabiliza_Detalhado${estudo.tituloProjeto}');
  }
  /// 2. RELATÓRIO COMPARATIVO ENTRE DOIS ESTUDOS (CENÁRIO A vs CENÁRIO B)
  static Future exportarComparativo(
      BuildContext context,
      EstudoViabilidade estudoA,
      EstudoViabilidade estudoB,
      ) async {
    final simbolo = MoedaService.simbolo;
    final appName = context.tr('app_name');
    final dataFormatada = DateFormat('dd/MM/yyyy').format(DateTime.now());
    final unSufixo = context.tr('comp_sufixo_un');
    final mesesLabel = context.tr('pdf_unidade_meses');
    final resA = MotorFinanceiro.calcular(estudoA);
    final resB = MotorFinanceiro.calcular(estudoB);
    String fmtMoeda(double v) => '$simbolo ${v.toStringAsFixed(2)}';
    String fmtDeltaMoeda(double a, double b) {
      final diff = b - a;
      final sinal = diff >= 0 ? '+' : '';
      return '$sinal$simbolo ${diff.toStringAsFixed(2)}';
    }
    final pdf = pw.Document(
      title: '${context.tr('comp_titulo_tela')} - $appName',
      author: appName,
    );
    final fontRegular = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();
    final corPrimaria = PdfColor.fromHex('#1B4965');
    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (ctx) => _buildHeader(
          appName: appName,
          subtitulo: context.tr('pdf_comp_subtitulo'),
          titulo: '${estudoA.tituloProjeto}  VS  ${estudoB.tituloProjeto}',
          data: dataFormatada,
          corPrimaria: corPrimaria,
        ),
        footer: (ctx) => _buildFooter(ctx, appName, context.tr('disclaimer_texto_curto')),
        build: (ctx) => [
          _buildSecaoTitulo(context.tr('pdf_comp_secao'), corPrimaria),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 9),
            headerDecoration: pw.BoxDecoration(color: corPrimaria),
            cellStyle: const pw.TextStyle(fontSize: 8.5),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            headers: [
              context.tr('comp_col_indicador'),
              context.tr('home_badge_cenario_a'),
              context.tr('home_badge_cenario_b'),
              context.tr('comp_col_diff'),
            ],
            data: [
              [
                context.tr('comp_ind_volume'),
                estudoA.volumeVendasMensalPrevisto.toStringAsFixed(0),
                estudoB.volumeVendasMensalPrevisto.toStringAsFixed(0),
                '${(estudoB.volumeVendasMensalPrevisto - estudoA.volumeVendasMensalPrevisto).toStringAsFixed(0)}$unSufixo',
              ],
              [
                context.tr('comp_ind_preco'),
                fmtMoeda(estudoA.precoVendaUnitario),
                fmtMoeda(estudoB.precoVendaUnitario),
                fmtDeltaMoeda(estudoA.precoVendaUnitario, estudoB.precoVendaUnitario),
              ],
              [
                context.tr('comp_ind_capex'),
                fmtMoeda(resA.investimentoTotalComGiro - resA.necessidadeCapitalGiro),
                fmtMoeda(resB.investimentoTotalComGiro - resB.necessidadeCapitalGiro),
                fmtDeltaMoeda(
                  resA.investimentoTotalComGiro - resA.necessidadeCapitalGiro,
                  resB.investimentoTotalComGiro - resB.necessidadeCapitalGiro,
                ),
              ],
              [
                context.tr('comp_ind_ncg'),
                fmtMoeda(resA.necessidadeCapitalGiro),
                fmtMoeda(resB.necessidadeCapitalGiro),
                fmtDeltaMoeda(resA.necessidadeCapitalGiro, resB.necessidadeCapitalGiro),
              ],
              [
                context.tr('comp_ind_inv_total'),
                fmtMoeda(resA.investimentoTotalComGiro),
                fmtMoeda(resB.investimentoTotalComGiro),
                fmtDeltaMoeda(resA.investimentoTotalComGiro, resB.investimentoTotalComGiro),
              ],
              [
                context.tr('comp_ind_faturacao'),
                fmtMoeda(resA.faturamentoMensalPrevisto),
                fmtMoeda(resB.faturamentoMensalPrevisto),
                fmtDeltaMoeda(resA.faturamentoMensalPrevisto, resB.faturamentoMensalPrevisto),
              ],
              [
                context.tr('comp_ind_mcu'),
                fmtMoeda(resA.margemContribuicaoUnitaria),
                fmtMoeda(resB.margemContribuicaoUnitaria),
                fmtDeltaMoeda(resA.margemContribuicaoUnitaria, resB.margemContribuicaoUnitaria),
              ],
              [
                context.tr('comp_ind_ebitda'),
                fmtMoeda(resA.ebitdaMensal),
                fmtMoeda(resB.ebitdaMensal),
                fmtDeltaMoeda(resA.ebitdaMensal, resB.ebitdaMensal),
              ],
              [
                context.tr('comp_ind_lucro'),
                fmtMoeda(resA.lucroLiquidoMensal),
                fmtMoeda(resB.lucroLiquidoMensal),
                fmtDeltaMoeda(resA.lucroLiquidoMensal, resB.lucroLiquidoMensal),
              ],
              [
                context.tr('pdf_lbl_roi'),
                '${resA.rentabilidadeAnualPct.toStringAsFixed(1)}%',
                '${resB.rentabilidadeAnualPct.toStringAsFixed(1)}%',
                '${(resB.rentabilidadeAnualPct - resA.rentabilidadeAnualPct).toStringAsFixed(1)} p.p.',
              ],
              [
                context.tr('comp_ind_pec'),
                '${fmtMoeda(resA.pontoEquilibrioContabilValor)} (${resA.pontoEquilibrioContabilUnidades.ceil()}$unSufixo)',
                '${fmtMoeda(resB.pontoEquilibrioContabilValor)} (${resB.pontoEquilibrioContabilUnidades.ceil()}$unSufixo)',
                fmtDeltaMoeda(resA.pontoEquilibrioContabilValor, resB.pontoEquilibrioContabilValor),
              ],
              [
                context.tr('comp_ind_mso'),
                '${resA.margemSegurancaOperacionalPct.toStringAsFixed(1)}%',
                '${resB.margemSegurancaOperacionalPct.toStringAsFixed(1)}%',
                '${(resB.margemSegurancaOperacionalPct - resA.margemSegurancaOperacionalPct).toStringAsFixed(1)} p.p.',
              ],
              [
                context.tr('comp_ind_vpl'),
                fmtMoeda(resA.vpl),
                fmtMoeda(resB.vpl),
                fmtDeltaMoeda(resA.vpl, resB.vpl),
              ],
              [
                context.tr('comp_ind_tir'),
                resA.tirAnualPct != null ? '${resA.tirAnualPct!.toStringAsFixed(1)}%' : '--',
                resB.tirAnualPct != null ? '${resB.tirAnualPct!.toStringAsFixed(1)}%' : '--',
                (resA.tirAnualPct != null && resB.tirAnualPct != null)
                    ? '${(resB.tirAnualPct! - resA.tirAnualPct!).toStringAsFixed(1)} p.p.'
                    : '--',
              ],
              [
                context.tr('comp_ind_payback'),
                resA.paybackSimplesMeses != null ? '${resA.paybackSimplesMeses!.toStringAsFixed(1)} $mesesLabel' : '--',
                resB.paybackSimplesMeses != null ? '${resB.paybackSimplesMeses!.toStringAsFixed(1)} $mesesLabel' : '--',
                (resA.paybackSimplesMeses != null && resB.paybackSimplesMeses != null)
                    ? '${(resB.paybackSimplesMeses! - resA.paybackSimplesMeses!).toStringAsFixed(1)} $mesesLabel'
                    : '--',
              ],
            ],
          ),
        ],
      ),
    );
    final bytes = await pdf.save();
    await _descarregarPdf(bytes, 'Viabiliza_Comparativo${estudoA.tituloProjeto}vs${estudoB.tituloProjeto}');
  }
  static pw.Widget _buildHeader({
    required String appName,
    required String subtitulo,
    required String titulo,
    required String data,
    required PdfColor corPrimaria,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(appName.toUpperCase(), style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: corPrimaria)),
            pw.Text(data, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
          ],
        ),
        pw.SizedBox(height: 3),
        pw.Text(subtitulo, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
        pw.Text(titulo, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.Divider(color: corPrimaria, thickness: 1.5),
        pw.SizedBox(height: 6),
      ],
    );
  }
  static pw.Widget _buildFooter(pw.Context ctx, String appName, String disclaimer) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      padding: const pw.EdgeInsets.only(top: 6),
      decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300, width: 0.5))),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(child: pw.Text(disclaimer, style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey600))),
          pw.SizedBox(width: 12),
          pw.Text('$appName • ${ctx.pageNumber} / ${ctx.pagesCount}', style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700)),
        ],
      ),
    );
  }
  static pw.Widget _buildSecaoTitulo(String titulo, PdfColor cor) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Text(titulo, style: pw.TextStyle(fontSize: 11.5, fontWeight: pw.FontWeight.bold, color: cor)),
    );
  }
  static pw.Widget _buildTabelaDuasColunas(List<List> linhas) {
    return pw.TableHelper.fromTextArray(
      headers: null,
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      columnWidths: {0: const pw.FlexColumnWidth(2.3), 1: const pw.FlexColumnWidth(1.2)},
      data: linhas,
    );
  }
  static pw.Widget _buildTabelaFluxoTrimestral(
      List fluxoAcumulado,
      String Function(double) fmtMoeda,
      PdfColor cor, {
        required String mesLabel,
        required String colPeriodo,
        required String colSaldo,
      }) {
    final List<List> linhas = [];
    for (int m = 0; m < fluxoAcumulado.length; m += 3) {
      linhas.add(['$mesLabel $m', fmtMoeda(fluxoAcumulado[m])]);
    }
    if ((fluxoAcumulado.length - 1) % 3 != 0) {
      final ultimo = fluxoAcumulado.length - 1;
      linhas.add(['$mesLabel $ultimo', fmtMoeda(fluxoAcumulado[ultimo])]);
    }
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 9),
      headerDecoration: pw.BoxDecoration(color: cor),
      cellStyle: const pw.TextStyle(fontSize: 8.5),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      headers: [colPeriodo, colSaldo],
      data: linhas,
    );
  }
}