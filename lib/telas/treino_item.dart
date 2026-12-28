import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Move, NormalMove, Square;
import 'package:material_ui/material_ui.dart';

import '../dominio/arvore.dart' show ultimoLanceJogado;
import '../dominio/lances_a_conferir.dart' show ChaveDoLance;
import '../dominio/lances_para_rever.dart';
import '../dominio/repertorio.dart';
import '../dominio/treino.dart';
import '../l10n/app_localizations.dart';
import 'avaliacoes_do_treino.dart';
import 'avaliar_lance.dart';
import 'cartao_de_repertorio.dart';
import 'conferir_selos.dart' show letraPequena;
import 'estudo_vista.dart' show corDasSetas;
import 'icone_do_treino.dart';
import 'montagem_etiquetas.dart';
import 'treino_para_rever.dart';
import 'treino_selos.dart';

/// As setas, na ordem em que são desenhadas: as do repertório, verdes, e por
/// cima a [daPessoa]. As que saem da mesma casa na mesma direção ficam juntas, a
/// mais curta por cima: senão, a mais comprida a esconderia (T22b).
Set<Shape> setasDosLances({
  required Iterable<String> doRepertorio,
  ({String uci, Color cor})? daPessoa,
}) {
  final grupos = <(Square, int, int), List<(int, Arrow)>>{};
  void por(String uci, Color cor) {
    final NormalMove(from: de, to: para) = NormalMove.fromUci(uci);
    final colunas = para.file - de.file;
    final filas = para.rank - de.rank;
    final passo = colunas.gcd(filas);
    final direcao = (de, colunas ~/ passo, filas ~/ passo);
    // O grupo vai para o fim: quem chegou por último fica por cima dos outros.
    final grupo = grupos.remove(direcao) ?? [];
    grupos[direcao] = grupo
      ..add((passo, Arrow(color: cor, orig: de, dest: para)))
      ..sort((a, b) => b.$1.compareTo(a.$1));
  }

  for (final uci in doRepertorio) {
    por(uci, corDasSetas);
  }
  if (daPessoa case (:final uci, :final cor)) por(uci, cor);
  return {
    for (final grupo in grupos.values)
      for (final (_, seta) in grupo) seta,
  };
}

/// As de um lance para rever.
Set<Shape> setasParaRever(LanceParaRever item, LanceAvaliado? r) =>
    setasDosLances(
      doRepertorio: [item.lance.uci],
      daPessoa: switch (item.daPessoa) {
        final lance? => (uci: lance.uci, cor: corNoItem(item, r)),
        null => null,
      },
    );

Color corNoItem(LanceParaRever item, LanceAvaliado? r) =>
    corDoLanceDaPessoa(item.paraAvaliar, r, guardado: item.guardado != null);

/// [builder] de novo só quando chega a avaliação do [lance]; nulo, sem ela.
class ComAAvaliacao extends StatelessWidget {
  const ComAAvaliacao({
    super.key,
    required this.avaliacoes,
    required this.lance,
    required this.builder,
  });

  final AvaliacoesDoTreino avaliacoes;
  final ChaveDoLance? lance;
  final Widget Function(BuildContext, LanceAvaliado?) builder;

  @override
  Widget build(BuildContext context) => switch (lance) {
    null => builder(context, null),
    final lance => ValueListenableBuilder(
      valueListenable: avaliacoes.de(lance),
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
        avaliacoes: lista.avaliacoes,
        lance: item.paraAvaliar,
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
