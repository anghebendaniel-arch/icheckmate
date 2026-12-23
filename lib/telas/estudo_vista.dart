import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/comentario.dart';
import '../dominio/linha_do_estudo.dart';
import 'estudo_comentario.dart';
import 'estudo_painel.dart';

/// Cor das setas dos lances guardados (rgba 21, 120, 27, 0,80).
const corDasSetas = Color(0xCC15781B);

/// O que o estudo mostra para uma árvore, uma linha e uma base: calculado
/// uma vez a cada mudança (nomes, posições depois e outro caminho custam uma
/// busca na árvore ou na base), não a cada build.
class VistaDoEstudo {
  const VistaDoEstudo._({
    required this.chave,
    required this.fichas,
    required this.ultimoLance,
    required this.abertura,
    required this.itens,
    required this.outroCaminho,
    required this.setas,
  });

  static const inicial = VistaDoEstudo._(
    chave: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -',
    fichas: [],
    ultimoLance: null,
    abertura: null,
    itens: [],
    outroCaminho: null,
    setas: {},
  );

  /// Sem [arvore] (ainda não chegou ou falhou): a posição inicial.
  factory VistaDoEstudo.calcular(
    ArvoreDoRepertorio? arvore,
    LinhaDoEstudo linha,
    BaseDeAberturas? base,
  ) {
    final a = arvore ?? ArvoreDoRepertorio.vazia;
    final chaves = linha.chaves(a);
    final posicoes = posicoesDasChaves(chaves);
    final n = linha.lances.length;
    final itens = <ItemDoLance>[];
    final setas = <Shape>{};
    for (final l in linha.lancesDaPosicao(a)) {
      final destino = a.posicaoPorId(l.paraPosicaoId)!;
      itens.add(
        ItemDoLance(
          lance: l,
          numerado: lanceNumerado(n, l.san),
          nome: base?.daLinha([
            ...posicoes,
            posicaoDaChave(destino.chave),
          ])?.rotulo,
          posicoesDepois: a.posicoesDepois(destino),
          comentario: switch (l.comentario) {
            final texto? => comentarioNumaLinha(texto),
            null => null,
          },
        ),
      );
      final lance = Move.parse(l.uci);
      if (lance is NormalMove) {
        setas.add(Arrow(color: corDasSetas, orig: lance.from, dest: lance.to));
      }
    }
    return VistaDoEstudo._(
      chave: chaves.last,
      fichas: [
        for (var i = 0; i < n; i++) textoDaFicha(i, linha.lances[i].san),
      ],
      ultimoLance: arvore == null || linha.naInicial
          ? null
          : (
              id: linha.lances.last.id,
              numerado: lanceNumerado(n - 1, linha.lances.last.san),
              comentario: linha.lances.last.comentario,
            ),
      abertura: base?.daLinha(posicoes),
      itens: List.unmodifiable(itens),
      outroCaminho: arvore == null ? null : linha.outroCaminho(a),
      setas: setas,
    );
  }

  /// A chave da posição atual.
  final String chave;

  /// "1. e4" "e5" "2. Nf3" …; a última é a atual.
  final List<String> fichas;

  /// O último lance da linha, para o comentário (P03); nulo na inicial.
  final LanceAComentar? ultimoLance;

  /// A abertura da última posição da linha que está na base.
  final Abertura? abertura;
  final List<ItemDoLance> itens;
  final List<LanceDaArvore>? outroCaminho;

  /// Uma seta verde para cada lance guardado a partir da posição.
  final Set<Shape> setas;

  String? get textoDoOutroCaminho => switch (outroCaminho) {
    final caminho? => textoDoCaminho(caminho),
    null => null,
  };
}

/// Lance novo gravando: o tabuleiro já mostra o destino. [lanceId] chega do
/// gravarLance; o lance entra na linha quando a árvore com ele chegar.
class LancePendente {
  LancePendente(this.chave, this.lance, this.indice);

  final String chave;
  final Move lance;

  /// Índice do lance na linha (para "4. b4").
  final int indice;
  int? lanceId;
}

/// O tabuleiro do estudo na posição de [chave], com [ultimoLance] marcado e o
/// rei em xeque. Só aceita lance com [aceita] e fora do fim de partida (mate,
/// afogamento). [lado]: quem joga; no estudo, os dois; no treino, só a cor da
/// pessoa. Sem [aceita], nenhum: com uma cor só, o chessground aceitaria o
/// lance antecipado (premove) na vez do outro.
GameData dadosDoTabuleiro(
  String chave,
  Move? ultimoLance, {
  required bool aceita,
  PlayerSide lado = PlayerSide.both,
}) {
  final posicao = posicaoDaChave(chave);
  final joga = aceita && !posicao.isGameOver;
  return GameData(
    fen: posicao.fen,
    lastMove: ultimoLance,
    playerSide: joga ? lado : PlayerSide.none,
    sideToMove: posicao.turn,
    validMoves: makeLegalMoves(posicao),
    kingSquareInCheck: posicao.isCheck
        ? posicao.board.kingOf(posicao.turn)
        : null,
  );
}
