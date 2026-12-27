import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas_das_partidas.dart';
import '../l10n/app_localizations.dart';
import 'partidas_pecas.dart';
import 'partidas_textos.dart';

/// TEORIA, numa abertura (C02a): a média, as barras dos meses e quem sai
/// primeiro.
class CartaoDaTeoria extends StatelessWidget {
  const CartaoDaTeoria(this.teoria, {super.key});

  final TeoriaDaAbertura teoria;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return CartaoDasPartidas(
      key: const Key('cartao-da-teoria'),
      titulo: textos.partidasTeoria,
      children: [
        Row(
          children: [
            Text(
              umaCasa(teoria.lances),
              key: const Key('lances-de-teoria'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(textos.lancesDeTeoria, style: estiloMiudo(context)),
            ),
          ],
        ),
        if (teoria.meses.isNotEmpty) ...[
          const SizedBox(height: 12),
          _barras(context, textos),
        ],
        const Divider(height: 24),
        Text(
          textos.quemSaiPrimeiro(
            textos.contagemDePartidas(teoria.eu),
            teoria.ele,
          ),
          key: const Key('quem-sai-primeiro'),
          style: const TextStyle(fontSize: 14),
        ),
      ],
    );
  }

  Widget _barras(BuildContext context, AppLocalizations textos) {
    const altura = 56.0;
    final maior = teoria.meses.map((m) => m.lances).reduce(math.max);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final mes in teoria.meses)
          Expanded(
            child: Column(
              children: [
                Text(umaCasa(mes.lances), style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 2),
                Container(
                  height: maior == 0
                      ? 2
                      : math.max(2, altura * mes.lances / maior),
                  width: 26,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  textos.mesCurto('m${mes.mes}'),
                  style: estiloMiudo(context).copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
