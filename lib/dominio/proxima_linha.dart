/// De onde sai a próxima linha do treino (T20). A sessão vai sempre à
/// bifurcação que falta; com [comeco], a tela repete antes os lances do começo
/// do treino até ela.
library;

enum ProximaLinha {
  bifurcacao('bifurcacao'),
  comeco('comeco');

  const ProximaLinha(this.texto);

  /// O que fica guardado: nunca mudar.
  final String texto;

  static const padrao = bifurcacao;

  ProximaLinha get outra => this == bifurcacao ? comeco : bifurcacao;

  /// A de [texto]; a [padrao] se ele não é de nenhuma.
  static ProximaLinha doTexto(Object? texto) =>
      values.where((p) => p.texto == texto).firstOrNull ?? padrao;
}
