/// Planos na exportação (R08b): o PGN não tem lance nulo, então cada espera vira
/// um lance quieto do rei de quem espera, que sai de casa numa e volta na
/// seguinte, como no Chess Prep. A árvore é convertida antes de escrever; a
/// volta, na importação: esperas_do_rei.dart.
///
/// Com o rei fora de casa, as posições são outras: cada uma é refeita (um
/// [_Estado]) até voltar a ser igual à da árvore. O plano que não cabe fica de
/// fora, com tudo o que só se alcança por ele.
library;

import 'dart:collection';

import 'package:dartchess/dartchess.dart';

import 'arvore.dart';

/// A [arvore] com os planos em lances do rei e quantos ficaram de fora: um por
/// sequência, não por espera. Sem nenhuma espera, a mesma árvore.
({ArvoreDoRepertorio arvore, int deFora}) planosEmLancesDoRei(
  ArvoreDoRepertorio arvore,
) => arvore.raiz == null || !arvore.lances.any((l) => l.ehEspera)
    ? (arvore: arvore, deFora: 0)
    : _Conversao(arvore).resultado();

/// A posição [id] da árvore como sai no arquivo: na [chave], que é a dela ou a
/// refeita. [volta]: se a linha acaba aqui, o rei ainda tem de voltar para casa;
/// sem isso, a importação leria um lance normal, e não um plano.
typedef _Estado = ({int id, String chave, bool volta});

/// Um lance que sai de um estado. [de]: o lance da árvore; nulo na volta do rei
/// de um plano que acabou. [exige]: o estado de onde tudo o que vem depois ainda
/// tem de caber; nulo se dali a linha é a de sempre.
class _Saida {
  const _Saida(this.de, this.lance, this.para, {this.exige});

  final LanceDaArvore? de;
  final LanceNormalizado lance;

  /// A posição da árvore a que ela leva; na volta do rei, uma que não existe.
  final int para;
  final _Estado? exige;
}

/// Um estado na busca: as saídas possíveis de cada lance e as já escolhidas.
class _Quadro {
  _Quadro(this.estado, this.opcoes);

  final _Estado estado;

  /// Para cada lance, as saídas a tentar, na ordem.
  final List<List<_Saida>> opcoes;
  final escolhidas = <_Saida>[];
  int tentativa = 0;
}

class _Conversao {
  _Conversao(this._arvore) {
    for (final l in _arvore.lances) {
      if (l.ehEspera) _depoisDaEspera.add(l.paraPosicaoId);
    }
  }

  final ArvoreDoRepertorio _arvore;

  /// As posições em que uma espera chega.
  final _depoisDaEspera = <int>{};

  /// De quem é cada posição que já vai no arquivo.
  final _donos = <String, int>{};

  /// As da árvore que já vão no arquivo como são.
  final _iguais = <int>{};

  /// As que se alcançam sem passar por uma espera.
  final _foraDosPlanos = <int>{};

  /// Os estados refeitos que já vão no arquivo, com as saídas de cada um.
  final _refeitos = <_Estado, List<_Saida>>{};

  /// O lance do rei no lugar da espera, nas [_iguais].
  final _reis = <int, _Saida>{};

  /// Posições iguais de onde sai uma espera, por decidir.
  final _aDecidir = Queue<int>();

  /// O que já se sabe de cada estado: as saídas, ou nulo se não cabe.
  final _sabidos = <_Estado, List<_Saida>?>{};

  /// As posições refeitas que, no plano de agora, se misturariam com outra.
  final _evitar = <String>{};

  String _chave(int id) => _arvore.posicaoPorId(id)!.chave;
  List<LanceDaArvore> _saem(int id) =>
      _arvore.lancesDe(_arvore.posicaoPorId(id)!);
  List<LanceDaArvore> _chegam(int id) =>
      _arvore.lancesQueChegam(_arvore.posicaoPorId(id)!);
  LanceDaArvore? _espera(int id) =>
      _saem(id).where((l) => l.ehEspera).firstOrNull;
  bool _igual(_Estado e) => e.chave == _chaveOuNada(e.id);
  String? _chaveOuNada(int id) => _arvore.posicaoPorId(id)?.chave;

  ({ArvoreDoRepertorio arvore, int deFora}) resultado() {
    _incluirIguais(_arvore.raiz!.id);
    _foraDosPlanos.addAll(_iguais);
    final naoCabem = <int>[];
    while (_aDecidir.isNotEmpty) {
      final id = _aDecidir.removeFirst();
      if (!_reis.containsKey(id) && !_incluirPlano(id)) naoCabem.add(id);
    }
    return (arvore: _montar(), deFora: _quantosFicaram(naoCabem));
  }

