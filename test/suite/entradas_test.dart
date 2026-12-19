// Guarda da suíte em 2 partes (padrão do iCan, TEC-16): todo *_test.dart de
// test/ está em exatamente uma parte (test/suite/parte_1.dart ou
// parte_2.dart), com o import e o group correspondente.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../apoio_das_guardas.dart';

const partes = ['test/suite/parte_1.dart', 'test/suite/parte_2.dart'];

final _import = RegExp(r"import\s+'\.\./([^']+)_test\.dart'\s+as\s+(\w+)\s*;");
final _group = RegExp(
  r"group\(\s*'([^']+)_test\.dart'\s*,\s*(\w+)\.main\s*,?\s*\)\s*;",
);
final _tempo = RegExp(r'^// tempo-medido: (\d+) s', multiLine: true);

/// Prefixo do import: o caminho (relativo a test/, sem `_test.dart`) com `/`
/// virando `_`.
String prefixoDe(String caminho) => caminho.replaceAll('/', '_');

/// As duas linhas que põem [caminho] numa parte.
String linhasPara(String caminho) {
  final prefixo = prefixoDe(caminho);
  return "import '../${caminho}_test.dart' as $prefixo;\n"
      "group('${caminho}_test.dart', $prefixo.main);";
}

void main() {
  test('todo *_test.dart de test/ está em exatamente uma parte da suíte', () {
    final problemas = <String>[];
    final tempos = <String, int>{};
    final ondeEsta = <String, List<String>>{};

    for (final parte in partes) {
      final texto = File(parte).readAsStringSync();
      final tempo = _tempo.firstMatch(texto);
      if (tempo == null) {
        problemas.add(
          '$parte:1: falta "// tempo-medido: <N> s" na 1ª linha (tempo da '
          'parte medido na sessão).',
        );
      }
      tempos[parte] = int.tryParse(tempo?.group(1) ?? '') ?? 0;

      final imports = <String, String>{};
      final linhasDosImports = <String, int>{};
      for (final m in _import.allMatches(texto)) {
        final caminho = m.group(1)!;
        final linha = linhaDe(texto, m.start);
        imports[caminho] = m.group(2)!;
        linhasDosImports[caminho] = linha;
        ondeEsta.putIfAbsent(caminho, () => []).add('$parte:$linha');
        if (m.group(2) != prefixoDe(caminho)) {
          problemas.add(
            '$parte:$linha: o prefixo de ${caminho}_test.dart deve ser '
            '${prefixoDe(caminho)}. Escreva:\n${linhasPara(caminho)}',
          );
        }
        if (!File('test/${caminho}_test.dart').existsSync()) {
          problemas.add(
            '$parte:$linha: test/${caminho}_test.dart não existe. Tire o '
            'import e o group dele.',
          );
        }
      }
      final groups = <String, String>{};
      for (final m in _group.allMatches(texto)) {
        final caminho = m.group(1)!;
        final linha = linhaDe(texto, m.start);
        groups[caminho] = m.group(2)!;
        if (imports[caminho] != m.group(2)) {
          problemas.add(
            '$parte:$linha: group de ${caminho}_test.dart sem o import '
            'correspondente. Escreva:\n${linhasPara(caminho)}',
          );
        }
      }
      for (final MapEntry(key: caminho, value: prefixo) in imports.entries) {
        if (groups[caminho] != prefixo) {
          problemas.add(
            '$parte:${linhasDosImports[caminho]}: import de ${caminho}_test.dart '
            'sem o group '
            'correspondente. Escreva:\n${linhasPara(caminho)}',
          );
        }
      }
    }

    final maisRapida = partes.reduce((a, b) => tempos[b]! < tempos[a]! ? b : a);
    final arquivos =
        Directory('test')
            .listSync(recursive: true)
            .whereType<File>()
            .map((f) => f.path.replaceAll(r'\', '/'))
            .where((p) => p.endsWith('_test.dart'))
            .map(
              (p) =>
                  p.substring('test/'.length, p.length - '_test.dart'.length),
            )
            .toList()
          ..sort();
    for (final caminho in arquivos) {
      final lugares = ondeEsta[caminho] ?? const <String>[];
      if (lugares.isEmpty) {
        problemas.add(
          'test/${caminho}_test.dart:1: fora da suíte. Ponha em $maisRapida '
          '(a de menor tempo-medido) estas duas linhas, o import junto dos '
          'outros e o group no main():\n${linhasPara(caminho)}',
        );
      } else if (lugares.length > 1) {
        problemas.add(
          'test/${caminho}_test.dart:1: está em mais de um lugar '
          '(${lugares.join(', ')}). Deixe só em uma parte.',
        );
      }
    }
    expect(problemas, isEmpty, reason: problemas.join('\n'));
  });
}
