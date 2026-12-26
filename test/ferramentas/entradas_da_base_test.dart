// As entradas do workflow "Base de lances" são conferidas antes de qualquer
// download (R09a).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

(int, String) _conferir(String mes, String porFaixa, String corte) {
  final r = Process.runSync(
    'bash',
    ['ferramentas/base_de_lances/conferir_entradas.sh'],
    environment: {'MES': mes, 'PARTIDAS_POR_FAIXA': porFaixa, 'CORTE': corte},
  );
  return (r.exitCode, r.stdout as String);
}

void main() {
  test('valores certos passam, com os limites', () {
    expect(_conferir('2026-11', '5000000', '100000'), (0, ''));
    expect(_conferir('2020-01', '1000', '1000'), (0, ''));
    expect(_conferir('2026-12', '10000000', '300000'), (0, ''));
  });

  test('valor fora do formato ou do limite falha dizendo qual', () {
    for (final mes in ['', '2026-13', '2019-12', '2026-1', r'2026-11$(id)']) {
      final (codigo, texto) = _conferir(mes, '50000', '100000');
      expect(codigo, 1, reason: mes);
      expect(texto, startsWith('::error::mes tem de ser AAAA-MM'));
    }
    for (final n in ['999', '10000001', '5e6', '-5000', '', '99999999999999']) {
      final (codigo, texto) = _conferir('2026-11', n, '100000');
      expect(codigo, 1, reason: n);
      expect(
        texto,
        contains('partidas_por_faixa tem de ser um número de 1000'),
      );
    }
    for (final n in ['999', '300001', '01000', '1 000']) {
      final (codigo, texto) = _conferir('2026-11', '50000', n);
      expect(codigo, 1, reason: n);
      expect(texto, contains('corte tem de ser um número de 1000 a 300000'));
    }
  });
}
