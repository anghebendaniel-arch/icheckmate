/// O tamanho do treino (T16): quantos lances da pessoa pedir. O treino acaba no
/// fim da linha em que chega a ele.
library;

enum TamanhoDoTreino {
  vinte('20', 20),
  cinquenta('50', 50),
  tudo('tudo', null);

  const TamanhoDoTreino(this.texto, this.lances);

  /// O que fica guardado: nunca mudar.
  final String texto;

  /// Nulo: sem limite.
  final int? lances;

  static const padrao = cinquenta;

  /// O de [texto]; o [padrao] se ele não é de nenhum.
  static TamanhoDoTreino doTexto(Object? texto) =>
      values.where((t) => t.texto == texto).firstOrNull ?? padrao;
}
