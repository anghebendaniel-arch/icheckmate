// Guarda: os cenários do emulador digitam só pela função `digitar`
// (integration_test/apoio_dos_cenarios.dart), que espera o teclado de verdade
// e confere o campo. O enterText direto perdeu o texto no cenário 34 (23/12).
// E capturam só pela `capturar`, que manda a foto em base64: na lista de bytes do
// integration_test, uma falha perdeu todas as capturas (R14d). E cada grupo de
// cenários roda numa parte só do job emulador, com capturas de nomes diferentes: as
// duas partes vão para o mesmo branch (TEC-11).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'apoio_das_guardas.dart';

const _apoio = 'integration_test/apoio_dos_cenarios.dart';
const _partes = [
  'integration_test/cenarios_test.dart',
  'integration_test/cenarios_parte_2_test.dart',
];

void main() {
  test('nenhum enterText( em integration_test/ fora do apoio', () {
    final problemas = <String>[];
    for (final arquivo
        in Directory('integration_test')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      final linhas = arquivo.readAsLinesSync();
      for (final (i, linha) in linhas.indexed) {
        if (arquivo.path == _apoio || !linha.contains('enterText(')) continue;
        problemas.add(
          '${arquivo.path}:${i + 1}: use digitar(tester, campo, texto), de '
          '$_apoio.',
        );
      }
    }
    expect(problemas, isEmpty, reason: problemas.join('\n'));
    expect(File(_apoio).readAsStringSync(), contains('enterText('));
  });

  test('takeScreenshot só aparece em capturar', () {
    final problemas = <String>[];
    var naCapturar = 0;
    for (final caminho in arquivosDart('integration_test')) {
      final texto = File(caminho).readAsStringSync();
      final inicio = caminho == _apoio
          ? texto.indexOf('Future<void> capturar(')
          : -1;
      final fim = inicio < 0 ? -1 : texto.indexOf('\n}\n', inicio);
      for (final m in 'takeScreenshot('.allMatches(texto)) {
        if (m.start > inicio && m.start < fim) {
          naCapturar++;
          continue;
        }
        problemas.add(
          '$caminho:${linhaDe(texto, m.start)}: use capturar(tester, nome), de '
          '$_apoio.',
        );
      }
    }
    expect(problemas, isEmpty, reason: problemas.join('\n'));
    expect(naCapturar, 1);
  });

  test('cada grupo de cenários é chamado uma vez, numa das duas partes', () {
    final grupo = RegExp(r'^void (cenarios?[A-Z]\w*)\(', multiLine: true);
    final grupos = {
      for (final caminho in arquivosDart('integration_test'))
        for (final m in grupo.allMatches(File(caminho).readAsStringSync()))
          m[1]!: caminho,
    };
    expect(grupos.length, greaterThan(20));
    final chamadas = [
      for (final parte in _partes)
        for (final m in RegExp(
          r'^  (cenarios?[A-Z]\w*)\(\);',
          multiLine: true,
        ).allMatches(File(parte).readAsStringSync()))
          m[1]!,
    ];
    final problemas = [
      for (final MapEntry(key: nome, value: caminho) in grupos.entries)
        if (chamadas.where((c) => c == nome).length case final vezes
            when vezes != 1)
          '$caminho: $nome() é chamado $vezes vezes; o certo é uma, em '
              '${_partes.join(' ou em ')}.',
    ];
    expect(problemas, isEmpty, reason: problemas.join('\n'));
  });

  test('nenhum nome de captura se repete', () {
    final captura = RegExp(r"capturar(?:ComIcones)?\(\s*tester,\s*'([^']+)'");
    final onde = <String, List<String>>{};
    for (final caminho in arquivosDart('integration_test')) {
      final texto = File(caminho).readAsStringSync();
      for (final m in captura.allMatches(texto)) {
        (onde[m[1]!] ??= []).add('$caminho:${linhaDe(texto, m.start)}');
      }
    }
    expect(onde.length, greaterThan(100));
    final problemas = [
      for (final MapEntry(key: nome, value: lugares) in onde.entries)
        if (lugares.length > 1) '$nome: ${lugares.join(', ')}',
    ];
    expect(problemas, isEmpty, reason: problemas.join('\n'));
  });
}
