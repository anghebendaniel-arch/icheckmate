/// Os planos (R08a): a sequência espera, passo, espera, passo… que sai de uma
/// posição em que joga o adversário. A espera na árvore: espera.dart.
///
/// O que nunca pode quebrar: só a cor que não é a do repertório espera, e toda
/// espera guardada tem pelo menos um lance da pessoa depois dela.
library;

import 'dart:collection';

import 'package:dartchess/dartchess.dart';

import 'arvore.dart';
import 'espera.dart';
import 'linha_do_estudo.dart';
import 'repertorio.dart';

/// Um passo jogado numa posição do adversário: a espera e o lance da pessoa.
class PassoDoPlano {
  const PassoDoPlano._(
    this.tipo, {
    this.chaveDaEspera,
    this.jogada = const Jogada.ilegal(),
    this.espera,
  });

  /// [TipoDeJogada.novo] se falta gravar a espera, o lance ou os dois. O
  /// círculo de um deles vale para o passo.
  final TipoDeJogada tipo;

  /// A posição entre a espera e o lance; nula se o adversário não pode esperar.
  final String? chaveDaEspera;

  /// O lance da pessoa, depois da espera.
  final Jogada jogada;

  /// A espera, se já está guardada.
  final LanceDaArvore? espera;
}

extension PlanosDaArvore on ArvoreDoRepertorio {
  /// A espera guardada que sai de [posicao]; nula se não há.
  LanceDaArvore? esperaDe(PosicaoDaArvore posicao) =>
      lancesDe(posicao).where((l) => l.ehEspera).firstOrNull;

  /// O que acontece se o adversário espera na posição de [deChave] e a pessoa
  /// joga [lance].
  PassoDoPlano oQueAconteceNoPasso(String deChave, Move lance) {
    final chave = chaveDepoisDaEspera(deChave);
    final de = posicaoDaChaveGuardada(deChave);
    if (chave == null || de == null) {
      return const PassoDoPlano._(TipoDeJogada.ilegal);
    }
    final jogada = oQueAconteceAoJogar(chave, lance);
    final espera = esperaDe(de);
    // A espera que falta também pode fechar um círculo, sozinha ou com o lance.
    bool fecha(String? chave) =>
        espera == null &&
        switch (chave == null ? null : posicaoDaChaveGuardada(chave)) {
          final posicao? => levaA(posicao, de),
          null => false,
        };
    return PassoDoPlano._(
      switch (jogada.tipo) {
        TipoDeJogada.ilegal => TipoDeJogada.ilegal,
        TipoDeJogada.repete => TipoDeJogada.repete,
        _ when fecha(chave) || fecha(jogada.chaveDeDestino) =>
          TipoDeJogada.repete,
        TipoDeJogada.jaExiste when espera != null => TipoDeJogada.jaExiste,
        _ => TipoDeJogada.novo,
      },
      chaveDaEspera: chave,
      jogada: jogada,
      espera: espera,
    );
  }

  /// Os passos do plano que sai de [posicao], pelo 1º lance guardado depois de
  /// cada espera, até o que não tem outra espera depois; vazio sem plano.
  List<LanceDaArvore> passosDepois(PosicaoDaArvore posicao) {
    final passos = <LanceDaArvore>[];
    final vistas = <int>{};
    PosicaoDaArvore? atual = posicao;
    while (atual != null && vistas.add(atual.id)) {
      final espera = esperaDe(atual);
      final depois = espera == null ? null : posicaoPorId(espera.paraPosicaoId);
      final passo = depois == null ? null : lancesDe(depois).firstOrNull;
      if (passo == null) break;
      passos.add(passo);
      atual = posicaoPorId(passo.paraPosicaoId);
    }
    return passos;
  }

