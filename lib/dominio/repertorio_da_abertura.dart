/// Qual repertório treina uma abertura das partidas online (C02a).
library;

import 'arvore.dart';
import 'repertorio.dart';

/// A [arvore] tem a posição de [chave] e algum lance da pessoa dela em diante.
bool treinaAPosicao(
  ArvoreDoRepertorio arvore,
  String chave,
  CorDoRepertorio cor,
) {
  final posicao = arvore.posicaoDaChaveGuardada(chave);
  if (posicao == null || !arvore.alcanca(posicao)) return false;
  final vez = cor == CorDoRepertorio.brancas ? 'w' : 'b';
  final vistas = <int>{posicao.id};
  final fila = [posicao];
  while (fila.isNotEmpty) {
    final atual = fila.removeLast();
    final daPessoa = atual.chave.split(' ')[1] == vez;
    for (final lance in arvore.lancesDe(atual)) {
      if (daPessoa && !lance.ehEspera) return true;
      if (vistas.add(lance.paraPosicaoId)) {
        fila.add(arvore.posicaoPorId(lance.paraPosicaoId)!);
      }
    }
  }
  return false;
}

/// O de mais posições entre os que treinam a posição de [chave]; empate, o mais
/// antigo. Nulo se nenhum treina.
Repertorio? repertorioDaAbertura(
  Map<Repertorio, ArvoreDoRepertorio> daCor,
  String chave,
) {
  final treinam = [
    for (final MapEntry(key: r, value: arvore) in daCor.entries)
      if (treinaAPosicao(arvore, chave, r.cor))
        (repertorio: r, posicoes: arvore.totalDePosicoes),
  ];
  if (treinam.isEmpty) return null;
  treinam.sort((a, b) {
    final porPosicoes = b.posicoes.compareTo(a.posicoes);
    if (porPosicoes != 0) return porPosicoes;
    final porData = a.repertorio.criadoEm.compareTo(b.repertorio.criadoEm);
    return porData != 0 ? porData : a.repertorio.id.compareTo(b.repertorio.id);
  });
  return treinam.first.repertorio;
}
