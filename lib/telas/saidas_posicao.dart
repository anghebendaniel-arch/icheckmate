import 'dart:async';

import 'package:chessground/chessground.dart'
    show ChessboardController, GameData;
import 'package:material_ui/material_ui.dart';

import '../app/comparacao_das_partidas.dart';
import '../app/relatar_erro.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/grupos_das_saidas.dart';
import '../dominio/posicao_da_saida.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'avaliar_lance.dart';
import 'campos_do_repertorio.dart';
import 'estudo_aviso.dart';
import 'montagem_tipos.dart' show OrigemDaMontagem;
import 'posicao_pecas.dart';
import 'saidas_corpo.dart';
import 'saidas_fluxo.dart';
import 'saidas_partidas.dart';
import 'treino_fim.dart' show BotoesDeBaixo;
import 'treino_item.dart' show ComAAvaliacao;
import 'treino_para_rever.dart' show AcoesParaRever;
import 'treino_selos.dart' show ehBom;
import 'treinos_fluxo.dart';

/// Uma posição das partidas (C03): onde a pessoa saiu do repertório, onde o
/// adversário saiu ou onde ela demorou. Anda pelas da lista de onde veio, que
/// não muda por baixo dela, e fecha se a posição deixa de ser do caso dela.
class TelaDaPosicaoDaSaida extends StatefulWidget {
  const TelaDaPosicaoDaSaida({
    super.key,
    required this.mesa,
    required this.retrato,
    required this.posicoes,
    required this.lugar,
  });

  final MesaDasSaidas mesa;
  final RetratoDaComparacao retrato;

  /// As da lista à mostra, na ordem.
  final List<PosicaoDasPartidas> posicoes;
  final int lugar;

  @override
  State<TelaDaPosicaoDaSaida> createState() => _TelaDaPosicaoDaSaidaState();
}

class _TelaDaPosicaoDaSaidaState extends State<TelaDaPosicaoDaSaida> {
  MesaDasSaidas get _mesa => widget.mesa;
  late ScaffoldMessengerState _mensageiro;

  late List<PosicaoDasPartidas> _posicoes = widget.posicoes;
  late int _lugar = widget.lugar;

  /// O da tela; ao fechar porque ele saiu, continua até o fim da animação.
  late PosicaoDaSaida _item;

  /// Há lance a pedir dali em diante.
  late bool _treina;
  late final ChessboardController _tabuleiro = ChessboardController(
    game: _dadosDoTabuleiro(),
  );
  bool _ocupada = false;

  @override
  void initState() {
    super.initState();
    _mostrar(_naArvore(_posicoes[_lugar])!);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mensageiro = ScaffoldMessenger.of(context);
  }

  @override
  void dispose() {
    _tabuleiro.dispose();
    super.dispose();
  }

  PosicaoDaSaida? _naArvore(PosicaoDasPartidas posicao) =>
      _mesa.naArvore(posicao, widget.retrato);

  Repertorio get _repertorio =>
      widget.retrato.repertorios[_item.posicao.repertorioId]!.repertorio;
  ArvoreDoRepertorio get _arvore =>
      _mesa.arvoreDe(_repertorio.id, widget.retrato);
  FluxoDosTreinos get _fluxo => _mesa.fluxo.fluxoDosTreinos(_repertorio);

  void _mostrar(PosicaoDaSaida item) {
    _item = item;
    _treina =
        item.posicao is! AdversarioSaiu &&
        _fluxo.daquiEmDiante(_arvore, item.noEstudo) != null;
    if (item.paraAvaliar case final lance?) {
      _mesa.avaliacoes.passarNaFrente(lance);
    }
  }

  GameData _dadosDoTabuleiro() =>
      dadosDaPosicao(_item.chave, _item.linha.lastOrNull?.uci);

  /// Só vale para a posição que os botões mostravam: dois toques rápidos andam
  /// uma.
  void _andar(PosicaoDaSaida de, int quanto) {
    if (_ocupada || !identical(de, _item)) return;
    final outra = _posicoes.elementAtOrNull(_lugar + quanto);
    if (outra == null) return;
    _mensageiro.tirarAvisoDoEstudo();
    setState(() {
      _lugar += quanto;
      _mostrar(_naArvore(outra)!);
    });
    _tabuleiro.updatePosition(_dadosDoTabuleiro(), animate: false);
  }

