/// Quanto durou cada lance de uma partida online (C02a, C03).
library;

import 'dart:math' as math;

import 'partida_online.dart';
import 'repertorio.dart';

/// O tempo do lance de índice [i], em centésimos de segundo. Nulo no 1º lance de
/// cada lado, que não conta, e sem relógio. Quem entra em berserk, no Lichess,
/// perde o acréscimo.
int? tempoDoLance(PartidaOnline p, int i) {
  if (i < 2 || i >= p.relogios.length) return null;
  final daPessoa = i.isEven == (p.cor == CorDoRepertorio.brancas);
  final berserk = daPessoa ? p.meuBerserk : p.berserkDele;
  final acrescimo = berserk ? 0 : p.acrescimo * 100;
  return math.max(0, p.relogios[i - 2] - p.relogios[i] + acrescimo);
}

/// Com um número par de [valores], a média dos dois do meio. Não vazia.
double mediana(Iterable<num> valores) {
  final ordem = valores.toList()..sort();
  final meio = ordem.length ~/ 2;
  return ordem.length.isOdd
      ? ordem[meio].toDouble()
      : (ordem[meio - 1] + ordem[meio]) / 2;
}
