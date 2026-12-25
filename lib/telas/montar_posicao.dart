import 'dart:async';
import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/posicao_montada.dart';
import '../dominio/posicao_no_motor.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'montar_faixa.dart';
import 'montar_opcoes.dart';

/// O que "Abrir" devolve: a posição, nula se nada mudou, e o lado embaixo.
typedef PosicaoAberta = ({Position? posicao, bool pretasEmbaixo});

/// Montar uma posição à mão (E03), em tela cheia por cima do Tabuleiro livre.
/// Nada é gravado: a tela devolve uma [PosicaoAberta], ou nada.
class TelaDeMontar extends StatefulWidget {
  const TelaDeMontar({
    super.key,
    required this.posicao,
    required this.pretasEmbaixo,
  });

  /// A que estava no tabuleiro.
  final Position posicao;
  final bool pretasEmbaixo;

  @override
  State<TelaDeMontar> createState() => _TelaDeMontarState();
}

class _TelaDeMontarState extends State<TelaDeMontar> {
  late final PosicaoMontada _comeco = PosicaoMontada.de(widget.posicao);
  late PosicaoMontada _montada = _comeco;
  late bool _pretasEmbaixo = widget.pretasEmbaixo;

  /// Com a mão, um toque sem querer não muda nada.
  FerramentaDeMontar _ferramenta = FerramentaDeMontar.mao;
  bool _perguntando = false;

  /// O Android tomou o dedo (o gesto de voltar): o tabuleiro o trata como peça
  /// solta fora, na mesma chamada.
  bool _toqueCancelado = false;

  /// Onde o dedo desceu, até ele editar alguma casa: num arraste rápido, o
  /// tabuleiro só avisa depois de uns 36 dp, já na casa vizinha.
  Square? _casaDoToque;
  int _dedos = 0;

  bool get _mudou => !_montada.igualA(_comeco);

  void _mudar(PosicaoMontada montada) => setState(() => _montada = montada);

  void _escolher(FerramentaDeMontar ferramenta) =>
      setState(() => _ferramenta = ferramenta);

  /// Chega duas vezes na mesma casa quando o dedo começa a arrastar.
  void _editar(Square casa) {
    var montada = _montada;
    for (final c in {?_casaDoToque, casa}) {
      montada = switch (_ferramenta.peca) {
        final peca? => montada.por(c, peca),
        null => montada.tirar(c),
      };
    }
    _casaDoToque = null;
    _mudar(montada);
  }

  void _aoTocar(Square? casa) {
    if (_dedos++ == 0) _casaDoToque = casa;
  }

  void _aoTirarODedo() {
    _dedos--;
    _casaDoToque = null;
  }

  void _soltar(Square? de, Square para, Piece _) {
    if (de != null) _mudar(_montada.mover(de, para));
  }

  void _soltarFora(Square casa) {
    if (!_toqueCancelado) _mudar(_montada.tirar(casa));
  }

  /// Vem antes de o tabuleiro saber do cancelamento, que chega na mesma
  /// chamada: a marca só vale para esse dedo.
  void _aoCancelarToque(PointerCancelEvent _) {
    _aoTirarODedo();
    _toqueCancelado = true;
    scheduleMicrotask(() => _toqueCancelado = false);
  }

  void _abrir(Position posicao) => fecharRota<PosicaoAberta>(context, (
    posicao: _mudou ? posicao : null,
    pretasEmbaixo: _pretasEmbaixo,
  ));

  Future<void> _perguntarESair() async {
    if (_perguntando) return;
    _perguntando = true;
    final descartar = await showDialog<bool>(
      context: context,
      builder: (_) => const _PerguntaDeDescartar(),
    );
    _perguntando = false;
    if ((descartar ?? false) && mounted) fecharRota<PosicaoAberta>(context);
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final (:posicao, :motivo) = _montada.conferir();
    final semMotor =
        posicao != null &&
        posicaoNoMotor(chaveDaPosicao(posicao)).situacao ==
            SituacaoNoMotor.naoAceita;
    return PopScope<PosicaoAberta>(
      canPop: !_mudou,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) unawaited(_perguntarESair());
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(textos.montarPosicao),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton(
                key: const Key('montar-abrir'),
                onPressed: posicao == null ? null : () => _abrir(posicao),
                child: Text(textos.abrirPosicao),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, limites) {
              final altura = limites.maxHeight;
              final opcoes = alturaDasOpcoesDeMontar(context, limites.maxWidth);
              final lado = math.min(
                limites.maxWidth,
                math.max(altura / 2, altura - 2 * alturaDaFaixa - opcoes),
              );
              return Column(
                children: [
                  _faixa(emCima: true),
                  // Fora da rolagem: dentro, arrastar uma peça rolaria a tela.
                  _tabuleiro(lado),
                  _faixa(emCima: false),
                  Expanded(
                    child: SingleChildScrollView(
                      child: OpcoesDeMontar(
                        montada: _montada,
                        motivo: motivo,
                        semMotor: semMotor,
                        aoMudar: _mudar,
                        aoVirar: () =>
                            setState(() => _pretasEmbaixo = !_pretasEmbaixo),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// A mão fica sempre em cima e a lixeira embaixo; as peças acompanham o
  /// tabuleiro.
  Widget _faixa({required bool emCima}) => FaixaDePecas(
    cor: emCima == _pretasEmbaixo ? Side.white : Side.black,
    ferramenta: emCima ? FerramentaDeMontar.mao : FerramentaDeMontar.lixeira,
    escolhida: _ferramenta,
    aoEscolher: _escolher,
  );

  Widget _tabuleiro(double lado) {
    final tabuleiro = ChessboardEditor(
      key: const Key('montar-tabuleiro'),
      size: lado,
      orientation: _pretasEmbaixo ? Side.black : Side.white,
      pieces: _montada.pecas,
      pointerMode: _ferramenta == FerramentaDeMontar.mao
          ? EditorPointerMode.drag
          : EditorPointerMode.edit,
      onEditedSquare: _editar,
      onDroppedPiece: _soltar,
      onDiscardedPiece: _soltarFora,
    );
    return Listener(
      onPointerDown: (toque) =>
          _aoTocar(tabuleiro.offsetSquare(toque.localPosition)),
      onPointerUp: (_) => _aoTirarODedo(),
      onPointerCancel: _aoCancelarToque,
      child: tabuleiro,
    );
  }
}

/// "Descartar a posição?": verdadeiro só em "Descartar".
class _PerguntaDeDescartar extends StatelessWidget {
  const _PerguntaDeDescartar();

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(textos.descartarAPosicao),
      content: Text(textos.oQueMontouNaoSeraGuardado),
      actions: [
        TextButton(
          onPressed: () => fecharRota(context, false),
          child: Text(textos.continuarEditando),
        ),
        TextButton(
          key: const Key('descartar-posicao'),
          onPressed: () => fecharRota(context, true),
          child: Text(textos.descartar),
        ),
      ],
    );
  }
}
