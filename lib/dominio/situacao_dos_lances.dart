/// O que a pessoa já respondeu num repertório (T08): os alvos de "A rever" e
/// "Novos", na folha "Treinar".
library;

import 'arvore.dart';
import 'treino.dart';

class SituacaoDosLances {
  /// [ultimas]: a última resposta de cada lance já respondido, pelo id dele,
  /// também a das repetições (a regra do cartão).
  const SituacaoDosLances(this.ultimas);

  final Map<int, ResultadoDoLance> ultimas;

  /// Os lances cuja última resposta não foi certa.
  Set<int> get aRever => {
    for (final MapEntry(:key, :value) in ultimas.entries)
      if (value != ResultadoDoLance.certo) key,
  };

  /// Os lances da [arvore] nunca respondidos. Vão junto os do adversário, que
  /// a sessão ignora.
  Set<int> novos(ArvoreDoRepertorio arvore) => {
    for (final l in arvore.lances)
      if (!ultimas.containsKey(l.id)) l.id,
  };
}
