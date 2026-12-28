import 'package:dartchess/dartchess.dart' show Move;
import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/grupos_das_saidas.dart';
import '../dominio/posicao_da_saida.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'avaliar_lance.dart';
import 'cartao_de_repertorio.dart';
import 'conferir_selos.dart' show SeloDeTexto, letraPequena;
import 'montagem_etiquetas.dart';
import 'nome_da_abertura.dart';
import 'partidas_textos.dart';
import 'saidas_fluxo.dart';
import 'saidas_textos.dart';
import 'treino_item.dart';
import 'treino_lista.dart';
import 'treino_selos.dart';

import 'package:chessground/chessground.dart' show Shape;

/// As setas de uma posição das partidas: verdes as do repertório, e a do que a
/// pessoa jogou fora dele. Na do adversário, nenhuma.
Set<Shape> setasDaSaida(PosicaoDaSaida item, LanceAvaliado? r) =>
    setasDosLances(
      doRepertorio: [for (final l in item.doRepertorio) l.uci],
      daPessoa: switch (item.jogado) {
        final lance? => (
          uci: lance.uci,
          cor: corDoLanceDaPessoa(
            item.paraAvaliar,
            r,
            guardado: item.jogadoGuardado != null,
          ),
        ),
        null => null,
      },
    );

/// Os [itens], com o nome do repertório cada vez que ele muda. Trocados os itens,
/// a lista fica onde está, e o item em que o dedo já pousou é o que abre.
class ListaDePosicoes extends StatelessWidget {
  const ListaDePosicoes({
    super.key,
    required this.mesa,
    required this.itens,
    required this.repertorioDe,
    required this.aoTocar,
    this.antes = const [],
    this.depois,
  });

  final MesaDasSaidas mesa;
  final List<PosicaoDaSaida> itens;
  final Repertorio Function(int id) repertorioDe;

  /// Com o id do item.
  final ValueChanged<String> aoTocar;

  /// O que rola antes dos itens.
  final List<Widget> antes;

  /// Nulo: nada no fim.
  final Widget? depois;

  @override
  Widget build(BuildContext context) => ListView.builder(
    itemCount: antes.length + itens.length + (depois == null ? 0 : 1),
    findChildIndexCallback: (chave) {
      if (chave is! ValueKey<String>) return null;
      final i = itens.indexWhere((i) => i.posicao.id == chave.value);
      return i < 0 ? null : antes.length + i;
    },
    itemBuilder: (context, lugar) {
      if (lugar < antes.length) return antes[lugar];
      final i = lugar - antes.length;
      return i < itens.length ? _item(context, i) : depois!;
    },
  );

  Widget _item(BuildContext context, int i) {
    final item = itens[i];
    final id = item.posicao.repertorioId;
    final repertorio = repertorioDe(id);
    return Column(
      key: ValueKey(item.posicao.id),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (i > 0)
          Divider(
            height: 1,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        if (i == 0 || itens[i - 1].posicao.repertorioId != id)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: LinhaDoRepertorio(repertorio: repertorio, depois: ''),
          ),
        ItemDaSaida(
          key: Key('saida-${item.posicao.id}'),
          mesa: mesa,
          item: item,
          cor: repertorio.cor,
          aoTocar: () => aoTocar(item.posicao.id),
        ),
      ],
    );
  }
}

/// Um item das listas, no molde de "Lances para rever" (T22).
class ItemDaSaida extends StatelessWidget {
  const ItemDaSaida({
    super.key,
    required this.mesa,
    required this.item,
    required this.cor,
    required this.aoTocar,
  });

  final MesaDasSaidas mesa;
  final PosicaoDaSaida item;

  /// A do repertório.
  final CorDoRepertorio cor;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: aoTocar,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ComAAvaliacao(
        avaliacoes: mesa.avaliacoes,
        lance: item.paraAvaliar,
        builder: (context, r) => Row(
          children: [
            MiniTabuleiro(
              lado: 136,
              cor: cor,
              fen: item.chave,
              ultimoLance: switch (item.linha.lastOrNull) {
                final ultimo? => Move.parse(ultimo.uci),
                null => null,
              },
              formas: setasDaSaida(item, r),
            ),
            const SizedBox(width: 12),
            Expanded(child: _textos(context, r)),
          ],
        ),
      ),
    ),
  );

  Widget _textos(BuildContext context, LanceAvaliado? r) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final posicao = item.posicao;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          posicao is AdversarioSaiu
              ? lanceDoAdversario(item)
              : lancesGuardados(textos, item),
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: cores.onSurface,
          ),
        ),
        ValueListenableBuilder<BaseDeAberturas?>(
          valueListenable: mesa.base,
          builder: (context, base, _) =>
              switch (nomeDaVariante(base, item.chaves)) {
                null => const SizedBox.shrink(),
                final nome => Text(
                  nome,
                  style: TextStyle(fontSize: 13.5, color: cores.onSurface),
                ),
              },
        ),
        const SizedBox(height: 2),
        if (_oQueJogou(textos) case final jogou?)
          Text(jogou, style: letraPequena(context)),
        if (_selo(textos, r) case final selo?)
          Padding(padding: const EdgeInsets.only(top: 6), child: selo),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            textos.partidasEAUltima(
              posicao.partidas.length,
              diaPerto(posicao.ultima, mesa.fluxo.partidas.agora()),
            ),
            style: letraPequena(context).copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  String? _oQueJogou(AppLocalizations textos) => switch (item.posicao) {
    VoceSaiu(:final jogado) => textos.voceJogou(item.numerado(jogado.san)),
    AdversarioSaiu(respostas: [final uma]) => textos.voceJogou(
      item.numerado(uma.san),
    ),
    AdversarioSaiu(respostas: [final uma, ...]) => textos.voceJogouEOutros(
      item.numerado(uma.san),
    ),
    AdversarioSaiu() || Demorou() => null,
  };

  Widget? _selo(AppLocalizations textos, LanceAvaliado? r) =>
      switch (item.posicao) {
        VoceSaiu() => switch (r) {
          null => const CaixaDaAvaliacao(null),
          (avaliacao: null, perda: _) => null,
          final r => SeloDoLance(item.paraAvaliar!, r),
        },
        Demorou(:final tempo) => SeloDeTexto(
          textos.tempoEmGeral(segundosInteiros(textos, tempo)),
          cores: coresDaDemora,
        ),
        AdversarioSaiu() => null,
      };
}
