import 'dart:async';
import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Move, NormalMove, Side;
import 'package:material_ui/material_ui.dart';

import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dados/gravacao_da_montagem.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import '../dominio/sessao_da_variante.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'conferir_lance.dart' show corDaSetaDoQuePerde;
import 'estudo_vista.dart';
import 'montagem_a_decidir.dart';
import 'montagem_controle.dart';
import 'montagem_fim.dart';
import 'montagem_ja_guardou.dart';
import 'montagem_moldura.dart';
import 'montagem_sugestoes.dart';
import 'motor_barra.dart' show corDaSetaDoMotor;
import 'nome_da_abertura.dart';

/// As setas das sugestões que não são a 1ª (#1565C0, 47%).
const _corDasOutras = Color(0x781565C0);

/// O tabuleiro diminui até aqui para as 4 sugestões caberem inteiras.
const _menorTabuleiro = 160.0;

/// Vai para o estudo do repertório; [treinar]: com a folha "Treinar".
typedef AbrirEstudo = void Function(int repertorioId, {required bool treinar});

/// "Montar com ajuda" (R09b): o adversário joga, a pessoa escolhe a resposta, e
/// cada escolha é gravada. O andamento é do [ControleDaMontagem].
class TelaDaMontagem extends StatefulWidget {
  const TelaDaMontagem({
    super.key,
    required this.comeco,
    required this.base,
    required this.faixa,
    required this.gravacao,
    required this.motor,
    required this.preferencias,
    required this.carregarAberturas,
    required this.aoAbrirEstudo,
    this.origem = OrigemDaMontagem.estudo,
    this.consulta,
    this.presa,
    this.aoAcabar,
  }) : assert((presa == null) == (aoAcabar == null));

  final ComecoDaMontagem comeco;
  final BaseDeLances base;
  final FaixaDeRating faixa;
  final GravacaoDaMontagem gravacao;
  final MotorDeAnalise motor;
  final Preferencias preferencias;
  final Future<BaseDeAberturas> Function() carregarAberturas;

  final AbrirEstudo aoAbrirEstudo;

  /// Aberta por um treino, que está embaixo (T22).
  final OrigemDaMontagem origem;

  /// A de quem abriu, para não reler a base; nula: uma nova.
  final ConsultaDaBase? consulta;

  /// Só as perguntas de uma variante (R14). No fim delas, sem a tela "Etapa
  /// pronta", [aoAcabar] recebe a árvore e tira esta tela.
  final SessaoDaVariante? presa;
  final void Function(ArvoreDoRepertorio)? aoAcabar;

  @override
  State<TelaDaMontagem> createState() => _TelaDaMontagemState();
}

class _TelaDaMontagemState extends State<TelaDaMontagem> {
  late final ControleDaMontagem _controle = ControleDaMontagem(
    comeco: widget.comeco,
    base: widget.base,
    faixa: widget.faixa,
    gravacao: widget.gravacao,
    motor: widget.motor,
    preferencias: widget.preferencias,
    decidirTroca: (decisao) => mounted
        ? mostrarJaGuardou(context, decisao)
        : Future<EscolhaDaTroca?>.value(),
    aoAvisar: _avisar,
    consulta: widget.consulta,
    presa: widget.presa,
  );
  late final ChessboardController _tabuleiro = ChessboardController(
    game: _dadosDoTabuleiro(),
  );
  BaseDeAberturas? _aberturas;

