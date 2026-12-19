// Guarda: lib/dominio/ em Dart puro (regra 5 do CLAUDE.md), sem Flutter nem
// pacote de plataforma. O dartchess pode: é Dart puro.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'apoio_das_guardas.dart';

final _proibido = RegExp(
  r'''^\s*(?:import|export)\s+['"]'''
  r'(package:flutter(?:_\w+)?/|package:material_ui/|package:chessground/|'
  r'package:multistockfish/|dart:ui\b|dart:io\b)',
  multiLine: true,
);

void main() {
  test('lib/dominio/ não importa Flutter nem pacotes de plataforma', () {
    final problemas = <String>[];
    for (final caminho in arquivosDart('lib/dominio')) {
      final texto = File(caminho).readAsStringSync();
      for (final m in _proibido.allMatches(texto)) {
        problemas.add(
          '$caminho:${linhaDe(texto, m.start)}: importa ${m.group(1)}. O '
          'domínio é Dart puro: leve o que depende de plataforma para lib/app/ '
          'ou lib/telas/ e passe os dados ao domínio.',
        );
      }
    }
    expect(problemas, isEmpty, reason: problemas.join('\n'));
  });
}
