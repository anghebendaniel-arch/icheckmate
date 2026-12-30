// As peças pequenas de Aprender (R14) e as cores do caminho.
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Piece, Role, Side;
import 'package:material_ui/material_ui.dart';

bool _claro(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light;

Color corDoFeito(BuildContext context) =>
    _claro(context) ? const Color(0xFF2E7D32) : const Color(0xFF81C784);

/// Claro também no tema escuro: a peça preta sumia (R14b).
Color fundoDoFeito(BuildContext context) =>
    _claro(context) ? const Color(0xFFDDF1DE) : const Color(0xFFA5D6A7);

/// O da bolinha que é a vez.
Color fundoDaVez(BuildContext context) => _claro(context)
    ? Theme.of(context).colorScheme.secondaryContainer
    : const Color(0xFFEADDFF);

/// O contorno de uma bolinha ou de um nível por fazer.
Color contornoPorFazer(BuildContext context) => _claro(context)
    ? const Color(0xFFCAC4D0)
    : Theme.of(context).colorScheme.outline;

/// A linha do caminho e a do trilho por fazer.
Color linhaPorFazer(BuildContext context, {bool noTrilho = false}) =>
    !_claro(context)
    ? Theme.of(context).colorScheme.outlineVariant
    : noTrilho
    ? const Color(0xFFE1D9EA)
    : const Color(0xFFDAD3E1);

Color fundoPorFazer(BuildContext context) =>
    _claro(context) ? const Color(0xFFF7F2FA) : const Color(0xFFCAC4D0);

Color fundoCoberto(BuildContext context) => _claro(context)
    ? const Color(0xFFF1EBF5)
    : Theme.of(context).colorScheme.surfaceContainer;

Color contornoCoberto(BuildContext context) => _claro(context)
    ? const Color(0xFFCFC5DB)
    : Theme.of(context).colorScheme.outline;

class PecaPequena extends StatelessWidget {
  const PecaPequena(
    this.papel, {
    super.key,
    this.cor = Side.white,
    required this.lado,
  });

  final Role papel;
  final Side cor;
  final double lado;

  @override
  Widget build(BuildContext context) => PieceWidget(
    piece: Piece(color: cor, role: papel),
    size: lado,
    pieceAssets: const ChessboardSettings().pieceAssets,
  );
}
