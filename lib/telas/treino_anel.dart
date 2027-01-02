import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// O anel com a porcentagem no meio: 92 dp no fim do treino, 46 em "Treinos
/// anteriores".
class AnelDoTreino extends StatelessWidget {
  const AnelDoTreino({
    super.key,
    required this.porcentagem,
    required this.lado,
    required this.traco,
    required this.fonte,
    this.cheio = 1,
    this.chaveDoTexto,
  });

  final int porcentagem;

  /// Quanto do anel já encheu, de 0 a 1 (R14b).
  final double cheio;
  final double lado;
  final double traco;
  final double fonte;
  final Key? chaveDoTexto;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: TracoDoAnel(
        porcentagem / 100 * cheio,
        largura: traco,
        fundo: cores.secondaryContainer,
        cor: cores.primary,
      ),
      child: SizedBox.square(
        dimension: lado,
        child: Padding(
          padding: EdgeInsets.all(lado * .13),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              AppLocalizations.of(context)
                  .porcentagem((porcentagem * cheio).floor()),
              key: chaveDoTexto,
              style: TextStyle(
                fontSize: fonte,
                fontWeight: FontWeight.w500,
                color: cores.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Quanto do anel está cheio, do alto para a direita.
class TracoDoAnel extends CustomPainter {
  const TracoDoAnel(
    this.parte, {
    required this.largura,
    required this.fundo,
    required this.cor,
  });

  final double parte;
  final Color fundo;
  final Color cor;

  final double largura;

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = largura
      ..strokeCap = StrokeCap.round;
    final area = (Offset.zero & size).deflate(largura / 2);
    canvas.drawArc(area, 0, 2 * math.pi, false, pincel..color = fundo);
    if (parte > 0) {
      canvas.drawArc(
        area,
        -math.pi / 2,
        2 * math.pi * parte,
        false,
        pincel..color = cor,
      );
    }
  }

  @override
  bool shouldRepaint(TracoDoAnel anterior) =>
      anterior.parte != parte || anterior.fundo != fundo || anterior.cor != cor;
}
