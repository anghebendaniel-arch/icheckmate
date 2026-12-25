import 'dart:async';
import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dominio/aberturas.dart';
import '../dominio/diagnostico.dart';
import '../dominio/linha_jogada.dart';
import '../dominio/texto_colado.dart';
import '../l10n/app_localizations.dart';
import 'estudo_navegacao.dart';
import 'fichas_da_linha.dart';
import 'janela_de_colar.dart';
import 'motor_barra.dart';
import 'motor_bloco.dart';
import 'motor_na_tela.dart';
import 'motor_painel.dart';
import 'nome_da_abertura.dart';

/// Tabuleiro livre (TEC-02, A03; na barra de baixo desde a R01): os dois
/// lados jogam sem gravar. De cima para baixo: nome da abertura em 2 linhas,
/// tabuleiro, os 5 botões do estudo e o painel com as fichas da linha.
/// "Colar" troca a linha por um FEN ou um PGN (P05). O motor (E01) analisa a
/// posição mostrada, e tocar numa linha dele joga o lance.
class TelaTabuleiroLivre extends StatefulWidget {
  const TelaTabuleiroLivre({
    super.key,
    required this.carregarAberturas,
    required this.motor,
    required this.preferencias,
  });

  final Future<BaseDeAberturas> Function() carregarAberturas;
  final MotorDeAnalise motor;
  final Preferencias preferencias;

  @override
  State<TelaTabuleiroLivre> createState() => _TelaTabuleiroLivreState();
}

class _TelaTabuleiroLivreState extends State<TelaTabuleiroLivre>
    with MotorNaTela {
  @override
  MotorDeAnalise get motorDaTela => widget.motor;
  @override
  Preferencias get preferenciasDoMotor => widget.preferencias;

  LinhaJogada _linha = LinhaJogada.inicial();
  bool _pretasEmbaixo = false;
  bool _colando = false;

  /// `null` enquanto a base carrega: o texto fica "Posição inicial" (ou
  /// "Posição colada") e o tabuleiro já aceita lances.
  BaseDeAberturas? _base;

  late final ChessboardController _tabuleiro = ChessboardController(
    game: _dadosDoTabuleiro(),
  );

  @override
  void initState() {
    super.initState();
    _mostrarNoMotor();
    widget.carregarAberturas().then(
      (base) {
        if (mounted) setState(() => _base = base);
      },
      onError: (Object erro, StackTrace pilha) {
        // Sem a base, a tela segue com "Posição inicial"; o erro vai ao
        // Diagnóstico, em Aberturas.
        relatarErro(erro, pilha, AcaoDoApp.carregarAberturas);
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
    _mostrarNoMotor();
  }

  /// Vai a chave, sem os contadores: os de um FEN colado podem ser enormes.
  void _mostrarNoMotor() => motor.mostrar((
    chave: chaveDaPosicao(_linha.atual),
    antes: _linha.atual.ply,
  ));

  Future<void> _colar() async {
    // Dois toques: ler a área de transferência demora um pouco.
    if (_colando) return;
    _colando = true;
    try {
      final copiado = await lerAreaDeTransferencia();
      // A pessoa pode ter trocado de aba enquanto lia.
      if (!mounted || !Visibility.of(context)) return;
      final lido = await mostrarJanelaDeColar(context, copiado: copiado);
      if (lido != null && mounted) _abrir(lido);
    } finally {
      _colando = false;
    }
  }

  void _abrir(TextoColado lido) {
    if (lido.ladoEmbaixo case final lado?) _pretasEmbaixo = lado == Side.black;
    _irPara(lido.linha);
    final textos = AppLocalizations.of(context);
    final aviso = switch (lido.aviso) {
      AvisoDoTextoColado.semVariantes => textos.linhaSemVariantes,
      AvisoDoTextoColado.soOPrimeiroJogo => textos.linhaSoOPrimeiroJogo,
      null => null,
    };
    final avisos = ScaffoldMessenger.of(context)..removeCurrentSnackBar();
    if (aviso != null) avisos.showSnackBar(SnackBar(content: Text(aviso)));
  }

  /// Ir para [destino]; se não muda nada, botão apagado.
  VoidCallback? _ir(LinhaJogada destino) =>
      identical(destino, _linha) ? null : () => _irPara(destino);

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final abertura = _base?.daLinha(_linha.ateAMostrada);
    final saiDaInicial = _linha.saiDaInicial;
    return Scaffold(
      resizeToAvoidBottomInset: false, // ver tela_principal.dart
      appBar: AppBar(
        title: Text(textos.tabuleiroLivre),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonalIcon(
              key: const Key('colar'),
              onPressed: () => unawaited(_colar()),
              icon: const Icon(Icons.content_paste),
              label: Text(textos.colar),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, limites) {
          // Quadrado na largura da tela; deitado, cabe na altura.
          final lado = math.min(limites.maxWidth, limites.maxHeight * 0.6);
          return Column(
            children: [
              NomeDaAbertura(
                abertura: abertura,
                posicaoInicial:
                    saiDaInicial && (_linha.noInicio || _base == null),
                posicaoColada: !saiDaInicial,
              ),
              TabuleiroComMotor(
                motor: motor,
                lado: lado,
                pretasEmbaixo: _pretasEmbaixo,
                tabuleiro: (lado, melhor) => Chessboard(
                  key: const Key('tabuleiro'),
                  size: lado,
                  controller: _tabuleiro,
                  orientation: _pretasEmbaixo ? Side.black : Side.white,
                  shapes: comASetaDoMotor(const {}, melhor),
                  onMove: _aoMover,
                ),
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
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AltoDoPainel(
                          fichas: FichasDaLinha(
                            fichas: _linha.fichas,
                            atual: _linha.indice - 1,
                            aoTocar: (i) => _irPara(_linha.irPara(i + 1)),
                          ),
                          icones: [IconeDoMotor(motor: motor)],
                        ),
                        BlocoDoMotor(
                          motor: motor,
                          aoTocar: (linha) => _aoMover(linha.lance),
                        ),
                      ],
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
