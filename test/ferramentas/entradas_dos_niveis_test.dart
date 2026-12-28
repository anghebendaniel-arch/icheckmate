// As entradas do workflow "Níveis por rating" são conferidas antes de qualquer
// download (C02b1).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

(int, String) _conferir(String mes, String lidas, String porCelula) {
  final r = Process.runSync(
    'bash',
    ['ferramentas/niveis/conferir_entradas.sh'],
    environment: {
      'MES': mes,
      'PARTIDAS_LIDAS': lidas,
      'PARTIDAS_POR_CELULA': porCelula,
    },
  );
  return (r.exitCode, r.stdout as String);
}

void main() {
  test('valores certos passam, com os limites', () {
    expect(_conferir('2026-11', '3000000', '1000'), (0, ''));
    expect(_conferir('2020-01', '10000', '10'), (0, ''));
    expect(_conferir('2026-12', '20000000', '5000'), (0, ''));
  });

  test('valor fora do formato ou do limite falha dizendo qual', () {
    for (final mes in ['', '2026-13', '2019-12', '2026-1', r'2026-11$(id)']) {
      final (codigo, texto) = _conferir(mes, '10000', '10');
      expect(codigo, 1, reason: mes);
      expect(texto, startsWith('::error::mes tem de ser AAAA-MM'));
    }
    for (final n in ['9999', '20000001', '3e6', '-10000', '', '99999999999']) {
      final (codigo, texto) = _conferir('2026-11', n, '10');
      expect(codigo, 1, reason: n);
      expect(texto, contains('partidas_lidas tem de ser um número de 10000'));
    }
    for (final n in ['9', '5001', '0100', '1 000']) {
      final (codigo, texto) = _conferir('2026-11', '10000', n);
      expect(codigo, 1, reason: n);
      expect(
        texto,
        contains('partidas_por_celula tem de ser um número de 10 a 5000'),
      );
    }
  });
}
