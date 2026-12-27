/// O que o fim do treino e a lista de lances para rever precisam saber (T15,
/// T18), igual para a rodada da sessão (rodada_do_treino.dart) e para o treino
/// lido do banco (treino_antigo.dart).
library;

import 'dart:math';

import 'arvore.dart';
import 'consulta_da_base.dart';
import 'linha_do_estudo.dart';
import 'repertorio.dart';
import 'treino.dart';

/// O título do fim do treino.
enum TituloDoFim { perfeito, muitoBom, bomTreino, continueTreinando, emPausa }

/// Uma resposta e a linha em que ela foi dada.
class RespostaNaLinha {
  const RespostaNaLinha(this.resposta, this.linha, this.arvore);

  final LanceTreinado resposta;

  /// Da posição inicial até o lance respondido, com ele.
  final LinhaDoEstudo linha;

  /// A árvore de onde vem a [linha]: o repertório pode ter mudado depois.
  final ArvoreDoRepertorio arvore;

  /// As chaves das posições da [linha], para o nome da abertura.
  List<String> get chaves => linha.chaves(arvore);

  /// A linha da pergunta, sem o lance.
  LinhaDoEstudo get pergunta => linha.voltar();

  /// "5… exf6".
  String get numerado => lanceNumerado(resposta.indice, resposta.lance.san);

  /// "5… gxf6", o que a pessoa jogou no lugar; nulo se não houve.
  String? get jogadoNoLugar => switch (resposta.jogadoNoLugar) {
    final san? => lanceNumerado(resposta.indice, san),
    null => null,
  };
}

abstract class TreinoFeito {
  CorDoRepertorio get cor;
  NumerosDoFim get numeros;

  /// De onde o treino partiu, com os lances que ainda estão na [arvore].
  LinhaDoEstudo comecoEm(ArvoreDoRepertorio arvore);

  /// As respostas cujo lance ainda está na [arvore], na ordem do treino.
  Iterable<RespostaNaLinha> respostasEm(ArvoreDoRepertorio arvore);

  /// O lance que a pessoa marcou com "Rever no fim" na pergunta que o lance
  /// [lanceId] respondeu (T22); nulo se não marcou nenhum.
  LanceDaMontagem? marcaDe(int lanceId) => null;

  /// As que não foram de primeira e ainda estão na [arvore]: errados, com
  /// dica e viu a resposta; em cada grupo, na ordem do treino.
  List<RespostaNaLinha> paraRever(ArvoreDoRepertorio arvore) {
    final respostas = respostasEm(arvore).toList();
    return [
      for (final resultado in const [
        ResultadoDoLance.errado,
        ResultadoDoLance.comDica,
        ResultadoDoLance.resposta,
      ])
        for (final r in respostas)
          if (r.resposta.resultado == resultado) r,
    ];
  }

  /// A sessão do "Repetir os N": pede só os que estão para rever na [arvore],
  /// do mesmo começo ou, se dali não se alcança nenhum, da posição inicial.
  /// Nula se não há o que pedir.
  SessaoDeTreino? sessaoParaRepetir(
    ArvoreDoRepertorio arvore, {
    Random? sorteio,
  }) {
    final alvos = {for (final r in paraRever(arvore)) r.resposta.lance.id};
    for (final comeco in [comecoEm(arvore), LinhaDoEstudo.inicial]) {
      final nova = SessaoDeTreino(
        arvore,
        cor,
        comeco: comeco,
        alvos: alvos,
        sorteio: sorteio,
      );
      if (nova.total > 0) return nova;
    }
    return null;
  }
}

/// Os números do fim, só com o que foi respondido: uma pergunta aberta com
/// erro ou ajuda não conta.
class NumerosDoFim {
  const NumerosDoFim({
    required this.certos,
    required this.errados,
    required this.comDica,
    required this.viuAResposta,
    required this.total,
    required this.linhas,
  });

  factory NumerosDoFim.de(SessaoDeTreino sessao) {
    int quantos(ResultadoDoLance resultado) =>
        sessao.respostas.where((r) => r.resultado == resultado).length;
    return NumerosDoFim(
      certos: quantos(ResultadoDoLance.certo),
      errados: quantos(ResultadoDoLance.errado),
      comDica: quantos(ResultadoDoLance.comDica),
      viuAResposta: quantos(ResultadoDoLance.resposta),
      total: sessao.total,
      linhas: sessao.totalDeLinhas,
    );
  }

  final int certos;
  final int errados;
  final int comDica;
  final int viuAResposta;

  /// Quantos lances a sessão pedia.
  final int total;
  final int linhas;

  int get aRever => errados + comDica + viuAResposta;
  int get respondidos => certos + aRever;
  int get faltam => total - respondidos;
  bool get interrompido => faltam > 0;

  /// Dos respondidos, sem arredondar para cima: 100 só sem nenhum a rever.
  int get porcentagem => respondidos == 0 ? 0 : certos * 100 ~/ respondidos;

  TituloDoFim get titulo => switch (porcentagem) {
    _ when interrompido => TituloDoFim.emPausa,
    100 => TituloDoFim.perfeito,
    >= 80 => TituloDoFim.muitoBom,
    >= 50 => TituloDoFim.bomTreino,
    _ => TituloDoFim.continueTreinando,
  };
}
