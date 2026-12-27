/// Árvore do repertório (R02a; tela na R02b): posições e lances guardados,
/// por posição. Transposição: dois caminhos que chegam à mesma posição chegam
/// ao mesmo nó. Tudo na memória, montado a partir das linhas do banco, sem
/// uma consulta por nó; toda busca usa um conjunto de visitados.
library;

import 'dart:collection';

import 'package:dartchess/dartchess.dart';

import 'aberturas.dart';
import 'espera.dart';

/// Chave da posição inicial, a raiz de toda árvore com lances.
final String chaveInicial = chaveDaPosicao(Chess.initial);

/// A posição de uma chave. Os contadores de lances não fazem parte da chave
/// e não importam para a árvore: o número do lance vem do caminho (R02b).
Position posicaoDaChave(String chave) =>
    Chess.fromSetup(Setup.parseFen('$chave 0 1'));

/// Uma posição guardada (linha de `posicoes`).
class PosicaoDaArvore {
  const PosicaoDaArvore({required this.id, required this.chave});

  final int id;
  final String chave;

  @override
  String toString() => 'PosicaoDaArvore($id, $chave)';
}

/// Um lance guardado (linha de `lances`). [ordem]: ordem de gravação entre os
/// lances da mesma posição de origem.
class LanceDaArvore {
  const LanceDaArvore({
    required this.id,
    required this.dePosicaoId,
    required this.paraPosicaoId,
    required this.uci,
    required this.san,
    required this.ordem,
    this.comentario,
  });

  final int id;
  final int dePosicaoId;
  final int paraPosicaoId;
  final String uci;
  final String san;
  final int ordem;

  /// O comentário do lance (P03); nulo = sem comentário.
  final String? comentario;

  /// A vez do adversário sem lance (R08a).
  bool get ehEspera => uci == uciDaEspera;

  /// Tudo igual, também a ordem e o comentário.
  bool igualA(LanceDaArvore outro) =>
      id == outro.id &&
      dePosicaoId == outro.dePosicaoId &&
      paraPosicaoId == outro.paraPosicaoId &&
      uci == outro.uci &&
      san == outro.san &&
      ordem == outro.ordem &&
      comentario == outro.comentario;

  @override
  String toString() => 'LanceDaArvore($id, $san)';
}

/// O que acontece ao jogar um lance numa posição.
enum TipoDeJogada {
  /// O lance já está guardado: só navega.
  jaExiste,

  /// Lance novo: para uma posição nova ou, por transposição, para uma que já
  /// existe.
  novo,

  /// O destino já está na árvore e a origem se alcança a partir dele: gravar
  /// faria a árvore andar em círculo. Não é gravado (decisão de 20/12).
  repete,

  /// Lance ilegal na posição.
  ilegal,
}

/// Resultado de [ArvoreDoRepertorio.oQueAconteceAoJogar]. Fora de
/// [TipoDeJogada.ilegal], traz o lance na forma padrão: [uci] com o roque com
/// o rei na casa final (e1g1) e a promoção com a peça (e7e8q); [san] sem
/// número (O-O, e8=Q).
class Jogada {
  const Jogada._(
    this.tipo, {
    this.uci,
    this.san,
    this.chaveDeDestino,
    this.lanceExistente,
  });

  const Jogada.ilegal() : this._(TipoDeJogada.ilegal);

  final TipoDeJogada tipo;
  final String? uci;
  final String? san;
  final String? chaveDeDestino;

  /// O lance guardado, em [TipoDeJogada.jaExiste].
  final LanceDaArvore? lanceExistente;
}

/// O último lance de verdade de um caminho, para marcar no tabuleiro: a espera
/// não mexe nenhuma peça. Nulo se não há.
LanceDaArvore? ultimoLanceJogado(List<LanceDaArvore> caminho) =>
    caminho.where((l) => !l.ehEspera).lastOrNull;

/// A capa do cartão: a posição e o último lance do caminho mais curto até
/// ela (para marcar no mini tabuleiro; nulo na posição inicial).
typedef CapaDaArvore = ({String chave, LanceDaArvore? ultimoLance});

