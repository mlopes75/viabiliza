import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/estudo_viabilidade.dart';
import '../services/moeda_service.dart';
import '../services/motor_financeiro.dart';
import 'campo_numerico_explicativo.dart';

class CardFinanciamentoPrice extends StatefulWidget {
  final FinanciamentoBancario financiamento;
  final ResultadoViabilidade resultado;
  final ValueChanged<FinanciamentoBancario> onChanged;

  const CardFinanciamentoPrice({
    super.key,
    required this.financiamento,
    required this.resultado,
    required this.onChanged,
  });

  @override
  State<CardFinanciamentoPrice> createState() => _CardFinanciamentoPriceState();
}

class _CardFinanciamentoPriceState extends State<CardFinanciamentoPrice> {
  late TextEditingController _capDispCtrl;
  late TextEditingController _valFinCtrl;
  late TextEditingController _jurosCtrl;
  late TextEditingController _prazoCtrl;
  late TextEditingController _carenciaCtrl;

  @override
  void initState() {
    super.initState();
    final f = widget.financiamento;
    _capDispCtrl = TextEditingController(text: _fmtNum(f.capitalProprioDisponivel));
    _valFinCtrl = TextEditingController(text: _fmtNum(f.valorFinanciado));
    _jurosCtrl = TextEditingController(text: _fmtNum(f.taxaJurosAnualPct));
    _prazoCtrl = TextEditingController(text: f.prazoMeses.toString());
    _carenciaCtrl = TextEditingController(text: f.carenciaMeses.toString());
  }

  String _fmtNum(double v) {
    return v % 1 == 0 ? v.toInt().toString() : v.toString();
  }

  @override
  void didUpdateWidget(covariant CardFinanciamentoPrice oldWidget) {
    super.didUpdateWidget(oldWidget);
    final novoVal = widget.financiamento.valorFinanciado;
    final atualVal = double.tryParse(_valFinCtrl.text.replaceAll(',', '.')) ?? 0.0;

// Sincroniza visualmente quando o botão "Financiar Diferença" altera o valor
    if ((novoVal - atualVal).abs() > 0.009) {
      _valFinCtrl.text = _fmtNum(novoVal);
    }
  }

  @override
  void dispose() {
    _capDispCtrl.dispose();
    _valFinCtrl.dispose();
    _jurosCtrl.dispose();
    _prazoCtrl.dispose();
    _carenciaCtrl.dispose();
    super.dispose();
  }

