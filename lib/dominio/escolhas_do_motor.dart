/// O que a pessoa escolhe do Stockfish em Configurações (E05).
library;

/// Quanto o motor calcula em cada posição.
enum TempoDeAnalise {
  cinco(5),
  quinze(15),
  trinta(30);

  const TempoDeAnalise(this.segundos);

  /// O que o botão mostra e o que fica guardado: nunca mudar.
  final int segundos;

  Duration get duracao => Duration(seconds: segundos);

  static const padrao = quinze;

  /// O de [valor]; o [padrao] se ele não é de nenhum.
  static TempoDeAnalise doValor(Object? valor) =>
      values.where((t) => t.segundos == valor).firstOrNull ?? padrao;
}

/// Quantos lances o motor mostra.
const linhasDoMotorPossiveis = [1, 2, 3, 4, 5];
const linhasDoMotorPadrao = 3;

/// No treino, no máximo estas, mesmo com mais em Configurações (E02b).
const linhasDoMotorNoTreino = 3;

/// A quantidade guardada em [valor]; a padrão se ela não é possível.
int linhasDoMotorDoValor(Object? valor) =>
    valor is int && linhasDoMotorPossiveis.contains(valor)
    ? valor
    : linhasDoMotorPadrao;
