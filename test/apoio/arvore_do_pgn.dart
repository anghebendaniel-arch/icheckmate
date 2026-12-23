// Árvores para os testes de domínio, montadas de um PGN lido, sem o banco
// (com o banco: test/apoio/arvore_de_teste.dart).
import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';

/// A árvore do app com o que foi lido, como a importação grava.
ArvoreDoRepertorio arvoreDoPgn(PgnLido lido) {
  final ids = <String, int>{};
  int id(String chave) => ids.putIfAbsent(chave, () => ids.length + 1);
  final lances = [
    for (final (i, l) in lido.lances.indexed)
      LanceDaArvore(
        id: i + 1,
        dePosicaoId: id(l.chaveDeOrigem),
        paraPosicaoId: id(l.chaveDeDestino),
        uci: l.uci,
        san: l.san,
        ordem: l.ordem,
        comentario: l.comentario,
      ),
  ];
  return ArvoreDoRepertorio([
    for (final MapEntry(:key, :value) in ids.entries)
      PosicaoDaArvore(id: value, chave: key),
  ], lances);
}

/// 8 grupos de 2 lances de peão de cada lado, que se jogam em 4 ordens: 4
/// caminhos por grupo, 65.536 no fim. Poucas posições, texto enorme.
PgnLido muitasTransposicoes() {
  const brancas = [
    ('a3', 'b3'), ('c3', 'd3'), ('e3', 'f3'), ('g3', 'h3'), //
    ('a4', 'b4'), ('c4', 'd4'), ('e4', 'f4'), ('g4', 'h4'), //
  ];
  const pretas = [
    ('a6', 'b6'), ('c6', 'd6'), ('e6', 'f6'), ('g6', 'h6'), //
    ('a5', 'b5'), ('c5', 'd5'), ('e5', 'f5'), ('g5', 'h5'), //
  ];
  final jogos = StringBuffer();
  final antes = <String>[];
  for (var i = 0; i < brancas.length; i++) {
    final (b1, b2) = brancas[i];
    final (p1, p2) = pretas[i];
    for (final linha in [
      [b1, p1, b2, p2],
      [b1, p2, b2, p1],
      [b2, p1, b1, p2],
      [b2, p2, b1, p1],
    ]) {
      jogos.writeln('[Event "x"]\n');
      // No fim, uma continuação comum aos 65.536 caminhos.
      final sans = [
        ...antes,
        ...linha,
        if (i == brancas.length - 1) ...['Nc3', 'Nc6', 'Nf3', 'Nf6'],
      ];
      for (final (j, san) in sans.indexed) {
        if (j.isEven) jogos.write('${j ~/ 2 + 1}. ');
        jogos.write('$san ');
      }
      jogos.writeln('*\n');
    }
    antes.addAll([b1, p1, b2, p2]);
  }
  return lerPgn(jogos.toString());
}

/// Um PGN de 3.000 lances, para os testes de custo; gerado uma vez por
/// processo. Cada nível: um lance e, entre parênteses, a alternativa, que
/// segue a linha; posições sempre novas, para todo lance entrar na árvore.
/// Jogos de até 250 níveis, até somar 1.500 níveis (3.000 lances).
final ({String texto, int niveis}) pgnDe3000Lances = () {
  final sorteio = Random(7);
  final texto = StringBuffer();
  final vistas = <String>{chaveInicial};
  List<LanceNormalizado> novos(Position p) => {
    for (final MapEntry(:key, :value) in p.legalMoves.entries)
      for (final destino in value.squares)
        for (final peca in [null, Role.queen])
          if (normalizarLance(
                p,
                NormalMove(from: key, to: destino, promotion: peca),
              )
              case final l? when !vistas.contains(l.chaveDeDestino))
            l.uci: l,
  }.values.toList()..shuffle(sorteio);
  var niveis = 0;
  while (niveis < 1500) {
    Position p = Chess.initial;
    var nivelDoJogo = 0;
    while (nivelDoJogo < 250 && niveis < 1500) {
      final candidatos = novos(p);
      if (candidatos.length < 2) break;
      // A alternativa, que segue a linha, não pode levar a um beco.
      final alternativa = candidatos.firstWhere(
        (l) => novos(l.destino).length >= 3,
        orElse: () => candidatos.first,
      );
      final principal = candidatos.firstWhere((l) => l != alternativa);
      final numero =
          '${nivelDoJogo ~/ 2 + 1}${nivelDoJogo.isEven ? '.' : '...'}';
      texto.write('$numero ${principal.san} ( $numero ${alternativa.san} ');
      vistas.addAll([principal.chaveDeDestino, alternativa.chaveDeDestino]);
      p = alternativa.destino;
      nivelDoJogo++;
      niveis++;
    }
    texto.write('${')' * nivelDoJogo} *\n\n[Event "?"]\n\n');
  }
  return (texto: texto.toString(), niveis: niveis);
}();
