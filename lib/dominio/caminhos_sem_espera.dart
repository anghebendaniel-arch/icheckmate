/// A árvore sem os passos de plano (C03): só as posições a que se chega da
/// inicial jogando os dois lados, as únicas que uma partida pode ter.
library;

import 'dart:collection';

import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'comeco_da_montagem.dart';
import 'consulta_da_base.dart';

class CaminhosSemEspera {
  CaminhosSemEspera(this.arvore) {
    final raiz = arvore.raiz;
    if (raiz == null) return;
    _alcancadas.add(raiz.id);
    final fila = Queue<PosicaoDaArvore>.of([raiz]);
    while (fila.isNotEmpty) {
      for (final l in arvore.lancesDe(fila.removeFirst())) {
        if (l.ehEspera || !_alcancadas.add(l.paraPosicaoId)) continue;
        _chegouPor[l.paraPosicaoId] = l;
        fila.add(arvore.posicaoPorId(l.paraPosicaoId)!);
      }
    }
  }

  final ArvoreDoRepertorio arvore;
  final Set<int> _alcancadas = {};

  /// O lance pelo qual a busca em largura chegou a cada posição.
  final Map<int, LanceDaArvore> _chegouPor = {};

  bool alcanca(String chave) =>
      _alcancadas.contains(arvore.posicaoDaChaveGuardada(chave)?.id);

  /// O caminho com menos lances até a posição [chave] e, no empate, o de menor
  /// ordem de gravação; nulo se não há.
  List<LanceDaMontagem>? ate(String chave) {
    if (!alcanca(chave)) return null;
    final caminho = <LanceDaArvore>[];
    LanceDaArvore? por(int posicaoId) => _chegouPor[posicaoId];
    var lance = por(arvore.posicaoDaChaveGuardada(chave)!.id);
    while (lance != null) {
      caminho.add(lance);
      lance = por(lance.dePosicaoId);
    }
    return linhaDaArvore(arvore, caminho.reversed.toList());
  }
}

/// Os lances guardados da [linha], que sai da posição inicial, até o primeiro
/// que não está na árvore.
List<LanceDaArvore> guardadosDaLinha(
  ArvoreDoRepertorio arvore,
  List<LanceDaMontagem> linha,
) {
  final guardados = <LanceDaArvore>[];
  for (final l in linha) {
    final guardado = arvore.lanceGuardado(l.origem, l.uci);
    if (guardado == null) break;
    guardados.add(guardado);
  }
  return guardados;
}
