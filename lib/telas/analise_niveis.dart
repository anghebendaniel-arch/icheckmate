import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dominio/leitura_da_analise.dart';
import '../dominio/medidas_da_partida.dart';
import '../dominio/tabela_de_niveis.dart';
import '../l10n/app_localizations.dart';
import 'analise_linha.dart';
import 'analise_textos.dart';
import 'medida_do_texto.dart';
import 'partidas_pecas.dart';

/// Onde [rating] cai na escala, de 0 a 1; fora dela, encosta na ponta.
double _lugar(double rating) =>
    ((rating - menorNivel) / (maiorNivel - menorNivel)).clamp(0, 1);

/// SEU NÍVEL, na análise completa (C02b2): em cada medida que diz nível, a faixa
/// de rating de quem joga como a pessoa, ao lado do rating dela.
class CartaoDosNiveis extends StatelessWidget {
  const CartaoDosNiveis({
    super.key,
    required this.leitura,
    required this.aoAbrir,
  });

  final LeituraDaAnalise leitura;
  final void Function(MedidaDaPartida) aoAbrir;

  static const _medidas = [
    MedidaDaPartida.abertura,
    MedidaDaPartida.errosGraves,
  ];

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final linhas = Column(
      children: [
        for (final medida in _medidas) _linha(leitura.medidas[medida]!),
      ],
    );
    return CartaoDasPartidas(
      key: const Key('cartao-dos-niveis'),
      titulo: textos.seuNivelTitulo,
      children: [
        if (leitura.tabela == null)
          linhas
        else ...[
          Text(textos.seuNivelTexto, style: estiloMiudo(context)),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, espaco) {
              final nome = larguraDoNome(context, espaco.maxWidth);
              final barra = larguraDaBarra(context, espaco.maxWidth);
              final x = nome + barra * _lugar(leitura.rating.valor.toDouble());
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: nome),
                    child: _Eixo(rating: leitura.rating.valor, largura: barra),
                  ),
                  Stack(
                    children: [
                      linhas,
                      Positioned(
                        left: x - 1,
                        top: 0,
                        bottom: 0,
                        width: 2,
                        child: const IgnorePointer(
                          child: _Tracejado(key: Key('linha-do-rating')),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          _legenda(context, textos),
        ],
      ],
    );
  }

  Widget _linha(MedidaLida lida) => LinhaDaMedida(
    key: Key('medida-${lida.medida.name}'),
    lida: lida,
    altura: 44,
    barra: lida.faixa == null ? null : _BarraDaFaixa(lida),
    aoTocar: () => aoAbrir(lida.medida),
  );

  Widget _legenda(BuildContext context, AppLocalizations textos) => Wrap(
    spacing: 14,
    runSpacing: 4,
    children: [
      for (final (comparacao, texto) in [
        (ComparacaoComORating.melhor, textos.legendaAcima),
        (ComparacaoComORating.igual, textos.noSeuNivel),
        (ComparacaoComORating.pior, textos.legendaAbaixo),
      ])
        ItemDaLegenda(
          sinal: QuadradinhoDaCor(corDaComparacao(context, comparacao)),
          texto: texto,
        ),
      ItemDaLegenda(
        sinal: const SizedBox(width: 2, height: 14, child: _Tracejado()),
        texto: leitura.rating.estimado
            ? textos.legendaSeuRatingEstimado
            : textos.legendaSeuRating,
      ),
    ],
  );
}

/// "Rating no Lichess" e os números: as pontas da escala e, em negrito, o da
/// pessoa, que esconde a ponta que cobriria.
class _Eixo extends StatelessWidget {
  const _Eixo({required this.rating, required this.largura});

  final int rating;
  final double largura;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final comum = TextStyle(fontSize: 11.5, color: cores.onSurfaceVariant);
    final forte = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: cores.onSurface,
    );
    final menor = '${menorNivel.toInt()}';
    final maior = '${maiorNivel.toInt()}';
    final daPessoa = '$rating';
    Size medida(String texto, TextStyle estilo) =>
        medirTexto(context, TextSpan(text: texto, style: estilo));
    final doRating = medida(daPessoa, forte);
    final daPonta = medida(maior, comum).width;
    final sobra = math.max(0.0, largura - doRating.width);
    final esquerda = math.min(
      math.max(0.0, largura * _lugar(rating.toDouble()) - doRating.width / 2),
      sobra,
    );
    const folga = 4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.of(context).escalaNoLichess, style: comum),
        SizedBox(
          width: largura,
          height: doRating.height + 2,
          child: Stack(
            children: [
              if (esquerda > daPonta + folga)
                Positioned(left: 0, child: Text(menor, style: comum)),
              if (esquerda + doRating.width + folga < largura - daPonta)
                Positioned(right: 0, child: Text(maior, style: comum)),
              Positioned(
                left: esquerda,
                child: Text(
                  daPessoa,
                  key: const Key('rating-da-pessoa'),
                  style: forte,
                  softWrap: false,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// O trilho com a faixa por cima.
class _BarraDaFaixa extends StatelessWidget {
  const _BarraDaFaixa(this.lida);

  final MedidaLida lida;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, espaco) {
      const altura = 14.0;
      final largura = espaco.maxWidth;
      final de = largura * _lugar(lida.faixa!.de);
      final ate = largura * _lugar(lida.faixa!.ate);
      // Uma faixa na ponta ainda aparece inteira.
      final daFaixa = math.max(altura, ate - de);
      return SizedBox(
        height: altura,
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: const BorderRadius.all(Radius.circular(2)),
              ),
            ),
            Positioned(
              left: math.min(de, largura - daFaixa),
              width: daFaixa,
              height: altura,
              child: DecoratedBox(
                key: Key('faixa-${lida.medida.name}'),
                decoration: BoxDecoration(
                  color: corDaComparacao(context, lida.comparacao),
                  borderRadius: const BorderRadius.all(Radius.circular(7)),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Uma linha vertical tracejada, da altura que lhe derem.
class _Tracejado extends StatelessWidget {
  const _Tracejado({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PintorDoTracejado(Theme.of(context).colorScheme.onSurface),
  );
}

class _PintorDoTracejado extends CustomPainter {
  _PintorDoTracejado(this.cor);

  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..color = cor
      ..strokeWidth = 1.5;
    final x = size.width / 2;
    for (var y = 0.0; y < size.height; y += 6) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x, math.min(y + 3.5, size.height)),
        pincel,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorDoTracejado antes) => antes.cor != cor;
}
