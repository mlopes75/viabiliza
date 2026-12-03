import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/estudo_viabilidade.dart';
import '../services/moeda_service.dart';
import '../services/motor_financeiro.dart';
import '../services/repositorio_estudos.dart';
import '../services/gerador_pdf_viabilidade.dart';
import '../widgets/painel_config_setorial.dart';
import '../widgets/grafico_fluxo_acumulado.dart';
import '../widgets/card_financiamento_price.dart';
import '../widgets/card_mix_produtos.dart';
import '../widgets/campo_numerico_explicativo.dart';

class EstudoEditorScreen extends StatefulWidget {
  final EstudoViabilidade estudoInicial;

  const EstudoEditorScreen({super.key, required this.estudoInicial});

  @override
  State<EstudoEditorScreen> createState() => _EstudoEditorScreenState();
}

class _EstudoEditorScreenState extends State<EstudoEditorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late EstudoViabilidade _estudo;
  late ResultadoViabilidade _resultado;
  CenarioSimulacao _cenarioAtivo = CenarioSimulacao.realista;

  late TextEditingController _tituloCtrl;
  late TextEditingController _precoCtrl;
  late TextEditingController _volumeCtrl;
  late TextEditingController _tmaCtrl;
  late TextEditingController _horizonteCtrl;
  late TextEditingController _impostoLucroCtrl;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _estudo = widget.estudoInicial;

    _tituloCtrl = TextEditingController(text: _estudo.tituloProjeto);
    _precoCtrl = TextEditingController(text: _estudo.precoVendaUnitario.toString());
    _volumeCtrl = TextEditingController(text: _estudo.volumeVendasMensalPrevisto.toString());
    _tmaCtrl = TextEditingController(text: _estudo.tmaAnualPercentual.toString());
    _horizonteCtrl = TextEditingController(text: _estudo.horizonteAnaliseMeses.toString());
    _impostoLucroCtrl = TextEditingController(text: _estudo.aliquotaImpostoLucroPct.toString());

    _recalcular(guardar: false);
  }

  void _recalcular({bool guardar = true}) {
    setState(() {
      _resultado = MotorFinanceiro.calcular(_estudo, cenario: _cenarioAtivo);
    });
    if (guardar) {
      RepositorioEstudos.guardar(_estudo);
    }
  }

  EstudoViabilidade _copiarEstudoCom({
    String? tituloProjeto,
    PilarEconomico? pilar,
    double? precoVendaUnitario,
    double? volumeVendasMensalPrevisto,
    double? tmaAnualPercentual,
    int? horizonteAnaliseMeses,
    double? aliquotaImpostoLucroPct,
    ConfiguracaoSetorial? configSetorial,
    FinanciamentoBancario? financiamento,
  }) {
    return EstudoViabilidade(
      id: _estudo.id,
      tituloProjeto: tituloProjeto ?? _estudo.tituloProjeto,
      pilar: pilar ?? _estudo.pilar,
      dataCriacao: _estudo.dataCriacao,
      precoVendaUnitario: precoVendaUnitario ?? _estudo.precoVendaUnitario,
      volumeVendasMensalPrevisto: volumeVendasMensalPrevisto ?? _estudo.volumeVendasMensalPrevisto,
      horizonteAnaliseMeses: horizonteAnaliseMeses ?? _estudo.horizonteAnaliseMeses,
      tmaAnualPercentual: tmaAnualPercentual ?? _estudo.tmaAnualPercentual,
      lucroDesejadoPercentual: _estudo.lucroDesejadoPercentual,
      aliquotaImpostoLucroPct: aliquotaImpostoLucroPct ?? _estudo.aliquotaImpostoLucroPct,
      prazoMedioEstocagemDias: _estudo.prazoMedioEstocagemDias,
      prazoMedioRecebimentoDias: _estudo.prazoMedioRecebimentoDias,
      prazoMedioPagamentoDias: _estudo.prazoMedioPagamentoDias,
      investimentoMarketingMensal: _estudo.investimentoMarketingMensal,
      novosClientesMes: _estudo.novosClientesMes,
      tempoRetencaoClienteMeses: _estudo.tempoRetencaoClienteMeses,
      investimentosIniciais: _estudo.investimentosIniciais,
      custosFixosMensais: _estudo.custosFixosMensais,
      custosDiretosUnitarios: _estudo.custosDiretosUnitarios,
      despesasVariaveisVenda: _estudo.despesasVariaveisVenda,
      configSetorial: configSetorial ?? _estudo.configSetorial,
      financiamento: financiamento ?? _estudo.financiamento,
      mixProdutos: _estudo.mixProdutos,
    );
  }

  void _atualizarPremissasGerais() {
    _estudo = _copiarEstudoCom(
      tituloProjeto: _tituloCtrl.text.trim().isEmpty ? 'Novo Projeto' : _tituloCtrl.text.trim(),
      precoVendaUnitario: double.tryParse(_precoCtrl.text.replaceAll(',', '.')) ?? 0.0,
      volumeVendasMensalPrevisto: double.tryParse(_volumeCtrl.text.replaceAll(',', '.')) ?? 0.0,
      tmaAnualPercentual: double.tryParse(_tmaCtrl.text.replaceAll(',', '.')) ?? 12.0,
      horizonteAnaliseMeses: int.tryParse(_horizonteCtrl.text) ?? 36,
      aliquotaImpostoLucroPct: double.tryParse(_impostoLucroCtrl.text.replaceAll(',', '.')) ?? 0.0,
    );
    _recalcular();
  }

  String _formatarMoeda(double valor) {
    final simbolo = MoedaService.simbolo;
    return '$simbolo ${valor.toStringAsFixed(2)}';
  }

  @override
  void dispose() {
    _tabController.dispose();
    _tituloCtrl.dispose();
    _precoCtrl.dispose();
    _volumeCtrl.dispose();
    _tmaCtrl.dispose();
    _horizonteCtrl.dispose();
    _impostoLucroCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isViavel = _resultado.vpl > 0 &&
        (_resultado.tirAnualPct ?? 0) > _estudo.tmaAnualPercentual;

    return Scaffold(
      appBar: AppBar(
        title: Text(_estudo.tituloProjeto),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: context.tr('btn_exportar_pdf'),
            onPressed: () => GeradorPdfViabilidade.exportarRelatorio(context, _estudo),
          ),
          IconButton(
            icon: const Icon(Icons.save_outlined),
            tooltip: context.tr('btn_guardar'),
            onPressed: () async {
              await RepositorioEstudos.guardar(_estudo);
              await RepositorioEstudos.exportarArquivoJson(_estudo);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.tr('msg_estudo_guardado'))),
                );
              }
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(112),
          child: Column(
            children: [
// TERMÓMETRO DE VIABILIDADE EM TEMPO REAL
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: isViavel
                    ? Colors.green.withValues(alpha: 0.12)
                    : Colors.red.withValues(alpha: 0.12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMiniKpi(
                      context.tr('kpi_vpl'),
                      _formatarMoeda(_resultado.vpl),
                      isViavel ? Colors.green.shade800 : Colors.red.shade800,
                    ),
                    _buildMiniKpi(
                      context.tr('kpi_tir'),
                      _resultado.tirAnualPct != null
                          ? '${_resultado.tirAnualPct!.toStringAsFixed(1)}% a.a.'
                          : '--',
                      isViavel ? Colors.green.shade800 : Colors.red.shade800,
                    ),
                    _buildMiniKpi(
                      context.tr('kpi_pec'),
                      _formatarMoeda(_resultado.pontoEquilibrioContabilValor),
                      Theme.of(context).colorScheme.onSurface,
                    ),
                  ],
                ),
              ),
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabs: [
                  Tab(text: context.tr('tab_geral')),
                  Tab(text: context.tr('tab_investimentos')),
                  Tab(text: context.tr('tab_custos')),
                  Tab(text: context.tr('tab_resultados')),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAbaGeral(),
          _buildAbaInvestimentos(),
          _buildAbaCustos(),
          _buildAbaResultados(),
        ],
      ),
    );
  }

  Widget _buildMiniKpi(String label, String valor, Color cor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
        Text(valor, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: cor)),
      ],
    );
  }

