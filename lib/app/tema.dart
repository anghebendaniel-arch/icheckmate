import 'package:material_ui/material_ui.dart';

import '../telas/relevo_do_botao.dart';

/// O tema padrão do Material 3, com os botões da R14c: os de contorno com fundo
/// lilás claro, sombra em todo botão com fundo e o texto em negrito.
ThemeData temaDoApp(Brightness brilho) {
  final base = ThemeData(brightness: brilho);
  final claro = brilho == Brightness.light;
  final letra = WidgetStatePropertyAll(_letraDoBotao(base));
  final forma = formaDoBotao(brilho);
  WidgetStateProperty<T> porEstado<T>({required T aceso, required T apagado}) =>
      WidgetStateProperty.resolveWith(
        (estados) => estados.contains(WidgetState.disabled) ? apagado : aceso,
      );
  return base.copyWith(
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        textStyle: letra,
        shape: forma,
        backgroundColor: porEstado(
          aceso: claro ? const Color(0xFFF0E9FB) : const Color(0xFF2D2838),
          apagado: claro ? const Color(0xFFF6F1FA) : const Color(0xFF1D1B20),
        ),
        side: porEstado(
          aceso: BorderSide(
            color: claro ? const Color(0xFFCDBFE8) : const Color(0xFF5A4F72),
          ),
          apagado: BorderSide(
            color: claro ? const Color(0xFFE6DFEE) : const Color(0xFF35313B),
          ),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(textStyle: letra, shape: forma),
    ),
    textButtonTheme: TextButtonThemeData(style: ButtonStyle(textStyle: letra)),
  );
}

/// A do Material 3 no peso novo. O `labelLarge` do [ThemeData] ainda não tem as
/// medidas, que o `Theme.of` põe pela língua: a do português é a `englishLike`.
TextStyle _letraDoBotao(ThemeData tema) => tema
    .typography
    .englishLike
    .labelLarge!
    .merge(tema.textTheme.labelLarge)
    .copyWith(fontWeight: pesoDoBotao);
