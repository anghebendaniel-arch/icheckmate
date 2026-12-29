import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dominio/leitura_da_analise.dart';
import '../l10n/app_localizations.dart';
import 'analise_regua.dart';
import 'analise_textos.dart';
import 'medida_do_texto.dart';
import 'partidas_pecas.dart';

const _circulo = 28.0;
const _larguraDaSeta = 24.0;

/// Uma medida no cartão da análise (C02b5): o símbolo da comparação, o nome, o
/// número, a régua, o nível, se há um, e a seta. Com poucos casos, "poucas
/// partidas" no lugar da régua; sem a tabela, só o nome e o número.
class LinhaDaMedida extends StatelessWidget {
  const LinhaDaMedida({
    super.key,
    required this.lida,
    required this.rating,
    required this.aoTocar,
  });

  final MedidaLida lida;

  /// O da pessoa.
  final int rating;
  final VoidCallback aoTocar;

  /// O que a linha põe de cada lado da régua.
  static const antesDaRegua = _circulo + 10;
  static const depoisDaRegua = _larguraDaSeta;

  static const _doNivel = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
  );

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: linhaParaOLeitor(textos, lida, rating),
      onTap: aoTocar,
      excludeSemantics: true,
      child: InkWell(
        onTap: aoTocar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 58),
          child: Row(
            children: [
              if (lida.comparacao != null)
                SizedBox(width: antesDaRegua, child: _Simbolo(lida)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _nomeENumero(textos, cores),
                      if (lida.comparacao != null) ...[
                        const SizedBox(height: 3),
                        _reguaOuPoucas(context, textos),
                        if (lida.medida.temNivel) _nivel(context, textos),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: _larguraDaSeta,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: cores.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Lado a lado; se não couberem, o número desce.
  Widget _nomeENumero(AppLocalizations textos, ColorScheme cores) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    children: [
      Text(
        nomeDaMedida(textos, lida.medida),
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
      Text(
        numeroCurto(textos, lida),
        key: Key('numero-${lida.medida.name}'),
        style: TextStyle(fontSize: 12.5, color: cores.onSurfaceVariant),
      ),
    ],
  );

  /// As duas com a mesma altura: a linha não pula no meio da análise.
  Widget _reguaOuPoucas(BuildContext context, AppLocalizations textos) =>
      LayoutBuilder(
        builder: (context, espaco) {
          final poucas = textos.poucasPartidas;
          final estilo = estiloMiudo(context);
          return ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                alturaDaRegua,
                _altura(context, poucas, estilo, espaco.maxWidth),
              ),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              heightFactor: 1,
              child: lida.lugarNaRegua == null
                  ? Text(
                      poucas,
                      key: Key('poucas-${lida.medida.name}'),
                      style: estilo,
                    )
                  : ReguaDaComparacao(lida),
            ),
          );
        },
      );

  /// O espaço é sempre o de um nível, que pode aparecer no meio da análise.
  Widget _nivel(BuildContext context, AppLocalizations textos) => LayoutBuilder(
    builder: (context, espaco) => ConstrainedBox(
      constraints: BoxConstraints(
        minHeight:
            [textos.faixaDeRatings(2000, 2000), textos.faixaOuMenos(2000)]
                .map((f) {
                  final texto = textos.nivelDe(f);
                  return _altura(context, texto, _doNivel, espaco.maxWidth);
                })
                .reduce(math.max),
      ),
      child: switch (lida.faixa) {
        final faixa? => Text(
          textos.nivelDe(faixaNaTela(textos, faixa, rating)),
          key: Key('nivel-${lida.medida.name}'),
          style: _doNivel.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        null => null,
      },
    ),
  );

  static double _altura(
    BuildContext context,
    String texto,
    TextStyle estilo,
    double largura,
  ) => medirTexto(
    context,
    TextSpan(text: texto, style: estilo),
    largura: largura,
  ).height;
}

/// O círculo com o ícone da comparação; com poucos casos, só o contorno.
class _Simbolo extends StatelessWidget {
  const _Simbolo(this.lida);

  final MedidaLida lida;

  @override
  Widget build(BuildContext context) {
    final comparacao = lida.comparacao!;
    final cores = coresDaFrase(context, comparacao);
    final icone = Icon(
      iconeDaComparacao(comparacao),
      key: Key('simbolo-${lida.medida.name}'),
      size: 18,
      color: lida.poucas ? cores.circulo : cores.icone,
    );
    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox.square(
        dimension: _circulo,
        child: lida.poucas
            ? CustomPaint(
                painter: _PintorDoTracejado(cores.circulo),
                child: icone,
              )
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: cores.circulo,
                  shape: BoxShape.circle,
                ),
                child: icone,
              ),
      ),
    );
  }
}

/// Um contorno redondo tracejado.
class _PintorDoTracejado extends CustomPainter {
  _PintorDoTracejado(this.cor);

  final Color cor;

  static const _tracos = 12;

  @override
  void paint(Canvas canvas, Size size) {
    const espessura = 1.5;
    final pincel = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = espessura;
    const passo = 2 * math.pi / _tracos;
    for (var i = 0; i < _tracos; i++) {
      canvas.drawArc(
        (Offset.zero & size).deflate(espessura / 2),
        i * passo,
        passo * 0.6,
        false,
        pincel,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorDoTracejado antes) => antes.cor != cor;
}
