/// A linha jogada no tabuleiro da tela inicial (TEC-02).
library;

import 'package:dartchess/dartchess.dart';

/// Posições da linha, da inicial à atual, e o último lance. Imutável: cada
/// lance devolve uma linha nova.
class LinhaJogada {
  LinhaJogada._(this.posicoes, this.ultimoLance);

  /// Só a posição inicial.
  factory LinhaJogada.inicial() => LinhaJogada._(const [Chess.initial], null);

  final List<Position> posicoes;
  final Move? ultimoLance;

  Position get atual => posicoes.last;

  /// Xeque-mate, afogamento ou material insuficiente: não aceita mais lances.
  bool get terminou => atual.isGameOver;

  /// A linha com [lance] jogado, ou `null` se o lance for ilegal ou a partida
  /// já tiver terminado. O roque vale com o rei indo para a casa final (e1g1)
  /// ou para a torre (e1h1), como o tabuleiro pode mandar.
  LinhaJogada? jogar(Move lance) {
    if (terminou || !atual.isLegal(lance)) return null;
    final normalizado = lance is NormalMove
        ? atual.normalizeMove(lance)
        : lance;
    return LinhaJogada._(
      List.unmodifiable([...posicoes, atual.playUnchecked(normalizado)]),
      lance,
    );
  }
}