  /// Uma ação por vez, e a árvore de novo depois dela.
  Future<void> _sozinha(Future<void> Function() acao) async {
    if (_ocupada) return;
    _ocupada = true;
    try {
      await (_mesa.emCurso = _comAArvoreNova(acao));
    } finally {
      _ocupada = false;
    }
  }

  Future<void> _comAArvoreNova(Future<void> Function() acao) async {
    final repertorio = _repertorio.id;
    final fluxo = _mesa.fluxo;
    await acao();
    unawaited(fluxo.comparacao.refazer());
    try {
      _mesa.lida(
        repertorio,
        await fluxo.arvores.observarArvore(repertorio).first,
      );
    } catch (erro, pilha) {
      return relatarErro(erro, pilha, AcaoDoApp.abrirRepertorio);
    }
    if (!mounted) return;
    final agora = _naArvore(_item.posicao);
    if (agora == null) return fecharRota<void>(context);
    setState(() {
      // As outras que saíram do caso delas não contam mais no "de 9".
      _posicoes = [
        for (final p in _posicoes)
          if (_naArvore(p) != null) p,
      ];
      _lugar = _posicoes.indexOf(agora.posicao);
      _mostrar(agora);
    });
    _tabuleiro.updatePosition(_dadosDoTabuleiro(), animate: false);
  }

  /// O DESFAZER só vale aqui, e o cálculo do Stockfish para: o motor é da
  /// [tela].
  void _abrir(Future<void> Function() tela) => unawaited(
    _sozinha(() {
      _mensageiro.tirarAvisoDoEstudo();
      return _mesa.avaliacoes.cobertoPor(tela);
    }),
  );

  void _abrirEstudo(PosicaoDaSaida item) =>
      _abrir(() => _acoes.abrirEstudo(item.noEstudo));

  void _treinar(PosicaoDaSaida item) => _abrir(() async {
    final fluxo = _fluxo;
    if (fluxo.daquiEmDiante(_arvore, item.noEstudo) case final rodada?) {
      await fluxo.abrirTreino(rodada);
    }
  });

  AcoesParaRever get _acoes => _fluxo.acoesPara(OrigemDaMontagem.partidas);

