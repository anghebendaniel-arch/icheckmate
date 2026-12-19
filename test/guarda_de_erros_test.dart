// Guarda: nenhum erro engolido em lib/ (regra 6 do CLAUDE.md; iCan, TEC-09).
// Um onError ou catchError com corpo vazio (só espaços ou só comentários,
// `{}`, `=> null`, `=> {}`) precisa de `// erro-ignorado: <motivo>` dentro do
// corpo, na mesma linha ou na de cima.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'apoio_das_guardas.dart';

final _callback = RegExp(
  r'(?:\bonError\s*:|\bonError\s*\(|\.catchError\s*\()\s*'
  r'\([^()]*\)\s*(?:async\s*)?'
  r'(?:\{(?<corpo>[^{}]*)\}|=>\s*(?:null|\{\s*\})\s*[,;)])',
);
final _comentarios = RegExp(r'//[^\n]*|/\*[\s\S]*?\*/');
final _ignorado = RegExp(r'//\s*erro-ignorado:\s*\S');

/// Trechos de [texto] com onError ou catchError de corpo vazio sem o
/// comentário de motivo; devolve o número da linha de cada um.
List<int> errosEngolidos(String texto) {
  final linhas = texto.split('\n');
  final achados = <int>[];
  for (final m in _callback.allMatches(texto)) {
    final corpo = m.namedGroup('corpo');
    if (corpo != null && corpo.replaceAll(_comentarios, '').trim().isNotEmpty) {
      continue;
    }
    if (corpo != null && _ignorado.hasMatch(corpo)) continue;
    final linha = linhaDe(texto, m.start);
    final mesma = linhas[linha - 1];
    final deCima = linha >= 2 ? linhas[linha - 2] : '';
    if (_ignorado.hasMatch(mesma) || _ignorado.hasMatch(deCima)) continue;
    achados.add(linha);
  }
  return achados;
}

void main() {
  test('nenhum onError ou catchError vazio sem motivo em lib/', () {
    final problemas = <String>[];
    for (final caminho in arquivosDart('lib')) {
      for (final linha in errosEngolidos(File(caminho).readAsStringSync())) {
        problemas.add(
          '$caminho:$linha: onError/catchError com corpo vazio. Registre o '
          'erro no capturador do app (regra 6) ou, se ignorar for o certo, '
          'escreva "// erro-ignorado: <motivo>" no corpo, na mesma linha ou '
          'na de cima.',
        );
      }
    }
    expect(problemas, isEmpty, reason: problemas.join('\n'));
  });
}
