import 'package:material_ui/material_ui.dart';

import '../dominio/niveis_da_abertura.dart';
import '../l10n/app_localizations.dart';
import 'relevo.dart';

/// A medalha de um nível (R12b); [nivel] nulo: a de diamante. Por ganhar, a mesma
/// imagem em cinza claro, meio transparente: um disco da cor do cartão por baixo
/// esconde a linha do caminho.
class Medalha extends StatelessWidget {
  const Medalha(
    this.nivel, {
    super.key,
    required this.ganha,
    required this.altura,
    this.escolhida = false,
  });

  final NivelDaAbertura? nivel;
  final bool ganha;

  /// Com a fita.
  final double altura;

  /// Um anel em volta do disco, como nas bolinhas do caminho.
  final bool escolhida;

  static const _tamanho = Size(464, 726);

  /// Medidos na imagem: a altura do centro do disco e o raio dele, em partes da
  /// altura.
  static const centro = 476 / 726;
  static const raio = 187 / 726;

  static double larguraDe(double altura) =>
      altura * _tamanho.width / _tamanho.height;

  static String nomeDe(NivelDaAbertura? nivel) => nivel?.name ?? 'diamante';

  /// Lida no tamanho em que aparece.
  static ImageProvider imagem(
    BuildContext context,
    NivelDaAbertura? nivel,
    double altura,
  ) => ResizeImage(
    AssetImage('assets/medalhas/${nomeDe(nivel)}.webp'),
    height: (altura * MediaQuery.devicePixelRatioOf(context)).ceil(),
  );

  static const _cinza = ColorFilter.matrix([
    0.16, 0.54, 0.05, 0, 64, //
    0.16, 0.54, 0.05, 0, 64,
    0.16, 0.54, 0.05, 0, 64,
    0, 0, 0, 0.42, 0,
  ]);

  static const _anel = 4.0;

  @override
  Widget build(BuildContext context) {
    final largura = larguraDe(altura);
    final doDisco = raio * altura;
    final desenho = Image(
      image: imagem(context, nivel, altura),
      width: largura,
      height: altura,
      excludeFromSemantics: true,
    );
    Widget disco(double raio, Color cor) => Positioned(
      left: largura / 2 - raio,
      top: centro * altura - raio,
      width: 2 * raio,
      height: 2 * raio,
      child: DecoratedBox(
        decoration: BoxDecoration(shape: BoxShape.circle, color: cor),
      ),
    );
    return Semantics(
      // Uma por uma, também quando várias estão lado a lado.
      container: true,
      label: AppLocalizations.of(context)
          .medalhaDoNivel(nomeDe(nivel), ganha ? 'sim' : 'nao'),
      child: SizedBox(
        width: largura,
        height: altura,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (escolhida)
              disco(
                doDisco + _anel,
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.25),
              ),
            if (!ganha) disco(doDisco, corDoCartao(context)),
            ganha
                ? desenho
                : ColorFiltered(colorFilter: _cinza, child: desenho),
          ],
        ),
      ),
    );
  }
}
