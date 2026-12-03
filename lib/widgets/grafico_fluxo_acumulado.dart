import 'dart:math';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/motor_financeiro.dart';


class GraficoFluxoAcumulado extends StatefulWidget {
  final ResultadoViabilidade resultado;


  const GraficoFluxoAcumulado({super.key, required this.resultado});


  @override
  State<GraficoFluxoAcumulado> createState() => _GraficoFluxoAcumuladoState();
}


class _GraficoFluxoAcumuladoState extends State<GraficoFluxoAcumulado> {
  int? _mesSelecionado;


  @override
  Widget build(BuildContext context) {
    final dados = widget.resultado.fluxoCaixaAcumulado;
    if (dados.length < 2) return const SizedBox.shrink();


    final simbolo = context.tr('currency_symbol');
    final int mesAtivo = (_mesSelecionado ?? (dados.length - 1)).clamp(0, dados.length - 1);
    final double valorAtivo = dados[mesAtivo];


    return Card(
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('titulo_grafico_payback'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (valorAtivo >= 0 ? Colors.green : Colors.red).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${context.tr('label_mes')} $mesAtivo: $simbolo ${valorAtivo.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: valorAtivo >= 0 ? Colors.green.shade800 : Colors.red.shade800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 190,
              width: double.infinity,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    onPanDown: (details) => _atualizarToque(details.localPosition.dx, constraints.maxWidth, dados.length),
                    onPanUpdate: (details) => _atualizarToque(details.localPosition.dx, constraints.maxWidth, dados.length),
                    child: CustomPaint(
                      painter: _FluxoPainter(
                        dados: dados,
                        paybackMes: widget.resultado.paybackSimplesMeses,
                        mesSelecionado: _mesSelecionado,
                        corPrimaria: Theme.of(context).colorScheme.primary,
                        corTexto: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${context.tr('label_mes')} 0', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                Text(
                  context.tr('dica_toque_grafico'),
                  style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
                ),
                Text('${context.tr('label_mes')} ${dados.length - 1}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
  }


  void _atualizarToque(double dx, double larguraTotal, int totalPontos) {
    final double proporcao = (dx / larguraTotal).clamp(0.0, 1.0);
    final int indice = (proporcao * (totalPontos - 1)).round();
    setState(() {
      _mesSelecionado = indice;
    });
  }
}


class _FluxoPainter extends CustomPainter {
  final List<double> dados;
  final double? paybackMes;
  final int? mesSelecionado;
  final Color corPrimaria;
  final Color corTexto;


  _FluxoPainter({
    required this.dados,
    required this.paybackMes,
    required this.mesSelecionado,
    required this.corPrimaria,
    required this.corTexto,
  });


  @override
  void paint(Canvas canvas, Size size) {
    final double minVal = min(0.0, dados.reduce(min));
    final double maxVal = max(0.0, dados.reduce(max));
    final double amplitude = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);


    double yParaValor(double val) {
      return size.height - ((val - minVal) / amplitude) * size.height;
    }


    double xParaIndice(int i) {
      return (i / (dados.length - 1)) * size.width;
    }


    final double yZero = yParaValor(0.0);


    // 1. Linha tracejada do Zero (Break-even de caixa)
    final paintZero = Paint()
      ..color = Colors.grey.withValues(alpha: 0.6)
      ..strokeWidth = 1.2;
    const double dashWidth = 5;
    const double dashSpace = 4;
    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(Offset(startX, yZero), Offset(startX + dashWidth, yZero), paintZero);
      startX += dashWidth + dashSpace;
    }


    // 2. Construção do Caminho (Path) da curva
    final path = Path();
    for (int i = 0; i < dados.length; i++) {
      final x = xParaIndice(i);
      final y = yParaValor(dados[i]);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }


    // 3. Preenchimento suave sob a curva
    final fillPath = Path.from(path)
      ..lineTo(size.width, yZero)
      ..lineTo(0, yZero)
      ..close();


    final paintFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.green.withValues(alpha: 0.22),
          Colors.red.withValues(alpha: 0.18),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, paintFill);


    // 4. Linha principal da evolução de caixa
    final paintLinha = Paint()
      ..color = corPrimaria
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, paintLinha);


    // 5. Marcador do Payback (ponto onde cruza o zero)
    if (paybackMes != null && paybackMes! <= (dados.length - 1)) {
      final double xPayback = (paybackMes! / (dados.length - 1)) * size.width;
      canvas.drawCircle(
        Offset(xPayback, yZero),
        5.5,
        Paint()..color = Colors.green.shade700,
      );
      canvas.drawCircle(
        Offset(xPayback, yZero),
        2.5,
        Paint()..color = Colors.white,
      );
    }


    // 6. Cursor interativo ao tocar no gráfico
    if (mesSelecionado != null && mesSelecionado! < dados.length) {
      final double xSel = xParaIndice(mesSelecionado!);
      final double ySel = yParaValor(dados[mesSelecionado!]);


      canvas.drawLine(
        Offset(xSel, 0),
        Offset(xSel, size.height),
        Paint()
          ..color = corTexto.withValues(alpha: 0.35)
          ..strokeWidth = 1,
      );
      canvas.drawCircle(Offset(xSel, ySel), 5, Paint()..color = corPrimaria);
    }
  }


  @override
  bool shouldRepaint(covariant _FluxoPainter oldDelegate) => true;
}