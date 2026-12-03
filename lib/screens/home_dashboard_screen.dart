import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import '../models/estudo_viabilidade.dart';
import '../services/motor_financeiro.dart';
import '../services/repositorio_estudos.dart';
import '../services/templates_setoriais.dart';
import '../widgets/viabiliza_logo.dart';
import '../widgets/seletor_regiao_button.dart';
import '../widgets/web_container_responsivo.dart';
import '../widgets/dialog_assistente_ia.dart';
import 'estudo_editor_screen.dart';
import 'guia_empreendedor_screen.dart';
import 'comparador_estudos_screen.dart';
import '../main.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  List<EstudoViabilidade> _estudos = [];
  final List<String> _idsSelecionados = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarEstudos();
  }

  Future<void> _carregarEstudos() async {
    final lista = await RepositorioEstudos.listarTodos();
    if (mounted) {
      setState(() {
        _estudos = lista;
        _idsSelecionados.removeWhere((id) => !_estudos.any((e) => e.id == id));
        _carregando = false;
      });
    }
  }

  void _alternarSelecao(String id) {
    setState(() {
      if (_idsSelecionados.contains(id)) {
        _idsSelecionados.remove(id);
      } else if (_idsSelecionados.length < 2) {
        _idsSelecionados.add(id);
      }
    });
  }

  void _abrirComparadorSelecionados() {
    if (_idsSelecionados.length != 2) return;
    final estudoA = _estudos.firstWhere((e) => e.id == _idsSelecionados[0]);
    final estudoB = _estudos.firstWhere((e) => e.id == _idsSelecionados[1]);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => ComparadorEstudosScreen(
          estudos: _estudos,
          estudoInicialA: estudoA,
          estudoInicialB: estudoB,
        ),
      ),
    );
  }

  Future<void> _abrirEditor(EstudoViabilidade estudo) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => EstudoEditorScreen(estudoInicial: estudo),
      ),
    );
    _carregarEstudos();
  }

  Future<void> _importarFicheirosJson() async {
    try {
      final resultado = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: true,
        withData: true,
      );

      if (resultado == null || resultado.files.isEmpty) return;

      final List<EstudoViabilidade> importados = [];
      int seq = 0;

      for (final file in resultado.files) {
        if (file.bytes != null) {
          final conteudoJson = utf8.decode(file.bytes!);
          final bruto = EstudoViabilidade.fromJson(conteudoJson);

          final estudoUnico = EstudoViabilidade(
            id: '${DateTime.now().millisecondsSinceEpoch}_${seq++}',
            tituloProjeto: bruto.tituloProjeto,
            pilar: bruto.pilar,
            dataCriacao: DateTime.now(),
            precoVendaUnitario: bruto.precoVendaUnitario,
            volumeVendasMensalPrevisto: bruto.volumeVendasMensalPrevisto,
            horizonteAnaliseMeses: bruto.horizonteAnaliseMeses,
            tmaAnualPercentual: bruto.tmaAnualPercentual,
            lucroDesejadoPercentual: bruto.lucroDesejadoPercentual,
            aliquotaImpostoLucroPct: bruto.aliquotaImpostoLucroPct,
            prazoMedioEstocagemDias: bruto.prazoMedioEstocagemDias,
            prazoMedioRecebimentoDias: bruto.prazoMedioRecebimentoDias,
            prazoMedioPagamentoDias: bruto.prazoMedioPagamentoDias,
            investimentoMarketingMensal: bruto.investimentoMarketingMensal,
            novosClientesMes: bruto.novosClientesMes,
            tempoRetencaoClienteMeses: bruto.tempoRetencaoClienteMeses,
            investimentosIniciais: bruto.investimentosIniciais,
            custosFixosMensais: bruto.custosFixosMensais,
            custosDiretosUnitarios: bruto.custosDiretosUnitarios,
            despesasVariaveisVenda: bruto.despesasVariaveisVenda,
            configSetorial: bruto.configSetorial,
            financiamento: bruto.financiamento,
            mixProdutos: bruto.mixProdutos,
          );

          await RepositorioEstudos.guardar(estudoUnico);
          importados.add(estudoUnico);
        }
      }

      if (importados.isEmpty) return;

      await _carregarEstudos();
      if (!mounted) return;

      if (importados.length == 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('home_msg_importado_unico', args: [importados.first.tituloProjeto]),
            ),
          ),
        );
        _abrirEditor(importados.first);
      } else {
        setState(() {
          _idsSelecionados
            ..clear()
            ..add(importados[0].id)
            ..add(importados[1].id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('home_msg_importados_multi', args: ['${importados.length}']),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('home_erro_importar_json')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _mostrarSeletorNovoEstudo() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('titulo_novo_estudo'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              context.tr('subtitulo_escolha_pilar'),
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            _buildOpcaoPilar(ctx, PilarEconomico.comercio, Icons.storefront_outlined, context.tr('pilar_comercio')),
            _buildOpcaoPilar(ctx, PilarEconomico.servicos, Icons.handyman_outlined, context.tr('pilar_servicos')),
            _buildOpcaoPilar(ctx, PilarEconomico.industria, Icons.precision_manufacturing_outlined, context.tr('pilar_industria')),
            _buildOpcaoPilar(ctx, PilarEconomico.agronegocio, Icons.agriculture_outlined, context.tr('pilar_agronegocio')),
          ],
        ),
      ),
    );
  }

  Widget _buildOpcaoPilar(
      BuildContext sheetContext,
      PilarEconomico pilar,
      IconData icone,
      String titulo,
      ) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(icone, color: Theme.of(context).colorScheme.primary),
      ),
      title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        Navigator.pop(sheetContext);
        final novo = TemplatesSetoriais.criarPorPilar(context, pilar);
        await RepositorioEstudos.guardar(novo);
        if (mounted) {
          _abrirEditor(novo);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final simbolo = context.tr('currency_symbol');
    final mesSufixo = context.tr('comp_sufixo_mes');
    final bool emModoSelecao = _idsSelecionados.isNotEmpty;
    final bool prontoParaComparar = _idsSelecionados.length == 2;

    return PopScope(
      canPop: !emModoSelecao,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && emModoSelecao) {
          setState(() => _idsSelecionados.clear());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: emModoSelecao
              ? IconButton(
            icon: const Icon(Icons.close),
            tooltip: context.tr('home_tooltip_limpar_selecao'),
            onPressed: () => setState(() => _idsSelecionados.clear()),
          )
              : null,
          title: emModoSelecao
              ? Text(context.tr('home_selecionados_contador', args: ['${_idsSelecionados.length}']))
              : const ViabilizaLogo(),
          actions: [
            if (!emModoSelecao && _estudos.length >= 2)
              IconButton(
                icon: const Icon(Icons.compare_arrows_outlined),
                tooltip: context.tr('home_tooltip_comparar'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (ctx) => ComparadorEstudosScreen(estudos: _estudos),
                    ),
                  );
                },
              ),
            IconButton(
              icon: Icon(
                Theme.of(context).brightness == Brightness.dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
              tooltip: Theme.of(context).brightness == Brightness.dark
                  ? context.tr('home_tooltip_tema_claro')
                  : context.tr('home_tooltip_tema_escuro'),
              onPressed: () {
                themeModeNotifier.value =
                Theme.of(context).brightness == Brightness.dark
                    ? ThemeMode.light
                    : ThemeMode.dark;
              },
            ),
            IconButton(
              icon: const Icon(Icons.auto_awesome_outlined),
              tooltip: context.tr('ia_titulo_dialogo'),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => DialogAssistenteIa(
                    onEstudoImportado: (estudoIa) async {
                      await RepositorioEstudos.guardar(estudoIa);
                      if (mounted) _abrirEditor(estudoIa);
                    },
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.folder_open_outlined),
              tooltip: context.tr('home_tooltip_importar_json'),
              onPressed: _importarFicheirosJson,
            ),
            IconButton(
              icon: const Icon(Icons.menu_book_outlined),
              tooltip: context.tr('guia_titulo_principal'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (ctx) => const GuiaEmpreendedorScreen()),
                );
              },
            ),
            SeletorRegiaoButton(
              onMoedaAlterada: () => setState(() {}),
            ),
          ],
        ),
        body: WebContainerResponsivo(
          child: _carregando
              ? const Center(child: CircularProgressIndicator())
              : _estudos.isEmpty
              ? _buildEstadoVazio()
              : ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: _estudos.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final estudo = _estudos[index];
              final res = MotorFinanceiro.calcular(estudo);
              final bool isViavel = res.vpl > 0 &&
                  (res.tirAnualPct ?? 0) > estudo.tmaAnualPercentual;
              final int ordemSelecao = _idsSelecionados.indexOf(estudo.id);
              final bool isSelecionado = ordemSelecao != -1;
              final bool limiteAtingido = _idsSelecionados.length >= 2 && !isSelecionado;
              return Card(
                elevation: isSelecionado ? 2 : 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: isSelecionado
                        ? (ordemSelecao == 0
                        ? const Color(0xFF1B4965)
                        : const Color(0xFFE07A5F))
                        : Theme.of(context).dividerColor.withValues(alpha: 0.4),
                    width: isSelecionado ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    if (emModoSelecao) {
                      if (!limiteAtingido) _alternarSelecao(estudo.id);
                    } else {
                      _abrirEditor(estudo);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 10, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: isSelecionado,
                              onChanged: limiteAtingido
                                  ? null
                                  : (val) => _alternarSelecao(estudo.id),
                            ),
                            Expanded(
                              child: Text(
                                estudo.tituloProjeto,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: limiteAtingido ? Colors.grey : null,
                                ),
                              ),
                            ),
                            if (isSelecionado)
                              Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: ordemSelecao == 0
                                      ? const Color(0xFF1B4965)
                                      : const Color(0xFFE07A5F),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  ordemSelecao == 0
                                      ? context.tr('home_badge_cenario_a')
                                      : context.tr('home_badge_cenario_b'),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (isViavel ? Colors.green : Colors.orange).withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isViavel ? context.tr('badge_viavel') : context.tr('badge_atencao'),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isViavel ? Colors.green.shade800 : Colors.orange.shade900,
                                ),
                              ),
                            ),
                            PopupMenuButton(
                              onSelected: (acao) async {
                                if (acao == 'duplicar') {
                                  await RepositorioEstudos.duplicar(estudo, context.tr('sufixo_copia'));
                                  _carregarEstudos();
                                } else if (acao == 'eliminar') {
                                  await RepositorioEstudos.eliminar(estudo.id);
                                  _carregarEstudos();
                                }
                              },
                              itemBuilder: (ctx) => [
                                PopupMenuItem(value: 'duplicar', child: Text(context.tr('menu_duplicar'))),
                                PopupMenuItem(
                                  value: 'eliminar',
                                  child: Text(context.tr('menu_eliminar'), style: const TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 12, top: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${context.tr('kpi_vpl')}: $simbolo ${res.vpl.toStringAsFixed(0)}',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                '${context.tr('kpi_tir')}: ${res.tirAnualPct != null ? "${res.tirAnualPct!.toStringAsFixed(1)}%" : "--"}',
                                style: const TextStyle(fontSize: 13),
                              ),
                              Text(
                                'Payback: ${res.paybackSimplesMeses != null ? "${res.paybackSimplesMeses!.toStringAsFixed(1)}$mesSufixo" : "--"}',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        floatingActionButtonLocation: prontoParaComparar
            ? FloatingActionButtonLocation.centerFloat
            : FloatingActionButtonLocation.endFloat,
        floatingActionButton: prontoParaComparar
            ? FloatingActionButton.extended(
          onPressed: _abrirComparadorSelecionados,
          backgroundColor: const Color(0xFF1B4965),
          foregroundColor: Colors.white,
          icon: const Icon(Icons.compare_arrows),
          label: Text(
            context.tr('home_btn_comparar_ab'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        )
            : FloatingActionButton.extended(
          onPressed: _mostrarSeletorNovoEstudo,
          backgroundColor: const Color(0xFF1B4965),
          foregroundColor: Colors.white,
          elevation: 4,
          icon: const Icon(Icons.add),
          label: Text(
            context.tr('btn_novo_estudo'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
  Widget _buildEstadoVazio() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ViabilizaLogo(tamanho: 64, mostrarTexto: false),
            const SizedBox(height: 16),
            Text(
              context.tr('empty_titulo'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('empty_subtitulo'),
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}