/// A espera (R08a): a vez do adversário sem lance, para a pessoa mostrar um
/// plano em sequência. Na árvore, é um lance que leva à mesma posição com a vez
/// trocada. Os planos em si: plano.dart.
library;

import 'package:dartchess/dartchess.dart';

import 'aberturas.dart';

/// O uci e o san gravados na linha de `lances`. O dartchess não lê nenhum dos
/// dois como lance (`Move.parse` dá nulo). Vão para o banco: nunca mudar.
const uciDaEspera = '0000';
const sanDaEspera = '—';

/// A chave da posição depois da espera: a mesma, com a vez trocada e sem en
/// passant. Nula se quem joga em [chave] não pode esperar: está em xeque, a
/// partida acabou, ou o outro lado não teria nenhum lance legal.
String? chaveDepoisDaEspera(String chave) {
  final antes = Setup.parseFen('$chave 0 1');
  final Position depois;
  try {
    if (Chess.fromSetup(antes).isGameOver) return null;
    depois = Chess.fromSetup(
      Setup(
        board: antes.board,
        turn: antes.turn.opposite,
        castlingRights: antes.castlingRights,
        halfmoves: 0,
        fullmoves: 1,
      ),
    );
  } on PositionSetupException {
    return null; // o rei de quem espera ficaria em xeque na vez do outro
  }
  return depois.isGameOver ? null : chaveDaPosicao(depois);
}
