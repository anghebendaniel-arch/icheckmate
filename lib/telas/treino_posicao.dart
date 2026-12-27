import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Move, Side;
import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/diagnostico.dart';
import '../dominio/arvore.dart' show ultimoLanceJogado;
import '../dominio/lances_para_rever.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'avaliar_lance.dart';
import 'campos_do_repertorio.dart';
import 'conferir_selos.dart';
import 'estudo_aviso.dart';
import 'estudo_vista.dart';
import 'nome_da_abertura.dart';
import 'treino_fim.dart';
import 'treino_item.dart';
import 'treino_para_rever.dart';
import 'treino_selos.dart';

/// A posição de um lance para rever (T22): o lance do repertório e o que a
/// pessoa jogou, que ela pode guardar também se é bom. Continua no mesmo lance
/// quando a árvore muda, e fecha se ele sai do repertório.
class TelaDaPosicaoParaRever extends StatefulWidget {
  const TelaDaPosicaoParaRever({
    super.key,
    required this.lista,
    required this.inicial,
  });

  final ListaParaRever lista;

  /// O id do item.
  final int inicial;

  @override
  State<TelaDaPosicaoParaRever> createState() => _TelaDaPosicaoState();
}

class _TelaDaPosicaoState extends State<TelaDaPosicaoParaRever> {
  ListaParaRever get _lista => widget.lista;
  late ScaffoldMessengerState _mensageiro;

  /// O da tela; ao fechar porque ele saiu da lista, continua até o fim da
  /// animação.
  late LanceParaRever _item;
  late int _lugar;
  late int _total;
  late final ChessboardController _tabuleiro = ChessboardController(
    game: _dadosDoTabuleiro(),
  );

  @override
  void initState() {
    super.initState();
    _achar(widget.inicial);
    _lista.addListener(_aoMudar);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mensageiro = ScaffoldMessenger.of(context);
  }

  @override
  void dispose() {
    _lista.removeListener(_aoMudar);
    _tabuleiro.dispose();
    super.dispose();
  }

  /// Falso se o lance não está na lista.
  bool _achar(int id) {
    final lugar = _lista.itens.indexWhere((i) => i.id == id);
    if (lugar < 0) return false;
    _item = _lista.itens[lugar];
    _lugar = lugar;
    _total = _lista.itens.length;
    if (_item.paraAvaliar case final lance?) {
      _lista.avaliacoes.passarNaFrente(lance);
    }
    return true;
  }

  void _aoMudar() {
    if (!_achar(_item.id)) return fecharRota<void>(context);
    setState(() {});
  }

  GameData _dadosDoTabuleiro() {
    final ultimo = ultimoLanceJogado(_item.pergunta.lances);
    return dadosDoTabuleiro(
      _item.origem,
      ultimo == null ? null : Move.parse(ultimo.uci),
      aceita: false,
    );
  }

  /// Só vale para o lance que os botões mostravam: dois toques rápidos andam um.
  void _andar(LanceParaRever de, int quanto) {
    if (de.id != _item.id) return;
    final outro = _lista.itens.elementAtOrNull(_lugar + quanto);
    if (outro == null) return;
    setState(() => _achar(outro.id));
    _tabuleiro.updatePosition(_dadosDoTabuleiro(), animate: false);
  }

  /// O DESFAZER só vale aqui: depois de outra tela, ele levaria junto o que a
  /// pessoa tivesse acrescentado.
  void _abrir(Future<void> Function() tela) {
    _mensageiro.tirarAvisoDoEstudo();
    unawaited(tela());
  }

  bool get _naTela => mounted && (ModalRoute.of(context)?.isCurrent ?? false);

  void _avisar(String texto, {VoidCallback? desfazer}) {
    if (_naTela) _mensageiro.avisarNoEstudo(texto, desfazer: desfazer);
  }