  /// [id] e tudo o que vem depois sem esperar vai como é.
  void _incluirIguais(int id) {
    final fila = Queue.of([id]);
    while (fila.isNotEmpty) {
      final atual = fila.removeFirst();
      if (!_iguais.add(atual)) continue;
      _donos[_chave(atual)] = atual;
      for (final l in _saem(atual)) {
        l.ehEspera ? _aDecidir.add(atual) : fila.add(l.paraPosicaoId);
      }
    }
  }

  // ---- A busca ----

  /// Põe no arquivo o plano que sai da posição [id]; falso se ele não cabe.
  bool _incluirPlano(int id) {
    final estado = (id: id, chave: _chave(id), volta: false);
    try {
      while (true) {
        if (!_cabe(estado)) return false;
        final conflito = _incluir(estado);
        if (conflito == null) return true;
        // Duas posições do próprio plano na mesma: tenta outras casas.
        if (!_evitar.add(conflito)) return false;
        _sabidos.clear();
      }
    } finally {
      if (_evitar.isNotEmpty) _sabidos.clear();
      _evitar.clear();
    }
  }

  /// Escolhe a casa do rei em cada espera depois de [inicio], a 1ª que serve
  /// para tudo o que vem depois. Cada estado é resolvido uma vez só, sem
  /// recursão.
  bool _cabe(_Estado inicio) {
    if (_sabidos.containsKey(inicio)) return _sabidos[inicio] != null;
    final pilha = [_Quadro(inicio, _opcoes(inicio))];
    final emCurso = {inicio};
    void decidir(_Quadro quadro, List<_Saida>? saidas) {
      _sabidos[quadro.estado] = saidas;
      emCurso.remove(quadro.estado);
      pilha.removeLast();
    }

    while (pilha.isNotEmpty) {
      final quadro = pilha.last;
      final feitas = quadro.escolhidas.length;
      if (feitas == quadro.opcoes.length) {
        decidir(quadro, quadro.escolhidas);
        continue;
      }
      final opcoes = quadro.opcoes[feitas];
      if (quadro.tentativa == opcoes.length) {
        decidir(quadro, null);
        continue;
      }
      final saida = opcoes[quadro.tentativa];
      final exige = saida.exige;
      if (exige == null ||
          _refeitos.containsKey(exige) ||
          _sabidos[exige] != null) {
        quadro.escolhidas.add(saida);
        quadro.tentativa = 0;
      } else if (_sabidos.containsKey(exige) || emCurso.contains(exige)) {
        quadro.tentativa++;
      } else {
        emCurso.add(exige);
        pilha.add(_Quadro(exige, _opcoes(exige)));
      }
    }
    return _sabidos[inicio] != null;
  }

  /// As saídas possíveis de cada lance que sai de [e]. Na posição que é a da
  /// árvore, só o que é do mesmo plano: o resto vai como é.
  List<List<_Saida>> _opcoes(_Estado e) {
    final posicao = posicaoDaChave(e.chave);
    if (_arvore.posicaoPorId(e.id) == null) return const [];
    final saem = _saem(e.id);
    if (_igual(e)) {
      if (!_depoisDaEspera.contains(e.id)) {
        return [_lancesDoRei(e, posicao, _espera(e.id)!)];
      }
      return [
        for (final l in saem) [?_seguir(e, posicao, l)],
      ];
    }
    if (saem.isEmpty && e.volta) return [_voltaDoFim(e, posicao)];
    return [
      for (final l in saem)
        l.ehEspera ? _lancesDoRei(e, posicao, l) : [?_seguir(e, posicao, l)],
    ];
  }

  /// O mesmo [lance] da árvore, na posição refeita; nulo se é ilegal ou leva a
  /// uma posição que já é de outra.
  _Saida? _seguir(_Estado e, Position posicao, LanceDaArvore lance) {
    final feito = normalizarLance(posicao, Move.parse(lance.uci)!);
    if (feito == null) return null;
    final para = lance.paraPosicaoId;
    if (!_livre(feito.chaveDeDestino, para)) return null;
    final passo = _depoisDaEspera.contains(e.id);
    final _Estado? exige;
    if (feito.chaveDeDestino != _chave(para)) {
      exige = (
        id: para,
        chave: feito.chaveDeDestino,
        volta: e.volta && _saem(para).isEmpty,
      );
    } else if (passo &&
        !_foraDosPlanos.contains(para) &&
        _espera(para) != null) {
      exige = (id: para, chave: feito.chaveDeDestino, volta: false);
    } else {
      exige = null;
    }
    return _Saida(lance, feito, para, exige: exige);
  }

