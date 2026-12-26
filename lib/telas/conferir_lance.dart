import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Move, NormalMove, Side;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/lances_a_conferir.dart';
import '../dominio/lances_conferidos.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../dominio/saida_do_motor.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'conferir_controle.dart';
import 'conferir_selos.dart';
import 'estudo_vista.dart';
import 'motor_barra.dart';
import 'motor_bloco.dart';
import 'nome_da_abertura.dart';
import 'treino_fim.dart';

/// Cor da seta do lance da pessoa (#C62828, 0,80).
const corDaSetaDoQuePerde = Color(0xCCC62828);

/// Um lance que perde vantagem (E06): o tabuleiro de antes dele, com o lance da
/// pessoa e o melhor. Continua no mesmo lance enquanto a lista cresce, e fecha
/// se ele sai do repertório.
class TelaDoLanceQuePerde extends StatefulWidget {
  const TelaDoLanceQuePerde({
    super.key,
    required this.controle,
    required this.inicial,
    required this.base,
    required this.abrirNoEstudo,
  });

  final ControleDaConferencia controle;
  final ChaveDoLance inicial;
  final ValueListenable<BaseDeAberturas?> base;

  /// Termina na volta do estudo, com a árvore já relida.
  final Future<void> Function(LinhaDoEstudo) abrirNoEstudo;

  @override
  State<TelaDoLanceQuePerde> createState() => _TelaDoLanceQuePerdeState();
}

class _TelaDoLanceQuePerdeState extends State<TelaDoLanceQuePerde> {
  /// O da tela; ao fechar porque ele saiu da lista, continua até o fim da
  /// animação.
  late LanceQuePerde _item;
  late int _lugar;
  late int _total;
  late final ChessboardController _tabuleiro = ChessboardController(
    game: _dadosDoTabuleiro(),
  );
  bool _estudoAberto = false;

  List<LanceQuePerde> get _lista => widget.controle.retrato?.perdem ?? const [];

  @override
  void initState() {
    super.initState();
    final lista = _lista;
    _lugar = lista.indexWhere((l) => l.chave == widget.inicial);
    _item = lista[_lugar];
    _total = lista.length;
    widget.controle.addListener(_aoMudar);
  }

  @override
  void dispose() {
    widget.controle.removeListener(_aoMudar);
    _tabuleiro.dispose();
    super.dispose();
  }

  void _aoMudar() {
    if (!_mostrar(_item.chave)) fecharRota<void>(context);
  }

  /// Falso se ele não está na lista.
  bool _mostrar(ChaveDoLance chave) {
    final lista = _lista;
    final lugar = lista.indexWhere((l) => l.chave == chave);
    if (lugar < 0) return false;
    final outro = chave != _item.chave;
    setState(() {
      _item = lista[lugar];
      _lugar = lugar;
      _total = lista.length;
    });
    if (outro) _tabuleiro.updatePosition(_dadosDoTabuleiro(), animate: false);
    return true;
  }

  GameData _dadosDoTabuleiro() {
    final ultimo = ultimoLanceJogado(_item.lance.antes.lances);
    return dadosDoTabuleiro(
      _item.chave.origem,
      ultimo == null ? null : Move.parse(ultimo.uci),
      aceita: false,
    );
  }

  /// Só vale para o lance que os botões mostravam: dois toques rápidos andam um.
  void _andar(LanceQuePerde de, int quanto) {
    if (de.chave != _item.chave) return;
    if (_lista.elementAtOrNull(_lugar + quanto) case final outro?) {
      _mostrar(outro.chave);
    }
  }

  /// Mostra o próximo; no último, o anterior; sem nenhum, volta à lista.
  void _manter(LanceQuePerde item) {
    if (item.chave != _item.chave) return;
    final lista = _lista;
    final outro =
        lista.elementAtOrNull(_lugar + 1) ??
        (_lugar > 0 ? lista[_lugar - 1] : null);
    if (outro != null) _mostrar(outro.chave);
    // Sem outro, ele sai da lista e a tela fecha.
    widget.controle.manter(item.chave);
  }

