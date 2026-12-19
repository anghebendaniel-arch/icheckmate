import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/linha_jogada.dart';
import '../l10n/app_localizations.dart';

/// Tabuleiro livre (TEC-02; na barra de baixo desde a R01): tabuleiro, nome
/// da abertura da linha jogada e o botão "Recomeçar".
class TelaTabuleiroLivre extends StatefulWidget {
  const TelaTabuleiroLivre({super.key, required this.carregarAberturas});

  final Future<BaseDeAberturas> Function() carregarAberturas;

  @override
  State<TelaTabuleiroLivre> createState() => _TelaTabuleiroLivreState();
}

class _TelaTabuleiroLivreState extends State<TelaTabuleiroLivre> {
  LinhaJogada _linha = LinhaJogada.inicial();

  /// `null` enquanto a base carrega: o texto fica "Posição inicial" e o
  /// tabuleiro já aceita lances.
  BaseDeAberturas? _base;

  late final ChessboardController _tabuleiro = ChessboardController(
    game: _dadosDoTabuleiro(),
  );

  @override
  void initState() {
    super.initState();
    widget.carregarAberturas().then(
      (base) {
        if (mounted) setState(() => _base = base);
      },
      onError: (Object erro, StackTrace pilha) {
        // Sem a base, a tela segue com "Posição inicial". O registro em
        // aberturas_ultimo_erro e a tela de Diagnóstico vêm na TEC-03.
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: erro,
            stack: pilha,
            library: 'iCheckmate',
            context: ErrorDescription('ao carregar a base de aberturas'),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _tabuleiro.dispose();
    super.dispose();
  }

  GameData _dadosDoTabuleiro() {
    final posicao = _linha.atual;
    return GameData(
      fen: posicao.fen,
      lastMove: _linha.ultimoLance,
      playerSide: _linha.terminou ? PlayerSide.none : PlayerSide.both,
      sideToMove: posicao.turn,
      validMoves: makeLegalMoves(posicao),
      kingSquareInCheck: posicao.isCheck
          ? posicao.board.kingOf(posicao.turn)
          : null,
    );
  }

  void _aoMover(Move lance, {bool? viaDragAndDrop}) {
    final proxima = _linha.jogar(lance);
    if (proxima == null) return;
    setState(() => _linha = proxima);
    _tabuleiro.updatePosition(_dadosDoTabuleiro());
  }

  void _recomecar() {
    setState(() => _linha = LinhaJogada.inicial());
    _tabuleiro.updatePosition(_dadosDoTabuleiro(), resetPremove: true);
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final abertura = _base?.daLinha(_linha.posicoes);
    return Scaffold(
      appBar: AppBar(title: Text(textos.tabuleiroLivre)),
      body: LayoutBuilder(
        builder: (context, limites) {
          // Quadrado na largura da tela; deitado, cabe na altura.
          final lado = math.min(limites.maxWidth, limites.maxHeight * 0.75);
          return Column(
            children: [
              Chessboard(
                key: const Key('tabuleiro'),
                size: lado,
                controller: _tabuleiro,
                orientation: Side.white,
                onMove: _aoMover,
              ),
              const SizedBox(height: 16),
              Text(
                abertura?.rotulo ?? textos.posicaoInicial,
                key: const Key('nome-da-abertura'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              TextButton(
                key: const Key('recomecar'),
                onPressed: _recomecar,
                child: Text(textos.recomecar),
              ),
            ],
          );
        },
      ),
    );
  }
}
