import 'package:material_ui/material_ui.dart';

import '../app/analise_completa.dart';
import '../l10n/app_localizations.dart';
import 'analise_frases.dart';
import 'analise_textos.dart';
import 'partidas_pecas.dart';
import 'quadro_do_andamento.dart';

/// ANÁLISE COMPLETA, no resumo das partidas (C02b2). O cartão inteiro abre a
/// tela.
class CartaoDaAnalise extends StatelessWidget {
  const CartaoDaAnalise({
    super.key,
    required this.analise,
    required this.aoTocar,
  });

  final AnaliseCompleta analise;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: analise,
    builder: (context, _) {
      final textos = AppLocalizations.of(context);
      final cores = Theme.of(context).colorScheme;
      final situacao = analise.situacao;
      final rodando = situacao == SituacaoDaAnalise.rodando;
      // Também com partidas novas por ver: o que se sabe continua valendo.
      final frases = rodando || analise.terminouEm == null
          ? const <FraseDaAnalise>[]
          : switch (analise.leitura) {
              final leitura? => frasesDaAnalise(textos, leitura),
              null => const <FraseDaAnalise>[],
            };
      final parada = switch (situacao) {
        SituacaoDaAnalise.parada => true,
        SituacaoDaAnalise.falhou =>
          analise.vistas > 0 && analise.terminouEm == null,
        _ => false,
      };
      return CartaoDasPartidas(
        key: const Key('cartao-da-analise'),
        titulo: textos.analiseCompletaTitulo,
        aoTocar: aoTocar,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cores.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.insights,
                  size: 22,
                  color: cores.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final frase in frases) FraseEmLinha(frase),
                    if (frases.isEmpty) ...[
                      Text(
                        textos.analiseDoPerfil,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        analise.pausadaPorCalor
                            ? textos.pausadaPeloCalorNoCartao
                            : rodando
                            ? textos.analisandoPartidas(
                                analise.vistas,
                                analise.total,
                              )
                            : parada
                            ? textos.analiseParadaEm(
                                analise.vistas,
                                analise.total,
                              )
                            : textos.analiseEmProfundidade,
                        key: const Key('cartao-da-analise-como'),
                        style: estiloMiudo(context),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: cores.onSurfaceVariant),
            ],
          ),
          if (rodando || parada)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: BarraDoAndamento(
                analise.vistas / analise.total,
                chave: const Key('cartao-da-analise-barra'),
              ),
            ),
        ],
      );
    },
  );
}
