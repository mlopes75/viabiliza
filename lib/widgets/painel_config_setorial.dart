import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/estudo_viabilidade.dart';
import '../services/motor_financeiro.dart';
import 'campo_numerico_explicativo.dart';
import '../services/moeda_service.dart';


class PainelConfigSetorial extends StatelessWidget {
  final PilarEconomico pilar;
  final ConfiguracaoSetorial config;
  final ResultadoViabilidade resultado;
  final ValueChanged<ConfiguracaoSetorial> onChanged;


  const PainelConfigSetorial({
    super.key,
    required this.pilar,
    required this.config,
    required this.resultado,
    required this.onChanged,
  });


  @override
  Widget build(BuildContext context) {
    final simbolo = MoedaService.simbolo;


    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_iconeDoPilar(pilar), size: 20, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  context.tr('titulo_parametros_setoriais'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 1. COMÉRCIO: Quebra de Estoque
            if (pilar == PilarEconomico.comercio) ...[
              CampoNumericoExplicativo(
                key: ValueKey('quebra-${pilar.name}'),
                labelCurta: 'Quebra Stock (%)',
                tituloCompleto: context.tr('label_quebra_estoque_pct'),
                explicacao: 'Percentagem média de mercadoria perdida por avaria, validade ou furto. O sistema ajusta o custo direto para compensar esta perda.',
                exemplo: 'Exemplo: Se 2% das unidades se perdem no armazenamento, introduza 2.',
                initialValue: config.percentualPerdaQuebra.toString(),
                onChanged: (txt) {
                  final v = double.tryParse(txt.replaceAll(',', '.')) ?? 0.0;
                  onChanged(ConfiguracaoSetorial(
                    percentualPerdaQuebra: v,
                    capacidadeMaximaMensal: config.capacidadeMaximaMensal,
                  ));
                },
              ),
            ],

            // 2. SERVIÇOS: Profissionais e Horas Produtivas
            if (pilar == PilarEconomico.servicos) ...[
              Row(
                children: [
                  Expanded(
                    child: CampoNumericoExplicativo(
                      key: ValueKey('prof-${pilar.name}'),
                      labelCurta: 'Profissionais',
                      tituloCompleto: context.tr('label_num_profissionais'),
                      explicacao: 'Número total de colaboradores técnicos ou operacionais que prestam serviços diretamente.',
                      exemplo: 'Exemplo: 2 técnicos ou consultores.',
                      initialValue: config.numeroProfissionais.toString(),
                      isInt: true,
                      onChanged: (txt) {
                        final v = double.tryParse(txt.replaceAll(',', '.')) ?? 1.0;
                        onChanged(ConfiguracaoSetorial(
                          numeroProfissionais: v.toInt().clamp(1, 999),
                          horasProdutivasMesPorProfissional: config.horasProdutivasMesPorProfissional,
                          capacidadeMaximaMensal: v.toInt() * config.horasProdutivasMesPorProfissional,
                        ));
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CampoNumericoExplicativo(
                      key: ValueKey('horas-${pilar.name}'),
                      labelCurta: 'Horas/Mês (Un.)',
                      tituloCompleto: context.tr('label_horas_produtivas_mes'),
                      explicacao: 'Horas efetivamente faturáveis por mês para cada profissional, descontando pausas e tarefas administrativas.',
                      exemplo: 'Exemplo: 140 horas produtivas por mês.',
                      initialValue: config.horasProdutivasMesPorProfissional.toString(),
                      onChanged: (txt) {
                        final v = double.tryParse(txt.replaceAll(',', '.')) ?? 0.0;
                        onChanged(ConfiguracaoSetorial(
                          numeroProfissionais: config.numeroProfissionais,
                          horasProdutivasMesPorProfissional: v,
                          capacidadeMaximaMensal: config.numeroProfissionais * v,
                        ));
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${context.tr('kpi_custo_hora_produtiva')}: $simbolo ${resultado.custoHoraProdutiva.toStringAsFixed(2)}/h  •  '
                    '${context.tr('kpi_ocupacao')}: ${resultado.taxaOcupacaoCapacidadePct.toStringAsFixed(0)}%',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary),
              ),
            ],

            // 3. INDÚSTRIA: Perda de Processo (%) e Capacidade Instalada
            if (pilar == PilarEconomico.industria) ...[
              Row(
                children: [
                  Expanded(
                    child: CampoNumericoExplicativo(
                      key: ValueKey('perda-ind-${pilar.name}'),
                      labelCurta: 'Perda Proc. (%)',
                      tituloCompleto: context.tr('label_perda_processo_pct'),
                      explicacao: 'Percentagem de desperdício técnico ou refugo na linha de produção (aumenta o consumo real de matéria-prima).',
                      exemplo: 'Exemplo: Se 4% da matéria-prima se perde na produção, introduza 4.',
                      initialValue: config.percentualPerdaQuebra.toString(),
                      onChanged: (txt) {
                        final v = double.tryParse(txt.replaceAll(',', '.')) ?? 0.0;
                        onChanged(ConfiguracaoSetorial(
                          percentualPerdaQuebra: v,
                          capacidadeMaximaMensal: config.capacidadeMaximaMensal,
                        ));
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CampoNumericoExplicativo(
                      key: ValueKey('cap-ind-${pilar.name}'),
                      labelCurta: 'Cap. Máx./Mês',
                      tituloCompleto: context.tr('label_capacidade_maxima'),
                      explicacao: 'Limite físico máximo de produção mensal da fábrica, na mesma unidade do Volume Mensal.',
                      exemplo: 'Exemplo: Se o preço é por Kg e a fábrica produz até 25 toneladas/mês, introduza 25000.',
                      initialValue: config.capacidadeMaximaMensal.toString(),
                      onChanged: (txt) {
                        final v = double.tryParse(txt.replaceAll(',', '.')) ?? 0.0;
                        onChanged(ConfiguracaoSetorial(
                          percentualPerdaQuebra: config.percentualPerdaQuebra,
                          capacidadeMaximaMensal: v,
                        ));
                      },
                    ),
                  ),
                ],
              ),
              if (config.capacidadeMaximaMensal > 0) ...[
                const SizedBox(height: 10),
                Text(
                  '${context.tr('kpi_ocupacao_planta')}: ${resultado.taxaOcupacaoCapacidadePct.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: resultado.taxaOcupacaoCapacidadePct > 100
                        ? Colors.red
                        : Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ],

            // 4. AGRONEGÓCIO: Meses de Carência e Calendário de Safra/Colheita
            if (pilar == PilarEconomico.agronegocio) ...[
              Row(
                children: [
                  Expanded(
                    child: CampoNumericoExplicativo(
                      key: ValueKey('carencia-agro-${pilar.name}'),
                      labelCurta: 'Carência (Meses)',
                      tituloCompleto: context.tr('label_meses_carencia'),
                      explicacao: 'Meses iniciais sem faturação (período de plantio, maturação ou crescimento até à primeira colheita).',
                      exemplo: 'Exemplo: 4 meses sem receitas no início do projeto.',
                      initialValue: config.mesesCarenciaReceita.toString(),
                      isInt: true,
                      onChanged: (txt) {
                        final v = double.tryParse(txt.replaceAll(',', '.')) ?? 0.0;
                        onChanged(ConfiguracaoSetorial(
                          percentualPerdaQuebra: config.percentualPerdaQuebra,
                          mesesCarenciaReceita: v.toInt().clamp(0, 36),
                          mesesColheitaOuPico: config.mesesColheitaOuPico,
                        ));
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CampoNumericoExplicativo(
                      key: ValueKey('quebra-agro-${pilar.name}'),
                      labelCurta: 'Quebra Safra (%)',
                      tituloCompleto: context.tr('label_quebra_safra_pct'),
                      explicacao: 'Margem de perda estimada por fatores climáticos, pragas ou armazenagem agrícola.',
                      exemplo: 'Exemplo: 5% de perda esperada sobre os insumos.',
                      initialValue: config.percentualPerdaQuebra.toString(),
                      onChanged: (txt) {
                        final v = double.tryParse(txt.replaceAll(',', '.')) ?? 0.0;
                        onChanged(ConfiguracaoSetorial(
                          percentualPerdaQuebra: v,
                          mesesCarenciaReceita: config.mesesCarenciaReceita,
                          mesesColheitaOuPico: config.mesesColheitaOuPico,
                        ));
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(context.tr('label_meses_colheita'), style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: List.generate(12, (idx) {
                  final mes = idx + 1;
                  final selecionado = config.mesesColheitaOuPico.contains(mes);
                  return FilterChip(
                    label: Text('$mes', style: const TextStyle(fontSize: 11)),
                    selected: selecionado,
                    visualDensity: VisualDensity.compact,
                    onSelected: (ativo) {
                      final novaLista = List<int>.from(config.mesesColheitaOuPico);
                      ativo ? novaLista.add(mes) : novaLista.remove(mes);
                      novaLista.sort();
                      onChanged(ConfiguracaoSetorial(
                        percentualPerdaQuebra: config.percentualPerdaQuebra,
                        mesesCarenciaReceita: config.mesesCarenciaReceita,
                        mesesColheitaOuPico: novaLista,
                      ));
                    },
                  );
                }),
              ),
            ],
          ],
        ),
      ),
    );
  }
  IconData _iconeDoPilar(PilarEconomico pilar) {
    switch (pilar) {
      case PilarEconomico.comercio:
        return Icons.storefront_outlined;
      case PilarEconomico.servicos:
        return Icons.handyman_outlined;
      case PilarEconomico.industria:
        return Icons.precision_manufacturing_outlined;
      case PilarEconomico.agronegocio:
        return Icons.agriculture_outlined;
    }
  }
}