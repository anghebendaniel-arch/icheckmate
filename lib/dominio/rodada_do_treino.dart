/// Uma rodada do treino na tela (T01b): a sessão, o tipo dela, por onde se
/// chegou a cada resposta e de que fim ela saiu ("Repetir os N", "Continuar" ou
/// o ramo mais fraco). O fim e a lista: treino_feito.dart.
library;

import 'dart:math';

import 'package:dartchess/dartchess.dart';

import 'arvore.dart';
import 'consulta_da_base.dart';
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
    SessaoDeTreino sessao, {
    required this.tipo,
    String? rotulo,
    this.anterior,
  }) : _sessao = sessao,
       comeco = sessao.linha,
       rotulo = rotulo ?? desdeDoComeco(sessao.linha);

  /// Em pausa, pode ser trocada por outra que segue o mesmo treino
  /// ([seguirEm], [continuar]).
  SessaoDeTreino get sessao => _sessao;
  SessaoDeTreino _sessao;
  final TipoDeTreino tipo;
  final String? rotulo;
  final RodadaDoTreino? anterior;

  /// É a Revisão do dia, ou saiu do fim de uma (T07).
  bool get saiuDaRevisao =>
      tipo == TipoDeTreino.revisaoDoDia || (anterior?.saiuDaRevisao ?? false);

  /// O nome da variante de Aprender (R14c): o rótulo do treino dela, também na
  /// repetição que saiu dele, que não grava rótulo.
  String? get nomeDaVariante => switch (tipo) {
    TipoDeTreino.variante => rotulo,
    TipoDeTreino.repeticao => anterior?.nomeDaVariante,
    _ => null,
  };

  /// De onde a sessão partiu.
  final LinhaDoEstudo comeco;

  final _respostas = <RespostaNaLinha>[];

  /// Os lances que saíram da conta deste treino porque um treino de depois os
  /// respondeu (T16b): um treino de antes também não os pede mais.
  final _descontados = <int>{};

  /// O "Rever no fim" (T22) da pergunta aberta: o último lance marcado nela.
  LanceDaMontagem? get marcaAberta => _marcaAberta;
  LanceDaMontagem? _marcaAberta;

  /// Os das perguntas já respondidas, pelo id do lance que as respondeu.
  final _marcas = <int, LanceDaMontagem>{};

  /// Marca [lance] na pergunta aberta, no lugar do que já estivesse marcado; se
  /// é ele, desmarca.
  void marcarOuDesmarcar(LanceDaMontagem lance) =>
      _marcaAberta = _marcaAberta == lance ? null : lance;

  @override
  LanceDaMontagem? marcaDe(int lanceId) => _marcas[lanceId];

  /// Em pausa, segue em [nova]; a marca some com a pergunta dela.
  void _seguirNa(SessaoDeTreino nova) {
    _sessao = nova;
    if (nova.vez is! SuaVez ||
        nova.linha.chaveAtual(nova.arvore) != _marcaAberta?.origem) {
      _marcaAberta = null;
    }
  }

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
      if (_marcaAberta case final marca?) {
        _marcas[retorno.resposta.lance.id] = marca;
        _marcaAberta = null;
      }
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

  /// O repertório mudou (T16b): esta rodada e as de cujos fins ela saiu seguem
  /// na [arvore] de agora. Só as que estão em pausa trocam de sessão: a que
  /// acabou, também pelo tamanho, fica com a dela, e o que o tamanho deixou para
  /// depois já é filtrado pela árvore ([_ficaram]).
  void seguirEm(ArvoreDoRepertorio arvore, {Random? sorteio}) {
    for (RodadaDoTreino? r = this; r != null; r = r.anterior) {
      if (!r.numeros.interrompido) continue;
      r._seguirNa(r._sessao.seguindoEm(arvore, sorteio: sorteio));
    }
  }

  /// O "Continuar" no fim desta rodada; nulo se não há o que continuar. Em
  /// pausa, é ela mesma. Completa: dela para trás, o 1º treino em que ainda
  /// falta algo que nenhum treino depois dele respondeu, como o de onde saiu a
  /// repetição ou o ramo mais fraco. A [arvore] é a do último [seguirEm].
  ParaContinuar? paraContinuar(ArvoreDoRepertorio arvore) =>
      _oQueContinuar(arvore)?.oque;

  /// [sessao]: a do treino sem os [respondidos] pelos de depois; a mesma, se
  /// ele não está em pausa.
  ({ParaContinuar oque, SessaoDeTreino sessao, Set<int> respondidos})?
  _oQueContinuar(ArvoreDoRepertorio arvore) {
    final respondidos = <int>{};
    for (RodadaDoTreino? r = this; r != null; r = r.anterior) {
      final sessao = r.numeros.interrompido
          ? r._sessao.seguindoEm(r._sessao.arvore, semOs: respondidos)
          : r._sessao;
      // O desconto pode acabar a pausa: a linha era a última do tamanho.
      final emPausa = sessao.faltam > 0;
      final faltam = emPausa
          ? sessao.faltam
          : _ficaram(sessao, arvore).difference(respondidos).length;
      if (faltam > 0) {
        return (
          oque: (treino: r, faltam: faltam, outroTreino: !emPausa),
          sessao: sessao,
          respondidos: respondidos,
        );
      }
      respondidos
        ..addAll(r._descontados)
        ..addAll(sessao.respostas.map((x) => x.lance.id));
    }
    return null;
  }

  /// A rodada que o "Continuar" deste fim abre: a que está em pausa, sem os
  /// lances que os treinos de depois já responderam, ou o [outroTreino]. Nula
  /// se não há o que continuar.
  RodadaDoTreino? continuar(
    ArvoreDoRepertorio arvore, {
    int? tamanho,
    Random? sorteio,
  }) {
    final continuar = _oQueContinuar(arvore);
    if (continuar == null) return null;
    final (:oque, :sessao, :respondidos) = continuar;
    final treino = oque.treino
      .._seguirNa(sessao)
      .._descontados.addAll(respondidos);
    if (!oque.outroTreino) return treino;
    return treino.outroTreino(
      arvore,
      saiuDe: this,
      tamanho: tamanho,
      sorteio: sorteio,
    );
  }

  /// Os que o tamanho deixou para depois em [sessao] e que ainda se alcançam na
  /// [arvore].
  static Set<int> _ficaram(SessaoDeTreino sessao, ArvoreDoRepertorio arvore) =>
      {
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
    final alvos = _ficaram(sessao, arvore).difference(_descontados);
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
