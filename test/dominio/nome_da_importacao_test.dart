// O nome com que a tela de importar começa (P01b).
import 'package:characters/characters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/nome_da_importacao.dart';

String _nome(String? evento, String arquivo) =>
    nomeInicialDaImportacao(evento: evento, nomeDoArquivo: arquivo);

void main() {
  test('o Event vence o nome do arquivo', () {
    expect(_nome('Índia do Rei', 'export.pgn'), 'Índia do Rei');
  });

  test('sem Event, o nome do arquivo sem a extensão', () {
    for (final (arquivo, esperado) in [
      ('Texto export india do rei.txt', 'Texto export india do rei'),
      ('Índia do Rei.PGN', 'Índia do Rei'),
      ('inglesa.bin', 'inglesa'),
      ('sem extensao', 'sem extensao'),
      ('1. e4 e5', '1. e4 e5'),
      ('.pgn', '.pgn'),
      (' com espaço .pgn', 'com espaço'),
    ]) {
      expect(_nome(null, arquivo), esperado, reason: arquivo);
      expect(_nome('  ', arquivo), esperado, reason: arquivo);
    }
  });

  test('corta em 60 caracteres como a pessoa vê', () {
    expect(_nome('🐴' * 70, 'x.pgn').characters.length, 60);
    expect(_nome(null, '${'é' * 61}.pgn'), 'é' * 60);
    // O corte não deixa espaço na ponta.
    expect(_nome('${'a' * 59} b', 'x.pgn'), 'a' * 59);
  });
}
