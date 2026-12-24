import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../app/arquivos_do_aparelho.dart';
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
import 'estudo_menu.dart';
import 'estudo_ramos.dart';
import 'estudo_treinar.dart';
import 'estudo_vista.dart';

/// O estudo do repertório (R02b, R03, A01), em tela cheia por cima da
/// TelaPrincipal: nome da abertura em 2 linhas, tabuleiro com setas para os
/// lances guardados, 5 botões e o painel. Lance novo grava na hora, com
/// DESFAZER. A linha atual segue a árvore que chega do banco: a cada árvore,
/// é cortada antes do 1º lance que saiu. Com [linhaInicial] (aberto pela lista
/// de lances para rever), começa nela e não mostra "Treinar" nem "Treinos
/// anteriores".
class TelaDoEstudo extends StatefulWidget {
  const TelaDoEstudo({
    super.key,
    required this.repertorioId,
    required this.repertorios,
    required this.arvores,
    required this.treinos,
    required this.salvarArquivo,
    required this.preferencias,
    required this.carregarAberturas,
    this.linhaInicial,
  });

  final int repertorioId;
  final RepositorioDeRepertorios repertorios;
  final RepositorioDaArvore arvores;
  final RepositorioDeTreinos treinos;
  final SalvarArquivo salvarArquivo;
  final Preferencias preferencias;
  final Future<BaseDeAberturas> Function() carregarAberturas;
  final LinhaDoEstudo? linhaInicial;

  @override
  State<TelaDoEstudo> createState() => _EstadoDoEstudo();
}

