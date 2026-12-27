/// Vitórias, empates e derrotas de um grupo de partidas (C02a), e o que eles
/// dizem.
library;

import 'dart:math' as math;

import 'partida_online.dart';

class Placar {
  const Placar({this.vitorias = 0, this.empates = 0, this.derrotas = 0});

  factory Placar.de(Iterable<PartidaOnline> partidas) {
    int com(ResultadoDaPartida r) =>
        partidas.where((p) => p.resultado == r).length;
    return Placar(
      vitorias: com(ResultadoDaPartida.vitoria),
      empates: com(ResultadoDaPartida.empate),
      derrotas: com(ResultadoDaPartida.derrota),
    );
  }

  final int vitorias;
  final int empates;
  final int derrotas;

  int get partidas => vitorias + empates + derrotas;

  /// De 0 a 1; nulo sem partidas. Só se arredonda na tela.
  double? get pontos =>
      partidas == 0 ? null : (vitorias + empates / 2) / partidas;
}

/// Os pontos de uma abertura contra a média da pessoa com aquela cor.
enum Veredito { poucas, naMedia, acima, abaixo }

/// Com menos partidas que isto, não se diz nada.
const partidasParaOVeredito = 30;

/// Até 98 ÷ √n pontos de diferença (o erro de 95% com n partidas), está na
/// média.
Veredito vereditoDe(Placar placar, double media) {
  final n = placar.partidas;
  if (n < partidasParaOVeredito) return Veredito.poucas;
  final diferenca = (placar.pontos! - media) * 100;
  // A folga é só para a conta em ponto flutuante não errar a borda.
  if (diferenca.abs() <= 98 / math.sqrt(n) + 1e-9) return Veredito.naMedia;
  return diferenca > 0 ? Veredito.acima : Veredito.abaixo;
}
