/// O que a pessoa já respondeu num repertório (T08, T07): os alvos da "Revisão
/// do dia" e dos "Novos", na folha "Treinar".
library;

import 'arvore.dart';
import 'datas_do_treino.dart';
import 'revisao_do_dia.dart';

class SituacaoDosLances {
  /// [prazos]: o de cada lance já respondido, pelo id dele, também nas
  /// repetições.
  const SituacaoDosLances(this.prazos);

  final Map<int, PrazoDoLance> prazos;

  /// Os lances da revisão, vista de [agora].
  Set<int> naRevisao(DateTime agora) {
    final hoje = numeroDoDia(agora);
    return {
      for (final MapEntry(:key, :value) in prazos.entries)
        if (value.diasAte(hoje) == 0) key,
    };
  }

  /// Os lances cuja última resposta não foi certa.
  Set<int> get aRever => {
    for (final MapEntry(:key, :value) in prazos.entries)
      if (value.degrau == null) key,
  };

  PrazosJuntos get prazosJuntos {
    final juntos = <PrazoDoLance, int>{};
    for (final prazo in prazos.values) {
      juntos[prazo] = (juntos[prazo] ?? 0) + 1;
    }
    return juntos;
  }

  /// Os lances da [arvore] nunca respondidos. Vão junto os do adversário, que
  /// a sessão ignora.
  Set<int> novos(ArvoreDoRepertorio arvore) => {
    for (final l in arvore.lances)
      if (!prazos.containsKey(l.id)) l.id,
  };
}