/// O que sai ao apagar um lance. [quantidadeDePosicoes] não conta a posição
/// inicial (como [ArvoreDoRepertorio.totalDePosicoes]) e conta o destino do
/// lance quando ele sai. Também não conta a posição da espera que sai só por
/// ficar sem lance (R08a): para a pessoa, ela é a mesma de antes.
typedef PlanoDeApagar = ({
  Set<int> lanceIds,
  Set<int> posicaoIds,
  int quantidadeDePosicoes,
});

/// A árvore de um repertório, a partir das posições e dos lances dele.
class ArvoreDoRepertorio {
  /// Lance que aponta para uma posição que não está em [posicoes] fica de
  /// fora (não acontece com as chaves estrangeiras do banco).
  factory ArvoreDoRepertorio(
    Iterable<PosicaoDaArvore> posicoes,
    Iterable<LanceDaArvore> lances,
  ) {
    final porId = {for (final p in posicoes) p.id: p};
    final saem = <int, List<LanceDaArvore>>{};
    final chegam = <int, List<LanceDaArvore>>{};
    final lancesPorId = <int, LanceDaArvore>{};
    for (final l in lances) {
      if (!porId.containsKey(l.dePosicaoId)) continue;
      if (!porId.containsKey(l.paraPosicaoId)) continue;
      lancesPorId[l.id] = l;
      saem.putIfAbsent(l.dePosicaoId, () => []).add(l);
      chegam.putIfAbsent(l.paraPosicaoId, () => []).add(l);
    }
    for (final lista in [...saem.values, ...chegam.values]) {
      lista.sort(_porOrdem);
    }
    return ArvoreDoRepertorio._(
      porId,
      {for (final p in porId.values) p.chave: p},
      saem,
      chegam,
      lancesPorId,
    );
  }

  ArvoreDoRepertorio._(
    this._porId,
    this._porChave,
    this._saem,
    this._chegam,
    this._lancesPorId,
  );

  /// Árvore sem nenhuma posição.
  static final vazia = ArvoreDoRepertorio(const [], const []);

  final Map<int, PosicaoDaArvore> _porId;
  final Map<String, PosicaoDaArvore> _porChave;
  final Map<int, List<LanceDaArvore>> _saem;
  final Map<int, List<LanceDaArvore>> _chegam;
  final Map<int, LanceDaArvore> _lancesPorId;

  static int _porOrdem(LanceDaArvore a, LanceDaArvore b) {
    final ordem = a.ordem.compareTo(b.ordem);
    return ordem != 0 ? ordem : a.id.compareTo(b.id);
  }

  /// A posição inicial; nula se não há lances (a raiz nasce com o 1º lance).
  PosicaoDaArvore? get raiz {
    if (_lancesPorId.isEmpty) return null;
    return _porChave[chaveInicial];
  }

  /// Todas as posições guardadas.
  Iterable<PosicaoDaArvore> get posicoes => _porId.values;

  /// Todos os lances guardados.
  Iterable<LanceDaArvore> get lances => _lancesPorId.values;

  PosicaoDaArvore? posicaoDaChaveGuardada(String chave) => _porChave[chave];
  PosicaoDaArvore? posicaoPorId(int id) => _porId[id];
  LanceDaArvore? lancePorId(int id) => _lancesPorId[id];

  /// As mesmas posições e os mesmos lances, com a ordem e os comentários.
  bool igualA(ArvoreDoRepertorio outra) =>
      identical(this, outra) ||
      _porId.length == outra._porId.length &&
          _lancesPorId.length == outra._lancesPorId.length &&
          _porId.values.every((p) => outra._porId[p.id]?.chave == p.chave) &&
          _lancesPorId.values.every(
            (l) => outra._lancesPorId[l.id]?.igualA(l) ?? false,
          );

  /// Lances que saem de [posicao], na ordem de gravação (ordem, depois id).
  List<LanceDaArvore> lancesDe(PosicaoDaArvore posicao) =>
      List.unmodifiable(_saem[posicao.id] ?? const <LanceDaArvore>[]);

