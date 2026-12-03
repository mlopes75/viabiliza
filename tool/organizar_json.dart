import 'dart:convert';
import 'dart:io';

void main() {
  final pasta = Directory(r'C:\Projetos\viab\assets\translations');

  if (!pasta.existsSync()) {
    stderr.writeln('Pasta não encontrada: ${pasta.path}');
    exit(1);
  }

  final ficheiros = pasta
      .listSync()
      .whereType<File>()
      .where((f) => f.path.toLowerCase().endsWith('.json'))
      .toList();

  if (ficheiros.isEmpty) {
    stderr.writeln('Nenhum ficheiro .json encontrado.');
    exit(1);
  }

  final Map<String, Map<String, dynamic>> dadosPorFicheiro = {};
  final Set<String> todasAsChaves = {};

  // 1. Ler, validar e ordenar cada JSON
  for (final ficheiro in ficheiros) {
    final nome = ficheiro.uri.pathSegments.last;
    try {
      final conteudo = ficheiro.readAsStringSync(encoding: utf8);
      final Map<String, dynamic> mapaOriginal = json.decode(conteudo);

      // Ordena as chaves alfabeticamente
      final chavesOrdenadas = mapaOriginal.keys.toList()..sort();
      final Map<String, dynamic> mapaOrdenado = {
        for (final k in chavesOrdenadas) k: mapaOriginal[k],
      };

      // Formata com indentação de 2 espaços e guarda em UTF-8
      const encoder = JsonEncoder.withIndent('  ');
      ficheiro.writeAsStringSync('${encoder.convert(mapaOrdenado)}\n', encoding: utf8);

      dadosPorFicheiro[nome] = mapaOrdenado;
      todasAsChaves.addAll(chavesOrdenadas);

      stdout.writeln('OK: $nome organizado (${mapaOrdenado.length} chaves).');
    } catch (e) {
      stderr.writeln('ERRO de sintaxe em $nome: $e');
      exit(1);
    }
  }

  // 2. Verificar se algum idioma tem chaves em falta
  stdout.writeln('\n--- Verificação de Chaves entre Idiomas ---');
  bool tudoSincronizado = true;

  for (final entry in dadosPorFicheiro.entries) {
    final faltam = todasAsChaves.difference(entry.value.keys.toSet()).toList()..sort();
    if (faltam.isNotEmpty) {
      tudoSincronizado = false;
      stdout.writeln('AVISO em ${entry.key}: faltam ${faltam.length} chave(s):');
      for (final chave in faltam) {
        stdout.writeln('  - $chave');
      }
    }
  }

  if (tudoSincronizado) {
    stdout.writeln('Perfeito! Todos os ${ficheiros.length} ficheiros têm exatamente as mesmas ${todasAsChaves.length} chaves.');
  }
}
