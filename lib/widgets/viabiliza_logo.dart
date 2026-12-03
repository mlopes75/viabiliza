import 'package:flutter/material.dart';

class ViabilizaLogo extends StatelessWidget {
  final double tamanho;
  final bool mostrarTexto;

  const ViabilizaLogo({
    super.key,
    this.tamanho = 30,
    this.mostrarTexto = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(tamanho * 0.22),
          child: CustomPaint(
            size: Size(tamanho, tamanho),
            painter: _LogoPainter(),
          ),
        ),
        if (mostrarTexto) ...[
          const SizedBox(width: 10),
          const Text(
            'Viabiliza',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.3),
          ),
        ],
      ],
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Fundo Azul Petróleo
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF1B4965),
    );

    // Barras de fundo
    final paintBarra = Paint()..color = const Color(0xFF2A6F97);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.26, h * 0.54, w * 0.09, h * 0.22),
        Radius.circular(w * 0.02),
      ),
      paintBarra,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.39, h * 0.43, w * 0.09, h * 0.33),
        Radius.circular(w * 0.02),
      ),
      paintBarra,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.52, h * 0.31, w * 0.09, h * 0.45),
        Radius.circular(w * 0.02),
      ),
      paintBarra,
    );

    // Perna esquerda do V (Branco)
    final paintBranco = Paint()
      ..color = Colors.white
      ..strokeWidth = w * 0.11
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(w * 0.25, h * 0.46),
      Offset(w * 0.43, h * 0.68),
      paintBranco,
    );

    // Perna direita ascendente do V (Verde Esmeralda)
    final paintVerde = Paint()
      ..color = const Color(0xFF2EC4B6)
      ..strokeWidth = w * 0.11
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(w * 0.43, h * 0.68),
      Offset(w * 0.76, h * 0.29),
      paintVerde,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}