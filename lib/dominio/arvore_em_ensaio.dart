/// A árvore como ela vai ficar (R09b), sem gravar: para saber antes o que um
/// lance guardado traz junto e o que uma troca apaga.
library;

import 'dart:math' as math;

import 'arvore.dart';
import 'consulta_da_base.dart';
import 'plano.dart' show vezDaCor;
import 'repertorio.dart';

extension ArvoreEmEnsaio on ArvoreDoRepertorio {
  /// O lance [uci] que sai da posição [origem]; nulo se não está guardado.
  LanceDaArvore? lanceGuardado(String origem, String uci) {
    final posicao = posicaoDaChaveGuardada(origem);
    return posicao == null
        ? null
        : lancesDe(posicao).where((l) => l.uci == uci).firstOrNull;
  }

  /// Os lances guardados da posição [chave], sem a espera.
  List<LanceDaArvore> guardadosEm(String chave) {
    final posicao = posicaoDaChaveGuardada(chave);
    return [
      if (posicao != null)
        for (final l in lancesDe(posicao))
          if (!l.ehEspera) l,
    ];
  }

  /// O lance é de quem joga de [cor]; uma espera não é de ninguém.
  bool ehDaCor(LanceDaArvore lance, CorDoRepertorio cor) =>
      !lance.ehEspera && vezDaCor(posicaoPorId(lance.dePosicaoId)!.chave, cor);

  /// Com os [novos] que faltam, na ordem, depois dos guardados. Os de antes
  /// ficam com o id deles; os novos têm ids negativos. Lance que repete uma
  /// posição: StateError, como na gravação.
  ArvoreDoRepertorio comLances(Iterable<LanceDaMontagem> novos) {
    var arvore = this;
    for (final novo in novos) {
      if (arvore.lanceGuardado(novo.origem, novo.uci) != null) continue;
      if (arvore.fechaCirculo(novo.origem, novo.destino)) {
        throw StateError('o lance ${novo.san} repete uma posição');
      }
      arvore = arvore._com(novo);
    }
    return arvore;
  }

  ArvoreDoRepertorio _com(LanceDaMontagem novo) {
    var ultimo = [
      ...posicoes.map((p) => p.id),
      ...lances.map((l) => l.id),
    ].fold(0, math.min);
    final novas = <PosicaoDaArvore>[];
    int idDe(String chave) {
      if (posicaoDaChaveGuardada(chave) case final guardada?) {
        return guardada.id;
      }
      novas.add(PosicaoDaArvore(id: --ultimo, chave: chave));
      return ultimo;
    }

    final de = idDe(novo.origem);
    final para = idDe(novo.destino);
    final daPosicao = posicaoPorId(de);
    final ordens = daPosicao == null
        ? const <int>[]
        : lancesDe(daPosicao).map((l) => l.ordem);
    return ArvoreDoRepertorio(
      [...posicoes, ...novas],
      [
        ...lances,
        LanceDaArvore(
          id: --ultimo,
          dePosicaoId: de,
          paraPosicaoId: para,
          uci: novo.uci,
          san: novo.san,
          ordem: ordens.fold(0, math.max) + 1,
        ),
      ],
    );
  }
}
