import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/linha_jogada.dart';
import '../l10n/app_localizations.dart';
import 'estudo_navegacao.dart';
import 'fichas_da_linha.dart';
import 'nome_da_abertura.dart';

/// Tabuleiro livre (TEC-02, A03; na barra de baixo desde a R01): os dois
/// lados jogam sem gravar. De cima para baixo: nome da abertura em 2 linhas,
/// tabuleiro, os 5 botões do estudo e o painel com as fichas da linha.
class TelaTabuleiroLivre extends StatefulWidget {
  const TelaTabuleiroLivre({super.key, required this.carregarAberturas});

  final Future<BaseDeAberturas> Function() carregarAberturas;

  @override
  State<TelaTabuleiroLivre> createState() => _TelaTabuleiroLivreState();
}

class _TelaTabuleiroLivreState extends State<TelaTabuleiroLivre> {
  LinhaJogada _linha = LinhaJogada.inicial();
  bool _pretasEmbaixo = false;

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
    _irPara(proxima);
  }

  void _irPara(LinhaJogada linha) {
    setState(() => _linha = linha);
    _tabuleiro.updatePosition(_dadosDoTabuleiro(), resetPremove: true);
  }

  /// Ir para [destino]; se não muda nada, botão apagado.
  VoidCallback? _ir(LinhaJogada destino) =>
      identical(destino, _linha) ? null : () => _irPara(destino);

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final abertura = _base?.daLinha(_linha.ateAMostrada);
    final sans = _linha.sans;
    return Scaffold(
      appBar: AppBar(title: Text(textos.tabuleiroLivre)),
      body: LayoutBuilder(
        builder: (context, limites) {
          // Quadrado na largura da tela; deitado, cabe na altura.
          final lado = math.min(limites.maxWidth, limites.maxHeight * 0.6);
          return Column(
            children: [
              NomeDaAbertura(
                abertura: abertura,
                posicaoInicial: _linha.noInicio || _base == null,
              ),
              Chessboard(
                key: const Key('tabuleiro'),
                size: lado,
                controller: _tabuleiro,
                orientation: _pretasEmbaixo ? Side.black : Side.white,
                onMove: _aoMover,
              ),
              NavegacaoDoEstudo(
                aoVirar: () => setState(() => _pretasEmbaixo = !_pretasEmbaixo),
                aoIrAoInicio: _ir(_linha.irAoInicio()),
                aoVoltar: _ir(_linha.voltar()),
                aoAvancar: _ir(_linha.avancar()),
                aoIrAoFim: _ir(_linha.irAoFim()),
              ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: cores.surfaceContainer,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 12, bottom: 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: FichasDaLinha(
                        fichas: [
                          for (var i = 0; i < sans.length; i++)
                            textoDaFicha(i, sans[i]),
                        ],
                        atual: _linha.indice - 1,
                        aoTocar: (i) => _irPara(_linha.irPara(i + 1)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
