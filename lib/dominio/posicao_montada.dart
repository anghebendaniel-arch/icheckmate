/// A posição que a pessoa monta à mão (E03): as peças, quem joga e os roques, e
/// por que ela ainda não vale. Sem Flutter e sem texto de tela.
library;

import 'package:dartchess/dartchess.dart';

import 'linha_jogada.dart';

/// Um roque que a pessoa liga ou desliga. [sigla]: a do FEN.
enum RoqueDaPosicao {
  brancasCurto('K', Side.white, Square.e1, Square.h1),
  brancasLongo('Q', Side.white, Square.e1, Square.a1),
  pretasCurto('k', Side.black, Square.e8, Square.h8),
  pretasLongo('q', Side.black, Square.e8, Square.a8);

  const RoqueDaPosicao(this.sigla, this.cor, this.casaDoRei, this.casaDaTorre);

  final String sigla;
  final Side cor;
  final Square casaDoRei;
  final Square casaDaTorre;

  bool get curto => casaDaTorre.file == File.h;
}

/// Por que a posição não vale.
enum MotivoDaPosicao {
  faltaOReiDasBrancas,
  faltaOReiDasPretas,
  faltamOsDoisReis,
  reisLadoALado,
  peaoNaPrimeiraOuNaOitava,

  /// Em xeque quem não joga.
  brancasEmXeque,
  pretasEmXeque,

  /// Xeques que nenhum lance dá (três peças, ou duas na mesma linha).
  xequeImpossivel,
}

/// Imutável: cada mudança devolve outra.
class PosicaoMontada {
  const PosicaoMontada._(this._tabuleiro, this.vez, this._roquesEscolhidos);

  /// A de [posicao], sem o en passant e sem os roques fora do comum (Chess960).
  factory PosicaoMontada.de(Position posicao) {
    var tabuleiro = Board.empty;
    for (final (casa, peca) in posicao.board.pieces) {
      tabuleiro = tabuleiro.setPieceAt(
        casa,
        Piece(color: peca.color, role: peca.role),
      );
    }
    return PosicaoMontada._(tabuleiro, posicao.turn, {
      for (final roque in RoqueDaPosicao.values)
        if (posicao.castles.castlingRights.has(roque.casaDaTorre) &&
            _podeRocar(tabuleiro, roque))
          roque,
    });
  }

  /// A inicial, com os 4 roques.
  static final inicial = PosicaoMontada.de(Chess.initial);

  /// Sem peças nem roques, com as brancas a jogar.
  static const vazia = PosicaoMontada._(Board.empty, Side.white, {});

  final Board _tabuleiro;

  /// Quem joga.
  final Side vez;

  /// Lembrados também enquanto o rei ou a torre está fora do lugar.
  final Set<RoqueDaPosicao> _roquesEscolhidos;

  Map<Square, Piece> get pecas => {
    for (final (casa, peca) in _tabuleiro.pieces) casa: peca,
  };

  /// O rei e a torre estão nas casas de onde saem.
  bool podeTer(RoqueDaPosicao roque) => _podeRocar(_tabuleiro, roque);

  /// Os escolhidos que são possíveis.
  Set<RoqueDaPosicao> get roques => {..._roquesEscolhidos.where(podeTer)};

  static bool _podeRocar(Board tabuleiro, RoqueDaPosicao roque) =>
      tabuleiro.piecesOf(roque.cor, Role.king).has(roque.casaDoRei) &&
      tabuleiro.piecesOf(roque.cor, Role.rook).has(roque.casaDaTorre);

  PosicaoMontada _com({
    Board? tabuleiro,
    Side? vez,
    Set<RoqueDaPosicao>? roques,
  }) => PosicaoMontada._(
    tabuleiro ?? _tabuleiro,
    vez ?? this.vez,
    roques ?? _roquesEscolhidos,
  );

  /// [peca] em [casa], no lugar da que estiver ali. Um rei por cor: o que já
  /// estava em outra casa sai.
  PosicaoMontada por(Square casa, Piece peca) {
    var tabuleiro = _tabuleiro;
    if (peca.role == Role.king) {
      final reis = tabuleiro.piecesOf(peca.color, Role.king);
      for (final outro in reis.squares) {
        tabuleiro = tabuleiro.removePieceAt(outro);
      }
    }
    return _com(tabuleiro: tabuleiro.setPieceAt(casa, peca));
  }

  PosicaoMontada tirar(Square casa) =>
      _com(tabuleiro: _tabuleiro.removePieceAt(casa));

  /// A peça de [de] vai para [para]; na mesma casa, nada muda.
  PosicaoMontada mover(Square de, Square para) {
    final peca = _tabuleiro.pieceAt(de);
    return peca == null ? this : tirar(de).por(para, peca);
  }

  PosicaoMontada comAVez(Side vez) => _com(vez: vez);

  /// Liga ou desliga [roque]; se ele não é possível, nada muda.
  PosicaoMontada trocarRoque(RoqueDaPosicao roque) => !podeTer(roque)
      ? this
      : _com(
          roques: _roquesEscolhidos.contains(roque)
              ? {..._roquesEscolhidos.where((r) => r != roque)}
              : {..._roquesEscolhidos, roque},
        );

  /// As mesmas peças, a mesma vez e os mesmos roques possíveis.
  bool igualA(PosicaoMontada outra) =>
      _tabuleiro == outra._tabuleiro &&
      vez == outra.vez &&
      roques.length == outra.roques.length &&
      roques.containsAll(outra.roques);

  /// A posição, se ela vale (a inicial é sempre [Chess.initial]), ou o motivo.
  ({Position? posicao, MotivoDaPosicao? motivo}) conferir() {
    final motivo = _motivoDosReis();
    if (motivo != null) return (posicao: null, motivo: motivo);
    try {
      final posicao = Chess.fromSetup(
        Setup(
          board: _tabuleiro,
          turn: vez,
          castlingRights: SquareSet.fromSquares(
            roques.map((r) => r.casaDaTorre),
          ),
          halfmoves: 0,
          fullmoves: 1,
        ),
      );
      return (posicao: posicaoDePartida(posicao), motivo: null);
    } on PositionSetupException catch (erro) {
      return (posicao: null, motivo: _motivoDo(erro));
    }
  }

  /// O dartchess junta estes: sem rei, tanto faz a cor; reis vizinhos são xeque
  /// em quem não joga.
  MotivoDaPosicao? _motivoDosReis() {
    final branco = _tabuleiro.kingOf(Side.white);
    final preto = _tabuleiro.kingOf(Side.black);
    if (branco == null) {
      return preto == null
          ? MotivoDaPosicao.faltamOsDoisReis
          : MotivoDaPosicao.faltaOReiDasBrancas;
    }
    if (preto == null) return MotivoDaPosicao.faltaOReiDasPretas;
    return kingAttacks(branco).has(preto)
        ? MotivoDaPosicao.reisLadoALado
        : null;
  }

  MotivoDaPosicao _motivoDo(PositionSetupException erro) =>
      switch (erro.cause) {
        IllegalSetupCause.pawnsOnBackrank =>
          MotivoDaPosicao.peaoNaPrimeiraOuNaOitava,
        IllegalSetupCause.oppositeCheck =>
          vez == Side.white
              ? MotivoDaPosicao.pretasEmXeque
              : MotivoDaPosicao.brancasEmXeque,
        IllegalSetupCause.impossibleCheck => MotivoDaPosicao.xequeImpossivel,
        // Os reis já foram conferidos.
        _ => throw StateError('conferência inesperada: $erro'),
      };
}
