/// A posição que vai ao Stockfish e as linhas dele em SAN (E01, E02).
library;

import 'dart:math' as math;

import 'package:dartchess/dartchess.dart';

import 'arvore.dart';
import 'linha_do_estudo.dart';
import 'saida_do_motor.dart';

/// O que dá para fazer com uma posição.
enum SituacaoNoMotor {
  analisa,
  xequeMate,
  empate,

  /// O Stockfish fecharia o app inteiro (`std::exit`) ao recebê-la.
  naoAceita,
}

/// A posição de [chave] para o motor: quantos lances legais ela tem e se vai
/// a ele.
({SituacaoNoMotor situacao, Side vez, int lancesLegais}) posicaoNoMotor(
  String chave,
) {
  const recusada = (
    situacao: SituacaoNoMotor.naoAceita,
    vez: Side.white,
    lancesLegais: 0,
  );
  final Position posicao;
  try {
    posicao = posicaoDaChave(chave);
  } on FenException {
    return recusada;
  } on PositionSetupException {
    return recusada;
  }
  final situacao = posicao.isCheckmate
      ? SituacaoNoMotor.xequeMate
      : posicao.isGameOver
      ? SituacaoNoMotor.empate
      : Side.values.every((lado) => _pecasPossiveis(posicao.board, lado))
      ? SituacaoNoMotor.analisa
      : SituacaoNoMotor.naoAceita;
  return (
    situacao: situacao,
    vez: posicao.turn,
    lancesLegais: _lancesLegais(posicao),
  );
}

/// A avaliação de quando o jogo acabou, sem o motor: o xeque-mate vale mate de
/// quem o deu ([vez] é quem o levou); o empate, 0.0. Nula nas outras.
Avaliacao? avaliacaoDoFim(SituacaoNoMotor situacao, Side vez) =>
    switch (situacao) {
      SituacaoNoMotor.xequeMate => Avaliacao.mate(vez == Side.white ? -1 : 1),
      SituacaoNoMotor.empate => const Avaliacao.centipeoes(0),
      SituacaoNoMotor.analisa || SituacaoNoMotor.naoAceita => null,
    };

/// A conferência do Position::set (position.cpp do multistockfish_light) que o
/// dartchess não faz: até 8 peões, e as peças a mais só no lugar dos que
/// faltam. O resto dela (reis, peões na 1ª e na 8ª, xeque em quem não joga,
/// roques, en passant e contadores) o dartchess e a chave já garantem.
bool _pecasPossiveis(Board board, Side lado) {
  int aMais(Role peca, int normais) =>
      math.max(0, board.piecesOf(lado, peca).size - normais);
  final peoes = board.piecesOf(lado, Role.pawn).size;
  final extras =
      aMais(Role.knight, 2) +
      aMais(Role.bishop, 2) +
      aMais(Role.rook, 2) +
      aMais(Role.queen, 1);
  return peoes <= 8 && extras <= 8 - peoes;
}

/// Cada promoção conta 4, como no motor.
int _lancesLegais(Position posicao) {
  var total = 0;
  posicao.legalMoves.forEach((de, casas) {
    total += casas.size;
    if (posicao.board.roleAt(de) == Role.pawn) {
      total += 3 * casas.intersect(SquareSet.backranks).size;
    }
  });
  return total;
}

/// O comando que põe a posição de [chave] no motor. Os contadores são sempre
/// "0 1": a análise não precisa dos de um FEN colado.
String comandoDaPosicao(String chave) => 'position fen $chave 0 1';

/// Uma linha do motor como a tela a mostra.
class LanceDoMotor {
  const LanceDoMotor({
    required this.chave,
    required this.avaliacao,
    required this.lance,
    required this.numerado,
    required this.continuacao,
  });

  /// A posição de onde o lance sai.
  final String chave;
  final Avaliacao avaliacao;

  /// O 1º lance, na forma padrão (roque com o rei na casa final).
  final NormalMove lance;

  /// "4. d3", "2… d5".
  final String numerado;

  /// "Nf6 5. c3 O-O 6. O-O": até [_maximoDaContinuacao] meios-lances.
  final String continuacao;
}

const _maximoDaContinuacao = 8;

/// As linhas de [bloco], calculadas na posição de [chave], com [antes]
/// meios-lances jogados até ela (para numerar). A continuação acaba no 1º lance
/// que não é legal no dartchess (o roque de um FEN fora do comum); se é o 1º,
/// ou se ele já está em outra linha, a linha não aparece.
List<LanceDoMotor> lancesDoMotor(
  String chave,
  List<LinhaDoMotor> bloco, {
  required int antes,
}) {
  final partida = posicaoDaChave(chave);
  final saida = <LanceDoMotor>[];
  for (final linha in bloco) {
    final lances = <LanceNormalizado>[];
    var posicao = partida;
    for (final uci in linha.lances.take(_maximoDaContinuacao + 1)) {
      final lance = Move.parse(uci);
      final jogado = lance == null ? null : normalizarLance(posicao, lance);
      if (jogado == null) break;
      lances.add(jogado);
      posicao = jogado.destino;
    }
    if (lances.isEmpty) continue;
    final primeiro = NormalMove.fromUci(lances.first.uci);
    if (saida.any((l) => l.lance == primeiro)) continue;
    saida.add(
      LanceDoMotor(
        chave: chave,
        avaliacao: linha.avaliacao,
        lance: primeiro,
        numerado: lanceNumerado(antes, lances.first.san),
        continuacao: [
          for (var i = 1; i < lances.length; i++)
            textoDaFicha(antes + i, lances[i].san),
        ].join(' '),
      ),
    );
  }
  return List.unmodifiable(saida);
}