  /// Lances que chegam a [posicao], na ordem de gravação.
  List<LanceDaArvore> lancesQueChegam(PosicaoDaArvore posicao) =>
      List.unmodifiable(_chegam[posicao.id] ?? const <LanceDaArvore>[]);

  /// Ids das posições alcançáveis a partir de [inicio] (ele incluído), sem
  /// passar pelos lances [semLances].
  Set<int> _alcancaveis(int inicio, {Set<int> semLances = const {}}) {
    final visitados = <int>{inicio};
    final fila = Queue<int>.of([inicio]);
    while (fila.isNotEmpty) {
      for (final l in _saem[fila.removeFirst()] ?? const <LanceDaArvore>[]) {
        if (semLances.contains(l.id)) continue;
        if (visitados.add(l.paraPosicaoId)) fila.add(l.paraPosicaoId);
      }
    }
    return visitados;
  }

  /// De [de] se chega a [ate] (ela mesma também vale).
  bool levaA(PosicaoDaArvore de, PosicaoDaArvore ate) =>
      _alcancaveis(de.id).contains(ate.id);

  /// Quantas posições diferentes se alcançam a partir de [posicao], sem
  /// contar ela mesma (transposição conta uma vez). 0 = sem continuação.
  int posicoesDepois(PosicaoDaArvore posicao) =>
      (_alcancaveis(posicao.id)..remove(posicao.id)).length;

  /// Todas as posições menos a inicial (0 sem lances): o "N posições" do
  /// cartão.
  int get totalDePosicoes {
    final r = raiz;
    return r == null ? 0 : posicoesDepois(r);
  }

  /// Por qual lance a busca em largura a partir da raiz chegou a cada
  /// posição. Os lances de cada posição entram na ordem de gravação, então o
  /// caminho achado é o mais curto e, no empate, o de menor (ordem, id),
  /// lance a lance a partir da raiz.
  late final Map<int, LanceDaArvore> _chegouPor = () {
    final chegouPor = <int, LanceDaArvore>{};
    final r = raiz;
    if (r == null) return chegouPor;
    final visitados = <int>{r.id};
    final fila = Queue<int>.of([r.id]);
    while (fila.isNotEmpty) {
      for (final l in _saem[fila.removeFirst()] ?? const <LanceDaArvore>[]) {
        if (!visitados.add(l.paraPosicaoId)) continue;
        chegouPor[l.paraPosicaoId] = l;
        fila.add(l.paraPosicaoId);
      }
    }
    return chegouPor;
  }();

  /// Chega-se a [posicao] a partir da raiz.
  bool alcanca(PosicaoDaArvore posicao) =>
      posicao.id == raiz?.id || _chegouPor.containsKey(posicao.id);

  /// Os lances da raiz até [posicao], pelo menor número de lances (empate:
  /// ordem de gravação, depois id). Vazio na raiz; nulo se [posicao] não se
  /// alcança a partir da raiz.
  List<LanceDaArvore>? caminhoMaisCurto(PosicaoDaArvore posicao) {
    final r = raiz;
    if (r == null) return null;
    final caminho = <LanceDaArvore>[];
    var atual = posicao.id;
    while (atual != r.id) {
      final lance = _chegouPor[atual];
      if (lance == null) return null;
      caminho.add(lance);
      atual = lance.dePosicaoId;
    }
    return List.unmodifiable(caminho.reversed);
  }

  /// Outro caminho até [posicao], para o "↔ Também se chega aqui por …": só
  /// quando chegam 2 ou mais lances a ela. É o caminho mais curto que termina
  /// por um lance diferente de [ultimoLanceDoCaminhoAtual]; nulo se não há.
  List<LanceDaArvore>? outroCaminho(
    PosicaoDaArvore posicao,
    LanceDaArvore ultimoLanceDoCaminhoAtual,
  ) {
    final chegam = _chegam[posicao.id] ?? const <LanceDaArvore>[];
    if (chegam.length < 2) return null;
    List<LanceDaArvore>? melhor;
    for (final l in chegam) {
      if (l.id == ultimoLanceDoCaminhoAtual.id) continue;
      final antes = caminhoMaisCurto(_porId[l.dePosicaoId]!);
      if (antes == null) continue;
      final caminho = [...antes, l];
      if (melhor == null || _compararCaminhos(caminho, melhor) < 0) {
        melhor = caminho;
      }
    }
    return melhor == null ? null : List.unmodifiable(melhor);
  }

