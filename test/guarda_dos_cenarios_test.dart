// Guarda: os cenários do emulador digitam só pela função `digitar`
// (integration_test/apoio_dos_cenarios.dart), que espera o teclado de verdade
// e confere o campo. O enterText direto perdeu o texto no cenário 34 (23/12).
// E capturam só pela `capturar`, que manda a foto em base64: na lista de bytes do
// integration_test, uma falha perdeu todas as capturas (R14d).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'apoio_das_guardas.dart';

const _apoio = 'integration_test/apoio_dos_cenarios.dart';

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
}
