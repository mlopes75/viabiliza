import 'dart:math';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/estudo_viabilidade.dart';
import '../services/motor_financeiro.dart';
import '../services/gerador_pdf_viabilidade.dart';
import '../widgets/web_container_responsivo.dart';

class ComparadorEstudosScreen extends StatefulWidget {
  final List<EstudoViabilidade> estudos;
  final EstudoViabilidade? estudoInicialA;
  final EstudoViabilidade? estudoInicialB;

  const ComparadorEstudosScreen({
    super.key,
    required this.estudos,
    this.estudoInicialA,
    this.estudoInicialB,
  });

  @override
  State<ComparadorEstudosScreen> createState() => _ComparadorEstudosScreenState();
}

class _ComparadorEstudosScreenState extends State<ComparadorEstudosScreen> {
  late EstudoViabilidade _estudoA;
  late EstudoViabilidade _estudoB;
  CenarioSimulacao _cenario = CenarioSimulacao.realista;

  @override
  void initState() {
    super.initState();
    _estudoA = widget.estudoInicialA ?? widget.estudos[0];
    _estudoB = widget.estudoInicialB ??
        (widget.estudos.length > 1 ? widget.estudos[1] : widget.estudos[0]);
  }

  @override
  Widget build(BuildContext context) {
    final simbolo = context.tr('currency_symbol');
    final unSufixo = context.tr('comp_sufixo_un');
    final mesSufixo = context.tr('comp_sufixo_mes');
    final resA = MotorFinanceiro.calcular(_estudoA, cenario: _cenario);
    final resB = MotorFinanceiro.calcular(_estudoB, cenario: _cenario);
    final bool mesmoEstudo = _estudoA.id == _estudoB.id;

    String fmtMoeda(double v) => '$simbolo ${v.toStringAsFixed(0)}';
    String fmtMoedaDec(double v) => '$simbolo ${v.toStringAsFixed(2)}';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(context.tr('comp_titulo_tela')),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: context.tr('comp_tooltip_pdf'),
            onPressed: () => GeradorPdfViabilidade.exportarComparativo(
              context,
              _estudoA,
              _estudoB,
            ),
          ),
        ],
      ),
      body: WebContainerResponsivo(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildSeletorEstudo(
                    label: context.tr('comp_estudo_a_label'),
                    cor: const Color(0xFF1B4965),
                    valor: _estudoA,
                    onChanged: (v) => setState(() => _estudoA = v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSeletorEstudo(
                    label: context.tr('comp_estudo_b_label'),
                    cor: const Color(0xFFE07A5F),
                    valor: _estudoB,
                    onChanged: (v) => setState(() => _estudoB = v),
                  ),
                ),
              ],
            ),
            if (mesmoEstudo) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  context.tr('comp_aviso_mesmo_estudo'),
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
            const SizedBox(height: 14),
            SegmentedButton<CenarioSimulacao>(
              segments: [
                ButtonSegment(value: CenarioSimulacao.pessimista, label: Text(context.tr('cenario_pessimista'))),
                ButtonSegment(value: CenarioSimulacao.realista, label: Text(context.tr('cenario_realista'))),
                ButtonSegment(value: CenarioSimulacao.otimista, label: Text(context.tr('cenario_otimista'))),
              ],
              selected: {_cenario},
              onSelectionChanged: (novo) => setState(() => _cenario = novo.first),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Theme.of(context).dividerColor.withValues(alpha: 0.4)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('comp_titulo_grafico'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 16,
                      children: [
                        _buildLegenda(const Color(0xFF1B4965), 'A: ${_estudoA.tituloProjeto}'),
                        _buildLegenda(const Color(0xFFE07A5F), 'B: ${_estudoB.tituloProjeto}'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _ComparadorFluxoPainter(
                          dadosA: resA.fluxoCaixaAcumulado,
                          dadosB: resB.fluxoCaixaAcumulado,
                          corA: const Color(0xFF1B4965),
                          corB: const Color(0xFFE07A5F),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Theme.of(context).dividerColor.withValues(alpha: 0.4)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        context.tr('comp_titulo_tabela'),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ),
                    _buildCabecalhoTabela(context),
                    const Divider(),
                    _buildLinhaComparativa(
                      context.tr('comp_ind_volume'),
                      '${_estudoA.volumeVendasMensalPrevisto.toStringAsFixed(0)}$unSufixo',
                      '${_estudoB.volumeVendasMensalPrevisto.toStringAsFixed(0)}$unSufixo',
                      _estudoB.volumeVendasMensalPrevisto - _estudoA.volumeVendasMensalPrevisto,
                      sufixo: unSufixo,
                    ),
                    _buildLinhaComparativa(
                      context.tr('comp_ind_preco'),
                      fmtMoedaDec(_estudoA.precoVendaUnitario),
                      fmtMoedaDec(_estudoB.precoVendaUnitario),
                      _estudoB.precoVendaUnitario - _estudoA.precoVendaUnitario,
                      prefixo: '$simbolo ',
                      decimais: 2,
                    ),
                    _buildLinhaComparativa(
                      context.tr('comp_ind_capex'),
                      fmtMoeda(resA.investimentoTotalComGiro - resA.necessidadeCapitalGiro),
                      fmtMoeda(resB.investimentoTotalComGiro - resB.necessidadeCapitalGiro),
                      (resB.investimentoTotalComGiro - resB.necessidadeCapitalGiro) -
                          (resA.investimentoTotalComGiro - resA.necessidadeCapitalGiro),
                      prefixo: '$simbolo ',
                      inversoMelhor: true,
                    ),
                    _buildLinhaComparativa(
                      context.tr('comp_ind_ncg'),
                      fmtMoeda(resA.necessidadeCapitalGiro),
                      fmtMoeda(resB.necessidadeCapitalGiro),
                      resB.necessidadeCapitalGiro - resA.necessidadeCapitalGiro,
                      prefixo: '$simbolo ',
                      inversoMelhor: true,
                    ),
                    _buildLinhaComparativa(
                      context.tr('comp_ind_inv_total'),
                      fmtMoeda(resA.investimentoTotalComGiro),
                      fmtMoeda(resB.investimentoTotalComGiro),
                      resB.investimentoTotalComGiro - resA.investimentoTotalComGiro,
                      prefixo: '$simbolo ',
                      inversoMelhor: true,
                    ),
                    const Divider(),
                    _buildLinhaComparativa(
                      context.tr('comp_ind_faturacao'),
                      fmtMoeda(resA.faturamentoMensalPrevisto),
                      fmtMoeda(resB.faturamentoMensalPrevisto),
                      resB.faturamentoMensalPrevisto - resA.faturamentoMensalPrevisto,
                      prefixo: '$simbolo ',
                    ),
                    _buildLinhaComparativa(
                      context.tr('comp_ind_mcu'),
                      fmtMoedaDec(resA.margemContribuicaoUnitaria),
                      fmtMoedaDec(resB.margemContribuicaoUnitaria),
                      resB.margemContribuicaoUnitaria - resA.margemContribuicaoUnitaria,
                      prefixo: '$simbolo ',
                      decimais: 2,
                    ),
                    _buildLinhaComparativa(
                      context.tr('comp_ind_ebitda'),
                      fmtMoeda(resA.ebitdaMensal),
                      fmtMoeda(resB.ebitdaMensal),
                      resB.ebitdaMensal - resA.ebitdaMensal,
                      prefixo: '$simbolo ',
                    ),
                    _buildLinhaComparativa(
                      context.tr('comp_ind_lucro'),
                      fmtMoeda(resA.lucroLiquidoMensal),
                      fmtMoeda(resB.lucroLiquidoMensal),
                      resB.lucroLiquidoMensal - resA.lucroLiquidoMensal,
                      prefixo: '$simbolo ',
                    ),
                    const Divider(),
                    _buildLinhaComparativa(
                      context.tr('comp_ind_pec'),
                      fmtMoeda(resA.pontoEquilibrioContabilValor),
                      fmtMoeda(resB.pontoEquilibrioContabilValor),
                      resB.pontoEquilibrioContabilValor - resA.pontoEquilibrioContabilValor,
                      prefixo: '$simbolo ',
                      inversoMelhor: true,
                    ),
                    _buildLinhaComparativa(
                      context.tr('comp_ind_mso'),
                      '${resA.margemSegurancaOperacionalPct.toStringAsFixed(1)}%',
                      '${resB.margemSegurancaOperacionalPct.toStringAsFixed(1)}%',
                      resB.margemSegurancaOperacionalPct - resA.margemSegurancaOperacionalPct,
                      sufixo: '%',
                      decimais: 1,
                    ),
                    const Divider(),
                    _buildLinhaComparativa(
                      context.tr('comp_ind_vpl'),
                      fmtMoeda(resA.vpl),
                      fmtMoeda(resB.vpl),
                      resB.vpl - resA.vpl,
                      prefixo: '$simbolo ',
                      destaque: true,
                    ),
                    _buildLinhaComparativa(
                      context.tr('comp_ind_tir'),
                      resA.tirAnualPct != null ? '${resA.tirAnualPct!.toStringAsFixed(1)}%' : '--',
                      resB.tirAnualPct != null ? '${resB.tirAnualPct!.toStringAsFixed(1)}%' : '--',
                      (resA.tirAnualPct != null && resB.tirAnualPct != null)
                          ? (resB.tirAnualPct! - resA.tirAnualPct!)
                          : null,
                      sufixo: '%',
                      decimais: 1,
                      destaque: true,
                    ),
                    _buildLinhaComparativa(
                      context.tr('comp_ind_payback'),
                      resA.paybackSimplesMeses != null ? '${resA.paybackSimplesMeses!.toStringAsFixed(1)}$mesSufixo' : '--',
                      resB.paybackSimplesMeses != null ? '${resB.paybackSimplesMeses!.toStringAsFixed(1)}$mesSufixo' : '--',
                      (resA.paybackSimplesMeses != null && resB.paybackSimplesMeses != null)
                          ? (resB.paybackSimplesMeses! - resA.paybackSimplesMeses!)
                          : null,
                      sufixo: mesSufixo,
                      decimais: 1,
                      inversoMelhor: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildSeletorEstudo({
    required String label,
    required Color cor,
    required EstudoViabilidade valor,
    required ValueChanged onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cor, width: 1.5),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton(
          value: valor,
          isExpanded: true,
          isDense: true,
          items: widget.estudos.map((e) {
            return DropdownMenuItem(
              value: e,
              child: Text(
                e.tituloProjeto,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            );
          }).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
  Widget _buildLegenda(Color cor, String texto) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: cor, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Text(texto, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
        ),
      ],
    );
  }
  Widget _buildCabecalhoTabela(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              context.tr('comp_col_indicador'),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              context.tr('comp_col_estudo_a'),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1B4965)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              context.tr('comp_col_estudo_b'),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFE07A5F)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              context.tr('comp_col_diff'),
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildLinhaComparativa(
      String titulo,
      String valA,
      String valB,
      double? diff, {
        String prefixo = '',
        String sufixo = '',
        int decimais = 0,
        bool inversoMelhor = false,
        bool destaque = false,
      }) {
    Color corDiff = Colors.grey;
    String textoDiff = '--';
    if (diff != null) {
      final bool isPositivo = diff > 0;
      final bool isMelhor = inversoMelhor ? diff < 0 : diff > 0;
      if (diff.abs() > 0.01) {
        corDiff = isMelhor ? Colors.green.shade700 : Colors.red.shade700;
      }
      final sinal = isPositivo ? '+' : '';
      textoDiff = '$sinal$prefixo${diff.toStringAsFixed(decimais)}$sufixo';
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(titulo, style: TextStyle(fontSize: 12, fontWeight: destaque ? FontWeight.bold : FontWeight.normal)),
          ),
          Expanded(
            flex: 2,
            child: Text(valA, textAlign: TextAlign.right, style: TextStyle(fontSize: 12, fontWeight: destaque ? FontWeight.bold : FontWeight.normal)),
          ),
          Expanded(
            flex: 2,
            child: Text(valB, textAlign: TextAlign.right, style: TextStyle(fontSize: 12, fontWeight: destaque ? FontWeight.bold : FontWeight.normal)),
          ),
          Expanded(
            flex: 2,
            child: Text(textoDiff, textAlign: TextAlign.right, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: corDiff)),
          ),
        ],
      ),
    );
  }
}
class _ComparadorFluxoPainter extends CustomPainter {
  final List dadosA;
  final List dadosB;
  final Color corA;
  final Color corB;
  _ComparadorFluxoPainter({
    required this.dadosA,
    required this.dadosB,
    required this.corA,
    required this.corB,
  });
  @override
  void paint(Canvas canvas, Size size) {
    if (dadosA.isEmpty || dadosB.isEmpty) return;

    double minVal = 0.0;
    double maxVal = 0.0;
    for (final v in dadosA) {
      if (v < minVal) minVal = v;
      if (v > maxVal) maxVal = v;
    }
    for (final v in dadosB) {
      if (v < minVal) minVal = v;
      if (v > maxVal) maxVal = v;
    }

    final double amplitude = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);
    final int maxPontos = max(dadosA.length, dadosB.length);

    double yParaValor(double val) => size.height - ((val - minVal) / amplitude) * size.height;
    double xParaIndice(int i) => (i / max(1, maxPontos - 1)) * size.width;

    final double yZero = yParaValor(0.0);
    canvas.drawLine(
      Offset(0, yZero),
      Offset(size.width, yZero),
      Paint()
        ..color = Colors.grey.withValues(alpha: 0.5)
        ..strokeWidth = 1,
    );

    void desenharCurva(List serie, Color cor) {
      final path = Path();
      for (int i = 0; i < serie.length; i++) {
        final x = xParaIndice(i);
        final y = yParaValor((serie[i] as num).toDouble());
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = cor
          ..strokeWidth = 2.6
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }

    desenharCurva(dadosA, corA);
    desenharCurva(dadosB, corB);
  }

  @override
  bool shouldRepaint(covariant _ComparadorFluxoPainter oldDelegate) => true;
}