  static int _compararCaminhos(List<LanceDaArvore> a, List<LanceDaArvore> b) {
    if (a.length != b.length) return a.length.compareTo(b.length);
    for (var i = 0; i < a.length; i++) {
      final c = _porOrdem(a[i], b[i]);
      if (c != 0) return c;
    }
    return 0;
  }

  /// A capa do cartão. [capaEscolhida] (chave) que está na árvore: ela. Se
  /// não (nula ou sumiu), a automática: o fim do [tronco]. Sem lances: a
  /// inicial.
  CapaDaArvore capa(String? capaEscolhida) {
    if (capaEscolhida != null) {
      final escolhida = _porChave[capaEscolhida];
      final caminho = escolhida == null ? null : caminhoMaisCurto(escolhida);
      if (escolhida != null && caminho != null) {
        return (
          chave: escolhida.chave,
          ultimoLance: ultimoLanceJogado(caminho),
        );
      }
    }
    final ultimo = tronco.lastOrNull;
    return (
      chave: ultimo == null
          ? chaveInicial
          : _porId[ultimo.paraPosicaoId]!.chave,
      ultimoLance: ultimo,
    );
  }

  /// Da raiz, enquanto a posição tem um lance só, que não é uma espera.
  List<LanceDaArvore> get tronco {
    final tronco = <LanceDaArvore>[];
    final visitados = <int>{?raiz?.id};
    var saem = _saem[raiz?.id];
    while (saem != null && saem.length == 1 && !saem.single.ehEspera) {
      if (!visitados.add(saem.single.paraPosicaoId)) break;
      tronco.add(saem.single);
      saem = _saem[saem.single.paraPosicaoId];
    }
    return tronco;
  }

  /// Um lance novo da posição de chave [deChave] para a de [paraChave] faria a
  /// árvore andar em círculo ([TipoDeJogada.repete]).
  bool fechaCirculo(String deChave, String paraChave) =>
      levaAAlguma(paraChave, [deChave]);

  /// De [deChave] se chega a alguma das posições [chaves], com uma busca só.
  bool levaAAlguma(String deChave, Iterable<String> chaves) {
    final de = _porChave[deChave];
    if (de == null) return false;
    final ids = _alcancaveis(de.id);
    return chaves.any((c) => ids.contains(_porChave[c]?.id));
  }

  /// O que acontece ao jogar [lance] na posição de chave [deChave] (que pode
  /// ainda não estar na árvore, como a inicial de um repertório vazio). O
  /// roque vale com o rei na casa final (e1g1) ou na torre (e1h1).
  Jogada oQueAconteceAoJogar(String deChave, Move lance) {
    final Position origem;
    try {
      origem = posicaoDaChave(deChave);
    } on FenException {
      return const Jogada.ilegal();
    } on PositionSetupException {
      return const Jogada.ilegal();
    }
    final normalizado = normalizarLance(origem, lance);
    if (normalizado == null) return const Jogada.ilegal();
    final (:uci, :san, :chaveDeDestino, destino: _) = normalizado;

    final de = _porChave[deChave];
    if (de != null) {
      for (final l in _saem[de.id] ?? const <LanceDaArvore>[]) {
        if (l.uci == uci) {
          return Jogada._(
            TipoDeJogada.jaExiste,
            uci: uci,
            san: san,
            chaveDeDestino: chaveDeDestino,
            lanceExistente: l,
          );
        }
      }
    }
    return Jogada._(
      fechaCirculo(deChave, chaveDeDestino)
          ? TipoDeJogada.repete
          : TipoDeJogada.novo,
      uci: uci,
      san: san,
      chaveDeDestino: chaveDeDestino,
    );
  }

