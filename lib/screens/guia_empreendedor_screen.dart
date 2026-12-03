import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../widgets/web_container_responsivo.dart';

class GuiaEmpreendedorScreen extends StatelessWidget {
  const GuiaEmpreendedorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('guia_titulo_principal')),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(
                icon: const Icon(Icons.search_outlined, size: 18),
                text: context.tr('guia_tab_pesquisa'),
              ),
              Tab(
                icon: const Icon(Icons.touch_app_outlined, size: 18),
                text: context.tr('guia_tab_passo_passo'),
              ),
              Tab(
                icon: const Icon(Icons.category_outlined, size: 18),
                text: context.tr('guia_tab_setores'),
              ),
              Tab(
                icon: const Icon(Icons.analytics_outlined, size: 18),
                text: context.tr('guia_tab_indicadores'),
              ),
            ],
          ),
        ),
        body: WebContainerResponsivo(
          child: TabBarView(
            children: [
              _buildAbaPesquisaCampo(context),
              _buildAbaPassoAPasso(context),
              _buildAbaPorSetor(context),
              _buildAbaIndicadores(context),
            ],
          ),
        ),
      ),
    );
  }

  // --- ABA 1: GUIÃO DE PESQUISA PRÉVIA ---
  Widget _buildAbaPesquisaCampo(BuildContext context) {
    final etapasPesquisa = [
      (
      Icons.groups_outlined,
      context.tr('pesq_1_titulo'),
      context.tr('pesq_1_desc'),
      context.tr('pesq_1_checklist'),
      ),
      (
      Icons.inventory_2_outlined,
      context.tr('pesq_2_titulo'),
      context.tr('pesq_2_desc'),
      context.tr('pesq_2_checklist'),
      ),
      (
      Icons.apartment_outlined,
      context.tr('pesq_3_titulo'),
      context.tr('pesq_3_desc'),
      context.tr('pesq_3_checklist'),
      ),
      (
      Icons.receipt_long_outlined,
      context.tr('pesq_4_titulo'),
      context.tr('pesq_4_desc'),
      context.tr('pesq_4_checklist'),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildBannerIntro(
          context,
          context.tr('guia_intro_pesquisa'),
          Icons.lightbulb_outline,
        ),
        const SizedBox(height: 14),
        ...etapasPesquisa.map(
              (item) => _buildCardDidatico(
            context,
            icone: item.$1,
            titulo: item.$2,
            descricao: item.$3,
            destaque: item.$4,
          ),
        ),
      ],
    );
  }

  // --- ABA 2: PASSO A PASSO NA APLICAÇÃO ---
  Widget _buildAbaPassoAPasso(BuildContext context) {
    final passos = [
      ('1', context.tr('passo_1_titulo'), context.tr('passo_1_desc')),
      ('2', context.tr('passo_2_titulo'), context.tr('passo_2_desc')),
      ('3', context.tr('passo_3_titulo'), context.tr('passo_3_desc')),
      ('4', context.tr('passo_4_titulo'), context.tr('passo_4_desc')),
      ('5', context.tr('passo_5_titulo'), context.tr('passo_5_desc')),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildBannerIntro(
          context,
          context.tr('guia_intro_passos'),
          Icons.route_outlined,
        ),
        const SizedBox(height: 14),
        ...passos.map(
              (p) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                child: Text(p.$1, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              title: Text(p.$2, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(p.$3, style: const TextStyle(height: 1.4)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- ABA 3: ORIENTAÇÃO POR SETOR ---
  Widget _buildAbaPorSetor(BuildContext context) {
    final setores = [
      (
      Icons.storefront_outlined,
      context.tr('pilar_comercio'),
      context.tr('setor_comercio_guia'),
      context.tr('setor_comercio_alerta'),
      ),
      (
      Icons.handyman_outlined,
      context.tr('pilar_servicos'),
      context.tr('setor_servicos_guia'),
      context.tr('setor_servicos_alerta'),
      ),
      (
      Icons.precision_manufacturing_outlined,
      context.tr('pilar_industria'),
      context.tr('setor_industria_guia'),
      context.tr('setor_industria_alerta'),
      ),
      (
      Icons.agriculture_outlined,
      context.tr('pilar_agronegocio'),
      context.tr('setor_agro_guia'),
      context.tr('setor_agro_alerta'),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: setores
          .map(
            (s) => _buildCardDidatico(
          context,
          icone: s.$1,
          titulo: s.$2,
          descricao: s.$3,
          destaque: s.$4,
          isAlerta: true,
        ),
      )
          .toList(),
    );
  }

  // --- ABA 4: INTERPRETAÇÃO DOS INDICADORES ---
  Widget _buildAbaIndicadores(BuildContext context) {
    final indicadores = [
      (
      Icons.trending_up_outlined,
      context.tr('ind_vpl_titulo'),
      context.tr('ind_vpl_desc'),
      context.tr('ind_vpl_regra'),
      ),
      (
      Icons.percent_outlined,
      context.tr('ind_tir_titulo'),
      context.tr('ind_tir_desc'),
      context.tr('ind_tir_regra'),
      ),
      (
      Icons.timelapse_outlined,
      context.tr('ind_payback_titulo'),
      context.tr('ind_payback_desc'),
      context.tr('ind_payback_regra'),
      ),
      (
      Icons.balance_outlined,
      context.tr('ind_pe_titulo'),
      context.tr('ind_pe_desc'),
      context.tr('ind_pe_regra'),
      ),
      (
      Icons.account_balance_wallet_outlined,
      context.tr('ind_ncg_titulo'),
      context.tr('ind_ncg_desc'),
      context.tr('ind_ncg_regra'),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildBannerIntro(
          context,
          context.tr('guia_intro_indicadores'),
          Icons.school_outlined,
        ),
        const SizedBox(height: 14),
        ...indicadores.map(
              (ind) => _buildCardDidatico(
            context,
            icone: ind.$1,
            titulo: ind.$2,
            descricao: ind.$3,
            destaque: ind.$4,
          ),
        ),
        const SizedBox(height: 8),
        _buildBannerIntro(
          context,
          context.tr('disclaimer_texto_completo'),
          Icons.gavel_outlined,
        ),
      ],
    );
  }

  Widget _buildBannerIntro(BuildContext context, String texto, IconData icone) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icone, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardDidatico(
      BuildContext context, {
        required IconData icone,
        required String titulo,
        required String descricao,
        required String destaque,
        bool isAlerta = false,
      }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icone, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    titulo,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(descricao, style: const TextStyle(fontSize: 13.5, height: 1.4)),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (isAlerta ? Colors.orange : Colors.green).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                destaque,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: isAlerta ? Colors.orange.shade900 : Colors.green.shade900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}