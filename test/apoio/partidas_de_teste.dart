// Partidas sintéticas para a base de lances (R09a): sempre as mesmas para a
// mesma semente, com poucos lances por posição, para as linhas se cruzarem.
import 'dart:math';

import 'package:dartchess/dartchess.dart';

typedef PartidaDeTeste = ({int brancas, int pretas, List<String> lances});

/// Linhas com o que dá mais trabalho: roque dos dois lados, en passant,
/// promoção com captura (dama e cavalo) e transposição.
const linhasDificeis = [
  'e4 e5 Nf3 Nc6 Bc4 Bc5 O-O Nf6 d3 O-O',
  'Nf3 Nc6 e4 e5 Bc4 Nf6 O-O Bc5 d3 O-O',
  'd4 d5 Bf4 Nc6 Nc3 Bf5 Qd2 Qd7 O-O-O O-O-O',
  'e4 Nf6 e5 d5 exd6 exd6',
  'e4 a6 e5 f5 exf6 Nxf6',
  'a4 b5 axb5 a6 bxa6 Bb7 axb7 Nc6 bxa8=Q Qxa8',
  'a4 b5 axb5 a6 bxa6 Bb7 axb7 Nc6 bxa8=N Qxa8',
  'Nf3 Nf6 Ng1 Ng8 e4 e5',
];

List<PartidaDeTeste> partidasDeTeste(int quantas, {int semente = 1}) {
  final sorteio = Random(semente);
  final partidas = <PartidaDeTeste>[];
  for (var i = 0; i < quantas; i++) {
    final rating = 1000 + sorteio.nextInt(1400);
    final outro = rating + sorteio.nextInt(100);
    if (i % 10 == 0) {
      final linha = linhasDificeis[i ~/ 10 % linhasDificeis.length];
      partidas.add((brancas: rating, pretas: outro, lances: linha.split(' ')));
      continue;
    }
    final lances = <String>[];
    Position posicao = Chess.initial;
    final tamanho = 2 + sorteio.nextInt(50); // passa dos 40 contados
    while (lances.length < tamanho) {
      final possiveis = [
        for (final MapEntry(key: de, value: casas)
            in posicao.legalMoves.entries)
          for (final para in casas.squares)
            if (posicao.board.roleAt(de) != Role.pawn ||
                (para.rank != Rank.first && para.rank != Rank.eighth))
              NormalMove(from: de, to: para),
      ];
      if (possiveis.isEmpty) break;
      final torto = pow(sorteio.nextDouble(), 4) * min(6, possiveis.length);
      final (depois, san) = posicao.makeSan(possiveis[torto.floor()]);
      posicao = depois;
      lances.add(san);
    }
    partidas.add((brancas: rating, pretas: outro, lances: lances));
  }
  return partidas;
}

/// O PGN no formato do Lichess, com o relógio em todos os lances.
String pgnDe(List<PartidaDeTeste> partidas, {String ritmo = '300+0'}) {
  final pgn = StringBuffer();
  for (final p in partidas) {
    pgn.write(
      '[Event "Rated Blitz game"]\n[WhiteElo "${p.brancas}"]\n'
      '[BlackElo "${p.pretas}"]\n[TimeControl "$ritmo"]\n\n',
    );
    for (final (i, lance) in p.lances.indexed) {
      pgn.write('${i ~/ 2 + 1}${i.isEven ? '.' : '...'} $lance ');
      pgn.write('{ [%clk 0:05:00] } ');
    }
    pgn.write('1-0\n\n');
  }
  return pgn.toString();
}
