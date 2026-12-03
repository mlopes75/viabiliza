import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/estudo_viabilidade.dart';
import '../services/importador_ia_service.dart';

enum _ModoIa { guiao, apiDireta }

class DialogAssistenteIa extends StatefulWidget {
  final ValueChanged<EstudoViabilidade> onEstudoImportado;

  const DialogAssistenteIa({super.key, required this.onEstudoImportado});

  @override
  State<DialogAssistenteIa> createState() => _DialogAssistenteIaState();
}

class _DialogAssistenteIaState extends State<DialogAssistenteIa> {
  final _ideiaCtrl = TextEditingController();
  final _apiKeyCtrl = TextEditingController();
  final _jsonCtrl = TextEditingController();

  _ModoIa _modo = _ModoIa.guiao;
  ProvedorIa _provedor = ProvedorIa.gemini;
  bool _ocultarChave = true;
  bool _gerando = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarPreferencias();
  }

  Future<void> _carregarPreferencias() async {
    final (prov, key) = await ImportadorIaService.carregarConfiguracao();
    if (mounted) {
      setState(() {
        _provedor = prov;
        _apiKeyCtrl.text = key;
        if (key.isNotEmpty) {
          _modo = _ModoIa.apiDireta;
        }
      });
    }
  }

  @override
  void dispose() {
    _ideiaCtrl.dispose();
    _apiKeyCtrl.dispose();
    _jsonCtrl.dispose();
    super.dispose();
  }

  Future<void> _gerarAutomaticamente() async {
    final ideia = _ideiaCtrl.text.trim();
    if (ideia.isEmpty) {
      setState(() => _erro = context.tr('ia_erro_ideia_vazia'));
      return;
    }

    setState(() {
      _gerando = true;
      _erro = null;
    });

    try {
      await ImportadorIaService.salvarConfiguracao(
        provedor: _provedor,
        apiKey: _apiKeyCtrl.text,
      );

      final isPortugal = context.locale.countryCode == 'PT';
      final estudo = await ImportadorIaService.gerarEstudoViaApi(
        provedor: _provedor,
        apiKey: _apiKeyCtrl.text,
        descricaoNegocio: ideia,
        moeda: context.tr('currency_symbol'),
        paisRegiao: isPortugal ? 'Portugal' : 'Brasil',
      );

      if (mounted) {
        Navigator.pop(context);
        widget.onEstudoImportado(estudo);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _erro = e.toString().replaceFirst('Exception: ', '');
          _gerando = false;
        });
      }
    }
  }

  void _copiarPrompt() {
    final isPortugal = context.locale.countryCode == 'PT';
    final prompt = ImportadorIaService.gerarPromptPesquisa(
      descricaoNegocio: _ideiaCtrl.text.trim().isEmpty
          ? context.tr('ia_ideia_padrao')
          : _ideiaCtrl.text.trim(),
      moeda: context.tr('currency_symbol'),
      paisRegiao: isPortugal ? 'Portugal' : 'Brasil',
    );

    Clipboard.setData(ClipboardData(text: prompt));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('ia_msg_prompt_copiado'))),
    );
  }

  void _importarJsonManual() {
    try {
      final estudo = ImportadorIaService.parseRespostaIa(_jsonCtrl.text);
      Navigator.pop(context);
      widget.onEstudoImportado(estudo);
    } catch (e) {
      setState(() {
        _erro = context.tr('ia_erro_json_invalido');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.auto_awesome, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(context.tr('ia_titulo_dialogo'))),
        ],
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
// PASSO 1: SEMPRE NO TOPO
              Text(
                context.tr('ia_passo_1_titulo'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _ideiaCtrl,
                maxLines: 2,
                enabled: !_gerando,
                decoration: InputDecoration(
                  hintText: context.tr('ia_hint_ideia'),
                ),
              ),
              const SizedBox(height: 16),

// SELETOR LIMPO DO MODO DE GERAÇÃO
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<_ModoIa>(
                  segments: [
                    ButtonSegment(
                      value: _ModoIa.guiao,
                      label: Text(context.tr('ia_modo_guiao')),
                      icon: const Icon(Icons.content_copy, size: 16),
                    ),
                    ButtonSegment(
                      value: _ModoIa.apiDireta,
                      label: Text(context.tr('ia_modo_api')),
                      icon: const Icon(Icons.bolt, size: 16),
                    ),
                  ],
                  selected: {_modo},
                  onSelectionChanged: _gerando
                      ? null
                      : (novo) => setState(() {
                    _modo = novo.first;
                    _erro = null;
                  }),
                ),
              ),
              const SizedBox(height: 16),

// CONTEÚDO DO MODO GUIÃO (SEQUÊNCIA NATURAL: COPIAR -> COLAR)
              if (_modo == _ModoIa.guiao) ...[
                Text(
                  context.tr('ia_guiao_passo_2'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _copiarPrompt,
                    icon: const Icon(Icons.copy, size: 18),
                    label: Text(context.tr('ia_btn_copiar_prompt')),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  context.tr('ia_guiao_passo_3'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _jsonCtrl,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: context.tr('ia_hint_colar_json'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _importarJsonManual,
                    icon: const Icon(Icons.upload_file),
                    label: Text(context.tr('ia_btn_carregar')),
                  ),
                ),
              ],

// CONTEÚDO DO MODO DIRETO (VIA CHAVE API)
              if (_modo == _ModoIa.apiDireta) ...[
                Text(
                  context.tr('ia_api_passo_2'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ProvedorIa>(
                    segments: const [
                      ButtonSegment(
                        value: ProvedorIa.gemini,
                        label: Text('Google Gemini'),
                      ),
                      ButtonSegment(
                        value: ProvedorIa.openai,
                        label: Text('OpenAI (GPT)'),
                      ),
                    ],
                    selected: {_provedor},
                    onSelectionChanged: _gerando
                        ? null
                        : (novo) async {
                      await ImportadorIaService.salvarConfiguracao(
                        provedor: _provedor,
                        apiKey: _apiKeyCtrl.text,
                      );
                      await ImportadorIaService.salvarConfiguracao(
                        provedor: novo.first,
                      );
                      final (_, k) = await ImportadorIaService.carregarConfiguracao();
                      setState(() {
                        _provedor = novo.first;
                        _apiKeyCtrl.text = k;
                        _erro = null;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _apiKeyCtrl,
                  obscureText: _ocultarChave,
                  enabled: !_gerando,
                  decoration: InputDecoration(
                    labelText: _provedor == ProvedorIa.gemini
                        ? 'Gemini API Key (AI Studio)'
                        : 'OpenAI API Key (sk-...)',
                    isDense: true,
                    suffixIcon: IconButton(
                      icon: Icon(_ocultarChave ? Icons.visibility : Icons.visibility_off, size: 18),
                      onPressed: () => setState(() => _ocultarChave = !_ocultarChave),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _gerando ? null : _gerarAutomaticamente,
                    icon: _gerando
                        ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                        : const Icon(Icons.auto_awesome),
                    label: Text(
                      _gerando ? context.tr('ia_btn_a_gerar') : context.tr('ia_btn_gerar_api'),
                    ),
                  ),
                ),
              ],
              if (_erro != null) ...[
                const SizedBox(height: 10),
                Text(
                  _erro!,
                  style: const TextStyle(color: Colors.red, fontSize: 12.5, fontWeight: FontWeight.w500),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _gerando ? null : () => Navigator.pop(context),
          child: Text(context.tr('btn_cancelar')),
        ),
      ],
    );
  }
}