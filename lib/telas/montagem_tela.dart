import 'dart:async';

import 'package:chessground/chessground.dart';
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
import '../dominio/etapas_da_sessao.dart';
import '../dominio/relembrar.dart';
import '../dominio/sessao_da_variante.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'montagem_a_decidir.dart';
import 'efeito_do_resultado.dart';
import 'montagem_controle.dart';
import 'montagem_corpo.dart';
import 'montagem_fim.dart';
import 'montagem_ja_guardou.dart';
import 'montagem_lance_novo.dart';
import 'montagem_moldura.dart';
import 'relembrar_controle.dart';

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
  /// pronta", [aoAcabar] recebe a árvore e as etapas da sessão (R14c) e tira esta
  /// tela.
  final SessaoDaVariante? presa;
  final void Function(ArvoreDoRepertorio, List<EtapaDaSessao>)? aoAcabar;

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
    game: dadosDaMontagem(_controle, null),
  );
  BaseDeAberturas? _aberturas;

  /// A passagem do lance 1 até a primeira pergunta de uma presa (R14b). O
  /// Stockfish já confere a pergunta enquanto isso.
  ControleDoRelembrar? _relembrar;

  @override
  void initState() {
    super.initState();
    // A conta da etapa lê a base: só com a tela já desenhada.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controle
        ..addListener(_aoMudar)
        ..comecar();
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

  bool _abriu = false;

  /// As da sessão, numa presa; vazias até a 1ª conta acabar (R14c).
  List<EtapaDaSessao> _etapas = const [];

  /// Uma vez, quando a 1ª pergunta aparece: a conta de antes dela é em passos
  /// (R14c).
  void _comecarARelembrar() {
    if (_abriu || _controle.calculando) return;
    _abriu = true;
    final presa = widget.presa;
    if (presa == null) return;
    final escolhe = _controle.perguntando;
    _etapas = EtapaDaSessao.daSessao(escolhe: escolhe);
    if (!escolhe) return;
    final passagem = Relembrar(
      linha: _controle.aqui.caminho,
      cor: widget.comeco.cor,
      arvore: _controle.arvore,
      treinados: presa.treinados,
    );
    if (passagem.total == 0) return;
    _etapas = EtapaDaSessao.daSessao(
      escolhe: true,
      relembra: passagem.relembra,
    );
    _controle.relembrando = true;
    _relembrar = ControleDoRelembrar(passagem, aoAcabar: _pararDeRelembrar)
      ..addListener(_aoMudar)
      ..comecar();
  }

  /// A linha chegou à pergunta, que já está pronta.
  void _pararDeRelembrar() {
    final relembrar = _relembrar;
    _relembrar = null;
    _controle.relembrando = false;
    _aoMudar();
    // Ele ainda está avisando desta mudança.
    scheduleMicrotask(() => relembrar?.dispose());
  }

  @override
  void dispose() {
    _relembrar?.dispose();
    _controle
      ..removeListener(_aoMudar)
      ..dispose();
    _tabuleiro.dispose();
    super.dispose();
  }

  void _aoMudar() {
    _comecarARelembrar();
    _tabuleiro.updatePosition(
      dadosDaMontagem(_controle, _relembrar),
      // Para outra linha, o tabuleiro troca de uma vez (R09d).
      animate:
          !(_relembrar?.voltou ?? false) &&
          switch (_controle.espera?.passo) {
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
    aoAcabar(_controle.arvore, _etapas);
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

  void _sair() {
    _relembrar?.parar();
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
    final relembrar = _relembrar;
    return PopScope(
      // O voltar do Android é igual ao X.
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) return;
        _relembrar?.parar();
        _controle.sair();
      },
      child: Scaffold(
        appBar: barraDaMontagem(
          context,
          _controle,
          aoSair: _sair,
          relembrando: !(relembrar?.passagem.ensinando ?? true),
        ),
        // Embaixo de tudo, e os avisos por cima dele.
        bottomNavigationBar: fim != null
            ? null
            : SafeArea(
                top: false,
                child: relembrar != null
                    ? RodapeDoRelembrar(relembrar)
                    : aDecidir == null
                    ? RodapeDaMontagem(controle: _controle, aoParar: _parar)
                    : BotoesDoAviso(_controle, aDecidir),
              ),
        body: SafeArea(
          top: false,
          bottom: fim != null,
          child: fim != null
              // Já houve a espera do último lance: só aparece subindo (R14b).
              ? EfeitoDoResultado(
                  key: ValueKey(_controle.etapa),
                  child: FimDaEtapaDaMontagem(
                    controle: _controle,
                    fim: fim,
                    abrirEstudo: _abrirEstudo,
                    origem: widget.origem,
                  ),
                )
              : CorpoDaMontagem(
                  controle: _controle,
                  relembrar: relembrar,
                  etapas: _etapas,
                  tabuleiro: _tabuleiro,
                  aberturas: _aberturas,
                ),
        ),
      ),
    );
  }
}
