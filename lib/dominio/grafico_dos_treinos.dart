/// O gráfico dos últimos treinos no fim do treino (T17).
library;

import 'dart:math';

import 'treino_antigo.dart';

/// Uma coluna: o treino, o número dele no repertório (1 = o 1º) e a altura de
/// cada parte, em dp.
typedef ColunaDoGrafico = ({
  int numero,
  TreinoGuardado treino,
  double certos,
  double aRever,
});

const _maiorAltura = 64.0;
const _menorParte = 3.0;

/// As colunas dos últimos [quantas] treinos, do mais antigo ao mais novo.
/// [treinos]: todos os do repertório, do mais novo ao mais antigo.
List<ColunaDoGrafico> colunasDoGrafico(
  List<TreinoGuardado> treinos, {
  int quantas = 10,
}) {
  final ultimos = treinos.take(quantas).toList();
  final maior = ultimos.fold(0, (m, t) => max(m, t.numeros.respondidos));
  return [
    for (final (i, t) in ultimos.indexed.toList().reversed)
      () {
        final (:certos, :aRever) = alturasDaColuna(
          t.numeros.certos,
          t.numeros.aRever,
          maior,
        );
        return (
          numero: treinos.length - i,
          treino: t,
          certos: certos,
          aRever: aRever,
        );
      }(),
  ];
}

/// A altura das 2 partes de uma coluna: a de [maior] lances soma 64, as
/// outras na proporção. Parte que não é 0 tem pelo menos 3: o que falta sai da
/// outra parte, para a soma continuar na proporção, se ela tem de sobra.
({double certos, double aRever}) alturasDaColuna(
  int certos,
  int aRever,
  int maior,
) {
  if (certos + aRever == 0) return (certos: 0, aRever: 0);
  final soma = _maiorAltura * (certos + aRever) / maior;
  double parte(int n, int outra) {
    if (n == 0) return 0;
    final minimoDaOutra = outra == 0 ? 0.0 : _menorParte;
    return max(_menorParte, min(soma * n / (n + outra), soma - minimoDaOutra));
  }

  return (certos: parte(certos, aRever), aRever: parte(aRever, certos));
}
