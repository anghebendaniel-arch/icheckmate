/// Como a pessoa e os adversários usam o relógio (C02a).
library;

import 'partida_online.dart';
import 'repertorio.dart';

/// "Nos 10 primeiros": do 2º ao 10º, porque o 1º lance não conta.
const lancesDoComeco = 10;

/// Com menos derrotas que isto de um dos lados, as derrotas no tempo não se
/// comparam.
const derrotasParaComparar = 20;

/// Um número da pessoa e o mesmo dos adversários.
typedef ParDoRelogio = ({double eu, double eles});

class RelogioDasPartidas {
  const RelogioDasPartidas({
    required this.derrotas,
    required this.derrotasNoTempo,
    required this.noTempo,
    required this.porLance,
    required this.noComeco,
  });

  factory RelogioDasPartidas.de(Iterable<PartidaOnline> partidas) {
    int com(ResultadoDaPartida resultado, {bool soNoTempo = false}) => partidas
        .where(
          (p) =>
              p.resultado == resultado &&
              (!soNoTempo || p.fim == FimDaPartida.tempo),
        )
        .length;
    final derrotas = com(ResultadoDaPartida.derrota);
    final noTempo = com(ResultadoDaPartida.derrota, soNoTempo: true);
    final vitorias = com(ResultadoDaPartida.vitoria);
    final delesNoTempo = com(ResultadoDaPartida.vitoria, soNoTempo: true);

    final meus = _Tempos();
    final deles = _Tempos();
    for (final p in partidas) {
      final brancas = p.cor == CorDoRepertorio.brancas;
      meus.somar(p, brancas ? 0 : 1, berserk: p.meuBerserk);
      deles.somar(p, brancas ? 1 : 0, berserk: p.berserkDele);
    }
    return RelogioDasPartidas(
      derrotas: derrotas,
      derrotasNoTempo: noTempo,
      noTempo:
          derrotas < derrotasParaComparar || vitorias < derrotasParaComparar
          ? null
          : (eu: 100 * noTempo / derrotas, eles: 100 * delesNoTempo / vitorias),
      porLance: _par(meus.media, deles.media),
      noComeco: _par(meus.mediaDoComeco, deles.mediaDoComeco),
    );
  }

  final int derrotas;
  final int derrotasNoTempo;

  /// Derrotas no tempo em cada 100 derrotas; nulo com poucas.
  final ParDoRelogio? noTempo;

  /// Segundos por lance; nulos sem relógio.
  final ParDoRelogio? porLance;
  final ParDoRelogio? noComeco;

  static ParDoRelogio? _par(double? eu, double? eles) =>
      eu == null || eles == null ? null : (eu: eu, eles: eles);

  /// "1 em cada N derrotas" foi no tempo, arredondado; nulo fora de 2 a 10,
  /// quando a frase dá os dois números.
  int? get umaEmCada {
    if (derrotasNoTempo == 0 || derrotasNoTempo * 2 > derrotas) return null;
    final cada = (derrotas / derrotasNoTempo).round();
    return cada <= 10 ? cada : null;
  }
}

/// A soma dos tempos de um lado, em centésimos.
class _Tempos {
  int _soma = 0;
  int _lances = 0;
  int _somaDoComeco = 0;
  int _lancesDoComeco = 0;

  double? get media => _lances == 0 ? null : _soma / _lances / 100;
  double? get mediaDoComeco =>
      _lancesDoComeco == 0 ? null : _somaDoComeco / _lancesDoComeco / 100;

  /// [primeiro]: 0 para as brancas, 1 para as pretas. Quem entra em berserk, no
  /// Lichess, perde o acréscimo.
  void somar(PartidaOnline p, int primeiro, {required bool berserk}) {
    final acrescimo = berserk ? 0 : p.acrescimo * 100;
    for (var i = primeiro + 2; i < p.relogios.length; i += 2) {
      final gasto = p.relogios[i - 2] - p.relogios[i] + acrescimo;
      final tempo = gasto < 0 ? 0 : gasto;
      _soma += tempo;
      _lances++;
      if (i ~/ 2 < lancesDoComeco) {
        _somaDoComeco += tempo;
        _lancesDoComeco++;
      }
    }
  }
}
