import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/comentario.dart';
import '../dominio/espera.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/plano.dart';
import '../dominio/repertorio.dart';
import 'estudo_comentario.dart';
import 'estudo_painel.dart';

/// Cor das setas dos lances guardados (rgba 21, 120, 27, 0,80).
const corDasSetas = Color(0xCC15781B);

/// Cor das setas dos passos do plano (rgba 103, 80, 164, 0,78) e do selo com o
/// número de cada um (R08a).
const corDasSetasDoPlano = Color(0xC76750A4);
const corDoSeloDoPlano = Color(0xFF6750A4);

/// O plano que sai da posição, para a lista: [passos], "Ba7 → h6 → Re8".
typedef PlanoNaLista = ({LanceDaArvore espera, String passos, int quantos});

/// O modo plano na tela: os passos do plano em que a linha acaba e se ele tem
/// de acabar ali (o adversário não pode esperar).
typedef PlanoAnotado = ({int passos, bool termina});

/// O que o estudo mostra para uma árvore, uma linha e uma base: calculado
/// uma vez a cada mudança (nomes, posições depois e outro caminho custam uma
/// busca na árvore ou na base), não a cada build.
class VistaDoEstudo {
  const VistaDoEstudo._({
    required this.chave,
    required this.fichas,
    required this.esperas,
    required this.ultimoLance,
    required this.abertura,
    required this.plano,
    required this.itens,
    required this.podeAnotarPlano,
    required this.anotado,
    required this.outroCaminho,
    required this.setas,
    required this.selos,
  });

  static const inicial = VistaDoEstudo._(
    chave: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -',
    fichas: [],
    esperas: {},
    ultimoLance: null,
    abertura: null,
    plano: null,
    itens: [],
    podeAnotarPlano: false,
    anotado: null,
    outroCaminho: null,
    setas: {},
    selos: {},
  );

  /// Sem [arvore] (ainda não chegou ou falhou): a posição inicial. [cor]: a do
  /// repertório; nula enquanto não chega. [anotando]: no modo plano, o
  /// tabuleiro já mostra a vez da pessoa, e as setas são as dos passos da linha.
  factory VistaDoEstudo.calcular(
    ArvoreDoRepertorio? arvore,
    LinhaDoEstudo linha,
    BaseDeAberturas? base, {
    required CorDoRepertorio? cor,
    bool anotando = false,
  }) {
    final a = arvore ?? ArvoreDoRepertorio.vazia;
    final chaves = linha.chaves(a);
    final posicoes = posicoesDasChaves(chaves);
    final n = linha.lances.length;
    final itens = <ItemDoLance>[];
    final setas = <Shape>{};
    final atual = linha.posicaoAtual(a);
    final espera = atual == null ? null : a.esperaDe(atual);
    final passos = anotando
        ? linha.passosAteAqui
        : [if (atual != null) ...a.passosDepois(atual)];
    final chaveDaVez = anotando ? chaveDepoisDaEspera(chaves.last) : null;
    for (final l in linha.lancesDaPosicao(a)) {
      if (anotando || l.ehEspera) continue;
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
    final selos = <Square, Annotation>{};
    for (final (i, passo) in passos.indexed) {
      final lance = NormalMove.fromUci(passo.uci);
      setas.add(
        Arrow(
          color: corDasSetasDoPlano,
          orig: lance.from,
          dest: lance.to,
          scale: 0.7,
        ),
      );
      // Dois passos na mesma casa: fica o menor número.
      selos.putIfAbsent(
        lance.to,
        () => Annotation(symbol: '${i + 1}', color: corDoSeloDoPlano),
      );
    }
    return VistaDoEstudo._(
      chave: chaveDaVez ?? chaves.last,
      fichas: linha.fichas,
      esperas: linha.esperas,
      // A espera não tem comentário.
      ultimoLance: arvore == null || linha.naInicial || linha.naEspera
          ? null
          : (
              id: linha.lances.last.id,
              numerado: lanceNumerado(n - 1, linha.lances.last.san),
              comentario: linha.lances.last.comentario,
            ),
      abertura: base?.daLinha(posicoes),
      plano: anotando || espera == null || passos.isEmpty
          ? null
          : (
              espera: espera,
              passos: passos.map((l) => l.san).join(' → '),
              quantos: passos.length,
            ),
      itens: List.unmodifiable(itens),
      podeAnotarPlano:
          !anotando && cor != null && linha.podeAnotarPlano(a, cor),
      anotado: anotando
          ? (passos: passos.length, termina: chaveDaVez == null)
          : null,
      outroCaminho: arvore == null ? null : linha.outroCaminho(a),
      setas: setas,
      selos: selos,
    );
  }

  /// A chave da posição no tabuleiro: a atual ou, no modo plano, a de depois da
  /// espera que o próximo passo vai gravar.
  final String chave;

  /// "1. e4" "e5" "2. Nf3" …; a última é a atual.
  final List<String> fichas;

  /// Os índices das fichas com a bandeira da espera.
  final Set<int> esperas;

  /// O último lance da linha, para o comentário (P03); nulo na inicial.
  final LanceAComentar? ultimoLance;

  /// A abertura da última posição da linha que está na base.
  final Abertura? abertura;

  /// O plano que sai da posição, o 1º da lista; nulo se não há.
  final PlanoNaLista? plano;

  /// Os outros lances da posição.
  final List<ItemDoLance> itens;
  final bool podeAnotarPlano;

  /// Nulo fora do modo plano.
  final PlanoAnotado? anotado;
  final List<LanceDaArvore>? outroCaminho;

  /// Uma seta verde para cada lance guardado a partir da posição e uma roxa
  /// para cada passo do plano.
  final Set<Shape> setas;

  /// O número de cada passo, na casa de destino.
  final Map<Square, Annotation> selos;

  String? get textoDoOutroCaminho => switch (outroCaminho) {
    final caminho? => textoDoCaminho(caminho),
    null => null,
  };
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