// --- ABA 1: GERAL & PILAR ---
  Widget _buildAbaGeral() {
    final simbolo = MoedaService.simbolo;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _tituloCtrl,
          decoration: InputDecoration(labelText: context.tr('label_nome_projeto')),
          onChanged: (_) => _atualizarPremissasGerais(),
        ),
        const SizedBox(height: 16),
        Text(context.tr('label_selecione_pilar'),
            style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SegmentedButton<PilarEconomico>(
          segments: [
            ButtonSegment(value: PilarEconomico.comercio, label: Text(context.tr('pilar_curto_comercio'))),
            ButtonSegment(value: PilarEconomico.servicos, label: Text(context.tr('pilar_curto_servicos'))),
            ButtonSegment(value: PilarEconomico.industria, label: Text(context.tr('pilar_curto_industria'))),
            ButtonSegment(value: PilarEconomico.agronegocio, label: Text(context.tr('pilar_curto_agro'))),
          ],
          selected: {_estudo.pilar},
          onSelectionChanged: (novo) {
            _estudo = _copiarEstudoCom(pilar: novo.first);
            _recalcular();
          },
        ),
        const SizedBox(height: 16),
        PainelConfigSetorial(
          pilar: _estudo.pilar,
          config: _estudo.configSetorial,
          resultado: _resultado,
          onChanged: (novaConfig) {
            _estudo = _copiarEstudoCom(configSetorial: novaConfig);
            _recalcular();
          },
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: CampoNumericoExplicativo(
                controller: _precoCtrl,
                enabled: _estudo.mixProdutos.isEmpty,
                labelCurta: 'Preço Unit. ($simbolo)',
                tituloCompleto: context.tr('label_preco_venda'),
                explicacao: 'Valor cobrado ao cliente por cada unidade física vendida (1 kg, 1 unidade, 1 hora de serviço ou 1 saca).',
                exemplo: 'Exemplo: Se vende café a € 16,50 por kg, introduza 16.50 e use Kg no volume mensal.',
                onChanged: (_) => _atualizarPremissasGerais(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CampoNumericoExplicativo(
                controller: _volumeCtrl,
                labelCurta: 'Volume / Mês',
                tituloCompleto: context.tr('label_volume_mensal'),
                explicacao: 'Quantidade física total que espera vender ou produzir por mês, na mesma unidade do Preço Unitário.',
                exemplo: 'Exemplo: Para 20 toneladas/mês com preço por kg, introduza 20000.',
                onChanged: (_) => _atualizarPremissasGerais(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: CampoNumericoExplicativo(
                controller: _tmaCtrl,
                labelCurta: 'TMA (% a.a.)',
                tituloCompleto: context.tr('label_tma_anual'),
                explicacao: 'Taxa Mínima de Atratividade anual: retorno mínimo que exige para o projeto valer a pena face a investimentos seguros.',
                exemplo: 'Exemplo: Se exigir pelo menos 12% ao ano de retorno, introduza 12.',
                onChanged: (_) => _atualizarPremissasGerais(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CampoNumericoExplicativo(
                controller: _horizonteCtrl,
                isInt: true,
                labelCurta: 'Prazo (Meses)',
                tituloCompleto: context.tr('label_horizonte_meses'),
                explicacao: 'Horizonte temporal de análise do fluxo de caixa do projeto (duração da projeção financeira).',
                exemplo: 'Exemplo: 36 meses (3 anos) ou 60 meses (5 anos).',
                onChanged: (_) => _atualizarPremissasGerais(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CampoNumericoExplicativo(
          controller: _impostoLucroCtrl,
          labelCurta: context.tr('label_imposto_lucro'),
          tituloCompleto: 'Imposto sobre o Lucro Líquido (IRC / IRPJ)',
          explicacao: 'Alíquota de imposto aplicada apenas sobre o lucro contabilístico positivo (após descontar custos fixos e depreciação). Se deixar em 0%, a análise será antes dos impostos sobre o lucro.',
          exemplo: 'Exemplo: 21% (IRC padrão em Portugal) ou 15% (IRPJ Presumido/Real no Brasil).',
          onChanged: (_) => _atualizarPremissasGerais(),
        ),
      ],
    );
  }
// --- ABA 2: INVESTIMENTOS (CAPEX) & FINANCIAMENTO ---
  Widget _buildAbaInvestimentos() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ListTile(
          title: Text(context.tr('titulo_investimentos_iniciais'),
              style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${context.tr('kpi_ncg')}: ${_formatarMoeda(_resultado.necessidadeCapitalGiro)}'),
          trailing: FilledButton.icon(
            icon: const Icon(Icons.add),
            label: Text(context.tr('btn_adicionar')),
            onPressed: () => _abrirDialogoItem(
              isPercentual: false,
              onSalvar: (item) {
                _estudo.investimentosIniciais.add(item);
                _recalcular();
              },
            ),
          ),
        ),
        ..._estudo.investimentosIniciais.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          return ListTile(
            title: Text(item.nome),
            subtitle: Text(context.tr('dica_toque_editar'), style: const TextStyle(fontSize: 11)),
            onTap: () => _abrirDialogoItem(
              itemExistente: item,
              isPercentual: false,
              onSalvar: (editado) {
                _estudo.investimentosIniciais[idx] = editado;
                _recalcular();
              },
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_formatarMoeda(item.valor), style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                    _estudo.investimentosIniciais.removeAt(idx);
                    _recalcular();
                  },
                ),
              ],
            ),
          );
        }),
        CardFinanciamentoPrice(
          financiamento: _estudo.financiamento,
          resultado: _resultado,
          onChanged: (novoFin) {
            _estudo = _copiarEstudoCom(financiamento: novoFin);
            _recalcular();
          },
        ),
      ],
    );
  }
