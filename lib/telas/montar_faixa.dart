import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// O que o toque no tabuleiro de "Montar posição" faz: pôr [peca], tirar ou,
/// com a mão, arrastar.
class FerramentaDeMontar {
  const FerramentaDeMontar.por(Piece this.peca);
  const FerramentaDeMontar._() : peca = null;

  static const mao = FerramentaDeMontar._();
  static const lixeira = _Lixeira();

  final Piece? peca;

  @override
  bool operator ==(Object other) =>
      other is FerramentaDeMontar &&
      other.runtimeType == runtimeType &&
      other.peca == peca;

  @override
  int get hashCode => Object.hash(runtimeType, peca);
}

class _Lixeira extends FerramentaDeMontar {
  const _Lixeira() : super._();
}

/// As peças de uma faixa, na ordem, com o nome nas chaves.
const _pecas = {
  Role.king: 'rei',
  Role.queen: 'dama',
  Role.rook: 'torre',
  Role.bishop: 'bispo',
  Role.knight: 'cavalo',
  Role.pawn: 'peao',
};

const alturaDaFaixa = 48.0;

/// O escolhido, igual nos dois temas.
const _fundoDoEscolhido = Color(0xFFE8DEF8);
const _contornoDoEscolhido = Color(0xFF6750A4);

/// Uma faixa de "Montar posição" (E03): as 6 peças de [cor] e, no fim, a
/// [ferramenta] (a mão ou a lixeira).
class FaixaDePecas extends StatelessWidget {
  const FaixaDePecas({
    super.key,
    required this.cor,
    required this.ferramenta,
    required this.escolhida,
    required this.aoEscolher,
  });

  final Side cor;
  final FerramentaDeMontar ferramenta;
  final FerramentaDeMontar escolhida;
  final ValueChanged<FerramentaDeMontar> aoEscolher;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final escuro = cores.brightness == Brightness.dark;
    final daMao = ferramenta == FerramentaDeMontar.mao;
    return Container(
      height: alturaDaFaixa,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        // No escuro, a cor do tema esconderia as peças pretas.
        color: escuro ? const Color(0xFFCFC8D6) : cores.surfaceContainer,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Row(
        children: [
          for (final MapEntry(key: papel, value: nome) in _pecas.entries)
            _espaco(
              chave: 'montar-${cor == Side.white ? 'branca' : 'preta'}-$nome',
              rotulo: textos.nomeDaPeca(papel.name, cor.name),
              da: FerramentaDeMontar.por(Piece(color: cor, role: papel)),
              child: PieceWidget(
                piece: Piece(color: cor, role: papel),
                size: 38,
                pieceAssets: const ChessboardSettings().pieceAssets,
              ),
            ),
          _espaco(
            chave: daMao ? 'montar-mao' : 'montar-apagar',
            rotulo: daMao ? textos.moverPecas : textos.tirarPecas,
            da: ferramenta,
            child: Icon(
              daMao ? Icons.pan_tool_outlined : Icons.delete_outline,
              color: escuro ? const Color(0xFF49454F) : cores.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _espaco({
    required String chave,
    required String rotulo,
    required FerramentaDeMontar da,
    required Widget child,
  }) => Expanded(
    child: BotaoDeMontar(
      key: Key(chave),
      rotulo: rotulo,
      escolhido: da == escolhida,
      aoTocar: () => aoEscolher(da),
      raio: 10,
      decoracao: da == escolhida
          ? BoxDecoration(
              color: _fundoDoEscolhido,
              border: Border.all(color: _contornoDoEscolhido, width: 2),
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            )
          : const BoxDecoration(),
      child: child,
    ),
  );
}

/// Um botão que se escolhe, com o nome e o estado para o leitor de tela.
class BotaoDeMontar extends StatelessWidget {
  const BotaoDeMontar({
    super.key,
    required this.rotulo,
    required this.escolhido,
    required this.aoTocar,
    required this.raio,
    required this.decoracao,
    required this.child,
  });

  final String rotulo;
  final bool escolhido;

  /// Nula: apagado.
  final VoidCallback? aoTocar;
  final double raio;
  final BoxDecoration decoracao;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: aoTocar != null,
    selected: escolhido,
    label: rotulo,
    onTap: aoTocar,
    child: ExcludeSemantics(
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: decoracao,
          child: InkWell(
            onTap: aoTocar,
            borderRadius: BorderRadius.all(Radius.circular(raio)),
            child: Center(child: child),
          ),
        ),
      ),
    ),
  );
}
