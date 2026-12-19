// Guarda: arquivos de lib/ pequenos (iCan, TEC-06 a TEC-08). Arquivo que
// passaria do limite é dividido na própria sprint.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'apoio_das_guardas.dart';

// Só muda pelo post-mortem da semana.
const limiteDasTelas = 400;
// Só muda pelo post-mortem da semana.
const limiteDoResto = 500;

bool _gerado(String caminho) =>
    caminho.endsWith('.g.dart') ||
    caminho.endsWith('.steps.dart') ||
    caminho.startsWith('lib/l10n/');

void main() {
  test('arquivos de lib/telas/ até $limiteDasTelas linhas e o resto de lib/ '
      'até $limiteDoResto', () {
    final problemas = <String>[];
    for (final caminho in arquivosDart('lib').where((c) => !_gerado(c))) {
      final limite = caminho.startsWith('lib/telas/')
          ? limiteDasTelas
          : limiteDoResto;
      final linhas = File(caminho).readAsLinesSync().length;
      if (linhas > limite) {
        problemas.add(
          '$caminho:${limite + 1}: $linhas linhas, o limite é $limite. Divida '
          'o arquivo nesta sprint (mover por script e conferir que nenhuma '
          'linha sumiu); o limite não sobe.',
        );
      }
    }
    expect(problemas, isEmpty, reason: problemas.join('\n'));
  });
}
