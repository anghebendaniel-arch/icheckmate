// Guarda: toda dependência do pubspec.yaml tem linha em docs/dependencias.md,
// com licença (regra 7 do CLAUDE.md: compatível com GPL-3).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Nomes das dependências de `dependencies` e `dev_dependencies`, com a
/// linha de cada uma no pubspec.yaml.
Map<String, int> dependenciasDoPubspec(String pubspec) {
  final nomes = <String, int>{};
  String? secao;
  final linhas = pubspec.split('\n');
  for (var i = 0; i < linhas.length; i++) {
    final linha = linhas[i];
    final topo = RegExp(r'^(\w+):').firstMatch(linha);
    if (topo != null) {
      secao = topo.group(1);
      continue;
    }
    if (secao != 'dependencies' && secao != 'dev_dependencies') continue;
    final nome = RegExp(r'^  ([a-z0-9_]+):').firstMatch(linha);
    if (nome != null) nomes[nome.group(1)!] = i + 1;
  }
  return nomes;
}

void main() {
  test('toda dependência do pubspec.yaml está em docs/dependencias.md', () {
    final doc = File('docs/dependencias.md').readAsStringSync();
    final deps = dependenciasDoPubspec(File('pubspec.yaml').readAsStringSync());
    expect(deps, isNotEmpty, reason: 'nenhuma dependência lida do pubspec');
    final problemas = <String>[
      for (final MapEntry(key: nome, value: linha) in deps.entries)
        if (!RegExp(
          '^\\|\\s*`?${RegExp.escape(nome)}`?\\s*\\|',
          multiLine: true,
        ).hasMatch(doc))
          'pubspec.yaml:$linha: "$nome" não tem linha em docs/dependencias.md. '
              'Acrescente "| $nome | <versão do pubspec.lock> | <licença> | '
              '<vai no app?> | <para quê> |" e confira se a licença é '
              'compatível com GPL-3.',
    ];
    expect(problemas, isEmpty, reason: problemas.join('\n'));
  });
}
