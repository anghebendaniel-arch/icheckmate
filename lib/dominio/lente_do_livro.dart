/// A base de lances vista pelo Livro (R17): só os lances de teoria, com a parte
/// das partidas de mestres no lugar da parte da faixa. Com ela, o percurso, as
/// sugestões, a duração e a montagem servem ao Livro como estão.
library;

import 'package:dartchess/dartchess.dart';

import 'aberturas.dart' show chaveDaPosicao;
import 'arvore.dart';
import 'base_de_lances.dart';
import 'consulta_da_base.dart';

/// Uma posição pelo Livro. As [respostas] são os lances que levam a uma posição de
/// teoria, também sem partidas de mestres (os que só estão na lista do Scid), cada
/// um com a parte dos mestres entre eles; [legais], os mesmos.
class LugarNoLivro extends LugarNaBase {
  LugarNoLivro(
    String chave,
    int mestres,
    List<LanceDaFaixa> respostas,
    this.legais,
  ) : super(chave, mestres, mestres, respostas, true);

  @override
  final List<LanceDaMontagem> legais;

  @override
  LanceDaMontagem? lance(String uci) =>
      legais.where((l) => l.uci == uci).firstOrNull ?? super.lance(uci);
}

class LenteDoLivro extends ConsultaDaBase {
  /// [daEtiqueta]: a da faixa da pessoa.
  LenteDoLivro(this.daEtiqueta) : super(daEtiqueta.base, daEtiqueta.faixa);

  /// Muda com a faixa; nada mais aqui depende dela.
  @override
  ConsultaDaBase daEtiqueta;

  @override
  LugarNaBase lerLugar(String chave) {
    final mestres = base.daChave(chave)?.partidasDeMestres ?? 0;
    if (!base.ehTeoria(chave)) {
      return LugarNaBase(chave, mestres, mestres, const [], false);
    }
    final lances = _deTeoria(chave);
    final partidas = {
      for (final l in lances)
        l.uci: base.daChave(l.destino)?.partidasDeMestres ?? 0,
    };
    final total = partidas.values.fold(0, (soma, n) => soma + n);
    final respostas =
        <LanceDaFaixa>[
          for (final MapEntry(key: uci, value: n) in partidas.entries)
            (uci: uci, partidas: n, parte: total == 0 ? 0 : n / total),
        ]..sort((a, b) {
          final porPartidas = b.partidas.compareTo(a.partidas);
          return porPartidas != 0 ? porPartidas : a.uci.compareTo(b.uci);
        });
    return LugarNoLivro(
      chave,
      mestres,
      List.unmodifiable(respostas),
      List.unmodifiable(lances),
    );
  }

  /// O que mais pesa na conta: de cada lance legal se faz só a posição a que ele
  /// leva; o lance, com o SAN, só dos que são de teoria.
  List<LanceDaMontagem> _deTeoria(String chave) {
    final posicao = posicaoDaChave(chave);
    return [
      for (final lance in _legais(posicao))
        if (base.ehTeoria(
          chaveDaPosicao(posicao.playUnchecked(posicao.normalizeMove(lance))),
        ))
          ?lanceDaMontagem(chave, lance, posicao),
    ];
  }

  static Iterable<NormalMove> _legais(Position posicao) sync* {
    for (final MapEntry(key: de, value: casas) in posicao.legalMoves.entries) {
      final peca = posicao.board.roleAt(de);
      for (final para in casas.squares) {
        if (peca == Role.pawn && SquareSet.backranks.has(para)) {
          for (final promocao in const [
            Role.queen,
            Role.rook,
            Role.bishop,
            Role.knight,
          ]) {
            yield NormalMove(from: de, to: para, promotion: promocao);
          }
        } else {
          yield NormalMove(from: de, to: para);
        }
      }
    }
  }

  /// Há teoria a jogar.
  @override
  bool segue(String chave) => lugar(chave).respostas.isNotEmpty;

  /// Um lance que sai da teoria acaba ali.
  @override
  bool andaPor(LanceDaMontagem lance) => base.ehTeoria(lance.destino);
}
