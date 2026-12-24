/// O que um treino pede (T06).
///
/// Vai para o banco pelo nome: valor novo só no fim, e nunca renomear.
enum TipoDeTreino {
  repertorioInteiro,

  /// Da posição do estudo em diante.
  daquiParaAFrente,

  /// "Repetir os N": reforço do treino de onde saiu. Não conta como treino no
  /// cartão, no gráfico nem em "Treinos anteriores"; as respostas valem para
  /// os certos e a rever do cartão e para os dias seguidos.
  repeticao,
}