  /// A árvore sem as esperas e sem o que só se alcança por elas, para o PGN, e
  /// quantos planos ficaram de fora: um por sequência, não por espera.
  ({ArvoreDoRepertorio arvore, int planos}) semPlanos() {
    final inicio = raiz;
    final esperas = lances.where((l) => l.ehEspera).toList();
    if (inicio == null || esperas.isEmpty) return (arvore: this, planos: 0);
    final depoisDeEspera = {for (final l in esperas) l.paraPosicaoId};
    // Começa um plano a espera que não vem de um passo de outro.
    final planos = esperas.where(
      (l) => lancesQueChegam(posicaoPorId(l.dePosicaoId)!)
          .every((anterior) => !depoisDeEspera.contains(anterior.dePosicaoId)),
    );
    final ficam = <int>{inicio.id};
    final fila = Queue.of([inicio]);
    while (fila.isNotEmpty) {
      for (final l in lancesDe(fila.removeFirst())) {
        if (l.ehEspera || !ficam.add(l.paraPosicaoId)) continue;
        fila.add(posicaoPorId(l.paraPosicaoId)!);
      }
    }
    return (
      arvore: ArvoreDoRepertorio(
        posicoes.where((p) => ficam.contains(p.id)),
        lances.where((l) => !l.ehEspera && ficam.contains(l.dePosicaoId)),
      ),
      planos: planos.length,
    );
  }
}

extension PlanoNaLinha on LinhaDoEstudo {
  /// A linha acaba numa espera.
  bool get naEspera => !naInicial && lances.last.ehEspera;

  /// Os textos das fichas; o da espera é só o número ("8.") ou, com as pretas,
  /// vazio: o resto é a bandeira.
  List<String> get fichas => [
    for (final (i, l) in lances.indexed)
      l.ehEspera ? textoDaFicha(i, '').trimRight() : textoDaFicha(i, l.san),
  ];

  /// Os índices das fichas que são esperas.
  Set<int> get esperas => {
    for (final (i, l) in lances.indexed)
      if (l.ehEspera) i,
  };

  /// Os passos do plano em que a linha acaba, do 1º ao último; depois de uma
  /// espera, os de antes dela.
  List<LanceDaArvore> get passosAteAqui {
    final passos = <LanceDaArvore>[];
    var fim = lances.length - (naEspera ? 1 : 0);
    while (fim >= 2 && lances[fim - 2].ehEspera) {
      passos.add(lances[fim - 1]);
      fim -= 2;
    }
    return passos.reversed.toList();
  }

  /// "Anotar plano" vale aqui: vez do adversário, que pode esperar, fora da
  /// posição inicial e sem um plano que já saia dela.
  bool podeAnotarPlano(ArvoreDoRepertorio arvore, CorDoRepertorio cor) {
    final posicao = posicaoAtual(arvore);
    return !naInicial &&
        posicao != null &&
        !vezDaCor(posicao.chave, cor) &&
        arvore.esperaDe(posicao) == null &&
        chaveDepoisDaEspera(posicao.chave) != null;
  }

  /// Com [lance]; se ele é uma espera de onde sai um lance só, já depois desse
  /// lance.
  LinhaDoEstudo entrando(LanceDaArvore lance, ArvoreDoRepertorio arvore) {
    final linha = com(lance);
    return linha._numaEsperaDePassagem(arvore) ? linha.avancar(arvore) : linha;
  }

  /// O ▶ do estudo: [avancar], sem parar numa espera de onde sai um lance só.
  LinhaDoEstudo avancarSemParar(ArvoreDoRepertorio arvore) =>
      switch (lancesDaPosicao(arvore).firstOrNull) {
        final lance? => entrando(lance, arvore),
        null => this,
      };

  /// O ◀ do estudo: [voltar], até antes da espera de onde sai um lance só. O
  /// `voltar` não a pula: `RespostaNaLinha.pergunta` precisa parar nela.
  LinhaDoEstudo voltarSemParar(ArvoreDoRepertorio arvore) {
    final linha = voltar();
    return linha._numaEsperaDePassagem(arvore) ? linha.voltar() : linha;
  }

  bool _numaEsperaDePassagem(ArvoreDoRepertorio arvore) =>
      naEspera && lancesDaPosicao(arvore).length == 1;
}

/// Na posição de [chave], joga a cor do repertório.
bool vezDaCor(String chave, CorDoRepertorio cor) =>
    chave.split(' ')[1] == (cor == CorDoRepertorio.brancas ? 'w' : 'b');
