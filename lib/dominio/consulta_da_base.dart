/// A base de lances vista numa faixa de rating (R09b), com o que já foi lido em
/// memória: a base não muda, e a conta da montagem passa pelas mesmas posições
/// a cada lance guardado.
library;

import 'package:dartchess/dartchess.dart';

import 'arvore.dart';
import 'base_de_lances.dart';
import 'duracao_da_teoria.dart';

/// Com menos partidas que isto na faixa, a posição encerra o ramo.
const partidasParaSeguir = 20;

/// Um lance legal, na forma padrão (ver [LanceNormalizado]), e de onde ele sai.
typedef LanceDaMontagem = ({
  String origem,
  String uci,
  String san,
  String destino,
});

/// O lance [uci] na posição [origem]; nulo se é ilegal.
LanceDaMontagem? lanceDaMontagem(String origem, Move lance, [Position? de]) {
  final jogado = normalizarLance(de ?? posicaoDaChave(origem), lance);
  return jogado == null
      ? null
      : (
          origem: origem,
          uci: jogado.uci,
          san: jogado.san,
          destino: jogado.chaveDeDestino,
        );
}

/// Uma posição na faixa da consulta.
class LugarNaBase {
  LugarNaBase(
    this.chave,
    this.partidas,
    this.partidasDeMestres,
    this.respostas,
    this.ehTeoria,
  );

  final String chave;

  /// As partidas da faixa; 0 se a posição não está na base.
  final int partidas;
  final int partidasDeMestres;

  /// Os lances jogados na faixa, do mais jogado ao menos.
  final List<LanceDaFaixa> respostas;
  final bool ehTeoria;

  late final Position posicao = posicaoDaChave(chave);

  /// Mate ou empate.
  late final bool acabou = posicao.isGameOver;

  final Map<String, LanceDaMontagem?> _lances = {};

  /// O lance [uci], nulo se a base trouxer um que não é legal aqui.
  LanceDaMontagem? lance(String uci) => _lances.putIfAbsent(uci, () {
    final lance = Move.parse(uci);
    return lance == null ? null : lanceDaMontagem(chave, lance, posicao);
  });

  /// Todos os lances legais, com cada promoção.
  List<LanceDaMontagem> get legais => _legais;
  late final List<LanceDaMontagem> _legais = [
    for (final MapEntry(key: de, value: casas) in posicao.legalMoves.entries)
      for (final para in casas.squares)
        if (posicao.board.roleAt(de) == Role.pawn &&
            SquareSet.backranks.has(para))
          for (final peca in const ['q', 'r', 'b', 'n'])
            ?lance('${de.name}${para.name}$peca')
        else
          ?lance('${de.name}${para.name}'),
  ];
}

class ConsultaDaBase {
  ConsultaDaBase(this.base, this.faixa);

  final BaseDeLances base;
  final FaixaDeRating faixa;
  final Map<String, LugarNaBase> _lugares = {};

  /// Quanto a teoria ainda dura, com o que já foi contado (R14c).
  late final DuracaoDaTeoria duracao = DuracaoDaTeoria(this);

  /// A consulta de onde sai a etiqueta "Mais jogado": a da faixa da pessoa.
  ConsultaDaBase get daEtiqueta => this;

  LugarNaBase lugar(String chave) =>
      _lugares.putIfAbsent(chave, () => lerLugar(chave));

  /// O de [lugar], lido agora: quem chama é [lugar].
  LugarNaBase lerLugar(String chave) {
    final posicao = base.daChave(chave);
    return LugarNaBase(
      chave,
      posicao?.partidas(faixa) ?? 0,
      posicao?.partidasDeMestres ?? 0,
      posicao?.lancesDaFaixa(faixa) ?? const [],
      base.ehTeoria(chave),
    );
  }

  /// A conta passa de [chave]: a base tem partidas, e o jogo não acabou ali.
  bool segue(String chave) {
    final aqui = lugar(chave);
    return aqui.partidas >= partidasParaSeguir && !aqui.acabou;
  }

  /// A conta anda por um [lance] guardado da pessoa.
  bool andaPor(LanceDaMontagem lance) => true;
}
