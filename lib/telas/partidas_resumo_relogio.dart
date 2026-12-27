import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dominio/analise_das_partidas.dart';
import '../dominio/relogio_das_partidas.dart';
import '../l10n/app_localizations.dart';
import 'partidas_pecas.dart';
import 'partidas_textos.dart';

/// RELÓGIO, no resumo (C02a): a frase e os pares "você" e "eles".
class CartaoDoRelogio extends StatelessWidget {
  const CartaoDoRelogio(this.relogio, {super.key});

  final RelogioDasPartidas relogio;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    String segundos(double s) => textos.tempoEmSegundos(umaCasa(s));
    // Os dois pares de tempo na mesma escala.
    final maior = [
      relogio.porLance,
      relogio.noComeco,
    ].nonNulls.expand((p) => [p.eu, p.eles]).fold<double>(0, math.max);
    return CartaoDasPartidas(
      key: const Key('cartao-do-relogio'),
      titulo: textos.partidasRelogio,
      children: [
        Text(
          fraseDoRelogio(textos, relogio),
          key: const Key('frase-do-relogio'),
          style: const TextStyle(fontSize: 15),
        ),
        if (relogio.noTempo case final par?)
          ..._par(
            context,
            textos.noTempoEmCada100,
            par,
            math.max(par.eu, par.eles),
            (n) => '${n.round()}',
          ),
        if (relogio.porLance case final par?)
          ..._par(context, textos.tempoPorLance, par, maior, segundos),
        if (relogio.noComeco case final par?)
          ..._par(context, textos.tempoNosPrimeiros, par, maior, segundos),
      ],
    );
  }

  List<Widget> _par(
    BuildContext context,
    String titulo,
    ParDoRelogio par,
    double maior,
    String Function(double) numero,
  ) {
    final textos = AppLocalizations.of(context);
    return [
      const SizedBox(height: 12),
      Text(titulo, style: const TextStyle(fontSize: 13.5)),
      for (final (rotulo, valor, cor) in [
        (textos.relogioVoce, par.eu, null),
        (textos.relogioEles, par.eles, corDoEmpate(context)),
      ])
        LinhaComBarra(
          rotulo: rotulo,
          larguraDoRotulo: 30,
          parte: maior == 0 ? 0 : valor / maior,
          numero: numero(valor),
          cor: cor,
        ),
    ];
  }
}

/// COMO VOCÊ PERDEU, no resumo (C02a), do maior ao menor.
class CartaoDasDerrotas extends StatelessWidget {
  const CartaoDasDerrotas(this.comoPerdeu, {super.key});

  final List<DerrotasDoFim> comoPerdeu;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return CartaoDasPartidas(
      key: const Key('cartao-das-derrotas'),
      titulo: textos.comoVocePerdeu,
      children: [
        for (final (:fim, :derrotas) in comoPerdeu)
          LinhaComBarra(
            rotulo: nomeDoFim(textos, fim),
            larguraDoRotulo: 100,
            parte: derrotas / comoPerdeu.first.derrotas,
            numero: '$derrotas',
          ),
      ],
    );
  }
}
