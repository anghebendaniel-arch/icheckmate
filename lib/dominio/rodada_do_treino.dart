/// Uma rodada do treino na tela (T01b): a sessão, por onde se chegou a cada
/// resposta, os números do fim e a lista de lances para rever (T15).
library;

import 'dart:math';

import 'package:dartchess/dartchess.dart';

import 'arvore.dart';
import 'linha_do_estudo.dart';
import 'treino.dart';

/// O título do fim do treino.
enum TituloDoFim { perfeito, muitoBom, bomTreino, continueTreinando, emPausa }

/// Uma resposta e a linha em que ela foi dada.
class RespostaNaLinha {
  const RespostaNaLinha(this.resposta, this.linha);

  final LanceTreinado resposta;

  /// Da posição inicial até o lance respondido, com ele.
  final LinhaDoEstudo linha;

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

class RodadaDoTreino {
  /// [anterior]: a rodada de onde saiu a repetição; nula no 1º treino.
  RodadaDoTreino(this.sessao, {this.anterior}) : comeco = sessao.linha;

  final SessaoDeTreino sessao;
  final RodadaDoTreino? anterior;

  /// De onde a sessão partiu.
  final LinhaDoEstudo comeco;

  final _respostas = <RespostaNaLinha>[];

  /// A pessoa jogou [lance]; o que ela acertou entra na lista com a linha.
  RetornoDaResposta responder(Move lance) {
    final retorno = sessao.responder(lance);
    if (retorno is LanceRespondido) {
      _respostas.add(RespostaNaLinha(retorno.resposta, sessao.linha));
    }
    return retorno;
  }

  /// As que não foram de primeira e ainda estão na [arvore]: errados, com
  /// dica e viu a resposta; em cada grupo, na ordem do treino.
  List<RespostaNaLinha> paraRever(ArvoreDoRepertorio arvore) => [
    for (final resultado in const [
      ResultadoDoLance.errado,
      ResultadoDoLance.comDica,
      ResultadoDoLance.resposta,
    ])
      for (final r in _respostas)
        if (r.resposta.resultado == resultado &&
            arvore.lancePorId(r.resposta.lance.id) != null)
          r,
  ];

  /// "Repetir os N": pede só os que estão para rever na [arvore], do mesmo
  /// começo ou, se dali não se alcança nenhum, da posição inicial. Nula se
  /// não há o que pedir.
  RodadaDoTreino? repetir(ArvoreDoRepertorio arvore, {Random? sorteio}) {
    final alvos = {for (final r in paraRever(arvore)) r.resposta.lance.id};
    for (final de in [comeco, LinhaDoEstudo.inicial]) {
      final nova = SessaoDeTreino(
        arvore,
        sessao.cor,
        comeco: de,
        alvos: alvos,
        sorteio: sorteio,
      );
      if (nova.total > 0) return RodadaDoTreino(nova, anterior: this);
    }
    return null;
  }

  NumerosDoFim get numeros => NumerosDoFim.de(sessao);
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

  int get respondidos => certos + errados + comDica + viuAResposta;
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