  Future<void> _abrirNoEstudo() async {
    if (_estudoAberto) return;
    _estudoAberto = true;
    await widget.abrirNoEstudo(_item.lance.antes);
    _estudoAberto = false;
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final item = _item;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => fecharRota<void>(context)),
        titleSpacing: 0,
        title: Text(textos.posicaoNaLista(_lugar + 1, _total)),
        actions: [
          IconButton(
            key: const Key('conferir-anterior'),
            tooltip: textos.lanceAnteriorDaLista,
            onPressed: _lugar == 0 ? null : () => _andar(item, -1),
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            key: const Key('conferir-proximo'),
            tooltip: textos.proximoLanceDaLista,
            onPressed: _lugar == _total - 1 ? null : () => _andar(item, 1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _nome(item),
                    Center(child: _oTabuleiro(context, item)),
                    const SizedBox(height: 6),
                    _OSeuLance(item),
                    _divisoria(context),
                    _OMelhor(item),
                    _divisoria(context),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                      child: Text(
                        textos.comoTrocarOLance,
                        style: _pequeno(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            BotoesDeBaixo(
              children: [
                OutlinedButton(
                  key: const Key('conferir-manter'),
                  onPressed: () => _manter(item),
                  child: Text(textos.manterOLance),
                ),
                FilledButton(
                  key: const Key('conferir-abrir-estudo'),
                  onPressed: () => unawaited(_abrirNoEstudo()),
                  child: Text(textos.abrirNoEstudo),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// O nome da posição no tabuleiro, como no estudo.
  Widget _nome(LanceQuePerde item) => ValueListenableBuilder(
    valueListenable: widget.base,
    builder: (_, base, _) {
      final arvore = widget.controle.arvore;
      return NomeDaAbertura(
        abertura: arvore == null
            ? null
            : base?.daLinhaDeChaves(item.lance.antes.chaves(arvore)),
        posicaoInicial: item.lance.antes.naInicial,
      );
    },
  );

  Widget _oTabuleiro(BuildContext context, LanceQuePerde item) {
    final doLance = NormalMove.fromUci(item.chave.uci);
    final melhor = item.melhor.lance;
    // Sem toque, também para não segurar a rolagem.
    return IgnorePointer(
      child: Chessboard(
        key: const Key('conferir-tabuleiro'),
        size: MediaQuery.sizeOf(context).shortestSide,
        controller: _tabuleiro,
        orientation: widget.controle.repertorio.cor == CorDoRepertorio.pretas
            ? Side.black
            : Side.white,
        shapes: {
          Arrow(color: corDaSetaDoMotor, orig: melhor.from, dest: melhor.to),
          Arrow(
            color: corDaSetaDoQuePerde,
            orig: doLance.from,
            dest: doLance.to,
          ),
        },
        onMove: (_, {viaDragAndDrop}) {},
      ),
    );
  }
}

Widget _divisoria(BuildContext context) =>
    Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant);

TextStyle _pequeno(BuildContext context) => TextStyle(
  fontSize: 12.5,
  color: Theme.of(context).colorScheme.onSurfaceVariant,
);

TextStyle _doLance(BuildContext context) => TextStyle(
  fontSize: 14.5,
  fontWeight: FontWeight.w600,
  color: Theme.of(context).colorScheme.onSurface,
);

/// A avaliação, um traço da cor da seta e o que vem à direita.
class _Linha extends StatelessWidget {
  const _Linha({
    required this.avaliacao,
    required this.cor,
    required this.child,
  });

  final Avaliacao avaliacao;
  final Color cor;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
    child: Row(
      children: [
        EtiquetaDaAvaliacao(avaliacao),
        const SizedBox(width: 10),
        Container(width: 4, height: 36, color: cor.withValues(alpha: 1)),
        const SizedBox(width: 10),
        Expanded(child: child),
      ],
    ),
  );
}

class _OSeuLance extends StatelessWidget {
  const _OSeuLance(this.item);

  final LanceQuePerde item;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = coresDaGravidade(context, item.gravidade);
    return _Linha(
      avaliacao: item.perda.depois,
      cor: corDaSetaDoQuePerde,
      // Com a fonte grande, a etiqueta da perda desce.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.lance.numerado, style: _doLance(context)),
              Text(textos.oSeuLance, style: _pequeno(context)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: cores.fundo,
              borderRadius: const BorderRadius.all(Radius.circular(8)),
            ),
            child: Text(
              textos.gravidadeEPerda(
                nomeDaGravidade(textos, item.gravidade),
                textoDaPerda(textos, item),
              ),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: cores.texto,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OMelhor extends StatelessWidget {
  const _OMelhor(this.item);

  final LanceQuePerde item;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return _Linha(
      avaliacao: item.perda.antes,
      cor: corDaSetaDoMotor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: item.melhor.numerado,
              style: _doLance(context),
              children: [
                if (item.melhor.continuacao.isNotEmpty)
                  TextSpan(
                    text: '  ${item.melhor.continuacao}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: cores.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            AppLocalizations.of(context).oMelhorDoStockfish,
            style: _pequeno(context),
          ),
        ],
      ),
    );
  }
}
