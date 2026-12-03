import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/estudo_viabilidade.dart';
import '../services/motor_financeiro.dart';


class CardMixProdutos extends StatelessWidget {
  final List<ProdutoMix> produtos;
  final ResultadoViabilidade resultado;
  final VoidCallback onChanged;


  const CardMixProdutos({
    super.key,
    required this.produtos,
    required this.resultado,
    required this.onChanged,
  });


  @override
  Widget build(BuildContext context) {
    final simbolo = context.tr('currency_symbol');


    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(context.tr('titulo_mix_produtos'), style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => _abrirDialogoProduto(context),
                ),
              ],
            ),
            if (produtos.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  'Modo Produto Único ativo (adiciona itens para simular mix).',
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),
            ...produtos.asMap().entries.map((entry) {
              final idx = entry.key;
              final p = entry.value;
              final peUnidades = resultado.pontoEquilibrioPorProdutoUnidades[p.nome];


              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('${p.nome} (${p.participacaoVendasPct.toStringAsFixed(0)}%)'),
                subtitle: Text(
                  'PV: $simbolo ${p.precoVenda.toStringAsFixed(2)}  •  CD: $simbolo ${p.custoDiretoUnitario.toStringAsFixed(2)}'
                      '${peUnidades != null ? "  •  PE: ${peUnidades.ceil()} un." : ""}',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    produtos.removeAt(idx);
                    onChanged();
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }


  void _abrirDialogoProduto(BuildContext context) {
    final nomeCtrl = TextEditingController();
    final precoCtrl = TextEditingController();
    final custoCtrl = TextEditingController();
    final partCtrl = TextEditingController(text: '50');


    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('titulo_mix_produtos')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nomeCtrl, decoration: InputDecoration(labelText: context.tr('label_descricao'))),
            const SizedBox(height: 8),
            TextField(
              controller: precoCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: context.tr('label_preco_venda')),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: custoCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: context.tr('grupo_custos_diretos')),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: partCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: context.tr('label_participacao_pct')),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.tr('btn_cancelar'))),
          FilledButton(
            onPressed: () {
              final pv = double.tryParse(precoCtrl.text.replaceAll(',', '.')) ?? 0.0;
              final cd = double.tryParse(custoCtrl.text.replaceAll(',', '.')) ?? 0.0;
              final part = double.tryParse(partCtrl.text.replaceAll(',', '.')) ?? 0.0;
              if (nomeCtrl.text.isNotEmpty && pv > 0 && part > 0) {
                produtos.add(ProdutoMix(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  nome: nomeCtrl.text.trim(),
                  precoVenda: pv,
                  custoDiretoUnitario: cd,
                  participacaoVendasPct: part,
                ));
                onChanged();
                Navigator.pop(ctx);
              }
            },
            child: Text(context.tr('btn_guardar')),
          ),
        ],
      ),
    );
  }
}