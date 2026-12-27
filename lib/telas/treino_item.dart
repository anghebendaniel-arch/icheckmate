import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Move, NormalMove;
import 'package:material_ui/material_ui.dart';

import '../dominio/arvore.dart' show ultimoLanceJogado;
import '../dominio/lances_para_rever.dart';
import '../dominio/repertorio.dart';
import '../dominio/treino.dart';
import '../l10n/app_localizations.dart';
import 'avaliar_lance.dart';
import 'cartao_de_repertorio.dart';
import 'conferir_selos.dart' show letraPequena;
import 'estudo_vista.dart' show corDasSetas;
import 'icone_do_treino.dart';
import 'montagem_etiquetas.dart';
import 'treino_para_rever.dart';
import 'treino_selos.dart';

/// A seta do lance do repertório e, por cima, a do lance da pessoa.
Set<Shape> setasParaRever(LanceParaRever item, LanceAvaliado? r) {
  Arrow seta(String uci, Color cor) {
    final lance = NormalMove.fromUci(uci);
    return Arrow(color: cor, orig: lance.from, dest: lance.to);
  }

  return {
    seta(item.lance.uci, corDasSetas),
    if (item.daPessoa case final daPessoa?)
      seta(daPessoa.uci, corDoLanceDaPessoa(item, r)),
  };
}

/// [builder] de novo só quando chega a avaliação de [item].
class ComAAvaliacao extends StatelessWidget {
  const ComAAvaliacao({
    super.key,
    required this.lista,
    required this.item,
    required this.builder,
  });

  final ListaParaRever lista;
  final LanceParaRever item;
  final Widget Function(BuildContext, LanceAvaliado?) builder;

  @override
  Widget build(BuildContext context) => switch (item.paraAvaliar) {
    null => builder(context, null),
    final lance => ValueListenableBuilder(
      valueListenable: lista.avaliacoes.de(lance),
      builder: (context, r, _) => builder(context, r),
    ),
  };
}

/// Um item da lista "Lances para rever" (T22).
class ItemParaRever extends StatelessWidget {
  const ItemParaRever({
    super.key,
    required this.lista,
    required this.item,
    required this.aoTocar,
  });

  final ListaParaRever lista;
  final LanceParaRever item;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: aoTocar,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ComAAvaliacao(
        lista: lista,
        item: item,
        builder: (context, r) => Row(
          children: [
            _tabuleiro(r),
            const SizedBox(width: 12),
            Expanded(child: _textos(context, r)),
          ],
        ),
      ),
    ),
  );

  Widget _tabuleiro(LanceAvaliado? r) {
    final CorDoRepertorio cor = lista.repertorio.cor;
    final ultimo = ultimoLanceJogado(item.pergunta.lances);
    return Stack(
      children: [
        MiniTabuleiro(
          lado: 136,
          cor: cor,
          fen: item.origem,
          ultimoLance: ultimo == null ? null : Move.parse(ultimo.uci),
          formas: setasParaRever(item, r),
        ),
        Positioned(
          left: 3,
          top: 3,
          child: switch (item.resultado) {
            ResultadoDoLance.errado ||
            ResultadoDoLance.certo => IconeDoTreino.errado,
            ResultadoDoLance.comDica => IconeDoTreino.dica,
            ResultadoDoLance.resposta => IconeDoTreino.resposta,
          }.comLado(28),
        ),
      ],
    );
  }

  Widget _textos(BuildContext context, LanceAvaliado? r) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final lance = item.paraAvaliar;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.numerado,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: cores.onSurface,
          ),
        ),
        if (lista.nomeDe(item) case final nome?)
          Text(nome, style: TextStyle(fontSize: 13.5, color: cores.onSurface)),
        const SizedBox(height: 2),
        Text(switch (item.jogado) {
          final jogado? => textos.voceJogou(jogado),
          null when item.resultado == ResultadoDoLance.resposta =>
            textos.viuAResposta,
          null when item.resultado == ResultadoDoLance.comDica =>
            textos.comDica,
          null => textos.voceJogou(''),
        }, style: letraPequena(context)),
        if (lance != null && (r == null || r.avaliacao != null))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: r == null
                ? const CaixaDaAvaliacao(null)
                : SeloDoLance(lance, r),
          ),
      ],
    );
  }
}
