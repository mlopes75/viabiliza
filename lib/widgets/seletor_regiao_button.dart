import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/moeda_service.dart';

class SeletorRegiaoButton extends StatelessWidget {
  final VoidCallback? onMoedaAlterada;

  const SeletorRegiaoButton({super.key, this.onMoedaAlterada});

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode.toUpperCase();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ActionChip(
        avatar: const Icon(Icons.language, size: 16),
        label: Text(
          '$lang (${MoedaService.simbolo})',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        visualDensity: VisualDensity.compact,
        onPressed: () => _abrirSeletor(context),
      ),
    );
  }

  void _abrirSeletor(BuildContext context) {
    // Identifica qual opção de idioma está ativa (pt_PT, pt_BR, en_US ou es_ES)
    String chaveLocaleAtual = '${context.locale.languageCode}_${context.locale.countryCode ?? ''}';
    if (!['pt_PT', 'pt_BR', 'en_US', 'es_ES'].contains(chaveLocaleAtual)) {
      chaveLocaleAtual = 'pt_PT';
    }

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Idioma / Language',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Português (PT)'),
                    selected: chaveLocaleAtual == 'pt_PT',
                    onSelected: (_) {
                      context.setLocale(const Locale('pt', 'PT'));
                      setSheetState(() => chaveLocaleAtual = 'pt_PT');
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Português (BR)'),
                    selected: chaveLocaleAtual == 'pt_BR',
                    onSelected: (_) {
                      context.setLocale(const Locale('pt', 'BR'));
                      setSheetState(() => chaveLocaleAtual = 'pt_BR');
                    },
                  ),
                  ChoiceChip(
                    label: const Text('English'),
                    selected: chaveLocaleAtual == 'en_US',
                    onSelected: (_) {
                      context.setLocale(const Locale('en', 'US'));
                      setSheetState(() => chaveLocaleAtual = 'en_US');
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Español'),
                    selected: chaveLocaleAtual == 'es_ES',
                    onSelected: (_) {
                      context.setLocale(const Locale('es', 'ES'));
                      setSheetState(() => chaveLocaleAtual = 'es_ES');
                    },
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'Moeda / Currency',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MoedaService.opcoes.map((m) {
                  final selecionada = MoedaService.simbolo == m.simbolo;
                  return ChoiceChip(
                    label: Text('${m.simbolo} (${m.codigo})'),
                    selected: selecionada,
                    onSelected: (_) async {
                      await MoedaService.definir(m.simbolo);
                      setSheetState(() {});
                      onMoedaAlterada?.call();
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
