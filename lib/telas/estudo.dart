import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../app/arquivos_do_aparelho.dart';
import '../app/conferencias.dart';
import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dados/repositorio_da_arvore.dart';
import '../dados/repositorio_de_repertorios.dart';
import '../dados/repositorio_de_treinos.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'estudo_aviso.dart';
import 'estudo_barra.dart';
import 'estudo_corpo.dart';
import 'estudo_gravar.dart';
import 'estudo_menu.dart';
import 'estudo_plano.dart';
import 'estudo_ramos.dart';
import 'estudo_treinar.dart';
import 'estudo_vista.dart';
import 'montagem_fluxo.dart' show MontarDaqui;
import 'motor_controle.dart';
import 'motor_na_tela.dart';

/// O estudo do repertório (R02b, R03, A01), em tela cheia por cima da
/// TelaPrincipal: nome da abertura em 2 linhas, tabuleiro com setas para os
/// lances guardados, 5 botões e o painel. Lance novo grava na hora, com
/// DESFAZER. A linha atual segue a árvore que chega do banco: a cada árvore,
/// é cortada antes do 1º lance que saiu. Com [linhaInicial] (aberto pela lista
/// de lances para rever ou pela conferência), começa nela e não mostra
/// "Treinar", "Treinos anteriores" nem "Conferir com o Stockfish".
class TelaDoEstudo extends StatefulWidget {
  const TelaDoEstudo({
    super.key,
    required this.repertorioId,
    required this.repertorios,
    required this.arvores,
    required this.treinos,
    required this.salvarArquivo,
    required this.preferencias,
    required this.motor,
    required this.conferencias,
    required this.carregarAberturas,
    this.linhaInicial,
    this.comOMotorLigado = false,
    this.treinarAoAbrir = false,
    this.montarDaqui,
  });

  final int repertorioId;
  final RepositorioDeRepertorios repertorios;
  final RepositorioDaArvore arvores;
  final RepositorioDeTreinos treinos;
  final SalvarArquivo salvarArquivo;
  final Preferencias preferencias;
  final MotorDeAnalise motor;
  final Conferencias conferencias;
  final Future<BaseDeAberturas> Function() carregarAberturas;
  final LinhaDoEstudo? linhaInicial;

  /// Aberto pela conferência (E06): ver [ControleDoMotor.jaLigado].
  final bool comOMotorLigado;

  /// Abre com a folha "Treinar" por cima ("Treinar agora", R09b).
  final bool treinarAoAbrir;

  /// "Montar daqui com ajuda" (R09c); nula, o item não aparece.
  final MontarDaqui? montarDaqui;

  @override
  State<TelaDoEstudo> createState() => _EstadoDoEstudo();
}

