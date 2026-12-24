/// Uma rodada do treino na tela (T01b): a sessão, o tipo dela, por onde se
/// chegou a cada resposta e de que fim ela saiu ("Repetir os N", "Continuar" ou
/// o ramo mais fraco). O fim e a lista: treino_feito.dart.
library;

import 'dart:math';

import 'package:dartchess/dartchess.dart';

import 'arvore.dart';
import 'linha_do_estudo.dart';
import 'repertorio.dart';
import 'tipo_de_treino.dart';
import 'treino.dart';
import 'treino_antigo.dart';
import 'treino_feito.dart';

/// O "Continuar" de um fim (T16): o [treino] que ele segue e quantos lances
/// [faltam] nele. [outroTreino]: ele acabou pelo tamanho, e o que falta é um
/// treino novo; senão, ele está em pausa e volta à mesma pergunta.
typedef ParaContinuar = ({RodadaDoTreino treino, int faltam, bool outroTreino});

class RodadaDoTreino extends TreinoFeito {
  /// [rotulo]: o que vai na lista de treinos (nulo: o último lance do começo,
  /// se houver). [anterior]: a rodada de cujo fim esta saiu; nula se ela não
  /// saiu de um fim desta tela.
  RodadaDoTreino(
    this.sessao, {
    required this.tipo,
    String? rotulo,
    this.anterior,
  }) : comeco = sessao.linha,
       rotulo = rotulo ?? desdeDoComeco(sessao.linha);

  final SessaoDeTreino sessao;
  final TipoDeTreino tipo;
  final String? rotulo;
  final RodadaDoTreino? anterior;

  /// De onde a sessão partiu.
  final LinhaDoEstudo comeco;

  final _respostas = <RespostaNaLinha>[];

  @override
  CorDoRepertorio get cor => sessao.cor;

  @override
  NumerosDoFim get numeros => NumerosDoFim.de(sessao);

  /// A pessoa jogou [lance]; o que ela acertou entra na lista com a linha.
  RetornoDaResposta responder(Move lance) {
    final retorno = sessao.responder(lance);
    if (retorno is LanceRespondido) {
      _respostas.add(
        RespostaNaLinha(retorno.resposta, sessao.linha, sessao.arvore),
      );
    }
    return retorno;
  }

  /// Quem corta o começo é a sessão nova.
  @override
  LinhaDoEstudo comecoEm(ArvoreDoRepertorio arvore) => comeco;

  /// Com a linha em que cada uma foi dada.
  @override
  Iterable<RespostaNaLinha> respostasEm(ArvoreDoRepertorio arvore) =>
      _respostas.where((r) => arvore.lancePorId(r.resposta.lance.id) != null);

  /// "Repetir os N"; nula se não há o que pedir.
  RodadaDoTreino? repetir(ArvoreDoRepertorio arvore, {Random? sorteio}) =>
      switch (sessaoParaRepetir(arvore, sorteio: sorteio)) {
        final nova? => RodadaDoTreino(
          nova,
          tipo: TipoDeTreino.repeticao,
          anterior: this,
        ),
        null => null,
      };

  /// O "Continuar" no fim desta rodada; nulo se não há o que continuar. No fim
  /// completo de uma repetição, é o do treino de onde ela saiu: repetir os
  /// errados e depois seguir não pode perder o caminho.
  ParaContinuar? paraContinuar(ArvoreDoRepertorio arvore) {
    if (numeros.interrompido) return _emPausa;
    RodadaDoTreino? treino = this;
    while (treino != null && treino.tipo == TipoDeTreino.repeticao) {
      treino = treino.anterior;
    }
    if (treino == null) return null;
    if (treino.numeros.interrompido) return treino._emPausa;
    final faltam = treino._ficaram(arvore).length;
    return faltam == 0
        ? null
        : (treino: treino, faltam: faltam, outroTreino: true);
  }

  ParaContinuar get _emPausa =>
      (treino: this, faltam: numeros.faltam, outroTreino: false);

  /// Os que o tamanho deixou para depois e que ainda se alcançam na [arvore].
  Set<int> _ficaram(ArvoreDoRepertorio arvore) => {
    for (final id in sessao.paraDepois)
      if (arvore.lancePorId(id) case final lance?)
        if (arvore.posicaoPorId(lance.dePosicaoId) case final de?)
          if (arvore.alcanca(de)) id,
  };

  /// Outro treino, do mesmo tipo e com o mesmo rótulo, só com os lances que
  /// ficaram para depois; nulo se não sobrou nenhum. Parte do mesmo começo ou,
  /// se dali não se alcançam todos (o repertório mudou), da posição inicial.
  /// [saiuDe]: o fim em que se tocou "Continuar".
  RodadaDoTreino? outroTreino(
    ArvoreDoRepertorio arvore, {
    required RodadaDoTreino saiuDe,
    int? tamanho,
    Random? sorteio,
  }) {
    final alvos = _ficaram(arvore);
    if (alvos.isEmpty) return null;
    SessaoDeTreino de(LinhaDoEstudo comeco) => SessaoDeTreino(
      arvore,
      cor,
      comeco: comeco,
      alvos: alvos,
      tamanho: tamanho,
      sorteio: sorteio,
    );
    var nova = de(comeco);
    if (nova.pendentes < alvos.length) nova = de(LinhaDoEstudo.inicial);
    return RodadaDoTreino(nova, tipo: tipo, rotulo: rotulo, anterior: saiuDe);
  }
}
