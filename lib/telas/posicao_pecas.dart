// As peças que a posição de um lance para rever (T22) e a de uma das partidas
// online (C03) dividem.
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Move, Side;
import 'package:material_ui/material_ui.dart';

import '../dominio/linha_do_estudo.dart' show textoDosLances;
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'conferir_selos.dart';
import 'estudo_vista.dart';

/// "1 de 9" e as setas de anterior e próxima; [depois], à direita delas.
class BarraDaPosicao extends StatelessWidget implements PreferredSizeWidget {
  const BarraDaPosicao({
    super.key,
    required this.lugar,
    required this.total,
    required this.aoAndar,
    this.depois,
  });

  /// Contado de 0.
  final int lugar;
  final int total;

  /// Um para trás ou um para a frente.
  final ValueChanged<int> aoAndar;
  final Widget? depois;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return AppBar(
      leading: BackButton(
        key: const Key('posicao-voltar'),
        onPressed: () => fecharRota<void>(context),
      ),
      titleSpacing: 0,
      title: Text(textos.posicaoNaLista(lugar + 1, total)),
      actions: [
        IconButton(
          key: const Key('posicao-anterior'),
          tooltip: textos.lanceAnteriorDaLista,
          onPressed: lugar == 0 ? null : () => aoAndar(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        IconButton(
          key: const Key('posicao-proxima'),
          tooltip: textos.proximoLanceDaLista,
          onPressed: lugar == total - 1 ? null : () => aoAndar(1),
          icon: const Icon(Icons.chevron_right),
        ),
        ?depois,
      ],
    );
  }
}

/// A posição [chave] parada, com o último lance marcado.
GameData dadosDaPosicao(String chave, String? ultimoUci) => dadosDoTabuleiro(
  chave,
  ultimoUci == null ? null : Move.parse(ultimoUci),
  aceita: false,
);

/// O tabuleiro na largura da tela, sem toque, também para não segurar a rolagem.
class TabuleiroDaPosicao extends StatelessWidget {
  const TabuleiroDaPosicao({
    super.key,
    required this.controle,
    required this.cor,
    required this.setas,
  });

  final ChessboardController controle;

  /// A que fica embaixo.
  final CorDoRepertorio cor;
  final Set<Shape> setas;

  @override
  Widget build(BuildContext context) => Center(
    child: IgnorePointer(
      child: Chessboard(
        key: const Key('posicao-tabuleiro'),
        size: MediaQuery.sizeOf(context).shortestSide,
        controller: controle,
        orientation: cor == CorDoRepertorio.pretas ? Side.black : Side.white,
        shapes: setas,
        onMove: (_, {viaDragAndDrop}) {},
      ),
    ),
  );
}

/// Os lances até a posição: "1. e4 c6 2. d4 d5".
class LancesDaPosicao extends StatelessWidget {
  const LancesDaPosicao(this.sans, {super.key});

  final Iterable<String> sans;

  @override
  Widget build(BuildContext context) => sans.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 2),
          child: Text(
            textoDosLances(sans),
            key: const Key('posicao-lances'),
            style: letraPequena(context),
          ),
        );
}

/// O traço da [cor], "3… c5 · o que você jogou" e o [selo], que desce com a fonte
/// grande.
class LinhaDoLance extends StatelessWidget {
  const LinhaDoLance({
    super.key,
    required this.cor,
    required this.lance,
    required this.oQueE,
    this.selo,
  });

  final Color cor;
  final String lance;
  final String oQueE;
  final Widget? selo;

  @override
  Widget build(BuildContext context) => LinhaComTraco(
    cor: cor,
    child: Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        Text.rich(
          TextSpan(
            text: lance,
            style: letraDoLance(context),
            children: [
              TextSpan(text: ' · $oQueE', style: letraPequena(context)),
            ],
          ),
        ),
        ?selo,
      ],
    ),
  );
}

/// O lance da pessoa não pode ser guardado: a árvore andaria em círculo.
class AvisoDeQueRepete extends StatelessWidget {
  const AvisoDeQueRepete({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
    child: Text(
      AppLocalizations.of(context).lanceRepetePosicao,
      key: const Key('posicao-repete'),
      style: letraPequena(context),
    ),
  );
}
