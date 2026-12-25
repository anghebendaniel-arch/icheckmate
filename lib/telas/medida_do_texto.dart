import 'package:material_ui/material_ui.dart';

/// O tamanho de [texto] na tela, com o estilo e a fonte de [context] e no
/// máximo [largura].
Size medirTexto(
  BuildContext context,
  InlineSpan texto, {
  double largura = double.infinity,
}) {
  final pintor = TextPainter(
    text: TextSpan(
      style: DefaultTextStyle.of(context).style,
      children: [texto],
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout(maxWidth: largura);
  final tamanho = pintor.size;
  pintor.dispose();
  return tamanho;
}
