// Guarda: os cenários do emulador digitam só pela função `digitar`
// (integration_test/apoio_dos_cenarios.dart), que espera o teclado de verdade
// e confere o campo. O enterText direto perdeu o texto no cenário 34 (23/12).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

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
}
