// O texto do comentário de um lance (P03): limpeza e versão de uma linha.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/comentario.dart';

void main() {
  test('limpar: quebras em LF, pontas sem espaços nem linhas vazias, chaves '
      'viram parênteses', () {
    for (final (texto, limpo) in [
      ('Prepara d4', 'Prepara d4'),
      ('a\r\nb\rc\nd', 'a\nb\nc\nd'),
      (' \n\t a  b \r\n\r\n', 'a  b'),
      ('1º\n\n  2º', '1º\n\n  2º'),
      ('{se Nf6}, d3 }{', '(se Nf6), d3 )('),
      ('ação 🔥👍🏽', 'ação 🔥👍🏽'),
      ('{}', '()'),
    ]) {
      expect(limparComentario(texto), limpo);
      expect(limparComentario(limpo), limpo, reason: 'limpar 2 vezes');
    }
  });

  test('limpar: vazio, só espaços ou nulo vira nulo', () {
    for (final texto in [null, '', '  ', '\n\t\r\n \u00A0']) {
      expect(limparComentario(texto), isNull);
    }
  });

  test('sem limite de tamanho', () {
    final longo = 'parágrafo com acento\n\n' * 5000;
    expect(limparComentario(longo), longo.trim());
  });

  test('numa linha: cada sequência de espaços, tabulações e quebras vira um '
      'espaço', () {
    expect(
      comentarioNumaLinha('Prepara  d4;\n\n\tse Nf6,\r\n jogar d3 '),
      'Prepara d4; se Nf6, jogar d3',
    );
    expect(comentarioNumaLinha('uma só'), 'uma só');
  });
}
