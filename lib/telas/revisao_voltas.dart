import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../dominio/revisao_do_dia.dart';
import '../l10n/app_localizations.dart';
import 'icone_do_treino.dart';
import 'revisao_textos.dart';

/// "Quando estes lances voltam", no fim da Revisão do dia (T07): uma coluna por
/// dia com algum lance.
class QuadroDasVoltas extends StatelessWidget {
  const QuadroDasVoltas({super.key, required this.colunas});

  static const _maisAlta = 44.0;
  static const _maisBaixa = 4.0;

  /// Nunca vazias.
  final List<ColunaDaVolta> colunas;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final maior = colunas.map((c) => c.quantos).reduce(max);
    return Container(
      key: const Key('fim-voltas'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cores.surfaceContainerLow,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            textos.quandoEstesLancesVoltam,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: cores.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          Semantics(
            container: true,
            label: [
              for (final c in colunas)
                textos.colunaDaVolta(
                  textos.contagemDeLances(c.quantos),
                  diaDaVolta(textos, c),
                ),
            ].join('. '),
            // As barras alinhadas embaixo, e os dias, que podem quebrar a
            // linha, em cima.
            child: ExcludeSemantics(
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final c in colunas)
                        Expanded(child: _barra(context, c, maior)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final c in colunas)
                        Expanded(
                          child: Text(
                            diaDaVolta(textos, c),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: cores.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _barra(BuildContext context, ColunaDaVolta coluna, int maior) {
    final cores = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          coluna.quantos.toString(),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: cores.onSurface,
          ),
        ),
        const SizedBox(height: 3),
        Container(
          width: 26,
          height: max(_maisBaixa, _maisAlta * coluna.quantos / maior),
          decoration: BoxDecoration(
            color: coluna.dias == 0 ? corDeARever(context) : cores.primary,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
          ),
        ),
      ],
    );
  }
}
