import 'package:material_ui/material_ui.dart';

import '../app/minhas_partidas.dart';
import '../l10n/app_localizations.dart';
import 'partidas_textos.dart';

/// A faixa "Minhas partidas" de Meus treinos (C02a), embaixo da Revisão do dia.
class FaixaDasPartidas extends StatelessWidget {
  const FaixaDasPartidas({
    super.key,
    required this.partidas,
    required this.aoTocar,
  });

  final MinhasPartidas partidas;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    const cantos = BorderRadius.all(Radius.circular(14));
    return Material(
      color: cores.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: cantos,
        side: BorderSide(color: contornoDaFaixa(context)),
      ),
      child: InkWell(
        key: const Key('partidas-faixa'),
        borderRadius: cantos,
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          child: Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: cores.secondaryContainer,
                child: Icon(
                  Icons.query_stats,
                  size: 20,
                  color: cores.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      textos.minhasPartidas,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    ListenableBuilder(
                      listenable: partidas,
                      builder: (context, _) => Text(
                        _embaixo(textos),
                        key: const Key('partidas-faixa-texto'),
                        style: TextStyle(
                          fontSize: 12.5,
                          color: cores.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: cores.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  String _embaixo(AppLocalizations textos) {
    if (partidas.buscando) return textos.buscandoPartidas;
    final lista = partidas.partidas;
    return lista.isEmpty
        ? textos.partidasSubtitulo
        : textos.partidasAte(
            textos.contagemDePartidas(lista.length),
            diaDaMaisNova(lista, partidas.agora()),
          );
  }
}
