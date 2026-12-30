// As peças pequenas de Aprender (R14): as cores do caminho e o círculo de um
// nível, provisório até as medalhas (R12b).
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Piece, Role, Side;
import 'package:material_ui/material_ui.dart';

import '../dominio/niveis_da_abertura.dart';
import 'relevo.dart';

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

/// A peça de cada nível.
Role pecaDoNivel(NivelDaAbertura nivel) => switch (nivel) {
  NivelDaAbertura.latao => Role.pawn,
  NivelDaAbertura.bronze => Role.knight,
  NivelDaAbertura.prata => Role.bishop,
  NivelDaAbertura.ouro => Role.rook,
  NivelDaAbertura.platina => Role.queen,
};

/// A do diamante (R12b), no fim do trilho.
const pecaDoDiamante = Role.king;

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

/// O círculo com a peça de um nível: contorno verde quando [completo]; senão,
/// cinza, com a peça apagada.
class CirculoDoNivel extends StatelessWidget {
  const CirculoDoNivel(
    this.papel, {
    super.key,
    required this.completo,
    required this.lado,
  });

  final Role papel;
  final bool completo;
  final double lado;

  @override
  Widget build(BuildContext context) => Container(
    width: lado,
    height: lado,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: corDoCartao(context),
      border: Border.all(
        width: lado / 14,
        color: completo ? corDoFeito(context) : contornoPorFazer(context),
      ),
    ),
    child: Opacity(
      opacity: completo ? 1 : 0.45,
      child: PecaPequena(papel, lado: lado * 0.7),
    ),
  );
}
