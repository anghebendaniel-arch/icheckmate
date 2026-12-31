// O relevo dos botões com fundo (R14c): a sombra dos cartões, desenhada junto do
// contorno. A `elevation` do Material dá outra sombra, mais dura e só embaixo.
import 'package:material_ui/material_ui.dart';

import 'relevo.dart';

/// Quanto a sombra dos cartões passa da forma, com folga.
const _alcance = 24.0;

/// A [forma] de um botão, com as [sombras] em volta dela.
class FormaComSombra extends OutlinedBorder {
  FormaComSombra(this.forma, this.sombras) : super(side: forma.side);

  final OutlinedBorder forma;
  final List<BoxShadow> sombras;

  @override
  EdgeInsetsGeometry get dimensions => forma.dimensions;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      forma.getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      forma.getOuterPath(rect, textDirection: textDirection);

  /// Só por fora: por dentro estão o fundo e o texto, já pintados.
  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (sombras.isNotEmpty) {
      final dentro = getOuterPath(rect, textDirection: textDirection);
      canvas
        ..save()
        ..clipPath(
          Path.combine(
            PathOperation.difference,
            Path()..addRect(rect.inflate(_alcance)),
            dentro,
          ),
        );
      for (final sombra in sombras) {
        canvas.drawPath(dentro.shift(sombra.offset), sombra.toPaint());
      }
      canvas.restore();
    }
    forma.paint(canvas, rect, textDirection: textDirection);
  }

  @override
  FormaComSombra copyWith({BorderSide? side}) =>
      FormaComSombra(forma.copyWith(side: side), sombras);

  @override
  FormaComSombra scale(double t) => FormaComSombra(
    forma.scale(t) as OutlinedBorder,
    [for (final s in sombras) s.scale(t)],
  );

  /// Apertar e soltar passam de uma sombra à outra.
  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is FormaComSombra ? _entre(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is FormaComSombra ? _entre(this, b, t) : super.lerpTo(b, t);

  static FormaComSombra _entre(FormaComSombra a, FormaComSombra b, double t) =>
      FormaComSombra(
        OutlinedBorder.lerp(a.forma, b.forma, t)!,
        BoxShadow.lerpList(a.sombras, b.sombras, t)!,
      );

  @override
  bool operator ==(Object other) =>
      other is FormaComSombra &&
      other.forma == forma &&
      _iguais(other.sombras, sombras);

  static bool _iguais(List<BoxShadow> a, List<BoxShadow> b) =>
      a.length == b.length && a.indexed.every((i) => i.$2 == b[i.$1]);

  @override
  int get hashCode => Object.hash(forma, Object.hashAll(sombras));
}

/// A [forma] com a sombra dos cartões; apertado, só a de perto; apagado, nenhuma.
WidgetStateProperty<OutlinedBorder> formaDoBotao(
  Brightness tema, [
  OutlinedBorder forma = const StadiumBorder(),
]) => WidgetStateProperty.resolveWith((estados) {
  final sombras = sombrasDoCartao(tema);
  return FormaComSombra(
    forma,
    estados.contains(WidgetState.disabled)
        ? const []
        : estados.contains(WidgetState.pressed)
        ? [sombras.first]
        : sombras,
  );
});

/// O texto dos botões, em negrito: para medir se ele cabe.
TextStyle letraDoBotao(BuildContext context) =>
    Theme.of(context).textTheme.labelLarge!.copyWith(fontWeight: pesoDoBotao);

const pesoDoBotao = FontWeight.w700;
