/// A linha jogada no Tabuleiro livre (TEC-02, A03).
library;

import 'package:dartchess/dartchess.dart';

/// A linha jogada, da posição inicial ao último lance, e a posição mostrada
/// ([indice]). Imutável: cada lance ou navegação devolve uma linha nova.
class LinhaJogada {
  LinhaJogada._(this.posicoes, this.lances, this.sans, this.indice);

  /// Só a posição inicial.
  factory LinhaJogada.inicial() =>
      LinhaJogada._(const [Chess.initial], const [], const [], 0);

  /// Todas as posições da linha, da inicial à do último lance.
  final List<Position> posicoes;

  /// Os lances, como o tabuleiro mandou (lances[i] leva a posicoes[i + 1]).
  final List<Move> lances;

  /// Os lances em SAN ("e4", "Nf3"), para as fichas.
  final List<String> sans;

  /// O índice da posição mostrada em [posicoes] (0 = inicial).
  final int indice;

  /// A posição mostrada.
  Position get atual => posicoes[indice];

  /// As posições da inicial à mostrada, para o nome da abertura.
  List<Position> get ateAMostrada => posicoes.sublist(0, indice + 1);

  /// O lance que levou à posição mostrada; nulo na inicial.
  Move? get ultimoLance => indice == 0 ? null : lances[indice - 1];

  bool get noInicio => indice == 0;
  bool get noFim => indice == posicoes.length - 1;

  /// Xeque-mate, afogamento ou material insuficiente na posição mostrada:
  /// não aceita lances dali.
  bool get terminou => atual.isGameOver;

  LinhaJogada _em(int i) {
    final destino = i.clamp(0, posicoes.length - 1);
    return destino == indice
        ? this
        : LinhaJogada._(posicoes, lances, sans, destino);
  }

  /// Um lance atrás; no início, ela mesma.
  LinhaJogada voltar() => _em(indice - 1);

  /// Um lance à frente; no fim, ela mesma.
  LinhaJogada avancar() => _em(indice + 1);

  LinhaJogada irAoInicio() => _em(0);

  LinhaJogada irAoFim() => _em(posicoes.length - 1);

  /// A posição de índice [i] (0 = inicial; a ficha j é a posição j + 1).
  LinhaJogada irPara(int i) => _em(i);

  /// A linha com [lance] jogado a partir da posição mostrada, ou `null` se o
  /// lance for ilegal ou a partida tiver terminado ali. Se é o lance que já
  /// vem depois na linha, só avança; se é outro, corta a linha depois da
  /// posição mostrada e acrescenta. O roque vale com o rei indo para a casa
  /// final (e1g1) ou para a torre (e1h1), como o tabuleiro pode mandar.
  LinhaJogada? jogar(Move lance) {
    if (terminou || !atual.isLegal(lance)) return null;
    final normalizado = _normalizado(atual, lance);
    if (!noFim && _normalizado(atual, lances[indice]) == normalizado) {
      return avancar();
    }
    final (depois, san) = atual.makeSan(normalizado);
    return LinhaJogada._(
      List.unmodifiable([...posicoes.sublist(0, indice + 1), depois]),
      List.unmodifiable([...lances.sublist(0, indice), lance]),
      List.unmodifiable([...sans.sublist(0, indice), san]),
      indice + 1,
    );
  }
}

Move _normalizado(Position posicao, Move lance) =>
    lance is NormalMove ? posicao.normalizeMove(lance) : lance;