  void _notificarAlteracao({
    double? capitalDisponivel,
    double? valorFinanciado,
    double? taxaJuros,
    int? prazo,
    int? carencia,
  }) {
    final f = widget.financiamento;
    widget.onChanged(FinanciamentoBancario(
      capitalProprioDisponivel: capitalDisponivel ?? f.capitalProprioDisponivel,
      valorFinanciado: valorFinanciado ?? f.valorFinanciado,
      taxaJurosAnualPct: taxaJuros ?? f.taxaJurosAnualPct,
      prazoMeses: prazo ?? f.prazoMeses,
      carenciaMeses: carencia ?? f.carenciaMeses,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final simbolo = MoedaService.simbolo;
    final f = widget.financiamento;
    final double invTotal = widget.resultado.investimentoTotalComGiro;
    final double capDisp = f.capitalProprioDisponivel;
    final double diferenca = capDisp - invTotal; // Negativo = falta dinheiro

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_balance_outlined, size: 20, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(context.tr('titulo_financiamento'), style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 14),

// 1. CAPITAL PRÓPRIO DISPONÍVEL
            CampoNumericoExplicativo(
              controller: _capDispCtrl,
              labelCurta: 'Meu Capital Disponível ($simbolo)',
              tituloCompleto: 'Capital Próprio Disponível',
              explicacao: 'Montante em dinheiro que já tem disponível para investir no negócio. O sistema compara este valor com o Investimento Total (CAPEX + Fundo de Maneio) para indicar se precisa de financiamento.',
              exemplo: 'Exemplo: Se o projeto precisa de € 462.000 e dispõe de € 300.000, faltam € 162.000 de financiamento.',
              onChanged: (v) {
                final val = double.tryParse(v.replaceAll(',', '.')) ?? 0.0;
                _notificarAlteracao(capitalDisponivel: val);
              },
            ),

// BANNER DE DIAGNÓSTICO DE CAPITAL
            if (capDisp > 0) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: (diferenca >= 0 ? Colors.green : Colors.orange).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      diferenca >= 0 ? Icons.check_circle_outline : Icons.warning_amber_rounded,
                      size: 18,
                      color: diferenca >= 0 ? Colors.green.shade800 : Colors.orange.shade900,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        diferenca >= 0
                            ? 'Capital suficiente! Reserva livre: $simbolo ${diferenca.toStringAsFixed(0)}'
                            : 'Faltam $simbolo ${diferenca.abs().toStringAsFixed(0)} para cobrir CAPEX + Fundo de Maneio.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: diferenca >= 0 ? Colors.green.shade900 : Colors.orange.shade900,
                        ),
                      ),
                    ),
                    if (diferenca < 0)
                      FilledButton.tonal(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () {
                          final valorNecessario = double.parse(diferenca.abs().toStringAsFixed(2));
                          _valFinCtrl.text = _fmtNum(valorNecessario);
                          _notificarAlteracao(valorFinanciado: valorNecessario);
                        },
                        child: const Text('Financiar Diferença', style: TextStyle(fontSize: 11.5)),
                      ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 14),

// 2. VALOR FINANCIADO & JUROS ANUAIS
            Row(
              children: [
                Expanded(
                  child: CampoNumericoExplicativo(
                    controller: _valFinCtrl,
                    labelCurta: 'Financiado ($simbolo)',
                    tituloCompleto: context.tr('label_valor_financiado'),
                    explicacao: 'Montante total pedido ao banco ou instituição financeira. Este valor reduz o Capital Próprio desembolsado no início.',
                    exemplo: 'Exemplo: Se financiar € 162.000, introduza 162000.',
                    onChanged: (v) {
                      final val = double.tryParse(v.replaceAll(',', '.')) ?? 0.0;
                      _notificarAlteracao(valorFinanciado: val);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CampoNumericoExplicativo(
                    controller: _jurosCtrl,
                    labelCurta: 'Juros (% a.a.)',
                    tituloCompleto: context.tr('label_juros_anual'),
                    explicacao: 'Taxa de juro anual efetiva cobrada pelo empréstimo bancário (Tabela Price).',
                    exemplo: 'Exemplo: Para uma taxa de 8,5% ao ano, introduza 8.5.',
                    onChanged: (v) {
                      final val = double.tryParse(v.replaceAll(',', '.')) ?? 0.0;
                      _notificarAlteracao(taxaJuros: val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

// 3. PRAZO & CARÊNCIA
            Row(
              children: [
                Expanded(
                  child: CampoNumericoExplicativo(
                    controller: _prazoCtrl,
                    isInt: true,
                    labelCurta: 'Prazo (Meses)',
                    tituloCompleto: context.tr('label_prazo_meses'),
                    explicacao: 'Número total de prestações mensais de amortização do empréstimo (após a carência).',
                    exemplo: 'Exemplo: 48 meses (4 anos).',
                    onChanged: (v) {
                      final val = int.tryParse(v) ?? 36;
                      _notificarAlteracao(prazo: val);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CampoNumericoExplicativo(
                    controller: _carenciaCtrl,
                    isInt: true,
                    labelCurta: 'Carência (Meses)',
                    tituloCompleto: context.tr('label_carencia_meses'),
                    explicacao: 'Meses iniciais em que paga apenas os juros do empréstimo, sem amortizar o capital.',
                    exemplo: 'Exemplo: 6 meses de carência inicial (ou 0 se não houver).',
                    onChanged: (v) {
                      final val = int.tryParse(v) ?? 0;
                      _notificarAlteracao(carencia: val);
                    },
                  ),
                ),
              ],
            ),
// 4. RESUMO DA PRESTAÇÃO E CAPITAL PRÓPRIO EXIGIDO
            if (f.valorFinanciado > 0) ...[
              const Divider(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${context.tr('kpi_parcela_price')}: $simbolo ${widget.resultado.parcelaMensalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${context.tr('kpi_capital_proprio')}: $simbolo ${widget.resultado.capitalProprioNecessario.toStringAsFixed(0)}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}