import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dominio/leitura_da_analise.dart';
import '../dominio/medidas_da_partida.dart';
import '../l10n/app_localizations.dart';
import 'analise_linha.dart';
import 'analise_textos.dart';
import 'partidas_pecas.dart';

/// CONTRA GENTE DO SEU RATING, na análise completa (C02b2): as medidas que não
/// dizem nível, com o traço do normal na barra.
class CartaoDosNormais extends StatelessWidget {
  const CartaoDosNormais({
    super.key,
    required this.leitura,
    required this.aoAbrir,
  });

  final LeituraDaAnalise leitura;
  final void Function(MedidaDaPartida) aoAbrir;

  static const _medidas = [
    MedidaDaPartida.meioJogo,
    MedidaDaPartida.finalDaPartida,
    MedidaDaPartida.punir,
    MedidaDaPartida.converter,
    MedidaDaPartida.salvar,
    MedidaDaPartida.relogio,
  ];

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return CartaoDasPartidas(
      key: const Key('cartao-dos-normais'),
      titulo: textos.contraSeuRatingTitulo,
      children: [
        for (final medida in _medidas)
          _linha(context, textos, leitura.medidas[medida]!),
        if (leitura.tabela != null) ...[
          const SizedBox(height: 8),
          ItemDaLegenda(
            sinal: Container(
              width: 2,
              height: 14,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            texto: textos.legendaDoNormal,
          ),
        ],
      ],
    );
  }

  Widget _linha(
    BuildContext context,
    AppLocalizations textos,
    MedidaLida lida,
  ) {
    final taxa = lida.total.taxa;
    // As de erros e a do relógio são pequenas: a barra vai até o dobro da maior.
    final ate = sempreInteira(lida.medida)
        ? 1.0
        : 2 * math.max(taxa ?? 0, lida.normal ?? 0);
    double parte(double valor) => ate == 0 ? 0 : valor / ate;
    return LinhaDaMedida(
      key: Key('medida-${lida.medida.name}'),
      lida: lida,
      altura: 58,
      comoEsta: comoEstaDoNormal(textos, lida.comparacao),
      barra: taxa == null
          ? null
          : BarraDeParte(
              parte: parte(taxa),
              altura: 7,
              cor: corDaComparacao(context, lida.comparacao),
              marca: switch (lida.normal) {
                final normal? => parte(normal),
                null => null,
              },
            ),
      aoTocar: () => aoAbrir(lida.medida),
    );
  }
}