  /// Os lances do rei que podem valer a [espera], na ordem de tentar. Fora de
  /// casa (a da árvore), só a volta.
  List<_Saida> _lancesDoRei(_Estado e, Position posicao, LanceDaArvore espera) {
    final casa = _casaDoRei(e.id, posicao.turn);
    final emCasa = posicao.board.kingOf(posicao.turn) == casa;
    final para = espera.paraPosicaoId;
    final volta = emCasa && !_noMeioDeUmPlano(e.id);
    final guardados = {for (final l in _saem(e.id)) l.uci};
    return [
      for (final lance in _quietos(posicao, emCasa ? null : casa))
        if (!guardados.contains(lance.uci) &&
            _livre(lance.chaveDeDestino, para))
          _Saida(
            espera,
            lance,
            para,
            exige:
                lance.chaveDeDestino == _chave(para) &&
                    _foraDosPlanos.contains(para)
                ? null
                : (id: para, chave: lance.chaveDeDestino, volta: volta),
          ),
    ];
  }

  /// O plano acabou com o rei fora: ele volta, para uma posição só dele.
  List<_Saida> _voltaDoFim(_Estado e, Position posicao) => [
    for (final lance in _quietos(posicao, _casaDoRei(e.id, posicao.turn)))
      if (_livre(lance.chaveDeDestino, -e.id))
        _Saida(
          null,
          lance,
          -e.id,
          exige: (id: -e.id, chave: lance.chaveDeDestino, volta: false),
        ),
  ];

  Square _casaDoRei(int id, Side lado) =>
      posicaoDaChave(_chave(id)).board.kingOf(lado)!;

  /// Os lances do rei sem captura nem roque, com ele fora de xeque: só para
  /// [casa] ou, sem ela, primeiro para o lado, na direção da borda mais próxima,
  /// e depois da a1 à h8.
  Iterable<LanceNormalizado> _quietos(Position posicao, Square? casa) sync* {
    if (posicao.isCheck) return;
    final de = posicao.board.kingOf(posicao.turn)!;
    final coluna = de.file.value + (de.file.value >= 4 ? 1 : -1);
    final aoLado = coluna < 0 || coluna > 7
        ? null
        : Square.fromCoords(File(coluna), de.rank);
    for (final para in casa != null ? [casa] : [?aoLado, ...Square.values]) {
      final perto =
          (para.file.value - de.file.value).abs() <= 1 &&
          (para.rank.value - de.rank.value).abs() <= 1;
      if (!perto || posicao.board.occupied.has(para)) continue;
      final lance = normalizarLance(posicao, NormalMove(from: de, to: para));
      if (lance != null) yield lance;
    }
  }

  /// A posição de [chave] pode ser a [id] no arquivo: ainda não está nele, ou já
  /// é ela.
  bool _livre(String chave, int id) =>
      (_donos[chave] ?? id) == id &&
      (!_evitar.contains(chave) || chave == _chaveOuNada(id));

  /// A posição [id] só tem a espera, e só se chega a ela por outro passo do
  /// mesmo plano, sem mais nada no caminho: a importação junta os dois.
  bool _noMeioDeUmPlano(int id) {
    final chegada = _chegam(id).singleOrNull;
    if (chegada == null || _saem(id).length != 1) return false;
    final antes = chegada.dePosicaoId;
    return _saem(antes).length == 1 &&
        (_chegam(antes).singleOrNull?.ehEspera ?? false);
  }

  // ---- O arquivo ----

