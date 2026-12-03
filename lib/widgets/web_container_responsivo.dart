import 'package:flutter/material.dart';

class WebContainerResponsivo extends StatelessWidget {
  final Widget child;
  final double larguraMaxima;

  const WebContainerResponsivo({
    super.key,
    required this.child,
    this.larguraMaxima = 960,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final corFundoWeb = isDark
        ? const Color(0xFF0F1419)
        : const Color(0xFFE9EFF5);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        return Container(
          color: corFundoWeb,
          alignment: Alignment.topCenter,
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? 8 : 20,
            horizontal: isMobile ? 10 : 16,
          ),
          child: Container(
            constraints: BoxConstraints(maxWidth: larguraMaxima),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
              border: Border.all(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.35),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        );
      },
    );
  }
}