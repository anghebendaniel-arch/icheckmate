import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dados/repositorio_da_arvore.dart';
import '../dados/repositorio_de_repertorios.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'dialogo_de_repertorio.dart';
import 'estudo_barra.dart';
import 'estudo_corpo.dart';
import 'estudo_painel.dart';
import 'estudo_vista.dart';

/// O estudo do repertório (R02b, R03, A01), em tela cheia por cima da
/// TelaPrincipal: nome da abertura em 2 linhas, tabuleiro com setas para os
/// lances guardados, 5 botões e o painel. Lance novo grava na hora, com
/// DESFAZER. A linha atual segue a árvore que chega do banco: a cada árvore,
/// é cortada antes do 1º lance que saiu.
class TelaDoEstudo extends StatefulWidget {
  const TelaDoEstudo({
    super.key,
    required this.repertorioId,
    required this.repertorios,
    required this.arvores,
    required this.carregarAberturas,
  });

  final int repertorioId;
  final RepositorioDeRepertorios repertorios;
  final RepositorioDaArvore arvores;
  final Future<BaseDeAberturas> Function() carregarAberturas;

  @override
  State<TelaDoEstudo> createState() => _EstadoDoEstudo();
}

class _EstadoDoEstudo extends State<TelaDoEstudo> {
  StreamSubscription<List<Repertorio>>? _ativos;
  StreamSubscription<ArvoreDoRepertorio>? _observacao;
  Repertorio? _repertorio;
  ArvoreDoRepertorio? _arvore;
  bool _falhou = false;
  BaseDeAberturas? _base;
  LinhaDoEstudo _linha = LinhaDoEstudo.inicial;
  LancePendente? _pendente;