  /// Põe no arquivo o que [_cabe] escolheu a partir de [inicio]. Se duas
  /// posições diferentes caem na mesma, nada entra, e devolve a chave dela.
  String? _incluir(_Estado inicio) {
    final novos = <String, int>{};
    final reis = <int, _Saida>{};
    final iguais = <int>{};
    final refeitos = <_Estado, List<_Saida>>{};
    final fila = Queue.of([inicio]);

    bool entra(String chave, int id) =>
        (_donos[chave] ?? novos.putIfAbsent(chave, () => id)) == id;

    while (fila.isNotEmpty) {
      final e = fila.removeFirst();
      if (!_igual(e)) {
        if (_refeitos.containsKey(e) || refeitos.containsKey(e)) continue;
        if (!entra(e.chave, e.id)) return e.chave;
        final saidas = refeitos[e] = _sabidos[e]!;
        for (final s in saidas) {
          fila.add(
            s.exige ??
                (id: s.para, chave: s.lance.chaveDeDestino, volta: false),
          );
        }
        continue;
      }
      // Igual à da árvore: ela, o plano que segue e tudo o que vem depois.
      if (_sabidos[e] case final saidas?
          when !_depoisDaEspera.contains(e.id) && !_reis.containsKey(e.id)) {
        if (!reis.containsKey(e.id)) {
          reis[e.id] = saidas.single;
          fila.add(
            saidas.single.exige ??
                (
                  id: saidas.single.para,
                  chave: saidas.single.lance.chaveDeDestino,
                  volta: false,
                ),
          );
        }
      }
      if (_iguais.contains(e.id) || !iguais.add(e.id)) continue;
      if (!entra(e.chave, e.id)) return e.chave;
      for (final l in _saem(e.id)) {
        if (l.ehEspera) continue;
        final para = l.paraPosicaoId;
        fila.add((id: para, chave: _chave(para), volta: false));
      }
    }
    _donos.addAll(novos);
    _reis.addAll(reis);
    _refeitos.addAll(refeitos);
    iguais.forEach(_incluirIguais);
    return null;
  }

  /// Os que não couberam e os que só se alcançavam por eles, um por sequência.
  int _quantosFicaram(List<int> naoCabem) {
    final foram = {
      for (final s in _reis.values) s.de!.id,
      for (final saidas in _refeitos.values)
        for (final s in saidas)
          if (s.de case final de? when de.ehEspera) de.id,
    };
    // Continua um plano a espera que vem depois de um passo de outro.
    List<LanceDaArvore> anteriores(LanceDaArvore espera) => [
      for (final passo in _chegam(espera.dePosicaoId))
        for (final l in _chegam(passo.dePosicaoId))
          if (l.ehEspera) l,
    ];
    final ficaram = {
      for (final id in naoCabem) _espera(id)!.id,
      for (final l in _arvore.lances)
        if (l.ehEspera && !foram.contains(l.id) && anteriores(l).isEmpty) l.id,
    };
    bool vemDeOutro(int esperaId) {
      final vistos = <int>{};
      final fila = [...anteriores(_arvore.lancePorId(esperaId)!)];
      while (fila.isNotEmpty) {
        final l = fila.removeLast();
        if (ficaram.contains(l.id)) return true;
        if (vistos.add(l.id)) fila.addAll(anteriores(l));
      }
      return false;
    }

    return ficaram.where((id) => !vemDeOutro(id)).length;
  }

  ArvoreDoRepertorio _montar() {
    final ids = <String, int>{};
    int idDe(String chave) => ids.putIfAbsent(chave, () => ids.length + 1);
    final lances = <LanceDaArvore>[];
    final vistos = <(int, String)>{};
    void por(
      int de,
      String para, {
      required String uci,
      required String san,
      int ordem = 1,
      String? comentario,
    }) {
      // O mesmo estado, com e sem a volta do rei.
      if (!vistos.add((de, uci))) return;
      lances.add(
        LanceDaArvore(
          id: lances.length + 1,
          dePosicaoId: de,
          paraPosicaoId: idDe(para),
          uci: uci,
          san: san,
          ordem: ordem,
          comentario: comentario,
        ),
      );
    }

    void porSaida(int de, _Saida s) => por(
      de,
      s.lance.chaveDeDestino,
      uci: s.lance.uci,
      san: s.lance.san,
      ordem: s.de?.ordem ?? 1,
      comentario: s.de?.comentario,
    );

    for (final id in _iguais) {
      final de = idDe(_chave(id));
      for (final l in _saem(id)) {
        if (!l.ehEspera) {
          por(
            de,
            _chave(l.paraPosicaoId),
            uci: l.uci,
            san: l.san,
            ordem: l.ordem,
            comentario: l.comentario,
          );
        } else if (_reis[id] case final rei?) {
          porSaida(de, rei);
        }
      }
    }
    for (final MapEntry(key: e, value: saidas) in _refeitos.entries) {
      final de = idDe(e.chave);
      for (final s in saidas) {
        porSaida(de, s);
      }
    }
    return ArvoreDoRepertorio([
      for (final MapEntry(:key, :value) in ids.entries)
        PosicaoDaArvore(id: value, chave: key),
    ], lances);
  }
}
