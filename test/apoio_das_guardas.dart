// Apoio dos testes de guarda (test/guarda_*_test.dart e
// test/suite/entradas_test.dart). Os testes rodam na raiz do projeto.
import 'dart:io';

/// Arquivos `.dart` dentro de [pasta], com caminho relativo à raiz e `/`,
/// em ordem alfabética.
List<String> arquivosDart(String pasta) {
  final arquivos = Directory(pasta)
      .listSync(recursive: true)
      .whereType<File>()
      .map((f) => f.path.replaceAll(r'\', '/'))
      .where((p) => p.endsWith('.dart'))
      .toList();
  return arquivos..sort();
}

/// Número da linha (a partir de 1) da posição [indice] de [texto].
int linhaDe(String texto, int indice) =>
    '\n'.allMatches(texto.substring(0, indice)).length + 1;