class _EstadoDoEstudo extends State<TelaDoEstudo>
    with RamosDoEstudo, MenuDoEstudo, TreinarDoEstudo {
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
  LancePendente? _pendente;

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
      setState(() {
        _repertorio = todos
            .where((r) => r.id == widget.repertorioId)
            .firstOrNull;
      });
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
    if (mounted) setState(() => _falhou = true);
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
    _concluirPendente();
    _atualizarTabuleiro(animar: inicial == null);
  }

  void _recalcular() {
    _vista = VistaDoEstudo.calcular(_arvore, _linha, _base);
  }

  GameData _dadosDoTabuleiro() => dadosDoTabuleiro(
    _pendente?.chave ?? _vista.chave,
    _pendente?.lance ??
        (_linha.naInicial ? null : Move.parse(_linha.lances.last.uci)),
    aceita: _pendente == null && !ocupado && _arvore != null,
  );

  void _atualizarTabuleiro({bool animar = true}) {
    if (!mounted) return;
    _tabuleiro.updatePosition(_dadosDoTabuleiro(), animate: animar);
  }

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
    _atualizarTabuleiro();
  }

  /// [acao] só vale sem nada em curso.
  @override
  VoidCallback seLivre(VoidCallback acao) => () {
    if (!ocupado) acao();
  };

  void _irPara(LinhaDoEstudo linha) {
    setState(() {
      _linha = linha;
      _recalcular();
    });
    _atualizarTabuleiro();
  }

  void _aoMover(Move lance, {bool? viaDragAndDrop}) {
    final arvore = _arvore;
    if (arvore == null || ocupado || _pendente != null) return;
    final deChave = _linha.chaveAtual(arvore);
    final jogada = arvore.oQueAconteceAoJogar(deChave, lance);
    switch (jogada.tipo) {
      case TipoDeJogada.jaExiste:
        _irPara(_linha.com(jogada.lanceExistente!));
      case TipoDeJogada.novo:
        unawaited(_gravar(deChave, jogada));
      case TipoDeJogada.repete:
        avisar(AppLocalizations.of(context).lanceRepetePosicao);
        _atualizarTabuleiro();
      case TipoDeJogada.ilegal:
        _atualizarTabuleiro();
    }
  }

  Future<void> _gravar(String deChave, Jogada jogada) async {
    final pendente = LancePendente(
      jogada.chaveDeDestino!,
      Move.parse(jogada.uci!)!,
      _linha.lances.length,
    );
    setState(() {
      _pendente = pendente;
      ocupado = true;
    });
    _atualizarTabuleiro();
    final ResultadoDaGravacao resultado;
    try {
      resultado = await widget.arvores.gravarLance(
        widget.repertorioId,
        deChave,
        jogada.uci!,
      );
    } catch (erro, pilha) {
      _desistirDoPendente();
      falhaAoSalvar(erro, pilha, AcaoDoApp.gravarLance);
      return;
    }
    if (!mounted) return;
    if (resultado.lanceId == null) {
      // O banco viu outra árvore (o lance já existe ou repete): nada gravou.
      _desistirDoPendente();
      if (resultado.tipo == TipoDeJogada.repete) {
        avisar(AppLocalizations.of(context).lanceRepetePosicao);
      }
      return;
    }
    pendente.lanceId = resultado.lanceId;
    _concluirPendente();
  }

  void _desistirDoPendente() {
    if (!mounted) return;
    setState(() {
      _pendente = null;
      ocupado = false;
    });
    _atualizarTabuleiro();
  }

  /// Anda para o lance novo quando a árvore com ele já chegou (o gravarLance
  /// e a árvore chegam em qualquer ordem); até lá, o tabuleiro fica no
  /// destino, sem piscar de volta.
  void _concluirPendente() {
    final pendente = _pendente;
    final arvore = _arvore;
    final id = pendente?.lanceId;
    if (pendente == null || arvore == null || id == null) return;
    final lance = arvore.lancePorId(id);
    if (lance == null) return;
    var linha = _linha.cortada(arvore);
    if (linha.posicaoAtual(arvore)?.id == lance.dePosicaoId) {
      linha = linha.com(lance);
    }
    setState(() {
      _linha = linha;
      _pendente = null;
      ocupado = false;
      _recalcular();
    });
    _atualizarTabuleiro();
    avisar(
      AppLocalizations.of(context)
          .entrouNoRepertorio(lanceNumerado(pendente.indice, lance.san)),
      desfazer: seLivre(() => unawaited(_desfazerLanceNovo(id))),
    );
  }

  Future<void> _desfazerLanceNovo(int lanceId) async {
    ocupar(true);
    try {
      await widget.arvores.apagarRamo(lanceId);
      if (mounted) _irPara(_linha.semOLanceDesfeito(lanceId));
    } on StateError {
      // O lance já não existe: o repertório mudou depois.
      if (mounted) avisar(AppLocalizations.of(context).naoDeuParaDesfazer);
    } catch (erro, pilha) {
      falhaAoSalvar(erro, pilha, AcaoDoApp.desfazerLance);
    } finally {
      ocupar(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _repertorio;
    return PopScope(
      onPopInvokedWithResult: (saiu, _) {
        if (saiu) _mensageiro.tirarAvisoDoEstudo();
      },
      child: Scaffold(
        // O teclado só abre numa janela: o tabuleiro não encolhe atrás dela.
        resizeToAvoidBottomInset: false,
        appBar: barraDoEstudo(
          context,
          repertorio: r,
          temLances: _arvore?.lances.isNotEmpty ?? false,
          comTreinar: widget.linhaInicial == null,
          aoTreinar: _falhou || (_arvore?.lances.isEmpty ?? true)
              ? null
              : () => unawaited(treinar()),
          aComentar: _falhou ? null : _vista.ultimoLance,
          aoComentar: comentar,
          temTreinos: temTreinos,
          aoVerTreinos: () => unawaited(verTreinosAnteriores()),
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
    mostrarSetas: _pendente == null,
    ocupado: ocupado,
    aoMover: _aoMover,
    aoVirar: () => setState(() => _virado = !_virado),
    aoIrPara: _irPara,
    aoApagar: (item) => unawaited(apagar(item)),
    aoComentar: comentar,
  );
}
