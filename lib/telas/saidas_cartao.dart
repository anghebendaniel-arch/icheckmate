import 'package:material_ui/material_ui.dart';

import '../app/comparacao_das_partidas.dart';
import '../dominio/saidas_do_repertorio.dart';
import '../l10n/app_localizations.dart';
import 'partidas_pecas.dart';
import 'partidas_textos.dart';
import 'saidas_pecas.dart';

/// SEU REPERTÓRIO NAS PARTIDAS, no resumo (C03): quem saiu primeiro, e o caminho
/// para as posições.
class CartaoDoRepertorioNasPartidas extends StatelessWidget {
  const CartaoDoRepertorioNasPartidas({
    super.key,
    required this.retrato,
    required this.aoVerPosicoes,
    required this.aoVerDemoras,
    required this.aoVerAberturas,
  });

  /// Nulo até a primeira comparação chegar.
  final RetratoDaComparacao? retrato;
  final VoidCallback aoVerPosicoes;
  final VoidCallback aoVerDemoras;

  /// Nula sem a base de aberturas.
  final VoidCallback? aoVerAberturas;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return CartaoDasPartidas(
      key: const Key('cartao-do-repertorio'),
      titulo: textos.repertorioNasPartidas,
      children: switch (retrato?.comparacao) {
        null => [
          Text(
            textos.comparandoComOsRepertorios,
            key: const Key('comparando'),
            style: estiloMiudo(context),
          ),
        ],
        final c when c.saidas.isEmpty => _semNenhuma(textos),
        final c => _numeros(context, textos, c),
      },
    );
  }

  List<Widget> _semNenhuma(AppLocalizations textos) => [
    Text(
      textos.nenhumaPassou,
      key: const Key('nenhuma-passou'),
      style: const TextStyle(fontSize: 15),
    ),
    if (aoVerAberturas case final aoVer?)
      _aDireita(
        OutlinedButton(
          key: const Key('ver-as-aberturas'),
          onPressed: aoVer,
          child: Text(textos.verAsAberturas),
        ),
      ),
  ];

  List<Widget> _numeros(
    BuildContext context,
    AppLocalizations textos,
    ComparacaoDasPartidas c,
  ) => [
    Text(
      textos.partidasPassaram(c.saidas.length),
      key: const Key('quantas-passaram'),
      style: const TextStyle(fontSize: 15),
    ),
    const SizedBox(height: 8),
    BarraDePartes([
      for (final quem in QuemSaiu.values)
        (c.quantas(quem), corDeQuemSaiu(context, quem)),
    ]),
    const SizedBox(height: 6),
    for (final quem in QuemSaiu.values)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            QuadradinhoDaCor(corDeQuemSaiu(context, quem)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(switch (quem) {
                QuemSaiu.voce => textos.saiuVoce,
                QuemSaiu.adversario => textos.saiuAdversario,
                QuemSaiu.ninguem => textos.saiuNinguem,
              }, style: estiloMiudo(context)),
            ),
            const SizedBox(width: 8),
            Text(
              c.quantas(quem).toString(),
              key: Key('saiu-${quem.name}'),
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    if (c.quantas(QuemSaiu.ninguem) < c.saidas.length)
      _aDireita(
        FilledButton(
          key: const Key('ver-as-posicoes'),
          onPressed: aoVerPosicoes,
          child: Text(textos.verAsPosicoes),
        ),
      ),
    if (c.demoras.isNotEmpty)
      LinhaComIcone(
        key: const Key('ver-demoras'),
        icone: Icons.hourglass_empty,
        titulo: textos.acertouMasDemorou,
        embaixo: textos.emPosicoesDoRepertorio(c.demoras.length),
        aoTocar: aoVerDemoras,
      ),
  ];

  Widget _aDireita(Widget botao) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Align(alignment: Alignment.centerRight, child: botao),
  );
}