  /// Só vale para o quadro que o botão mostrava: o 2º de dois toques rápidos
  /// pode chegar com o lance já guardado.
  Future<void> _guardar(LanceParaRever item) async {
    if (!identical(item, _item)) return;
    final textos = AppLocalizations.of(context);
    try {
      final id = await _lista.guardar(item);
      if (id == null) return;
      _avisar(
        textos.lanceFoiGuardado(item.jogado!),
        desfazer: () => unawaited(_desfazer(id)),
      );
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.gravarLance);
      _avisar(textos.naoFoiPossivelSalvar);
    }
  }

  Future<void> _desfazer(int id) async {
    final textos = AppLocalizations.of(context);
    try {
      await _lista.desfazer(id);
    } on StateError {
      // O lance já não está lá: o repertório mudou depois de guardar.
      _avisar(textos.naoDeuParaDesfazer);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.desfazerLance);
      _avisar(textos.naoFoiPossivelSalvar);
    }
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
        lista: _lista,
        item: item,
        builder: (context, r) => Scaffold(
          appBar: AppBar(
            leading: BackButton(
              key: const Key('posicao-voltar'),
              onPressed: () => fecharRota<void>(context),
            ),
            titleSpacing: 0,
            title: Text(textos.posicaoNaLista(_lugar + 1, _total)),
            actions: [
              IconButton(
                key: const Key('posicao-anterior'),
                tooltip: textos.lanceAnteriorDaLista,
                onPressed: _lugar == 0 ? null : () => _andar(item, -1),
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton(
                key: const Key('posicao-proxima'),
                tooltip: textos.proximoLanceDaLista,
                onPressed: _lugar == _total - 1 ? null : () => _andar(item, 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          // Embaixo de tudo, e os avisos por cima dele.
          bottomNavigationBar: SafeArea(
            top: false,
            child: BotoesDeBaixo(children: _botoes(textos, item, r)),
          ),
          body: _corpo(context, item, r),
        ),
      ),
    );
  }

  List<Widget> _botoes(
    AppLocalizations textos,
    LanceParaRever item,
    LanceAvaliado? r,
  ) {
    final lance = item.paraAvaliar;
    final podeGuardar =
        lance != null &&
        item.guardado == null &&
        !item.repete &&
        (r == null || ehBom(lance, r));
    return [
      OutlinedButton(
        key: const Key('posicao-estudo'),
        onPressed: () => _abrir(() => _lista.abrirNoEstudo(item)),
        child: Text(textos.abrirNoEstudo),
      ),
      if (podeGuardar)
        FilledButton(
          key: const Key('posicao-guardar'),
          onPressed: r == null ? null : () => unawaited(_guardar(item)),
          child: Text(textos.guardarTambem(item.jogado!)),
        ),
      if (item.paraMontar != null && _lista.acoes.montar != null)
        FilledButton(
          key: const Key('posicao-montar'),
          onPressed: () => _abrir(() => _lista.montar(context, item)),
          child: Text(textos.montarDaquiComAjuda),
        ),
    ];
  }

  Widget _corpo(BuildContext context, LanceParaRever item, LanceAvaliado? r) {
    final textos = AppLocalizations.of(context);
    final lance = item.paraAvaliar;
    final divisoria = Divider(
      height: 1,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ValueListenableBuilder(
            valueListenable: _lista.base,
            builder: (_, base, _) => NomeDaAbertura(
              abertura: base?.daLinhaDeChaves(
                item.pergunta.chaves(_lista.arvore.value),
              ),
              posicaoInicial: item.pergunta.naInicial,
            ),
          ),
          Center(child: _oTabuleiro(context, item, r)),
          if (!item.pergunta.naInicial)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 2),
              child: Text(
                textoDoCaminho(item.pergunta.lances),
                key: const Key('posicao-lances'),
                style: letraPequena(context),
              ),
            ),
          LinhaComTraco(
            cor: corDasSetas,
            child: _linha(context, item.numerado, textos.oDoSeuRepertorio),
          ),
          if (item.daPessoa != null) ...[
            divisoria,
            LinhaComTraco(
              cor: corDoLanceDaPessoa(item, r),
              child: _linha(
                context,
                item.jogado!,
                item.guardado != null
                    ? textos.agoraTambemNoSeuRepertorio
                    : textos.oQueVoceJogou,
                selo: item.guardado != null
                    ? SeloVerde(textos.jaGuardado)
                    : lance != null && r?.avaliacao != null
                    ? SeloDoLance(lance, r!)
                    : null,
              ),
            ),
          ],
          if (lance != null && item.repete && ehBom(lance, r))
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
              child: Text(
                textos.lanceRepetePosicao,
                key: const Key('posicao-repete'),
                style: letraPequena(context),
              ),
            ),
        ],
      ),
    );
  }

  /// "3… c5 · o que você jogou" e o selo, que desce com a fonte grande.
  Widget _linha(
    BuildContext context,
    String lance,
    String oQueE, {
    Widget? selo,
  }) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    runSpacing: 4,
    children: [
      Text.rich(
        TextSpan(
          text: lance,
          style: letraDoLance(context),
          children: [TextSpan(text: ' · $oQueE', style: letraPequena(context))],
        ),
      ),
      ?selo,
    ],
  );

  Widget _oTabuleiro(
    BuildContext context,
    LanceParaRever item,
    LanceAvaliado? r,
  ) =>
      // Sem toque, também para não segurar a rolagem.
      IgnorePointer(
        child: Chessboard(
          key: const Key('posicao-tabuleiro'),
          size: MediaQuery.sizeOf(context).shortestSide,
          controller: _tabuleiro,
          orientation: _lista.repertorio.cor == CorDoRepertorio.pretas
              ? Side.black
              : Side.white,
          shapes: setasParaRever(item, r),
          onMove: (_, {viaDragAndDrop}) {},
        ),
      );
}
