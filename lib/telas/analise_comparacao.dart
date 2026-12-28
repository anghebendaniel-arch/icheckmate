import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dominio/leitura_da_analise.dart';
import '../l10n/app_localizations.dart';
import 'analise_textos.dart';
import 'partidas_pecas.dart';
import 'partidas_textos.dart';

/// Uma barra do cartão; [daPessoa] em negrito e na cor dela.
typedef _Barra = ({String rotulo, double taxa, bool daPessoa});

/// O 2º cartão do detalhe (C02b2): a pessoa entre os ratings, nas medidas com
/// nível; nas outras, ela e gente do rating dela, com a margem.
class CartaoDaComparacao extends StatelessWidget {
  const CartaoDaComparacao({
    super.key,
    required this.leitura,
    required this.lida,
  });

  final LeituraDaAnalise leitura;
  final MedidaLida lida;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final eu = (
      rotulo: textos.voceNaBarra,
      taxa: lida.total.taxa!,
      daPessoa: true,
    );
    final barras = lida.medida.temNivel
        ? _porRating(eu)
        : [
            eu,
            (
              rotulo: textos.genteDoSeuRating,
              taxa: lida.normal!,
              daPessoa: false,
            ),
          ];
    // As de 100 vão até 100; as outras, até a maior.
    final ate = sempreInteira(lida.medida)
        ? 1.0
        : barras.map((b) => b.taxa).reduce(math.max);
    return CartaoDasPartidas(
      key: const Key('cartao-da-comparacao'),
      titulo: tituloDaComparacao(textos, lida.medida),
      children: [
        for (final barra in barras) _linha(context, barra, ate),
        const SizedBox(height: 8),
        Text(
          lida.medida.temNivel
              ? textos.ratingEmBlitzERapidas
              : margemNaTela(textos, lida),
          key: const Key('comparacao-embaixo'),
          style: estiloMiudo(context),
        ),
      ],
    );
  }

  List<_Barra> _porRating(_Barra eu) {
    final taxas = [
      for (final rating in ratingsDoDetalhe)
        leitura.taxaDeQuemTem(lida, rating),
    ];
    return [
      for (final (i, taxa) in taxas.indexed)
        (rotulo: '${ratingsDoDetalhe[i]}', taxa: taxa, daPessoa: false),
    ]..insert(lugarDeVoce(taxas, eu.taxa), eu);
  }

  Widget _linha(BuildContext context, _Barra barra, double ate) {
    final cor = barra.daPessoa
        ? corDaComparacao(context, lida.comparacao)
        : corDoEmpate(context);
    final estilo = barra.daPessoa
        ? TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cor)
        : estiloMiudo(context);
    return LayoutBuilder(
      builder: (context, espaco) {
        final fonte = MediaQuery.textScalerOf(context);
        final rotulo = fonte.scale(lida.medida.temNivel ? 40 : 124);
        return Padding(
          key: Key('barra-${barra.rotulo}'),
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              SizedBox(
                // Com a fonte grande, o rótulo quebra e a barra encolhe.
                width: math.min(rotulo, espaco.maxWidth * 0.45),
                child: Text(barra.rotulo, style: estilo),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BarraDeParte(
                  parte: ate == 0 ? 0 : barra.taxa / ate,
                  altura: 7,
                  cor: cor,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: fonte.scale(34),
                child: Text(
                  numeroEm100(lida.medida, barra.taxa),
                  textAlign: TextAlign.end,
                  style: estilo,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
