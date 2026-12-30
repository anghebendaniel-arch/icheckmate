import 'package:material_ui/material_ui.dart';

import '../dominio/base_de_lances.dart';
import '../dominio/partida_online.dart';
import '../dominio/rating_dos_adversarios.dart';
import '../l10n/app_localizations.dart';
import 'montagem_textos.dart';
import 'partidas_textos.dart' show nomeDoSite;

/// As sete faixas de "Rating dos adversários" nas escalas dos dois sites (R12):
/// na pergunta da 1ª montagem e na janela de Configurações.
class TabelaDoRating extends StatelessWidget {
  const TabelaDoRating({
    super.key,
    required this.marcada,
    required this.daPessoa,
    required this.aoEscolher,
  });

  /// Nula sem escolha.
  final FaixaDeRating? marcada;

  /// A que leva a etiqueta "a sua"; nula sem partidas guardadas.
  final FaixaDeRating? daPessoa;
  final ValueChanged<FaixaDeRating> aoEscolher;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _Cabecalho(),
      for (final faixa in FaixaDeRating.values)
        LinhaDoRating(
          key: Key('rating-${faixa.texto}'),
          faixa: faixa,
          marcada: faixa == marcada,
          daPessoa: faixa == daPessoa,
          aoTocar: () => aoEscolher(faixa),
        ),
    ],
  );
}

const _margem = EdgeInsets.symmetric(horizontal: 8);
const _icone = 20.0;
const _folga = 8.0;

class _Cabecalho extends StatelessWidget {
  const _Cabecalho();

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 30),
      child: Padding(
        padding: _margem,
        child: Row(
          children: [
            const SizedBox(width: _icone + _folga),
            for (final site in SiteDePartidas.values)
              Expanded(
                // Uma palavra só: com a fonte grande, encolhe em vez de partir.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    nomeDoSite(textos, site),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class LinhaDoRating extends StatelessWidget {
  const LinhaDoRating({
    super.key,
    required this.faixa,
    required this.marcada,
    required this.daPessoa,
    required this.aoTocar,
  });

  final FaixaDeRating faixa;
  final bool marcada;
  final bool daPessoa;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    const cantos = BorderRadius.all(Radius.circular(12));
    final cor = marcada ? cores.onSecondaryContainer : cores.onSurface;
    Widget texto(SiteDePartidas site) => Text(
      nomeDaFaixa(textos, faixa, site),
      style: TextStyle(
        fontSize: 15,
        fontWeight: marcada ? FontWeight.w600 : FontWeight.w400,
        color: cor,
      ),
    );
    return Semantics(
      container: true,
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: marcada,
      label: _lida(textos),
      child: Material(
        color: marcada ? cores.secondaryContainer : Colors.transparent,
        borderRadius: cantos,
        child: InkWell(
          onTap: aoTocar,
          borderRadius: cantos,
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 42),
              child: Padding(
                padding: _margem,
                child: Row(
                  children: [
                    Icon(
                      marcada
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      size: _icone,
                      color: marcada ? cores.primary : cores.onSurfaceVariant,
                    ),
                    const SizedBox(width: _folga),
                    Expanded(child: texto(SiteDePartidas.chessCom)),
                    Expanded(
                      // Sem lugar ao lado, a etiqueta desce.
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        children: [
                          texto(SiteDePartidas.lichess),
                          if (daPessoa) _etiqueta(textos, cores),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _etiqueta(AppLocalizations textos, ColorScheme cores) => Container(
    key: const Key('rating-a-sua'),
    margin: const EdgeInsets.symmetric(vertical: 2),
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: cores.primary,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
    ),
    child: Text(
      textos.aSuaFaixa,
      style: TextStyle(fontSize: 11.5, color: cores.onPrimary),
    ),
  );

  /// "1000 a 1300 no Chess.com, 1400 a 1600 no Lichess", mais "a sua".
  String _lida(AppLocalizations textos) {
    String no(SiteDePartidas site) =>
        textos.faixaNoSite(switch (pontasDaFaixa(faixa, site)) {
          (de: null, :final ate) => textos.ratingAte(ate!),
          (:final de?, ate: null) => textos.faixaOuMais(de),
          (:final de?, :final ate?) => textos.faixaDeRatings(de, ate),
        }, nomeDoSite(textos, site));
    return [
      for (final site in SiteDePartidas.values) no(site),
      if (daPessoa) textos.aSuaFaixa,
    ].join(', ');
  }
}
