// Guarda: texto de tela vem do .arb (regra 1 do CLAUDE.md), nunca escrito
// direto num Text( em lib/telas/.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'apoio_das_guardas.dart';

final _textoFixo = RegExp(r'''\bText\(\s*r?['"]''');

void main() {
  test('nenhum Text( com texto entre aspas em lib/telas/', () {
    final problemas = <String>[];
    for (final caminho in arquivosDart('lib/telas')) {
      final texto = File(caminho).readAsStringSync();
      for (final m in _textoFixo.allMatches(texto)) {
        problemas.add(
          '$caminho:${linhaDe(texto, m.start)}: Text( com texto escrito no '
          'código. Ponha o texto em lib/l10n/app_pt.arb, rode '
          '"flutter gen-l10n" e use AppLocalizations.',
        );
      }
    }
    expect(problemas, isEmpty, reason: problemas.join('\n'));
  });
}
