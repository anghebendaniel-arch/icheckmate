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

  /// Os lances cuja última resposta não foi certa (T08). Só nos treinos já
  /// gravados: desde a T07, nenhum treino novo o usa.
  aRever,

  /// Os lances nunca respondidos (T08).
  novos,

  /// Todos os lances da variante com mais lances para rever num treino (T19).
  ramoMaisFraco,

  /// Os lances que a repetição espaçada pede hoje (T07).
  revisaoDoDia,

  /// Os lances de uma variante de Aprender num nível (R14).
  variante,

  /// A prova de um nível de Aprender (R12b), com a chave do nível
  /// (`NivelDaAbertura.chaveGravada`) em `desde`: a medalha dele sai daqui.
  prova,
}
