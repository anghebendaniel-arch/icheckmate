/// Uma rodada do treino na tela (T01b): a sessão, por onde se chegou a cada
/// resposta e de onde a repetição saiu. O fim e a lista: treino_feito.dart.
library;

import 'dart:math';

import 'package:dartchess/dartchess.dart';

import 'arvore.dart';
import 'linha_do_estudo.dart';
import 'repertorio.dart';
import 'treino.dart';
import 'treino_feito.dart';

class RodadaDoTreino extends TreinoFeito {
  /// [anterior]: a rodada de onde saiu a repetição; nula no 1º treino.
  RodadaDoTreino(this.sessao, {this.anterior}) : comeco = sessao.linha;

  final SessaoDeTreino sessao;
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
        final nova? => RodadaDoTreino(nova, anterior: this),
        null => null,
      };
}
