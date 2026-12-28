// A ordem em que as setas são desenhadas (T22b): a última fica por cima.
import 'dart:ui';

import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/telas/estudo_vista.dart' show corDasSetas;
import 'package:icheckmate/telas/treino_item.dart';

const _azul = Color(0xCC1565C0);

List<String> _ordem(List<String> doRepertorio, [String? daPessoa]) => [
  for (final seta in setasDosLances(
    doRepertorio: doRepertorio,
    daPessoa: daPessoa == null ? null : (uci: daPessoa, cor: _azul),
  ).cast<Arrow>())
    '${seta.orig.name}${seta.dest.name}'
        '${seta.color == corDasSetas ? '' : ' da pessoa'}',
];

void main() {
  test('na mesma direção, a mais curta por cima, seja de quem for', () {
    expect(_ordem(['c7c6'], 'c7c5'), ['c7c5 da pessoa', 'c7c6']);
    expect(_ordem(['c7c5'], 'c7c6'), ['c7c5', 'c7c6 da pessoa']);
    // Na diagonal e na coluna, também para trás.
    expect(_ordem(['c8d7'], 'c8g4'), ['c8g4 da pessoa', 'c8d7']);
    expect(_ordem(['d5d4'], 'd5d1'), ['d5d1 da pessoa', 'd5d4']);
  });

  test('nos outros casos, a da pessoa por cima', () {
    expect(_ordem(['c7c5'], 'c8f5'), ['c7c5', 'c8f5 da pessoa']);
    // Da mesma casa, noutra direção, e na contrária.
    expect(_ordem(['c8f5'], 'c8b7'), ['c8f5', 'c8b7 da pessoa']);
    expect(_ordem(['d4d5'], 'd4d3'), ['d4d5', 'd4d3 da pessoa']);
    // O cavalo: b8-c6 e b8-d7 não se cobrem.
    expect(_ordem(['b8c6'], 'b8d7'), ['b8c6', 'b8d7 da pessoa']);
    expect(_ordem(['c7c5']), ['c7c5']);
  });

  test('vários do repertório, com um na direção do da pessoa', () {
    expect(_ordem(['c7c6', 'g8f6', 'e7e5'], 'c7c5'), [
      'g8f6',
      'e7e5',
      'c7c5 da pessoa',
      'c7c6',
    ]);
    expect(_ordem(['e7e6', 'e7e5']), ['e7e5', 'e7e6']);
  });
}