  /// Um lance grava, ou um apagar ou desfazer está em curso: nenhum toque
  /// vale (dois toques rápidos não gravam dois lances).
  bool _ocupado = false;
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
    }, onError: _falhaAoAbrir);
    _observacao = widget.arvores
        .observarArvore(widget.repertorioId)
        .listen(_aoChegarArvore, onError: _falhaAoAbrir);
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
        relatarErro(erro, pilha, 'ao carregar a base de aberturas');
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
    _tirarAviso();
    super.dispose();
  }

  /// O DESFAZER não vale fora do estudo.
  void _tirarAviso() {
    if (_mensageiro.mounted) _mensageiro.removeCurrentSnackBar();
  }

  void _falhaAoAbrir(Object erro, StackTrace pilha) {
    relatarErro(erro, pilha, 'ao abrir o repertório');
    if (mounted) setState(() => _falhou = true);
  }

  void _aoChegarArvore(ArvoreDoRepertorio arvore) {
    if (!mounted) return;
    setState(() {
      _arvore = arvore;
      _falhou = false;
      _linha = _linha.cortada(arvore);
      _recalcular();
    });
    _concluirPendente();
    _atualizarTabuleiro();
  }

  void _recalcular() {
    _vista = VistaDoEstudo.calcular(_arvore, _linha, _base);
  }

  GameData _dadosDoTabuleiro() => dadosDoTabuleiro(
    _pendente?.chave ?? _vista.chave,
    _pendente?.lance ??
        (_linha.naInicial ? null : Move.parse(_linha.lances.last.uci)),
    aceita: _pendente == null && !_ocupado && _arvore != null,
  );

  void _atualizarTabuleiro() {
    if (mounted) _tabuleiro.updatePosition(_dadosDoTabuleiro());
  }

  void _avisar(String texto, {VoidCallback? desfazer}) {
    _mensageiro
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texto),
          duration: Duration(seconds: desfazer == null ? 4 : 5),
          // Com ação, o padrão do material_ui é não sumir sozinho.
          persist: false,
          action: desfazer == null
              ? null
              : SnackBarAction(
                  label: AppLocalizations.of(context).desfazer,
                  onPressed: desfazer,
                ),
        ),
      );
  }

  void _falhaAoSalvar(Object erro, StackTrace pilha, String ao) {
    relatarErro(erro, pilha, ao);
    if (mounted) _avisar(AppLocalizations.of(context).naoFoiPossivelSalvar);
  }

  void _ocupar(bool ocupado) {
    if (!mounted) return;
    setState(() => _ocupado = ocupado);
    _atualizarTabuleiro();
  }

  /// [acao] só vale sem nada em curso.
  VoidCallback _seLivre(VoidCallback acao) => () {
    if (!_ocupado) acao();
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
    if (arvore == null || _ocupado || _pendente != null) return;
    final deChave = _linha.chaveAtual(arvore);
    final jogada = arvore.oQueAconteceAoJogar(deChave, lance);
    switch (jogada.tipo) {
      case TipoDeJogada.jaExiste:
        _irPara(_linha.com(jogada.lanceExistente!));
      case TipoDeJogada.novo:
        unawaited(_gravar(deChave, jogada));
      case TipoDeJogada.repete:
        _avisar(AppLocalizations.of(context).lanceRepetePosicao);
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
      _ocupado = true;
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
      _falhaAoSalvar(erro, pilha, 'ao gravar um lance');
      return;
    }
    if (!mounted) return;
    if (resultado.lanceId == null) {
      // O banco viu outra árvore (o lance já existe ou repete): nada gravou.
      _desistirDoPendente();
      if (resultado.tipo == TipoDeJogada.repete) {
        _avisar(AppLocalizations.of(context).lanceRepetePosicao);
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
      _ocupado = false;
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
      _ocupado = false;
      _recalcular();
    });
    _atualizarTabuleiro();
    _avisar(
      AppLocalizations.of(context)
          .entrouNoRepertorio(lanceNumerado(pendente.indice, lance.san)),
      desfazer: _seLivre(() => unawaited(_desfazerLanceNovo(id))),
    );
  }

  Future<void> _desfazerLanceNovo(int lanceId) async {
    _ocupar(true);
    try {
      await widget.arvores.apagarRamo(lanceId);
      if (mounted) _irPara(_linha.semOLanceDesfeito(lanceId));
    } on StateError {
      // O lance já não existe: o repertório mudou depois.
      if (mounted) _avisar(AppLocalizations.of(context).naoDeuParaDesfazer);
    } catch (erro, pilha) {
      _falhaAoSalvar(erro, pilha, 'ao desfazer um lance');
    } finally {
      _ocupar(false);
    }
  }

  Future<void> _apagar(ItemDoLance item) async {
    final arvore = _arvore;
    if (arvore == null) return;
    final textos = AppLocalizations.of(context);
    final r = arvore.planoDeApagar(item.lance).quantidadeDePosicoes;
    if (!await confirmarApagar(context, item.numerado, r) ||
        !mounted ||
        _ocupado) {
      return;
    }
    _ocupar(true);
    final RamoApagado ramo;
    try {
      ramo = await widget.arvores.apagarRamo(item.lance.id);
    } catch (erro, pilha) {
      _falhaAoSalvar(erro, pilha, 'ao apagar um lance');
      return;
    } finally {
      _ocupar(false);
    }
    if (!mounted) return;
    _avisar(
      textos.saiuDoRepertorio(item.numerado),
      desfazer: _seLivre(() => unawaited(_restaurar(ramo))),
    );
  }

  Future<void> _restaurar(RamoApagado ramo) async {
    _ocupar(true);
    try {
      await widget.arvores.restaurarRamo(ramo);
    } on StateError {
      // O restaurarRamo recusa: o repertório mudou depois do apagar.
      if (mounted) _avisar(AppLocalizations.of(context).naoDeuParaDesfazer);
    } catch (erro, pilha) {
      _falhaAoSalvar(erro, pilha, 'ao desfazer um apagar');
    } finally {
      _ocupar(false);
    }
  }

  Future<void> _usarComoCapa() async {
    final arvore = _arvore;
    if (arvore == null) return;
    final textos = AppLocalizations.of(context);
    try {
      await widget.arvores.escolherCapa(
        widget.repertorioId,
        _linha.chaveAtual(arvore),
      );
    } catch (erro, pilha) {
      _falhaAoSalvar(erro, pilha, 'ao escolher a capa');
      return;
    }
    if (mounted) _avisar(textos.posicaoVirouACapa);
  }

  Future<void> _editar(Repertorio r) => mostrarDialogoDeRepertorio(
    context,
    editando: r,
    gravar: (nome, descricao, _) =>
        widget.repertorios.editar(r.id, nome: nome, descricao: descricao),
  );

  @override
  Widget build(BuildContext context) {
    final r = _repertorio;
    return PopScope(
      onPopInvokedWithResult: (saiu, _) {
        if (saiu) _tirarAviso();
      },
      child: Scaffold(
        appBar: barraDoEstudo(
          context,
          repertorio: r,
          temLances: _arvore?.lances.isNotEmpty ?? false,
          aoUsarComoCapa: () {
            if (!_ocupado) unawaited(_usarComoCapa());
          },
          aoEditar: () {
            if (!_ocupado && r != null) unawaited(_editar(r));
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
    ocupado: _ocupado,
    aoMover: _aoMover,
    aoVirar: () => setState(() => _virado = !_virado),
    aoIrPara: _irPara,
    aoApagar: (item) => unawaited(_apagar(item)),
  );
}
