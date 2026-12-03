import 'package:flutter/material.dart';

class CampoNumericoExplicativo extends StatelessWidget {
  final TextEditingController? controller;
  final String? initialValue;
  final String labelCurta;
  final String tituloCompleto;
  final String explicacao;
  final String? exemplo;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final bool isInt;

  const CampoNumericoExplicativo({
    super.key,
    this.controller,
    this.initialValue,
    required this.labelCurta,
    required this.tituloCompleto,
    required this.explicacao,
    this.exemplo,
    this.onChanged,
    this.enabled = true,
    this.isInt = false,
  });

  void _mostrarAjuda(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tituloCompleto,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              explicacao,
              style: const TextStyle(fontSize: 14, height: 1.45),
            ),
            if (exemplo != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  exemplo!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      enabled: enabled,
      keyboardType: TextInputType.numberWithOptions(decimal: !isInt),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: labelCurta,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        isDense: true,
        suffixIcon: IconButton(
          icon: Icon(
            Icons.help_outline,
            size: 19,
            color: Theme.of(context).colorScheme.primary,
          ),
          tooltip: '$tituloCompleto — Clique para ver detalhes',
          onPressed: () => _mostrarAjuda(context),
        ),
      ),
    );
  }
}
