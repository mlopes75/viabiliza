import 'package:shared_preferences/shared_preferences.dart';

class MoedaOpcao {
  final String codigo;
  final String simbolo;
  final String descricao;

  const MoedaOpcao(this.codigo, this.simbolo, this.descricao);
}

class MoedaService {
  static const String _prefMoeda = 'viabiliza_moeda_simbolo';
  static String simbolo = '€';

  static const List<MoedaOpcao> opcoes = [
    MoedaOpcao('EUR', '€', 'Euro (€) — Portugal / Europa'),
    MoedaOpcao('BRL', 'R\$', 'Real (R\$) — Brasil'),
    MoedaOpcao('AOA', 'Kz', 'Kwanza (Kz) — Angola'),
    MoedaOpcao('MZN', 'MT', 'Metical (MT) — Moçambique'),
    MoedaOpcao('USD', '\$', 'Dólar / Peso (\$) — EUA / América Latina'),
    MoedaOpcao('GBP', '£', 'Libra (£) — Reino Unido'),
  ];

  static Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    simbolo = prefs.getString(_prefMoeda) ?? '€';
  }

  static Future<void> definir(String novoSimbolo) async {
    simbolo = novoSimbolo;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefMoeda, novoSimbolo);
  }
}
