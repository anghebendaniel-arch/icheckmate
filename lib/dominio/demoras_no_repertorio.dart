/// Onde a pessoa jogou o lance do repertório, mas pensou muito mais que o normal
/// dela (C03).
library;

import 'dart:math' as math;

import 'consulta_da_base.dart';
import 'grupos_das_saidas.dart';
import 'partida_online.dart';
import 'tempos_do_relogio.dart';

/// Um ritmo com menos lances no repertório não tem um normal.
const lancesParaONormal = 20;

/// A demora começa aqui, em centésimos.
const demoraMinima = 500;

/// Quantas vezes o normal.
const vezesONormal = 3;

/// Na divisão, o normal vale pelo menos isto, em centésimos: o lance antecipado
/// não gasta tempo, e a mediana de um ritmo pode ser 0.
const menorNormalNaConta = 10;

/// Um lance da pessoa que estava no repertório, na posição em que ela o jogou.
class LanceNoRepertorio {
  const LanceNoRepertorio({
    required this.partida,
    required this.repertorioId,
    required this.indice,
    required this.lance,
    required this.linha,
    required this.linhaJogada,
  });

  final PartidaOnline partida;
  final int repertorioId;

  /// Na partida, contado de 0.
  final int indice;
  final LanceDaMontagem lance;

  /// Até a posição dele; ver `SaidaDaPartida.linhaJogada`.
  final List<LanceDaMontagem> linha;
  final bool linhaJogada;
}

/// Os [acertos] vêm das partidas mais novas para as mais velhas, um por posição
/// de cada partida.
List<Demorou> demorasDe(Iterable<LanceNoRepertorio> acertos) {
  final comTempo = [
    for (final a in acertos)
      if (tempoDoLance(a.partida, a.indice) case final tempo?)
        (acerto: a, tempo: tempo),
  ];
  final porRitmo = <RitmoDaPartida, List<int>>{};
  for (final (:acerto, :tempo) in comTempo) {
    porRitmo.putIfAbsent(acerto.partida.ritmo, () => []).add(tempo);
  }
  final normais = {
    for (final MapEntry(key: ritmo, value: tempos) in porRitmo.entries)
      if (tempos.length >= lancesParaONormal) ritmo: mediana(tempos),
  };
  final grupos = <String, List<({LanceNoRepertorio acerto, int tempo})>>{};
  for (final este in comTempo) {
    if (!normais.containsKey(este.acerto.partida.ritmo)) continue;
    final chave = '${este.acerto.repertorioId}|${este.acerto.lance.origem}';
    grupos.putIfAbsent(chave, () => []).add(este);
  }
  return [
    for (final grupo in grupos.values)
      if (grupo.length >= partidasParaRepetir) ?_demora(grupo, normais),
  ]..sort(maisPartidas);
}

Demorou? _demora(
  List<({LanceNoRepertorio acerto, int tempo})> grupo,
  Map<RitmoDaPartida, double> normais,
) {
  double normalDe(LanceNoRepertorio a) => normais[a.partida.ritmo]!;
  final tempo = mediana(grupo.map((g) => g.tempo));
  final vezes = mediana(
    grupo.map(
      (g) => g.tempo / math.max(menorNormalNaConta, normalDe(g.acerto)),
    ),
  );
  if (tempo < demoraMinima || vezes < vezesONormal) return null;
  final primeiro = grupo.first.acerto;
  final ritmo = _maisComum(grupo.map((g) => g.acerto.partida.ritmo));
  return Demorou(
    repertorioId: primeiro.repertorioId,
    linha:
        linhaMaisRepetida([
          for (final (:acerto, tempo: _) in grupo)
            if (acerto.linhaJogada) acerto.linha,
        ]) ??
        primeiro.linha,
    partidas: [for (final g in grupo) g.acerto.partida],
    chave: primeiro.lance.origem,
    jogados: {for (final g in grupo) g.acerto.lance.uci},
    tempos: [for (final g in grupo) g.tempo],
    tempo: tempo,
    ritmo: ritmo,
    normal: normais[ritmo]!,
  );
}

/// Empate: o da partida mais nova.
RitmoDaPartida _maisComum(Iterable<RitmoDaPartida> ritmos) {
  final vezes = <RitmoDaPartida, int>{};
  for (final r in ritmos) {
    vezes[r] = (vezes[r] ?? 0) + 1;
  }
  return vezes.entries.reduce((a, b) => b.value > a.value ? b : a).key;
}
