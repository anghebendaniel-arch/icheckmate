/// A prova de um nível de Aprender (R12b): posições já treinadas, fora de ordem
/// e sem dica, em que vale o primeiro lance.
library;

import 'dart:math';

import 'package:dartchess/dartchess.dart' show Move;

import 'andamento_da_abertura.dart';
import 'arvore.dart';
import 'consulta_da_base.dart';
import 'niveis_da_abertura.dart';
import 'nome_da_variante.dart';
import 'treino.dart' show LanceTreinado, ResultadoDoLance;

/// Quantas perguntas uma prova tem e quantas são do próprio nível; as outras são
/// dos anteriores. Se um lado não tem o bastante, o outro completa.
const perguntasDaProva = 12;
const _doNivel = 8;

/// Passa com esta parte de acertos, arredondada para cima.
const porCentoDaProva = 80;
bool passaNaProva({required int certos, required int total}) =>
    total > 0 && certos * 100 >= total * porCentoDaProva;

/// Com quantos acertos se passa: 10 de 12, 7 de 8.
int minimoDaProva(int total) => (total * porCentoDaProva + 99) ~/ 100;

/// As posições já treinadas das [variantes], pelo nome delas: uma variante que
/// volta em outro nível é a mesma no rodízio.
Map<NomeDaVariante, List<PosicaoDaVariante>> _treinadas(
  AndamentoDaAbertura andamento,
  Iterable<VarianteDoNivel> variantes,
) {
  final posicoes = <NomeDaVariante, List<PosicaoDaVariante>>{};
  for (final v in variantes) {
    final dela = v.posicoes.where((p) => p.treinada(andamento.treinados));
    if (dela.isNotEmpty) (posicoes[v.nome] ??= []).addAll(dela);
  }
  return posicoes;
}

Iterable<VarianteDoNivel> _deAntes(MapaDosNiveis mapa, NivelDaAbertura nivel) =>
    mapa.todas.where((v) => v.nivel.index < nivel.index);

/// Quantas perguntas a prova do [nivel] tem hoje.
int quantasNaProva(AndamentoDaAbertura andamento, NivelDaAbertura nivel) => min(
  perguntasDaProva,
  _treinadas(andamento, [
    ..._deAntes(andamento.mapa, nivel),
    ...andamento.mapa.variantes[nivel]!,
  ]).values.fold<int>(0, (soma, dela) => soma + dela.length),
);

/// As perguntas da prova do [nivel], na ordem em que são feitas.
List<PosicaoDaVariante> sortearProva(
  AndamentoDaAbertura andamento,
  NivelDaAbertura nivel, {
  Random? sorteio,
}) {
  final acaso = sorteio ?? Random();
  final mapa = andamento.mapa;
  final daqui = _emRodizio(
    _treinadas(andamento, mapa.variantes[nivel]!),
    acaso,
  );
  final deAntes = _emRodizio(
    _treinadas(andamento, _deAntes(mapa, nivel)),
    acaso,
  );
  const outras = perguntasDaProva - _doNivel;
  final quantas = min(
    daqui.length,
    _doNivel + max<int>(0, outras - deAntes.length),
  );
  return _emOrdem([
    ...daqui.take(quantas),
    ...deAntes.take(perguntasDaProva - quantas),
  ], acaso);
}

/// Uma de cada variante por volta, para nenhuma dominar: a ordem das variantes e
/// a das posições de cada uma são sorteadas.
List<PosicaoDaVariante> _emRodizio(
  Map<NomeDaVariante, List<PosicaoDaVariante>> porVariante,
  Random acaso,
) {
  final filas = [
    for (final dela in porVariante.values) [...dela]..shuffle(acaso),
  ]..shuffle(acaso);
  final maior = filas.fold<int>(0, (m, fila) => max(m, fila.length));
  return [
    for (var volta = 0; volta < maior; volta++)
      for (final fila in filas)
        if (volta < fila.length) fila[volta],
  ];
}

/// Sorteia a ordem com uma condição: se o caminho de uma posição passa por outra,
/// a outra vem antes. Senão, as fichas da mais funda mostrariam a resposta.
List<PosicaoDaVariante> _emOrdem(
  List<PosicaoDaVariante> posicoes,
  Random acaso,
) {
  final faltam = [...posicoes];
  final ordem = <PosicaoDaVariante>[];
  while (faltam.isNotEmpty) {
    final livres = [
      for (final p in faltam)
        if (!faltam.any(
          (q) => !identical(p, q) && p.posicao.passouPor(q.posicao.chave),
        ))
          p,
    ];
    // Duas que passam uma pela outra não têm ordem boa: a mais rasa primeiro.
    final proxima = livres.isEmpty
        ? faltam.reduce((a, b) => a.indice <= b.indice ? a : b)
        : livres[acaso.nextInt(livres.length)];
    ordem.add(proxima);
    faltam.remove(proxima);
  }
  return ordem;
}

/// Uma prova sendo feita. Não muda a árvore nem grava nada.
class Prova {
  Prova(this.nivel, this.perguntas) : assert(perguntas.isNotEmpty);

  final NivelDaAbertura nivel;
  final List<PosicaoDaVariante> perguntas;

  /// Uma por pergunta já respondida, na ordem.
  List<LanceTreinado> get respostas => List.unmodifiable(_respostas);
  final List<LanceTreinado> _respostas = [];

  int get total => perguntas.length;
  int get certos => _certas.length;
  int get minimo => minimoDaProva(total);
  bool get passou => passaNaProva(certos: certos, total: total);
  bool get acabou => _respostas.length == total;

  Iterable<LanceTreinado> get _certas =>
      _respostas.where((r) => r.resultado == ResultadoDoLance.certo);

  /// Os lances das que não foram certas: o que "Repetir os N" pede.
  Set<int> get errados => {
    for (final r in _respostas)
      if (r.resultado != ResultadoDoLance.certo) r.lance.id,
  };

  PosicaoDaVariante get pergunta => perguntas[_respostas.length];

  /// Vale o primeiro lance: certo é qualquer um guardado na posição; errado, a
  /// resposta fica com o primeiro guardado. Nulo: não é legal, e nada muda.
  LanceTreinado? responder(Move lance) {
    final jogado = lanceDaMontagem(pergunta.posicao.chave, lance);
    if (jogado == null) return null;
    final guardado = pergunta.guardados
        .where((l) => l.uci == jogado.uci)
        .firstOrNull;
    return guardado != null
        ? _guardar(guardado, ResultadoDoLance.certo)
        : _guardar(
            pergunta.guardados.first,
            ResultadoDoLance.errado,
            jogadoNoLugar: jogado.san,
          );
  }

  /// Conta como errado.
  LanceTreinado naoSei() =>
      _guardar(pergunta.guardados.first, ResultadoDoLance.resposta);

  LanceTreinado _guardar(
    LanceDaArvore lance,
    ResultadoDoLance resultado, {
    String? jogadoNoLugar,
  }) {
    final resposta = LanceTreinado(
      lance: lance,
      indice: pergunta.indice,
      resultado: resultado,
      jogadoNoLugar: jogadoNoLugar,
    );
    _respostas.add(resposta);
    return resposta;
  }
}