  @override
  void initState() {
    super.initState();
    _controle.addListener(_aoMudar);
    // A conta da etapa lê a base: só com a tela já desenhada.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controle.comecar();
    });
    widget.carregarAberturas().then(
      (base) {
        if (mounted) setState(() => _aberturas = base);
      },
      onError: (Object erro, StackTrace pilha) {
        // Sem a base, a tela fica sem o nome da abertura e das variantes.
        relatarErro(erro, pilha, AcaoDoApp.carregarAberturas);
      },
    );
  }

  @override
  void dispose() {
    _controle
      ..removeListener(_aoMudar)
      ..dispose();
    _tabuleiro.dispose();
    super.dispose();
  }

  void _aoMudar() {
    _tabuleiro.updatePosition(
      _dadosDoTabuleiro(),
      // Para outra linha, o tabuleiro troca de uma vez (R09d).
      animate: switch (_controle.espera?.passo) {
        PassoDaEspera.outraLinha || PassoDaEspera.maisAdiante => false,
        _ => true,
      },
    );
    setState(() {});
    if (_controle.fim != null) _acabar();
  }

  /// O fim de uma montagem presa a uma variante: uma vez só.
  void _acabar() {
    final aoAcabar = widget.aoAcabar;
    if (aoAcabar == null || _acabou || !mounted) return;
    _acabou = true;
    // Trocar esta tela não passa pelo PopScope.
    _controle.sair();
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    aoAcabar(_controle.arvore);
  }

  bool _acabou = false;

  void _avisar(AvisoDaMontagem aviso) {
    if (!mounted) return;
    final textos = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(switch (aviso) {
            AvisoDaMontagem.repete => textos.lanceRepetePosicao,
            AvisoDaMontagem.naoSalvou => textos.naoFoiPossivelSalvar,
          }),
        ),
      );
  }

  /// O lance que espera o Stockfish ou a gravação já aparece jogado.
  GameData _dadosDoTabuleiro() {
    final aqui = _controle.aqui;
    // No fim de uma presa, o tabuleiro fica como o último lance o deixou.
    final jogado =
        _controle.jogado ?? (_controle.fim == null ? null : _controle.ultimo);
    final (chave, ultimo) = switch (_controle.espera) {
      MomentoDaEspera(:final chave, :final lance) => (chave, lance),
      null => (jogado?.destino ?? aqui.chave, jogado ?? aqui.lance),
    };
    return dadosDoTabuleiro(
      chave,
      ultimo == null ? null : Move.parse(ultimo.uci),
      aceita:
          _controle.perguntando && jogado == null && _controle.aDecidir == null,
      lado: _brancas ? PlayerSide.white : PlayerSide.black,
    );
  }

  bool get _brancas => widget.comeco.cor == CorDoRepertorio.brancas;

  Set<Shape> get _setas {
    if (_controle.calculando ||
        _controle.jogado != null ||
        _controle.fim != null ||
        _controle.espera != null) {
      return const {};
    }
    Arrow seta(String uci, Color cor) {
      final lance = NormalMove.fromUci(uci);
      return Arrow(color: cor, orig: lance.from, dest: lance.to);
    }

    final aDecidir = _controle.aDecidir;
    final aVista = switch (aDecidir) {
      null => _controle.sugestoes.aVista,
      (:final jogado, gravidade: null, avaliacao: _, perda: _) =>
        _controle.melhoresAlemDe(jogado.lance).take(1).toList(),
      (:final jogado, gravidade: _, avaliacao: _, perda: _) =>
        _controle.melhoresAlemDe(jogado.lance),
    };
    return {
      // A 1ª por último, por cima das outras.
      for (final (i, s) in aVista.indexed.toList().reversed)
        seta(
          s.lance.uci,
          _controle.estaGuardado(s.lance)
              ? corDasSetas
              : i == 0
              ? corDaSetaDoMotor
              : _corDasOutras,
        ),
      if (aDecidir != null)
        seta(
          aDecidir.jogado.lance.uci,
          aDecidir.gravidade == null ? corDasSetas : corDaSetaDoQuePerde,
        ),
    };
  }

  void _sair() {
    _controle.sair();
    fecharRota<void>(context);
  }

  /// "Parar aqui": sem nada guardado, volta para Meus treinos.
  void _parar() {
    if (_controle.ocupado) return;
    _abrirEstudo(treinar: false);
  }

  void _abrirEstudo({required bool treinar}) {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    final id = _controle.repertorioId;
    if (id == null) return _sair();
    // Ir para o estudo não passa pelo PopScope.
    _controle.sair();
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    widget.aoAbrirEstudo(id, treinar: treinar);
  }

  @override
  Widget build(BuildContext context) {
    final fim = widget.presa == null ? _controle.fim : null;
    final aDecidir = _controle.aDecidir;
    return PopScope(
      // O voltar do Android é igual ao X.
      onPopInvokedWithResult: (saiu, _) {
        if (saiu) _controle.sair();
      },
      child: Scaffold(
        appBar: barraDaMontagem(context, _controle, aoSair: _sair),
        // Embaixo de tudo, e os avisos por cima dele.
        bottomNavigationBar: fim != null
            ? null
            : SafeArea(
                top: false,
                child: aDecidir == null
                    ? RodapeDaMontagem(controle: _controle, aoParar: _parar)
                    : BotoesDoAviso(_controle, aDecidir),
              ),
        body: SafeArea(
          top: false,
          bottom: fim != null,
          child: fim != null
              ? FimDaEtapaDaMontagem(
                  controle: _controle,
                  fim: fim,
                  abrirEstudo: _abrirEstudo,
                  origem: widget.origem,
                )
              : _pergunta(aDecidir),
        ),
      ),
    );
  }

  Widget _pergunta(LanceADecidir? aDecidir) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AndamentoDaMontagem(_controle),
      NomeDaAbertura(
        abertura: _aberturas?.daLinhaDeChaves(
          _controle.espera?.chaves ?? _controle.aqui.chaves,
        ),
        posicaoInicial: false,
      ),
      Expanded(
        child: LayoutBuilder(
          builder: (context, espaco) {
            // Deitado: o tabuleiro de um lado, as sugestões do outro.
            final deitado = espaco.maxWidth > espaco.maxHeight + 240;
            final lado = deitado
                ? espaco.maxHeight
                : [
                    espaco.maxWidth,
                    espaco.maxHeight,
                    math.max(
                      _menorTabuleiro,
                      espaco.maxHeight -
                          alturaDasSugestoes(
                            context,
                            _controle,
                            largura: espaco.maxWidth,
                          ),
                    ),
                  ].reduce(math.min);
            return Flex(
              direction: deitado ? Axis.horizontal : Axis.vertical,
              children: [
                Stack(
                  children: [
                    Chessboard(
                      key: const Key('montagem-tabuleiro'),
                      size: lado,
                      controller: _tabuleiro,
                      settings: ChessboardSettings(
                        animationDuration: _controle.animacao,
                      ),
                      orientation: _brancas ? Side.white : Side.black,
                      shapes: _setas,
                      onMove: (lance, {viaDragAndDrop}) => _controle.jogar(
                        lance,
                        arrastado: viaDragAndDrop ?? false,
                      ),
                    ),
                    // Sem aceitar lances, o tabuleiro não avisa do toque.
                    if (_controle.espera != null)
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _controle.pularEspera,
                        ),
                      ),
                  ],
                ),
                Expanded(child: _painel(aDecidir)),
              ],
            );
          },
        ),
      ),
    ],
  );

  Widget _painel(LanceADecidir? aDecidir) {
    if (_controle.calculando || _controle.fim != null) {
      return const SizedBox.shrink();
    }
    return aDecidir == null
        ? SugestoesDaMontagem(controle: _controle, base: _aberturas)
        : AvisoDoLance(
            controle: _controle,
            aDecidir: aDecidir,
            base: _aberturas,
          );
  }
}
