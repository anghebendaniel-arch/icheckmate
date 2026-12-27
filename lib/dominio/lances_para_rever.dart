/// A lista "Lances para rever" (T22): cada resposta com a posição e os lances
/// da árvore de agora, e o que a pessoa jogou no lugar.
library;

import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'consulta_da_base.dart';
import 'lances_a_conferir.dart';
import 'linha_do_estudo.dart';
import 'plano.dart';
import 'treino.dart';
import 'treino_feito.dart';

class LanceParaRever {
  LanceParaRever._(
    this.resposta,
    this._arvore, {
    required this.lance,
    required this.origem,
    required this.pergunta,
    required LanceDaMontagem? marca,
  }) : marcado = marca != null,
       daPessoa =
           marca ??
           (resposta.resposta.resultado == ResultadoDoLance.errado
               ? _doSan(origem, resposta.resposta.jogadoNoLugar)
               : null);

  final RespostaNaLinha resposta;
  final ArvoreDoRepertorio _arvore;

  /// O lance do repertório que a pergunta pedia.
  final LanceDaArvore lance;

  /// A chave da posição da pergunta.
  final String origem;

  /// Os lances até ela: os do treino, se ainda estão inteiros na árvore; senão,
  /// os do caminho mais curto.
  final LinhaDoEstudo pergunta;

  /// "Rever no fim".
  final bool marcado;

  /// O marcado ou, se a pessoa errou, o 1º erro. Nulo com dica ou com a
  /// resposta vista, sem marca, e se o texto gravado não se lê na posição.
  final LanceDaMontagem? daPessoa;

  ResultadoDoLance get resultado => resposta.resposta.resultado;
  int get id => lance.id;

  /// "3… Bf5" e "3… c5".
  String get numerado => _numerar(lance.san);
  String? get jogado => switch (daPessoa?.san ??
      (resultado == ResultadoDoLance.errado
          ? resposta.resposta.jogadoNoLugar
          : null)) {
    final san? => _numerar(san),
    null => null,
  };
  String _numerar(String san) => lanceNumerado(pergunta.lances.length, san);

  /// A pergunta era um passo de plano: não se mede pela avaliação.
  bool get noPlano => pergunta.naEspera;

  /// O que o Stockfish avalia; nulo sem lance da pessoa e num passo de plano.
  ChaveDoLance? get paraAvaliar => switch (daPessoa) {
    final lance? when !noPlano => (origem: lance.origem, uci: lance.uci),
    _ => null,
  };

  /// O lance da pessoa na árvore, se já está guardado.
  late final LanceDaArvore? guardado = switch (daPessoa) {
    final lance? => _arvore.lanceGuardado(origem, lance.uci),
    null => null,
  };

  /// O lance da pessoa repete uma posição e não pode ser guardado.
  late final bool repete =
      guardado == null &&
      switch (daPessoa) {
        final lance? => _arvore.fechaCirculo(origem, lance.destino),
        null => false,
      };

  /// A linha até depois do lance da pessoa, de onde a montagem parte; nula se
  /// ele não está guardado ou se a linha passa por uma espera.
  LinhaDoEstudo? get paraMontar => switch (guardado) {
    final lance? when !pergunta.lances.any((l) => l.ehEspera) => pergunta.com(
      lance,
    ),
    _ => null,
  };

  /// As chaves até depois do lance do repertório, para o nome da abertura.
  List<String> get chaves => pergunta.com(lance).chaves(_arvore);
}

/// O lance [san] na posição [origem]; nulo se não se lê nela.
LanceDaMontagem? _doSan(String origem, String? san) {
  if (san == null) return null;
  final posicao = posicaoDaChave(origem);
  final lance = posicao.parseSan(san);
  return lance == null ? null : lanceDaMontagem(origem, lance, posicao);
}

/// Os lances para rever do [treino] na [arvore] de agora: os marcados primeiro
/// e, em cada parte, na ordem de [TreinoFeito.paraRever].
List<LanceParaRever> lancesParaRever(
  TreinoFeito treino,
  ArvoreDoRepertorio arvore,
) {
  final itens = [
    for (final r in treino.paraRever(arvore))
      ?_naArvore(r, arvore, treino.marcaDe(r.resposta.lance.id)),
  ];
  return List.unmodifiable([
    ...itens.where((i) => i.marcado),
    ...itens.where((i) => !i.marcado),
  ]);
}

/// Nulo se a posição da pergunta não se alcança mais.
LanceParaRever? _naArvore(
  RespostaNaLinha r,
  ArvoreDoRepertorio arvore,
  LanceDaMontagem? marca,
) {
  final lance = arvore.lancePorId(r.resposta.lance.id)!;
  final posicao = arvore.posicaoPorId(lance.dePosicaoId)!;
  var pergunta = r.pergunta.cortada(arvore);
  if (pergunta.lances.length != r.pergunta.lances.length ||
      pergunta.posicaoAtual(arvore)?.id != posicao.id) {
    final caminho = arvore.caminhoMaisCurto(posicao);
    if (caminho == null) return null;
    pergunta = LinhaDoEstudo(caminho);
  }
  return LanceParaRever._(
    r,
    arvore,
    lance: lance,
    origem: posicao.chave,
    pergunta: pergunta,
    marca: marca,
  );
}
