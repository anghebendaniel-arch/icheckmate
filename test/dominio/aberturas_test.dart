import 'dart:io';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';

/// Lê os 5 TSV como o app (UTF-8) e monta a base uma vez para o arquivo.
BaseDeAberturas _carregarBase() {
  final arquivos = [
    for (final letra in ['a', 'b', 'c', 'd', 'e'])
      File('assets/aberturas/$letra.tsv').readAsStringSync(),
  ];
  return BaseDeAberturas.deTsv(arquivos);
}

void main() {
  late BaseDeAberturas base;

  setUpAll(() {
    base = _carregarBase();
  });

  String? nome(String pgn) => base.daLinha(posicoesDaLinha(pgn))?.rotulo;

  test('as 3.865 aberturas carregam, sem posição repetida', () {
    expect(base.repetidas, isEmpty);
    expect(base.tamanho, 3865);
  });

  test('1. e4 acha "B00 King\'s Pawn Game" (en passant sem captura legal)', () {
    final depoisDeE4 = posicoesDaLinha('1. e4').last;
    // O dartchess não escreve "e3": nenhuma captura en passant é legal.
    expect(
      chaveDaPosicao(depoisDeE4),
      'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -',
    );
    expect(nome('1. e4'), "B00 King's Pawn Game");
  });

  test('1. h4 acha "A00 Kádas Opening" (acento lido em UTF-8)', () {
    expect(nome('1. h4'), 'A00 Kádas Opening');
  });

  test('Italiana: 3. Bc4 dá C50 e, fora da base com 3... a6, continua', () {
    expect(nome('1. e4 e5 2. Nf3 Nc6 3. Bc4'), 'C50 Italian Game');
    expect(nome('1. e4 e5 2. Nf3 Nc6 3. Bc4 a6'), 'C50 Italian Game');
  });

  test('transposição: as duas ordens chegam ao mesmo nome', () {
    const zukertort = "D02 Queen's Pawn Game: Zukertort Variation";
    expect(nome('1. Nf3 d5 2. d4'), zukertort);
    expect(nome('1. d4 d5 2. Nf3'), zukertort);
  });

  test('Índia do Rei: 4. e4 d6 dá E70 Normal Variation', () {
    expect(
      nome('1. d4 Nf6 2. c4 g6 3. Nc3 Bg7 4. e4 d6'),
      "E70 King's Indian Defense: Normal Variation",
    );
  });

  test('posição inicial e linha só com a inicial não têm nome', () {
    expect(base.daPosicao(Chess.initial), isNull);
    expect(base.daLinha([Chess.initial]), isNull);
  });

  test('linha que sai da base logo no começo fica com o último nome', () {
    // 2. Ke2 tem nome; 2... Ke7 não está na base: fica o nome de 2. Ke2.
    expect(nome('1. e4 e5 2. Ke2'), isNotNull);
    expect(nome('1. e4 e5 2. Ke2 Ke7'), nome('1. e4 e5 2. Ke2'));
    expect(base.daPosicao(posicoesDaLinha('1. e4 e5 2. Ke2 Ke7').last), isNull);
  });

  test('TSV com coluna faltando ou lance ilegal lança FormatException', () {
    expect(
      () => BaseDeAberturas.deTsv(['eco\tname\tpgn\nA00\tX']),
      throwsFormatException,
    );
    expect(
      () => BaseDeAberturas.deTsv(['eco\tname\tpgn\nA00\tX\t1. e5']),
      throwsFormatException,
    );
  });

  test('posição repetida fica com a primeira e vai para repetidas', () {
    final b = BaseDeAberturas.deTsv([
      'eco\tname\tpgn\nA00\tPrimeira\t1. Nf3 d5 2. d4\n',
      'eco\tname\tpgn\nD02\tSegunda\t1. d4 d5 2. Nf3\n',
    ]);
    expect(b.tamanho, 1);
    expect(b.repetidas, hasLength(1));
    expect(
      b.daPosicao(posicoesDaLinha('1. d4 d5 2. Nf3').last)?.nome,
      'Primeira',
    );
  });
}
