// Árvores sorteadas com idas e voltas do rei, e o que nunca pode sair das
// conversões de planos (R08b).
import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/espera.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';
import 'package:icheckmate/dominio/plano.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import 'arvore_do_pgn.dart';

const _aberturas = [
  '',
  'e4 e5 Nf3 Nc6 Bc4 Bc5 O-O Nf6',
  'd4 Nf6 c4 g6 Nc3 Bg7 e4 O-O',
  'f4 e6 Nf3 Nf6 g3 b6 Bg2 Bb7 O-O Nc6',
];

/// Vários jogos que saem das mesmas aberturas, com um dos lados mexendo o rei
/// na maior parte das vezes. Poucos lances por posição: há transposições.
String pgnSorteado(int semente) {
  final sorteio = Random(semente);
  final texto = StringBuffer();
  final quemEspera = sorteio.nextBool() ? Side.white : Side.black;
  final abertura = _aberturas[sorteio.nextInt(_aberturas.length)];
  for (var jogo = 0; jogo < 4; jogo++) {
    texto.write('[Event "x"]\n\n');
    var posicao = Chess.initial as Position;
    var i = 0;
    void jogar(Move lance) {
      final (depois, san) = posicao.makeSan(lance);
      texto.write(i.isEven ? '${i ~/ 2 + 1}. $san ' : '$san ');
      posicao = depois;
      i++;
    }

    for (final san in abertura.split(' ')) {
      if (san.isNotEmpty) jogar(posicao.parseSan(san)!);
    }
    final fim = i + 4 + sorteio.nextInt(12);
    while (i < fim && !posicao.isGameOver) {
      final lances = [
        for (final MapEntry(:key, :value) in posicao.legalMoves.entries)
          for (final para in value.squares)
            if (posicao.board.roleAt(key) != Role.pawn ||
                (para.rank != Rank.first && para.rank != Rank.eighth))
              NormalMove(from: key, to: para),
      ];
      final doRei = [
        for (final l in lances)
          if (posicao.board.roleAt(l.from) == Role.king &&
              !posicao.board.occupied.has(l.to))
            l,
      ];
      final espera =
          posicao.turn == quemEspera &&
          doRei.isNotEmpty &&
          sorteio.nextInt(8) > 0;
      final quais = espera ? doRei : lances;
      // Os primeiros saem mais: linhas que se encontram.
      final ate = sorteio.nextInt(3) == 0 ? quais.length : min(4, quais.length);
      jogar(quais[sorteio.nextInt(ate)]);
      if (sorteio.nextInt(40) == 0) texto.write('{c$i} ');
    }
    texto.write('*\n\n');
  }
  return texto.toString();
}

bool lanceDaCor(
  ArvoreDoRepertorio arvore,
  LanceDaArvore lance,
  CorDoRepertorio cor,
) => vezDaCor(arvore.posicaoPorId(lance.dePosicaoId)!.chave, cor);

/// O que a importação nunca pode devolver, e cada lance conferido na posição
/// de onde sai.
void conferirPlanos(PgnLido lido, CorDoRepertorio cor, {String? reason}) {
  final arvore = arvoreDoPgn(lido);
  expect(arvore.totalDePosicoes, lido.totalDePosicoes, reason: reason);
  conferirArvore(arvore, reason: reason);
  for (final l in arvore.lances.where((l) => l.ehEspera)) {
    expect(lanceDaCor(arvore, l, cor), isFalse, reason: reason);
  }
}

/// Todo lance é legal e leva aonde diz; nenhuma espera na inicial ou sem lance
/// depois; nenhum círculo; nenhuma posição solta; ordens sem repetir.
void conferirArvore(ArvoreDoRepertorio arvore, {String? reason}) {
  for (final p in arvore.posicoes) {
    expect(arvore.alcanca(p), isTrue, reason: '$reason: $p solta');
    final saem = arvore.lancesDe(p);
    expect({for (final l in saem) l.ordem}, hasLength(saem.length));
    expect({for (final l in saem) l.uci}, hasLength(saem.length));
  }
  final chegam = {
    for (final p in arvore.posicoes) p.id: arvore.lancesQueChegam(p).length,
  };
  for (final l in arvore.lances) {
    final de = arvore.posicaoPorId(l.dePosicaoId)!;
    final para = arvore.posicaoPorId(l.paraPosicaoId)!;
    if (l.ehEspera) {
      expect(de.chave, isNot(chaveInicial), reason: reason);
      expect(chaveDepoisDaEspera(de.chave), para.chave, reason: reason);
      expect(arvore.lancesDe(para), isNotEmpty, reason: reason);
      continue;
    }
    final feito = normalizarLance(posicaoDaChave(de.chave), Move.parse(l.uci)!);
    expect(feito?.san, l.san, reason: '$reason: $l em ${de.chave}');
    expect(feito?.chaveDeDestino, para.chave, reason: '$reason: $l');
  }
  // Sem círculo: dá para tirar as posições uma a uma, a partir da inicial.
  final fila = [arvore.raiz!];
  var tiradas = 0;
  while (fila.isNotEmpty) {
    final p = fila.removeLast();
    tiradas++;
    for (final l in arvore.lancesDe(p)) {
      final faltam = chegam[l.paraPosicaoId] = chegam[l.paraPosicaoId]! - 1;
      if (faltam == 0) fila.add(arvore.posicaoPorId(l.paraPosicaoId)!);
    }
  }
  expect(tiradas, arvore.posicoes.length, reason: '$reason: círculo');
}
