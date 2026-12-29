import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dominio/leitura_da_analise.dart';
import '../dominio/tabela_de_niveis.dart';
import '../l10n/app_localizations.dart';
import 'analise_textos.dart';
import 'medida_do_texto.dart';

/// A altura da régua, que é a da bolinha.
const alturaDaRegua = 18.0;

/// A régua de uma medida (C02b5), na largura que lhe derem: à direita é melhor,
/// à esquerda é pior, e no meio está o normal. Para o leitor de tela, quem fala
/// é a linha ou a etiqueta.
class ReguaDaComparacao extends StatelessWidget {
  ReguaDaComparacao(this.lida) : super(key: Key('regua-${lida.medida.name}'));

  /// Com lugar na régua.
  final MedidaLida lida;

  static const _alturaDaParte = 8.0;
  static const _entreAsPartes = 2.0;
  static const _ponta = Radius.circular(4);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, espaco) {
      final largura = espaco.maxWidth;
      // A bolinha inteira cabe: o centro dela vai de um raio ao outro, e os
      // limites das partes usam a mesma conta.
      double onde(double lugar) =>
          alturaDaRegua / 2 + (largura - alturaDaRegua) * lugar;
      final limites = [0.0, onde(1 / 3), onde(2 / 3), largura];
      return SizedBox(
        height: alturaDaRegua,
        child: Stack(
          children: [
            for (final (i, parte) in const [
              ComparacaoComORating.pior,
              ComparacaoComORating.igual,
              ComparacaoComORating.melhor,
            ].indexed)
              Positioned(
                left: limites[i] + (i == 0 ? 0 : _entreAsPartes / 2),
                right:
                    largura -
                    limites[i + 1] +
                    (i == 2 ? 0 : _entreAsPartes / 2),
                top: (alturaDaRegua - _alturaDaParte) / 2,
                height: _alturaDaParte,
                child: DecoratedBox(
                  key: Key('parte-${parte.name}-${lida.medida.name}'),
                  decoration: BoxDecoration(
                    color: corDaParte(context, parte),
                    borderRadius: BorderRadius.horizontal(
                      left: i == 0 ? _ponta : Radius.zero,
                      right: i == 2 ? _ponta : Radius.zero,
                    ),
                  ),
                ),
              ),
            Positioned(
              left: onde(lida.lugarNaRegua!) - alturaDaRegua / 2,
              width: alturaDaRegua,
              height: alturaDaRegua,
              child: DecoratedBox(
                key: Key('bolinha-${lida.medida.name}'),
                decoration: BoxDecoration(
                  color: corDaComparacao(context, lida.comparacao),
                  shape: BoxShape.circle,
                  // A cor do cartão.
                  border: Border.all(
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// "pior", "normal" e "melhor", em cima da régua e com a largura dela: numa
/// linha, com o normal no meio; se não couber, quebra.
class LegendaDaRegua extends StatelessWidget {
  const LegendaDaRegua({super.key});

  static const _icone = 16.0;
  static const _folga = 4.0;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    const estilo = TextStyle(fontSize: 13, fontWeight: FontWeight.w600);
    Widget item(
      ComparacaoComORating comparacao,
      String texto, {
      bool iconeDepois = false,
    }) {
      final cor = corDaComparacao(context, comparacao);
      final partes = [
        Icon(iconeDaComparacao(comparacao), size: _icone, color: cor),
        const SizedBox(width: _folga),
        Text(
          texto,
          style: estilo.copyWith(
            color: comparacao == ComparacaoComORating.igual
                ? Theme.of(context).colorScheme.onSurfaceVariant
                : cor,
          ),
        ),
      ];
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: iconeDepois ? partes.reversed.toList() : partes,
      );
    }

    double largura(String texto) =>
        _icone +
        _folga +
        medirTexto(context, TextSpan(text: texto, style: estilo)).width;
    final (pior, normal, melhor) = (
      textos.legendaPior,
      textos.legendaNormal,
      textos.legendaMelhor,
    );
    final itens = [
      item(ComparacaoComORating.pior, pior),
      item(ComparacaoComORating.igual, normal),
      item(ComparacaoComORating.melhor, melhor, iconeDepois: true),
    ];
    final minima =
        largura(normal) + 2 * (8 + math.max(largura(pior), largura(melhor)));
    return Semantics(
      container: true,
      label: textos.linhaLida(pior, normal, melhor),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, espaco) => espaco.maxWidth >= minima
            ? Stack(
                children: [
                  for (final (i, lado) in const [
                    Alignment.centerLeft,
                    Alignment.center,
                    Alignment.centerRight,
                  ].indexed)
                    Align(alignment: lado, heightFactor: 1, child: itens[i]),
                ],
              )
            : Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                children: itens,
              ),
      ),
    );
  }
}
