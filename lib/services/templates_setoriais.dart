import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/estudo_viabilidade.dart';


class TemplatesSetoriais {
  /// Cria um novo EstudoViabilidade pré-configurado com rubricas típicas do Pilar
  static EstudoViabilidade criarPorPilar(BuildContext context, PilarEconomico pilar) {
    final String id = DateTime.now().millisecondsSinceEpoch.toString();


    switch (pilar) {
      case PilarEconomico.comercio:
        return EstudoViabilidade(
          id: id,
          tituloProjeto: context.tr('tpl_comercio_titulo'),
          pilar: pilar,
          dataCriacao: DateTime.now(),
          precoVendaUnitario: 50.0,
          volumeVendasMensalPrevisto: 600,
          prazoMedioEstocagemDias: 30,
          prazoMedioRecebimentoDias: 15,
          prazoMedioPagamentoDias: 30,
          investimentosIniciais: [
            ItemFinanceiro(id: '1', nome: context.tr('tpl_item_obras_loja'), valor: 15000),
            ItemFinanceiro(id: '2', nome: context.tr('tpl_item_mobiliario_ti'), valor: 8000),
            ItemFinanceiro(id: '3', nome: context.tr('tpl_item_estoque_inicial'), valor: 12000),
          ],
          custosFixosMensais: [
            ItemFinanceiro(id: '4', nome: context.tr('label_aluguer'), valor: 1500),
            ItemFinanceiro(id: '5', nome: context.tr('tpl_item_salarios_encargos'), valor: 3500),
            ItemFinanceiro(id: '6', nome: context.tr('tpl_item_agua_luz_net'), valor: 400),
            ItemFinanceiro(id: '7', nome: context.tr('tpl_item_depreciacao'), valor: 250, isNaoDesembolsavel: true),
          ],
          custosDiretosUnitarios: [
            ItemFinanceiro(id: '8', nome: context.tr('tpl_item_custo_mercadoria'), valor: 25.0),
            ItemFinanceiro(id: '9', nome: context.tr('tpl_item_embalagem'), valor: 0.80),
          ],
          despesasVariaveisVenda: [
            ItemFinanceiro(id: '10', nome: context.tr('tpl_item_impostos_venda'), valor: 12.0, isPercentual: true),
            ItemFinanceiro(id: '11', nome: context.tr('tpl_item_taxa_cartao'), valor: 2.5, isPercentual: true),
          ],
          configSetorial: const ConfiguracaoSetorial(
            percentualPerdaQuebra: 2.0, // Quebra/avaria de estoque
          ),
        );


      case PilarEconomico.servicos:
        return EstudoViabilidade(
          id: id,
          tituloProjeto: context.tr('tpl_servicos_titulo'),
          pilar: pilar,
          dataCriacao: DateTime.now(),
          precoVendaUnitario: 80.0, // Ex: Valor por hora ou atendimento
          volumeVendasMensalPrevisto: 180,
          prazoMedioEstocagemDias: 0,
          prazoMedioRecebimentoDias: 15,
          prazoMedioPagamentoDias: 15,
          investimentosIniciais: [
            ItemFinanceiro(id: '1', nome: context.tr('tpl_item_equipamentos_escritorio'), valor: 6000),
            ItemFinanceiro(id: '2', nome: context.tr('tpl_item_software_licencas'), valor: 2500),
          ],
          custosFixosMensais: [
            ItemFinanceiro(id: '3', nome: context.tr('label_aluguer'), valor: 900),
            ItemFinanceiro(id: '4', nome: context.tr('tpl_item_equipa_tecnica'), valor: 4200),
            ItemFinanceiro(id: '5', nome: context.tr('tpl_item_contabilidade_marketing'), valor: 600),
            ItemFinanceiro(id: '6', nome: context.tr('tpl_item_depreciacao'), valor: 150, isNaoDesembolsavel: true),
          ],
          custosDiretosUnitarios: [
            ItemFinanceiro(id: '7', nome: context.tr('tpl_item_insumos_atendimento'), valor: 5.0),
          ],
          despesasVariaveisVenda: [
            ItemFinanceiro(id: '8', nome: context.tr('tpl_item_impostos_servico'), valor: 10.0, isPercentual: true),
            ItemFinanceiro(id: '9', nome: context.tr('tpl_item_comissao'), valor: 5.0, isPercentual: true),
          ],
          configSetorial: const ConfiguracaoSetorial(
            horasProdutivasMesPorProfissional: 140.0,
            numeroProfissionais: 2,
            capacidadeMaximaMensal: 280.0,
          ),
        );


      case PilarEconomico.industria:
        return EstudoViabilidade(
          id: id,
          tituloProjeto: context.tr('tpl_industria_titulo'),
          pilar: pilar,
          dataCriacao: DateTime.now(),
          precoVendaUnitario: 18.0, // Ex: Litro, kg ou unidade fabricada
          volumeVendasMensalPrevisto: 4000,
          prazoMedioEstocagemDias: 20,
          prazoMedioRecebimentoDias: 30,
          prazoMedioPagamentoDias: 25,
          investimentosIniciais: [
            ItemFinanceiro(id: '1', nome: context.tr('tpl_item_maquinario_industrial'), valor: 45000),
            ItemFinanceiro(id: '2', nome: context.tr('tpl_item_adequacao_fabril'), valor: 15000),
            ItemFinanceiro(id: '3', nome: context.tr('tpl_item_licenciamento_ambiental'), valor: 4000),
          ],
          custosFixosMensais: [
            ItemFinanceiro(id: '4', nome: context.tr('tpl_item_aluguer_pavilhao'), valor: 2500),
            ItemFinanceiro(id: '5', nome: context.tr('tpl_item_mao_obra_fabrica'), valor: 6500),
            ItemFinanceiro(id: '6', nome: context.tr('tpl_item_manutencao_preventiva'), valor: 800),
            ItemFinanceiro(id: '7', nome: context.tr('tpl_item_depreciacao'), valor: 750, isNaoDesembolsavel: true),
          ],
          custosDiretosUnitarios: [
            ItemFinanceiro(id: '8', nome: context.tr('tpl_item_materia_prima_1'), valor: 6.50),
            ItemFinanceiro(id: '9', nome: context.tr('tpl_item_energia_direta_lote'), valor: 1.20),
            ItemFinanceiro(id: '10', nome: context.tr('tpl_item_envase_rotulo'), valor: 0.90),
          ],
          despesasVariaveisVenda: [
            ItemFinanceiro(id: '11', nome: context.tr('tpl_item_impostos_venda'), valor: 14.0, isPercentual: true),
            ItemFinanceiro(id: '12', nome: context.tr('tpl_item_frete_entrega'), valor: 4.0, isPercentual: true),
          ],
          configSetorial: const ConfiguracaoSetorial(
            percentualPerdaQuebra: 4.0, // Perda técnica de processo
            capacidadeMaximaMensal: 6000,
          ),
        );


      case PilarEconomico.agronegocio:
        return EstudoViabilidade(
          id: id,
          tituloProjeto: context.tr('tpl_agro_titulo'),
          pilar: pilar,
          dataCriacao: DateTime.now(),
          precoVendaUnitario: 35.0, // Ex: Saca, arroba, caixa ou tonelada
          volumeVendasMensalPrevisto: 500, // Média mensal equivalente (6.000/ano)
          horizonteAnaliseMeses: 48,
          prazoMedioEstocagemDias: 15,
          prazoMedioRecebimentoDias: 30,
          prazoMedioPagamentoDias: 30,
          investimentosIniciais: [
            ItemFinanceiro(id: '1', nome: context.tr('tpl_item_preparo_solo_irrigacao'), valor: 30000),
            ItemFinanceiro(id: '2', nome: context.tr('tpl_item_implementos_agricolas'), valor: 25000),
          ],
          custosFixosMensais: [
            ItemFinanceiro(id: '3', nome: context.tr('tpl_item_arrendamento_manutencao'), valor: 1800),
            ItemFinanceiro(id: '4', nome: context.tr('tpl_item_mao_obra_campo'), valor: 2800),
            ItemFinanceiro(id: '5', nome: context.tr('tpl_item_depreciacao'), valor: 450, isNaoDesembolsavel: true),
          ],
          custosDiretosUnitarios: [
            ItemFinanceiro(id: '6', nome: context.tr('tpl_item_sementes_fertilizantes'), valor: 11.0),
            ItemFinanceiro(id: '7', nome: context.tr('tpl_item_defensivos_colheita'), valor: 4.5),
          ],
          despesasVariaveisVenda: [
            ItemFinanceiro(id: '8', nome: context.tr('tpl_item_impostos_rurais'), valor: 5.0, isPercentual: true),
            ItemFinanceiro(id: '9', nome: context.tr('tpl_item_transporte_escoamento'), valor: 3.5, isPercentual: true),
          ],
          configSetorial: const ConfiguracaoSetorial(
            percentualPerdaQuebra: 5.0, // Quebra climática / armazenagem
            mesesCarenciaReceita: 4, // 4 meses de plantio até a 1ª colheita
            mesesColheitaOuPico: const [5, 11], // Colheita em Maio e Novembro
          ),
        );
    }
  }
}