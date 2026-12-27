/// Tudo o que as telas de "Minhas partidas" mostram (C02a), calculado uma vez
/// por conjunto de partidas. Só dados: atravessa de um isolate para outro.
library;

import 'aberturas.dart';
import 'aberturas_das_partidas.dart';
import 'base_de_lances.dart';
import 'partida_online.dart';
import 'placar.dart';
import 'relogio_das_partidas.dart';
import 'repertorio.dart';

/// Quantas derrotas acabaram de cada jeito.
typedef DerrotasDoFim = ({FimDaPartida fim, int derrotas});

/// As [partidas], da mais nova para a mais velha. Base nula: não abriu, e o que
/// depende dela não aparece.
typedef PedidoDaAnalise = ({
  List<PartidaOnline> partidas,
  BaseDeAberturas? aberturas,
  BaseDeLances? lances,
});

class AnaliseDasPartidas {
  const AnaliseDasPartidas._({
    required this.geral,
    required this.porCor,
    required this.relogio,
    required this.comoPerdeu,
    required this.aberturas,
    required this.comTeoria,
  });

  final Placar geral;
  final Map<CorDoRepertorio, Placar> porCor;
  final RelogioDasPartidas relogio;

  /// Do maior ao menor, sem os zerados.
  final List<DerrotasDoFim> comoPerdeu;

  /// Nulas sem a base de aberturas.
  final Map<CorDoRepertorio, AberturasDaCor>? aberturas;

  /// A base de lances abriu.
  final bool comTeoria;
}

/// Roda fora da linha da tela.
AnaliseDasPartidas analisarPartidas(PedidoDaAnalise pedido) {
  final (:partidas, aberturas: base, :lances) = pedido;
  Iterable<PartidaOnline> de(CorDoRepertorio cor) =>
      partidas.where((p) => p.cor == cor);
  int perdidasPor(FimDaPartida fim) => partidas
      .where((p) => p.resultado == ResultadoDaPartida.derrota && p.fim == fim)
      .length;
  final comoPerdeu = [
    for (final fim in FimDaPartida.values)
      if (perdidasPor(fim) case final derrotas when derrotas > 0)
        (fim: fim, derrotas: derrotas),
  ];
  return AnaliseDasPartidas._(
    geral: Placar.de(partidas),
    porCor: {for (final cor in CorDoRepertorio.values) cor: Placar.de(de(cor))},
    relogio: RelogioDasPartidas.de(partidas),
    comoPerdeu: _doMaior(comoPerdeu),
    aberturas: base == null
        ? null
        : {
            for (final cor in CorDoRepertorio.values)
              cor: AberturasDaCor.de(cor, de(cor), base, lances),
          },
    comTeoria: lances != null,
  );
}

/// Empate: a ordem do enum (o `sort` do Dart não a mantém sozinho).
List<DerrotasDoFim> _doMaior(List<DerrotasDoFim> lista) => lista
  ..sort((a, b) {
    final porDerrotas = b.derrotas.compareTo(a.derrotas);
    return porDerrotas != 0 ? porDerrotas : a.fim.index.compareTo(b.fim.index);
  });
