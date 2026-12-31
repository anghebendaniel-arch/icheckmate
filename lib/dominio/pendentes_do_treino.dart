/// O que falta pedir numa sessão de treino (T01a), por posição: quais lances
/// estão pendentes e se dali ainda se alcança algum. Usado por
/// lib/dominio/treino.dart.
library;

import 'dart:math';

import 'arvore.dart';
import 'plano.dart' show vezDaCor;
import 'repertorio.dart';

/// A parte da árvore que se alcança do começo da sessão. Não muda durante o
/// treino.
class _Caminhos {
  /// Os lances que saem de cada posição: os da cor do repertório na ordem de
  /// gravação, os do adversário na ordem sorteada.
  final saem = <int, List<LanceDaArvore>>{};

  /// Os lances que chegam a cada posição, sem os que voltam.
  final chegam = <int, List<LanceDaArvore>>{};

  /// Lances que voltam a uma posição do próprio caminho (círculo). O app não
  /// grava um, mas a sessão não pode travar com ele. Sem estes, a árvore não
  /// anda em círculo.
  final voltam = <int>{};

  /// As posições em que joga a cor do repertório.
  final daPessoa = <int>{};

  /// Cada posição depois de todas as que vêm adiante dela.
  final deTrasParaFrente = <int>[];
}

/// Os pendentes de uma sessão e, em cada posição, quantas saídas ainda levam
/// a um deles.
///
/// Uma saída conta uma vez: se o próprio lance está pendente, ou se ele não
/// volta (círculo) e a posição de destino ainda tem saída aberta.
class PendentesDoTreino {
  PendentesDoTreino._(this._caminhos, this._pendentes, this._abertas);

  /// Todos os lances da cor do repertório que se alcançam de [comeco] ou,
  /// com [alvos], só os que estão nele. [sorteio] embaralha, uma vez, os
  /// lances do adversário em cada posição.
  factory PendentesDoTreino(
    ArvoreDoRepertorio arvore,
    CorDoRepertorio cor,
    PosicaoDaArvore comeco, {
    Set<int>? alvos,
    Random? sorteio,
  }) {
    final caminhos = _percorrer(arvore, cor, comeco);
    final pendentes = {
      for (final id in caminhos.daPessoa)
        for (final l in caminhos.saem[id]!)
          if (alvos == null || alvos.contains(l.id)) l.id,
    };
    final abertas = <int, int>{};
    for (final id in caminhos.deTrasParaFrente) {
      abertas[id] = caminhos.saem[id]!
          .where(
            (l) =>
                pendentes.contains(l.id) ||
                (!caminhos.voltam.contains(l.id) &&
                    abertas[l.paraPosicaoId]! > 0),
          )
          .length;
    }
    if (sorteio != null) {
      for (final MapEntry(:key, :value) in caminhos.saem.entries) {
        if (!caminhos.daPessoa.contains(key)) value.shuffle(sorteio);
      }
    }
    return PendentesDoTreino._(caminhos, pendentes, abertas);
  }

  final _Caminhos _caminhos;
  final Set<int> _pendentes;
  final Map<int, int> _abertas;

  /// Busca em profundidade, sem recursão, com os lances na ordem de gravação.
  static _Caminhos _percorrer(
    ArvoreDoRepertorio arvore,
    CorDoRepertorio cor,
    PosicaoDaArvore comeco,
  ) {
    final caminhos = _Caminhos();
    final noCaminho = <int>{};
    final pilha = <(int, Iterator<LanceDaArvore>)>[];

    void entrar(PosicaoDaArvore posicao) {
      final lances = [...arvore.lancesDe(posicao)];
      caminhos.saem[posicao.id] = lances;
      if (vezDaCor(posicao.chave, cor)) {
        caminhos.daPessoa.add(posicao.id);
      }
      noCaminho.add(posicao.id);
      pilha.add((posicao.id, lances.iterator));
    }

    entrar(comeco);
    while (pilha.isNotEmpty) {
      final (id, lances) = pilha.last;
      if (!lances.moveNext()) {
        pilha.removeLast();
        noCaminho.remove(id);
        caminhos.deTrasParaFrente.add(id);
        continue;
      }
      final lance = lances.current;
      final destino = lance.paraPosicaoId;
      if (noCaminho.contains(destino)) {
        caminhos.voltam.add(lance.id);
        continue;
      }
      caminhos.chegam.putIfAbsent(destino, () => []).add(lance);
      if (!caminhos.saem.containsKey(destino)) {
        entrar(arvore.posicaoPorId(destino)!);
      }
    }
    return caminhos;
  }