  /// As partidas não mudam a árvore: não é uma das ações de [_sozinha].
  Future<void> _verPartidas(PosicaoDaSaida item) async {
    if (_ocupada) return;
    _ocupada = true;
    _mensageiro.tirarAvisoDoEstudo();
    final fluxo = _mesa.fluxo;
    try {
      await _mesa.avaliacoes.cobertoPor(
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TelaDasPartidasDaPosicao(
              item: item,
              cor: _repertorio.cor,
              agora: fluxo.partidas.agora(),
              abrirPagina: fluxo.abrirPagina,
            ),
          ),
        ),
      );
    } finally {
      _ocupada = false;
    }
  }

  void _avisar(String texto, {VoidCallback? desfazer}) {
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      _mensageiro.avisarNoEstudo(texto, desfazer: desfazer);
    }
  }

  /// Só vale para o quadro que o botão mostrava: o 2º de dois toques rápidos
  /// pode chegar com o lance já guardado.
  Future<void> _guardar(PosicaoDaSaida item) async {
    if (!identical(item, _item)) return;
    final textos = AppLocalizations.of(context);
    final jogado = item.jogado!;
    await _sozinha(() async {
      try {
        final id = await _acoes.guardar(jogado);
        if (id == null) return;
        _avisar(
          textos.lanceFoiGuardado(item.numerado(jogado.san)),
          desfazer: () => unawaited(_desfazer(id)),
        );
      } catch (erro, pilha) {
        relatarErro(erro, pilha, AcaoDoApp.gravarLance);
        _avisar(textos.naoFoiPossivelSalvar);
      }
    });
  }

  Future<void> _desfazer(int id) async {
    final textos = AppLocalizations.of(context);
    await _sozinha(() async {
      try {
        await _acoes.desfazer(id);
      } on StateError {
        // O lance já não está lá: o repertório mudou depois de guardar.
        _avisar(textos.naoDeuParaDesfazer);
      } catch (erro, pilha) {
        relatarErro(erro, pilha, AcaoDoApp.desfazerLance);
        _avisar(textos.naoFoiPossivelSalvar);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final item = _item;
    return PopScope(
      onPopInvokedWithResult: (saiu, _) {
        if (saiu) _mensageiro.tirarAvisoDoEstudo();
      },
      child: ComAAvaliacao(
        avaliacoes: _mesa.avaliacoes,
        lance: item.paraAvaliar,
        builder: (context, r) => Scaffold(
          appBar: BarraDaPosicao(
            lugar: _lugar,
            total: _posicoes.length,
            aoAndar: (quanto) => _andar(item, quanto),
            depois: item.posicao is VoceSaiu ? _menu(textos, item) : null,
          ),
          // Embaixo de tudo, e os avisos por cima dele.
          bottomNavigationBar: SafeArea(
            top: false,
            child: BotoesDeBaixo(
              children: switch (item.posicao) {
                VoceSaiu() => [
                  ?_guardarOuMontar(textos, item, r),
                  _botaoDeTreinar(textos, item),
                ],
                AdversarioSaiu() => [
                  _botaoDoEstudo(textos, item),
                  if (_acoes.montar != null)
                    FilledButton(
                      key: const Key('posicao-montar'),
                      onPressed: _aoMontar(item),
                      child: Text(textos.montarDaquiComAjuda),
                    ),
                ],
                Demorou() => [
                  _botaoDoEstudo(textos, item),
                  _botaoDeTreinar(textos, item),
                ],
              },
            ),
          ),
          body: CorpoDaSaida(
            item: item,
            cor: _repertorio.cor,
            base: _mesa.base,
            agora: _mesa.fluxo.partidas.agora(),
            tabuleiro: _tabuleiro,
            avaliacao: r,
            aoVerPartidas: () => unawaited(_verPartidas(item)),
          ),
        ),
      ),
    );
  }

  /// Nula sem ter de onde partir: o lance do adversário repete uma posição.
  VoidCallback? _aoMontar(PosicaoDaSaida item) => switch (item.paraMontar) {
    null => null,
    final lances => () => _abrir(
      () => _acoes.montar!(context, _arvore, lances),
    ),
  };

  /// "Guardar 3… Bf5 também" nas condições da T22; guardado, a montagem.
  Widget? _guardarOuMontar(
    AppLocalizations textos,
    PosicaoDaSaida item,
    LanceAvaliado? r,
  ) {
    if (item.jogadoGuardado != null) {
      return _acoes.montar == null
          ? null
          : OutlinedButton(
              key: const Key('posicao-montar'),
              onPressed: _aoMontar(item),
              child: Text(textos.montarDaquiComAjuda),
            );
    }
    if (item.repete || r != null && !ehBom(item.paraAvaliar!, r)) return null;
    return OutlinedButton(
      key: const Key('posicao-guardar'),
      onPressed: r == null ? null : () => unawaited(_guardar(item)),
      child: Text(textos.guardarTambem(item.numerado(item.jogado!.san))),
    );
  }

  Widget _botaoDeTreinar(AppLocalizations textos, PosicaoDaSaida item) =>
      FilledButton(
        key: const Key('posicao-treinar'),
        onPressed: _treina ? () => _treinar(item) : null,
        child: Text(textos.treinarDaqui),
      );

  Widget _botaoDoEstudo(AppLocalizations textos, PosicaoDaSaida item) =>
      OutlinedButton(
        key: const Key('posicao-estudo'),
        onPressed: () => _abrirEstudo(item),
        child: Text(textos.abrirNoEstudo),
      );

  Widget _menu(AppLocalizations textos, PosicaoDaSaida item) =>
      PopupMenuButton<VoidCallback>(
        key: const Key('posicao-menu'),
        tooltip: textos.maisOpcoes,
        icon: const Icon(Icons.more_vert),
        onSelected: (acao) => acao(),
        itemBuilder: (_) => [
          PopupMenuItem(
            key: const Key('posicao-estudo'),
            value: () => _abrirEstudo(item),
            child: Text(textos.abrirNoEstudo),
          ),
        ],
      );
}