class _EstadoDoEstudo extends State<TelaDoEstudo>
    with
        RamosDoEstudo,
        MenuDoEstudo,
        TreinarDoEstudo,
        GravarNoEstudo,
        PlanoDoEstudo,
        MotorNaTela {
  @override
  MotorDeAnalise get motorDaTela => widget.motor;
  @override
  Preferencias get preferenciasDoMotor => widget.preferencias;
  @override
  UsoDoMotor get usoDoMotor => UsoDoMotor.estudo;
  @override
  ControleDoMotor criarControleDoMotor() => widget.comOMotorLigado
      ? ControleDoMotor.jaLigado(motorDaTela, preferenciasDoMotor)
      : super.criarControleDoMotor();

  StreamSubscription<List<Repertorio>>? _ativos;
  StreamSubscription<ArvoreDoRepertorio>? _observacao;
  Repertorio? _repertorio;
  @override
  Repertorio? get repertorio => _repertorio;
  ArvoreDoRepertorio? _arvore;
  @override
  ArvoreDoRepertorio? get arvore => _arvore;
  bool _falhou = false;
  BaseDeAberturas? _base;
  LinhaDoEstudo _linha = LinhaDoEstudo.inicial;
  @override
  LinhaDoEstudo get linha => _linha;

  /// Um lance grava, ou um apagar ou desfazer está em curso: nenhum toque
  /// vale (dois toques rápidos não gravam dois lances).
  @override
  bool ocupado = false;
  bool _virado = false;
  VistaDoEstudo _vista = VistaDoEstudo.inicial;
  late ScaffoldMessengerState _mensageiro;
  late final ChessboardController _tabuleiro = ChessboardController(
    game: _dadosDoTabuleiro(),
  );

  @override
  void initState() {
    super.initState();
    _ativos = widget.repertorios.observarAtivos().listen((todos) {
      if (!mounted) return;
      final antes = _repertorio?.cor;
      setState(() {
        _repertorio = todos
            .where((r) => r.id == widget.repertorioId)
            .firstOrNull;
        if (_repertorio?.cor != antes) _recalcular();
      });
      treinarSePedido();
    }, onError: falhaAoAbrir);
    _observacao = widget.arvores
        .observarArvore(widget.repertorioId)
        .listen(aoChegarArvore, onError: falhaAoAbrir);
    widget.carregarAberturas().then(
      (base) {
        if (!mounted) return;
        setState(() {
          _base = base;
          _recalcular();
        });
      },
      onError: (Object erro, StackTrace pilha) {
        // Sem a base, o nome fica "Posição inicial" (como no Tabuleiro livre).
        relatarErro(erro, pilha, AcaoDoApp.carregarAberturas);
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mensageiro = ScaffoldMessenger.of(context);
  }

  @override
  void dispose() {
    unawaited(_ativos?.cancel());
    unawaited(_observacao?.cancel());
    _tabuleiro.dispose();
    _mensageiro.tirarAvisoDoEstudo();
    super.dispose();
  }

  @override
  void falhaAoAbrir(Object erro, StackTrace pilha) {
    relatarErro(erro, pilha, AcaoDoApp.abrirRepertorio);
    if (!mounted) return;
    setState(() => _falhou = true);
    _mostrarNoMotor();
    soltarOPasso();
  }

  @override
  void aoChegarArvore(ArvoreDoRepertorio arvore) {
    if (!mounted) return;
    // A linha inicial só vale com a árvore: antes, o tabuleiro mostraria a
    // posição inicial com o último lance dela marcado.
    final inicial = _arvore == null ? widget.linhaInicial : null;
    if (_arvore == null) unawaited(lerSeHaTreinos());
    setState(() {
      _arvore = arvore;
      _falhou = false;
      _linha = (inicial ?? _linha).cortada(arvore);
      _recalcular();
    });
    concluirPendente();
    atualizarTabuleiro(animar: inicial == null);
    treinarSePedido();
  }

  void _recalcular() {
    _vista = VistaDoEstudo.calcular(
      _arvore,
      _linha,
      _base,
      cor: _repertorio?.cor,
      anotando: anotando,
    );
  }

  GameData _dadosDoTabuleiro() {
    final ultimo = ultimoLanceJogado(_linha.lances);
    return dadosDoTabuleiro(
      pendente?.chave ?? _vista.chave,
      pendente?.lance ?? (ultimo == null ? null : Move.parse(ultimo.uci)),
      aceita:
          pendente == null &&
          !ocupado &&
          _arvore != null &&
          !(_vista.anotado?.termina ?? false),
      // No modo plano, só a pessoa joga.
      lado: switch (anotando ? _repertorio?.cor : null) {
        null => PlayerSide.both,
        CorDoRepertorio.brancas => PlayerSide.white,
        CorDoRepertorio.pretas => PlayerSide.black,
      },
    );
  }

  @override
  void atualizarTabuleiro({bool animar = true}) {
    if (!mounted) return;
    _tabuleiro.updatePosition(_dadosDoTabuleiro(), animate: animar);
    _mostrarNoMotor();
  }

  /// O motor (E01) analisa o que o tabuleiro mostra, também com um lance
  /// gravando; sem a árvore ou no modo plano, nada.
  void _mostrarNoMotor() => motor.mostrar(
    _arvore == null || _falhou || anotando
        ? null
        : (
            chave: pendente?.chave ?? _vista.chave,
            antes: _linha.lances.length + (pendente == null ? 0 : 1),
          ),
  );

  @override
  void avisar(String texto, {VoidCallback? desfazer}) =>
      _mensageiro.avisarNoEstudo(texto, desfazer: desfazer);

  @override
  void tirarAviso() => _mensageiro.tirarAvisoDoEstudo();

  @override
  String chaveNaTela(ArvoreDoRepertorio arvore) => _linha.chaveAtual(arvore);

  @override
  void falhaAoSalvar(Object erro, StackTrace pilha, AcaoDoApp ao) {
    relatarErro(erro, pilha, ao);
    if (mounted) avisar(AppLocalizations.of(context).naoFoiPossivelSalvar);
  }

  @override
  void ocupar(bool ocupado) {
    if (!mounted) return;
    setState(() => this.ocupado = ocupado);
    atualizarTabuleiro();
  }

  /// [acao] só vale sem nada em curso.
  @override
  VoidCallback seLivre(VoidCallback acao) => () {
    if (!ocupado) acao();
  };

  @override
  void irPara(LinhaDoEstudo linha) {
    setState(() {
      _linha = linha;
      _recalcular();
    });
    atualizarTabuleiro();
  }

  void _aoMover(Move lance, {bool? viaDragAndDrop}) =>
      anotando ? jogarPasso(lance) : jogar(lance);

  @override
  Widget build(BuildContext context) {
    final r = _repertorio;
    return PopScope(
      canPop: !anotando && !painelParado,
      onPopInvokedWithResult: (saiu, _) {
        if (saiu) return _mensageiro.tirarAvisoDoEstudo();
        sairDoPlano();
      },
      child: Scaffold(
        // O teclado só abre numa janela: o tabuleiro não encolhe atrás dela.
        resizeToAvoidBottomInset: false,
        appBar: barraDoEstudo(
          context,
          repertorio: r,
          temLances: _arvore?.lances.isNotEmpty ?? false,
          comTreinar: widget.linhaInicial == null,
          comMenu: !anotando,
          aoTreinar: _falhou || anotando || (_arvore?.lances.isEmpty ?? true)
              ? null
              : () => unawaited(treinar()),
          aComentar: _falhou ? null : _vista.ultimoLance,
          aoComentar: comentar,
          temTreinos: temTreinos,
          aoVerTreinos: () => unawaited(verTreinosAnteriores()),
          comMontar: widget.linhaInicial == null && widget.montarDaqui != null,
          aoMontar:
              _arvore == null || _falhou || _linha.lances.any((l) => l.ehEspera)
              ? null
              : () => unawaited(montarDaqui()),
          aoConferir: () => unawaited(conferir()),
          aoUsarComoCapa: () {
            if (!ocupado) unawaited(usarComoCapa());
          },
          aoEditar: () {
            if (!ocupado && r != null) unawaited(editar(r));
          },
          aoExportar: () {
            if (!ocupado && r != null) unawaited(exportar(r));
          },
        ),
        body: r == null ? const SizedBox.shrink() : _corpo(r),
      ),
    );
  }

  Widget _corpo(Repertorio r) => CorpoDoEstudo(
    arvore: _arvore,
    falhou: _falhou,
    linha: _linha,
    vista: _vista,
    semBase: _base == null,
    tabuleiro: _tabuleiro,
    pretasEmbaixo: (r.cor == CorDoRepertorio.pretas) != _virado,
    mostrarSetas: pendente == null,
    painelParado: painelParado,
    faixa: faixaDoPlano(_vista.anotado),
    ocupado: ocupado,
    motor: motor,
    aoMover: _aoMover,
    aoTocarNoMotor: jogar,
    aoVirar: () => setState(() => _virado = !_virado),
    aoIrPara: irPara,
    aoApagar: (item) => unawaited(apagar(item)),
    aoApagarPlano: (espera) => unawaited(apagarPlano(espera)),
    aoAnotarPlano: anotarPlano,
    aoComentar: comentar,
  );
}