  /// O que sai ao apagar [lance]: ele e tudo o que deixar de se alcançar a
  /// partir da raiz sem ele (posições e os lances que saem delas). Posição
  /// que ainda se alcança por outro caminho fica, com o que vem depois. Se a
  /// raiz ficar sem lances, ela também sai. Uma espera nunca fica sem lance
  /// depois: apagar o único que sai dela leva junto as esperas que chegam ali
  /// (podem ser duas: com e sem en passant, o destino é o mesmo).
  PlanoDeApagar planoDeApagar(LanceDaArvore lance) {
    final r = raiz;
    if (r == null || !_lancesPorId.containsKey(lance.id)) {
      return (lanceIds: <int>{}, posicaoIds: <int>{}, quantidadeDePosicoes: 0);
    }
    final antes = _alcancaveis(r.id);
    Set<int> saemSem(Set<int> lances) =>
        antes.difference(_alcancaveis(r.id, semLances: lances));
    final esperas = <int>{
      if (!lance.ehEspera && _saem[lance.dePosicaoId]!.length == 1)
        for (final l in _chegam[lance.dePosicaoId] ?? const <LanceDaArvore>[])
          if (l.ehEspera) l.id,
    };
    final quantidade = saemSem({lance.id}).where((id) => id != r.id).length;
    final saem = saemSem({lance.id, ...esperas});
    final raizSemLances = (_saem[r.id] ?? const <LanceDaArvore>[]).every(
      (l) => l.id == lance.id,
    );
    if (raizSemLances) saem.add(r.id);
    final lanceIds = <int>{
      lance.id,
      ...esperas,
      for (final id in saem) ...?_saem[id]?.map((l) => l.id),
    };
    return (
      lanceIds: lanceIds,
      posicaoIds: saem,
      quantidadeDePosicoes: quantidade,
    );
  }
}

/// Um lance legal na forma padrão (ver [Jogada]) e a posição a que ele leva.
typedef LanceNormalizado = ({
  String uci,
  String san,
  Position destino,
  String chaveDeDestino,
});

/// [lance] jogado em [origem], na forma padrão; nulo se é ilegal. Não
/// depende da árvore: usado pelo estudo
/// ([ArvoreDoRepertorio.oQueAconteceAoJogar]) e pela importação de PGN. O roque vale com o rei na casa final (e1g1) ou
/// na torre (e1h1).
LanceNormalizado? normalizarLance(Position origem, Move lance) {
  if (lance is! NormalMove ||
      !origem.isLegal(lance) ||
      _promoveSemPeca(origem, lance)) {
    return null;
  }
  final noTabuleiro = origem.normalizeMove(lance); // roque: rei na torre
  final (destino, san) = origem.makeSan(noTabuleiro);
  return (
    uci: _uciPadrao(origem, noTabuleiro as NormalMove),
    san: san,
    destino: destino,
    chaveDeDestino: chaveDaPosicao(destino),
  );
}

/// UCI na forma padrão: roque com o rei na casa final (e1g1, e1c1, e8g8,
/// e8c8), venha ele como vier, para a mesma jogada nunca virar duas linhas.
String _uciPadrao(Position origem, NormalMove lance) {
  final ehRoque =
      origem.board.roleAt(lance.from) == Role.king &&
      origem.board.bySide(origem.turn).has(lance.to);
  if (!ehRoque) return lance.uci;
  final coluna = lance.to > lance.from ? 'g' : 'c';
  return '${lance.from.name}$coluna${lance.from.rank.name}';
}

/// Peão que chega à última fila sem a peça da promoção (a7a8): o isLegal do
/// dartchess 0.15 só confere a peça quando ela vem, e o lance gravaria um
/// nó com peão na última fila (R02c).
bool _promoveSemPeca(Position origem, NormalMove lance) =>
    lance.promotion == null &&
    origem.board.roleAt(lance.from) == Role.pawn &&
    (lance.to.rank == Rank.first || lance.to.rank == Rank.eighth);
