// O que o workflow "Base de lances" confere e calcula antes de ler: as entradas
// (R09a) e quanto tempo há para a leitura (R12).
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

  test('a leitura: até 300 min, ou até faltarem 20 para o limite do job', () {
    (int, String) minutos(int segundosPassados) {
      const inicio = 1767000000;
      final r = Process.runSync('bash', [
        'ferramentas/base_de_lances/minutos_de_leitura.sh',
        '$inicio',
        '${inicio + segundosPassados}',
      ]);
      return (r.exitCode, (r.stdout as String).trim());
    }

    expect(minutos(0), (0, '300'));
    expect(minutos(30 * 60), (0, '300'));
    expect(minutos(30 * 60 + 1), (0, '299')); // o minuto começado conta
    expect(minutos(100 * 60), (0, '230'));
    expect(minutos(329 * 60), (0, '1'));
    expect(minutos(330 * 60), (1, ''));
    expect(minutos(400 * 60), (1, ''));
  });

  test('o limite do job é o mesmo no workflow e na conta da leitura', () {
    String numero(String arquivo, String antes) => RegExp(
      '^ *$antes(\\d+)\$',
      multiLine: true,
    ).firstMatch(File(arquivo).readAsStringSync())![1]!;
    expect(
      numero('.github/workflows/base-de-lances.yml', 'timeout-minutes: '),
      numero(
        'ferramentas/base_de_lances/minutos_de_leitura.sh',
        'limite_do_job=',
      ),
    );
  });
}
