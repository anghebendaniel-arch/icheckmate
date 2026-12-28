import 'package:dartchess/dartchess.dart' show Move;
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'cartao_de_repertorio.dart';
import 'montagem_controle.dart';
import 'montagem_partes.dart';
import 'montagem_textos.dart';

/// "Etapa 1 pronta" (R09b): o que ela cobre, a conta e o que dá para fazer.
class FimDaEtapaDaMontagem extends StatelessWidget {
  const FimDaEtapaDaMontagem({
    super.key,
    required this.controle,
    required this.fim,
    required this.abrirEstudo,
    this.origem = OrigemDaMontagem.estudo,
  });

  final ControleDaMontagem controle;
  final FimDaEtapa fim;
  final void Function({required bool treinar}) abrirEstudo;

  /// Fora do estudo, "Voltar ao treino" ou "Voltar às partidas" no lugar de
  /// "Treinar agora" e "Ver no estudo" (T22, C03).
  final OrigemDaMontagem origem;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    // Um repertório que já existia mostra de onde a montagem partiu (R09c).
    final jaExistia = controle.comeco.existente != null;
    final capa = controle.arvore.capa(null);
    final proxima = controle.etapa.proxima;
    // Pulou tudo: não há repertório para treinar nem ver.
    final temRepertorio = controle.repertorioId != null;
    return ListView(
      key: const Key('montagem-fim'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        Center(
          child: jaExistia
              ? TabuleiroDaPartida(controle.comeco, lado: 176)
              : MiniTabuleiro(
                  lado: 176,
                  cor: controle.comeco.cor,
                  fen: capa.chave,
                  ultimoLance: switch (capa.ultimoLance) {
                    null => null,
                    final lance => Move.parse(lance.uci),
                  },
                ),
        ),
        const SizedBox(height: 16),
        Text(
          textos.etapaPronta(controle.etapa.numero),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, color: cores.onSurface),
        ),
        const SizedBox(height: 8),
        if (temRepertorio)
          Text(
            textos.oQueAEtapaCobre(
              controle.etapa.umaEmCada,
              adversariosDaFaixa(textos, controle.faixa),
            ),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: cores.onSurfaceVariant),
          ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: cores.surfaceContainer,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceEvenly,
            spacing: 16,
            runSpacing: 4,
            children: [
              for (final texto in [
                jaExistia
                    ? textos.lancesNovos(fim.guardados)
                    : textos.contagemDeLancesSeus(fim.guardados),
                textos.pulados(fim.pulados),
              ])
                Text(
                  texto,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: cores.onSurface,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (origem != OrigemDaMontagem.estudo)
          FilledButton(
            key: const Key('montagem-voltar'),
            onPressed: () => abrirEstudo(treinar: false),
            child: Text(
              origem == OrigemDaMontagem.treino
                  ? textos.voltarAoTreino
                  : textos.voltarAsPartidas,
            ),
          )
        else if (temRepertorio)
          FilledButton(
            key: const Key('montagem-treinar'),
            onPressed: () => abrirEstudo(treinar: true),
            child: Text(textos.treinarAgora),
          ),
        if (proxima != null && fim.acrescenta > 0)
          OutlinedButton(
            key: const Key('montagem-continuar'),
            onPressed: controle.continuar,
            child: Text(
              textos.continuarNaEtapa(fim.acrescenta, proxima.numero),
            ),
          ),
        if (temRepertorio && origem == OrigemDaMontagem.estudo)
          TextButton(
            key: const Key('montagem-ver-estudo'),
            onPressed: () => abrirEstudo(treinar: false),
            child: Text(textos.verNoEstudo),
          ),
      ],
    );
  }
}
