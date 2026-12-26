import 'package:material_ui/material_ui.dart';

import '../dominio/revisao_do_dia.dart';
import '../l10n/app_localizations.dart';
import 'icone_do_treino.dart';
import 'revisao_ajuda.dart';
import 'revisao_textos.dart';

/// A faixa "Revisão do dia" de Meus treinos (T07): a soma dos repertórios.
class FaixaDaRevisao extends StatelessWidget {
  const FaixaDaRevisao({
    super.key,
    required this.revisao,
    required this.repertorios,
    required this.aoTreinar,
  });

  final RevisaoDoDia revisao;

  /// Quantos têm lances para hoje.
  final int repertorios;
  final VoidCallback aoTreinar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final temLances = revisao.lances > 0;
    return Container(
      key: const Key('revisao-faixa'),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: temLances ? cores.secondaryContainer : cores.surfaceContainerLow,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
      ),
      child: Row(
        children: [
          Opacity(
            opacity: temLances ? 1 : 0.45,
            child: IconeDoTreino.revisao.comLado(44),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        temLances ? textos.revisaoDoDia : textos.revisaoEmDia,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: temLances
                              ? cores.onSecondaryContainer
                              : cores.onSurface,
                        ),
                      ),
                    ),
                    const BotaoDeAjudaDaRevisao(
                      key: Key('revisao-ajuda'),
                      lado: 32,
                    ),
                  ],
                ),
                Text(
                  temLances
                      ? textos.lancesEmRepertorios(
                          textos.contagemDeLances(revisao.lances),
                          textos.contagemDeRepertorios(repertorios),
                        )
                      : lancesQueVoltam(textos, revisao),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: cores.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (temLances) ...[
            const SizedBox(width: 8),
            FilledButton(
              key: const Key('revisao-treinar'),
              onPressed: aoTreinar,
              child: Text(textos.treinar),
            ),
          ],
        ],
      ),
    );
  }
}
