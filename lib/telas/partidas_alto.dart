import 'package:material_ui/material_ui.dart';

import '../dominio/partida_online.dart';
import '../l10n/app_localizations.dart';
import 'partidas_pecas.dart';
import 'partidas_textos.dart';

/// O alto de "Minhas partidas" e da "Análise completa" (C02b5): quantas
/// partidas, quantas de cada site e de quando.
class AltoDasPartidas extends StatelessWidget {
  const AltoDasPartidas({
    super.key,
    required this.chave,
    required this.partidas,
    required this.agora,
    this.analisadas,
  });

  /// A do texto.
  final String chave;

  /// As que a tela usa, da mais nova para a mais velha.
  final List<PartidaOnline> partidas;
  final DateTime agora;

  /// "hoje, 10:40", com a análise pronta.
  final String? analisadas;

  @override
  Widget build(BuildContext context) {
    // Vazia só entre "Apagar" e a tela sair.
    if (partidas.isEmpty) return const SizedBox.shrink();
    final textos = AppLocalizations.of(context);
    final periodo = periodoDasPartidas(textos, partidas, agora);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: quantasPartidas(textos, partidas.length),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            TextSpan(text: '\n${partidasDeCadaSite(textos, partidas)}'),
            TextSpan(
              text: switch (analisadas) {
                null => '\n$periodo',
                final quando => '\n${textos.analisadas(periodo, quando)}',
              },
            ),
          ],
        ),
        key: Key(chave),
        style: estiloMiudo(context),
      ),
    );
  }
}