  /// Quantos lances ainda não foram respondidos.
  int get quantos => _pendentes.length;

  /// Os ids deles.
  Set<int> get ids => {..._pendentes};

  bool contem(LanceDaArvore lance) => _pendentes.contains(lance.id);

  /// O lance volta a uma posição do próprio caminho: a linha acaba nele.
  bool volta(LanceDaArvore lance) => _caminhos.voltam.contains(lance.id);

  /// Da posição ainda se alcança um pendente (um que sai dela também vale).
  bool abertaEm(int posicaoId) => _abertas[posicaoId]! > 0;

  /// Quantas saídas de cada posição ainda levam a um pendente.
  Map<int, int> get saidasAbertas => Map.unmodifiable(_abertas);

  /// Os mesmos caminhos, na mesma ordem, sem pedir os lances de [ids].
  PendentesDoTreino sem(Iterable<int> ids) {
    final resto = _copia();
    final tirar = ids.toSet();
    for (final l in [
      for (final id in _caminhos.daPessoa) ..._caminhos.saem[id]!,
    ]) {
      if (tirar.contains(l.id) && resto.contem(l)) resto.responder(l);
    }
    return resto;
  }

  PendentesDoTreino _copia() =>
      PendentesDoTreino._(_caminhos, {..._pendentes}, {..._abertas});

  /// O 1º pendente que sai da posição, na ordem de gravação; nulo se não há.
  LanceDaArvore? primeiroEm(int posicaoId) =>
      _caminhos.saem[posicaoId]!.where(contem).firstOrNull;

  /// O 1º lance da posição que leva a uma posição com pendente adiante; nulo
  /// se não há.
  LanceDaArvore? passagemEm(int posicaoId) => _caminhos.saem[posicaoId]!
      .where((l) => !volta(l) && abertaEm(l.paraPosicaoId))
      .firstOrNull;

  /// Os lances que o app joga da posição até uma com pendente. Eles nunca
  /// voltam, e a árvore sem os que voltam não anda em círculo.
  Iterable<LanceDaArvore> ateAPerguntaDe(int posicaoId) sync* {
    var aqui = posicaoId;
    while (primeiroEm(aqui) == null) {
      final lance = passagemEm(aqui);
      if (lance == null) return;
      yield lance;
      aqui = lance.paraPosicaoId;
    }
  }

  /// Tira [lance] dos pendentes e fecha as saídas que não levam a mais nada.
  void responder(LanceDaArvore lance) {
    final tirou = _pendentes.remove(lance.id);
    assert(tirou, '$lance não estava pendente');
    if (!volta(lance) && abertaEm(lance.paraPosicaoId)) return;
    final fecham = [lance];
    while (fecham.isNotEmpty) {
      final de = fecham.removeLast().dePosicaoId;
      final restam = _abertas[de]! - 1;
      assert(restam >= 0, 'saída fechada duas vezes na posição $de');
      _abertas[de] = restam;
      if (restam > 0) continue;
      // Quem chega aqui ainda pendente continua contando até ser respondido.
      for (final l in _caminhos.chegam[de] ?? const <LanceDaArvore>[]) {
        if (!contem(l)) fecham.add(l);
      }
    }
  }

  /// O que ainda se joga, com a pessoa respondendo sempre o 1º pendente:
  /// quantas linhas depois da atual e quantos lances pedidos, com os da atual.
  /// Só conta: joga numa cópia. [trilha]: as posições da linha atual, do
  /// começo da sessão em diante. [acabou]: a linha atual já terminou num lance
  /// que volta. [limite]: com esse número de lances, ou mais, nenhuma linha
  /// nova começa; a que está em curso vai até o fim (nulo: joga tudo).
  ({int linhas, int lances}) oQueAindaSeJoga(
    List<int> trilha, {
    required bool acabou,
    int? limite,
  }) {
    final resto = _copia();
    final posicoes = [...trilha];
    var linhas = 0;
    var lances = 0;
    var jogando = !acabou;
    while (true) {
      while (jogando && resto.abertaEm(posicoes.last)) {
        final pendente = resto.primeiroEm(posicoes.last);
        if (pendente != null) {
          resto.responder(pendente);
          lances++;
        }
        final lance = pendente ?? resto.passagemEm(posicoes.last)!;
        if (volta(lance)) break;
        posicoes.add(lance.paraPosicaoId);
      }
      while (posicoes.isNotEmpty && !resto.abertaEm(posicoes.last)) {
        posicoes.removeLast();
      }
      if (posicoes.isEmpty || (limite != null && lances >= limite)) {
        return (linhas: linhas, lances: lances);
      }
      linhas++;
      jogando = true;
    }
  }
}
