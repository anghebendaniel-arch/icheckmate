/// A velocidade do treino (T03): quanto o app espera depois da resposta e
/// quanto dura o movimento da peça. Os tempos são os da T03b: a 2x de agora é a
/// 1x de antes.
library;

enum VelocidadeDoTreino {
  umaVez(
    '1x',
    Duration(milliseconds: 900),
    Duration(milliseconds: 600),
    Duration(milliseconds: 450),
    Duration(milliseconds: 250),
    Duration(milliseconds: 1500),
  ),
  duasVezes(
    '2x',
    Duration(milliseconds: 600),
    Duration(milliseconds: 400),
    Duration(milliseconds: 300),
    Duration(milliseconds: 200),
    Duration(seconds: 1),
  ),
  tresVezes(
    '3x',
    Duration(milliseconds: 300),
    Duration(milliseconds: 200),
    Duration(milliseconds: 150),
    Duration(milliseconds: 120),
    Duration(milliseconds: 700),
  );

  const VelocidadeDoTreino(
    this.texto,
    this.pausa,
    this.animacao,
    this.passoDaRepeticao,
    this.passoDaCorrida,
    this.esperaDoErro,
  );

  /// O que o botão mostra e o que fica guardado: nunca mudar.
  final String texto;

  /// Depois da resposta da pessoa ou no começo da linha, antes do lance do
  /// app.
  final Duration pausa;

  /// O movimento da peça no tabuleiro.
  final Duration animacao;

  /// Entre um lance e outro quando o app repete a linha do começo do treino até
  /// a bifurcação (T20), e o movimento da peça ali: dois terços disso.
  final Duration passoDaRepeticao;
  Duration get animacaoDaRepeticao => passoDaRepeticao * 2 ~/ 3;

  /// Entre um lance e outro quando o app vai até a próxima pergunta (R14c), e o
  /// movimento da peça ali: dois terços disso.
  final Duration passoDaCorrida;
  Duration get animacaoDaCorrida => passoDaCorrida * 2 ~/ 3;

  /// Quanto a peça do lance errado fica na casa, com o ✕, depois de chegar
  /// (T22).
  final Duration esperaDoErro;

  /// Entre um lance e outro no "Rever a linha".
  Duration get passoDoRever => animacao + const Duration(milliseconds: 100);

  /// A do próximo toque no botão: a mais rápida volta a 1x.
  VelocidadeDoTreino get proxima => values[(index + 1) % values.length];

  /// A de [texto]; 1x se ele não é de nenhuma.
  static VelocidadeDoTreino doTexto(Object? texto) =>
      values.where((v) => v.texto == texto).firstOrNull ?? umaVez;
}

/// Quantos lances o app joga um a um até a pergunta, no máximo: com mais, vai de
/// uma vez até faltarem estes (R14c). Na repetição eles podem passar de 100.
const lancesDaCorrida = 8;