// --- ABA 3: CUSTOS FIXOS, DIRETOS, MIX & TAXAS ---
  Widget _buildAbaCustos() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CardMixProdutos(
          produtos: _estudo.mixProdutos,
          resultado: _resultado,
          onChanged: () => _recalcular(),
        ),
        const SizedBox(height: 12),
        if (_estudo.mixProdutos.isEmpty) ...[
          _buildCardGrupoCustos(
            titulo: context.tr('grupo_custos_diretos'),
            itens: _estudo.custosDiretosUnitarios,
            isPercentual: false,
          ),
          const SizedBox(height: 12),
        ],
        _buildCardGrupoCustos(
          titulo: context.tr('grupo_custos_fixos'),
          itens: _estudo.custosFixosMensais,
          isPercentual: false,
        ),
        const SizedBox(height: 12),
        _buildCardGrupoCustos(
          titulo: context.tr('grupo_taxas_variaveis'),
          itens: _estudo.despesasVariaveisVenda,
          isPercentual: true,
        ),
      ],
    );
  }
// --- ABA 4: RESULTADOS COMPLETOS & SIMULADOR DE CENÁRIOS ---
  Widget _buildAbaResultados() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton(
          segments: [
            ButtonSegment(value: CenarioSimulacao.pessimista, label: Text(context.tr('cenario_pessimista'))),
            ButtonSegment(value: CenarioSimulacao.realista, label: Text(context.tr('cenario_realista'))),
            ButtonSegment(value: CenarioSimulacao.otimista, label: Text(context.tr('cenario_otimista'))),
          ],
          selected: {_cenarioAtivo},
          onSelectionChanged: (novo) {
            _cenarioAtivo = novo.first;
            _recalcular(guardar: false);
          },
        ),
        const SizedBox(height: 16),
        GraficoFluxoAcumulado(resultado: _resultado),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLinhaResultado(context.tr('label_faturamento'), _formatarMoeda(_resultado.faturamentoMensalPrevisto)),
                _buildLinhaResultado(context.tr('kpi_mcu'), _formatarMoeda(_resultado.margemContribuicaoUnitaria)),
                _buildLinhaResultado(context.tr('kpi_ebitda'), _formatarMoeda(_resultado.ebitdaMensal)),
                _buildLinhaResultado(
                  context.tr('kpi_roi'),
                  '${_resultado.rentabilidadeAnualPct.toStringAsFixed(1)}% a.a.',
                ),
                if (_estudo.financiamento.valorFinanciado > 0)
                  _buildLinhaResultado(context.tr('kpi_parcela_price'), _formatarMoeda(_resultado.parcelaMensalPrice)),
                const Divider(),
                _buildLinhaResultado(context.tr('kpi_pec'), _formatarMoeda(_resultado.pontoEquilibrioContabilValor)),
                _buildLinhaResultado(context.tr('kpi_pef'), _formatarMoeda(_resultado.pontoEquilibrioFinanceiroValor)),
                _buildLinhaResultado(context.tr('kpi_pee'), _formatarMoeda(_resultado.pontoEquilibrioEconomicoValor)),
                const Divider(),
                _buildLinhaResultado(
                  context.tr('kpi_payback_simples'),
                  _resultado.paybackSimplesMeses != null
                      ? '${_resultado.paybackSimplesMeses!.toStringAsFixed(1)} ${context.tr('pdf_unidade_meses')}'
                      : '--',
                ),
                _buildLinhaResultado(
                  context.tr('kpi_payback_descontado'),
                  _resultado.paybackDescontadoMeses != null
                      ? '${_resultado.paybackDescontadoMeses!.toStringAsFixed(1)} ${context.tr('pdf_unidade_meses')}'
                      : '--',
                ),
                _buildLinhaResultado(context.tr('kpi_vpl'), _formatarMoeda(_resultado.vpl), destaque: true),
              ],
            ),
          ),
        ),
      ],
    );
  }
  Widget _buildLinhaResultado(String label, String valor, {bool destaque = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, style: TextStyle(fontWeight: destaque ? FontWeight.bold : FontWeight.normal))),
          Text(valor, style: TextStyle(fontWeight: FontWeight.bold, fontSize: destaque ? 16 : 14)),
        ],
      ),
    );
  }
  Widget _buildCardGrupoCustos({
    required String titulo,
    required List itens,
    required bool isPercentual,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => _abrirDialogoItem(
                    isPercentual: isPercentual,
                    onSalvar: (novo) {
                      itens.add(novo);
                      _recalcular();
                    },
                  ),
                ),
              ],
            ),
            ...itens.asMap().entries.map((entry) {
              final idx = entry.key;
              final item = entry.value;
              return ListTile(
                dense: true,
                title: Text(item.nome),
                subtitle: item.isNaoDesembolsavel
                    ? Text('Não desembolsável • ${context.tr('dica_toque_editar')}', style: const TextStyle(fontSize: 10.5))
                    : Text(context.tr('dica_toque_editar'), style: const TextStyle(fontSize: 10.5)),
                onTap: () => _abrirDialogoItem(
                  itemExistente: item,
                  isPercentual: isPercentual,
                  onSalvar: (editado) {
                    itens[idx] = editado;
                    _recalcular();
                  },
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(isPercentual ? '${item.valor.toStringAsFixed(1)}%' : _formatarMoeda(item.valor)),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        itens.removeAt(idx);
                        _recalcular();
                      },
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
  void _abrirDialogoItem({
    required Function(ItemFinanceiro) onSalvar,
    required bool isPercentual,
    ItemFinanceiro? itemExistente,
  }) {
    final nomeCtrl = TextEditingController(text: itemExistente?.nome ?? '');
    final valorCtrl = TextEditingController(
      text: itemExistente != null ? itemExistente.valor.toString() : '',
    );
    bool isDepreciacao = itemExistente?.isNaoDesembolsavel ?? false;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(itemExistente == null ? context.tr('dialog_novo_item') : context.tr('dialog_editar_item')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomeCtrl,
                decoration: InputDecoration(labelText: context.tr('label_descricao')),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: valorCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: isPercentual ? context.tr('label_percentagem') : context.tr('label_valor'),
                ),
              ),
              if (!isPercentual)
                CheckboxListTile(
                  value: isDepreciacao,
                  title: Text(context.tr('label_nao_desembolsavel'), style: const TextStyle(fontSize: 13)),
                  onChanged: (v) => setDialogState(() => isDepreciacao = v ?? false),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.tr('btn_cancelar'))),
            FilledButton(
              onPressed: () {
                final val = double.tryParse(valorCtrl.text.replaceAll(',', '.')) ?? 0.0;
                if (nomeCtrl.text.isNotEmpty && val > 0) {
                  onSalvar(ItemFinanceiro(
                    id: itemExistente?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                    nome: nomeCtrl.text.trim(),
                    valor: val,
                    isPercentual: isPercentual,
                    isNaoDesembolsavel: isDepreciacao,
                  ));
                  Navigator.pop(ctx);
                }
              },
              child: Text(context.tr('btn_guardar')),
            ),
          ],
        ),
      ),
    );
  }
}