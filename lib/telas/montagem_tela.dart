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
import '../dominio/aberturas_para_montar.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'cartao_de_repertorio.dart';
import 'conferir_lance.dart' show corDaSetaDoQuePerde;
import 'estudo_vista.dart';
import 'montagem_controle.dart';
import 'montagem_fim.dart';
import 'montagem_ja_guardou.dart';
import 'montagem_lance_ruim.dart';
import 'montagem_moldura.dart';
import 'montagem_sugestoes.dart';
import 'motor_barra.dart' show corDaSetaDoMotor;
import 'nome_da_abertura.dart';

/// As setas das sugestões que não são a 1ª (#1565C0, 47%).
const _corDasOutras = Color(0x781565C0);

/// O tabuleiro diminui até aqui para as sugestões caberem.
const _menorTabuleiro = 160.0;

/// "Montar com ajuda" (R09b): o adversário joga, a pessoa escolhe a resposta, e
/// cada escolha é gravada. O andamento é do [ControleDaMontagem].
class TelaDaMontagem extends StatefulWidget {
  const TelaDaMontagem({
    super.key,
    required this.abertura,
    required this.base,
    required this.faixa,
    required this.gravacao,
    required this.motor,
    required this.preferencias,
    required this.carregarAberturas,
    required this.aoAbrirEstudo,
  });

  final AberturaParaMontar abertura;
  final BaseDeLances base;
  final FaixaDeRating faixa;
  final GravacaoDaMontagem gravacao;
  final MotorDeAnalise motor;
  final Preferencias preferencias;
  final Future<BaseDeAberturas> Function() carregarAberturas;

  /// O estudo entra no lugar desta tela; [treinar]: com a folha "Treinar".
  final void Function(int repertorioId, {required bool treinar}) aoAbrirEstudo;

  @override
  State<TelaDaMontagem> createState() => _TelaDaMontagemState();
}

class _TelaDaMontagemState extends State<TelaDaMontagem> {
  late final ControleDaMontagem _controle = ControleDaMontagem(
    abertura: widget.abertura,
    base: widget.base,
    faixa: widget.faixa,
    gravacao: widget.gravacao,
    motor: widget.motor,
    preferencias: widget.preferencias,
    decidirTroca: (decisao) => mounted
        ? mostrarJaGuardou(context, decisao)
        : Future<EscolhaDaTroca?>.value(),
    aoAvisar: _avisar,
  );
  late final ChessboardController _tabuleiro = ChessboardController(
    game: _dadosDoTabuleiro(),
  );
  BaseDeAberturas? _aberturas;

  /// A pergunta em que o "Mais N" foi aberto.
  String? _comTodas;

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
    _tabuleiro.updatePosition(_dadosDoTabuleiro());
    setState(() {});
  }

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
    final jogado = _controle.jogado;
    final ultimo = jogado ?? aqui.lance;
    return dadosDoTabuleiro(
      jogado?.destino ?? aqui.chave,
      ultimo == null ? null : Move.parse(ultimo.uci),
      aceita:
          jogado == null &&
          !_controle.calculando &&
          !_controle.ocupado &&
          _controle.ruim == null &&
          _controle.fim == null,
      lado: _brancas ? PlayerSide.white : PlayerSide.black,
    );
  }

  bool get _brancas => widget.abertura.cor == CorDoRepertorio.brancas;

  Set<Shape> get _setas {
    if (_controle.calculando || _controle.jogado != null) return const {};
    Arrow seta(String uci, Color cor) {
      final lance = NormalMove.fromUci(uci);
      return Arrow(color: cor, orig: lance.from, dest: lance.to);
    }

    final aVista = _controle.sugestoes.aVista;
    if (_controle.ruim case final ruim?) {
      return {
        if (aVista.firstOrNull case final primeira?)
          seta(primeira.lance.uci, corDaSetaDoMotor),
        seta(ruim.jogado.lance.uci, corDaSetaDoQuePerde),
      };
    }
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
    final textos = AppLocalizations.of(context);
    final fim = _controle.fim;
    final ruim = _controle.ruim;
    return PopScope(
      // O voltar do Android é igual ao X.
      onPopInvokedWithResult: (saiu, _) {
        if (saiu) _controle.sair();
      },
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 48,
          leading: IconButton(
            key: const Key('montagem-sair'),
            tooltip: textos.sairDaMontagem,
            onPressed: _sair,
            icon: const Icon(Icons.close),
          ),
          titleSpacing: 0,
          title: Text(
            widget.abertura.nome,
            style: const TextStyle(fontSize: 18),
          ),
          actions: [
            BolinhaDaCor(cor: widget.abertura.cor),
            const SizedBox(width: 16),
          ],
        ),
        // Embaixo de tudo, e os avisos por cima dele.
        bottomNavigationBar: fim != null
            ? null
            : SafeArea(
                top: false,
                child: ruim == null
                    ? RodapeDaMontagem(controle: _controle, aoParar: _parar)
                    : BotoesDoLanceRuim(_controle),
              ),
        body: SafeArea(
          top: false,
          bottom: fim != null,
          child: fim != null
              ? FimDaEtapaDaMontagem(
                  controle: _controle,
                  fim: fim,
                  abrirEstudo: _abrirEstudo,
                )
              : _pergunta(ruim),
        ),
      ),
    );
  }

  Widget _pergunta(LanceRuim? ruim) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AndamentoDaMontagem(_controle),
      NomeDaAbertura(
        abertura: _aberturas?.daLinhaDeChaves(_controle.aqui.chaves),
        posicaoInicial: false,
      ),
      Expanded(
        child: LayoutBuilder(
          builder: (context, espaco) {
            final painel = MediaQuery.textScalerOf(context).scale(150);
            // Deitado: o tabuleiro de um lado, as sugestões do outro.
            final deitado = espaco.maxWidth > espaco.maxHeight + 240;
            final lado = deitado
                ? espaco.maxHeight
                : [
                    espaco.maxWidth,
                    espaco.maxHeight,
                    math.max(_menorTabuleiro, espaco.maxHeight - painel),
                  ].reduce(math.min);
            return Flex(
              direction: deitado ? Axis.horizontal : Axis.vertical,
              children: [
                Chessboard(
                  key: const Key('montagem-tabuleiro'),
                  size: lado,
                  controller: _tabuleiro,
                  orientation: _brancas ? Side.white : Side.black,
                  shapes: _setas,
                  onMove: (lance, {viaDragAndDrop}) => _controle.jogar(lance),
                ),
                Expanded(child: _painel(ruim)),
              ],
            );
          },
        ),
      ),
    ],
  );

  Widget _painel(LanceRuim? ruim) {
    if (_controle.calculando) return const SizedBox.shrink();
    if (ruim != null) return AvisoDoLanceRuim(controle: _controle, ruim: ruim);
    final chave = _controle.aqui.chave;
    return SugestoesDaMontagem(
      controle: _controle,
      base: _aberturas,
      comTodas: _comTodas == chave,
      aoVerMais: () => setState(() => _comTodas = chave),
    );
  }
}
