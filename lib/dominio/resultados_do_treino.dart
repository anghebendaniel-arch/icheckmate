/// O que uma sessão de treino responde (saiu de treino.dart na T16c): como cada
/// lance foi respondido, de quem é a vez e o que aconteceu com o lance jogado.
library;

import 'arvore.dart';
import 'linha_do_estudo.dart';

/// Como a pessoa respondeu um lance: vale o 1º acontecimento da pergunta.
///
/// Vai para o banco pelo nome (T06): valor novo só no fim, e nunca renomear.
enum ResultadoDoLance {
  /// De primeira, sem ajuda.
  certo,

  /// Jogou fora do repertório antes de pedir ajuda.
  errado,

  /// Pediu a dica antes de errar.
  comDica,

  /// Viu a resposta sem ter errado antes, com ou sem dica.
  resposta,
}

/// Uma pergunta respondida.
class LanceTreinado {
  const LanceTreinado({
    required this.lance,
    required this.indice,
    required this.resultado,
    this.jogadoNoLugar,
  });

  final LanceDaArvore lance;

  /// O índice do meio-lance na linha (para o `lanceNumerado`).
  final int indice;

  final ResultadoDoLance resultado;

  /// O SAN do 1º lance fora do repertório jogado nesta pergunta, seja qual
  /// for o [resultado]; nulo se não houve.
  final String? jogadoNoLugar;

  @override
  String toString() =>
      'LanceTreinado(${lanceNumerado(indice, lance.san)}, ${resultado.name})';
}

/// De quem é a vez na sessão.
sealed class VezDoTreino {
  const VezDoTreino();
}

/// O app joga [lance]: um do adversário ou, com alvos parciais, um da pessoa
/// que não é pedido.
class VezDoApp extends VezDoTreino {
  const VezDoApp(this.lance);

  final LanceDaArvore lance;
}

/// A pessoa joga.
class SuaVez extends VezDoTreino {
  const SuaVez();
}

/// A linha acabou e ainda falta lance.
class FimDaLinha extends VezDoTreino {
  const FimDaLinha(this.comecoDaProxima);

  /// Quantos meios-lances a próxima linha já tem ao começar (0 = posição
  /// inicial).
  final int comecoDaProxima;
}

/// Não falta mais nenhum lance ou, no fim de uma linha, a sessão chegou ao
/// tamanho dela.
class FimDoTreino extends VezDoTreino {
  const FimDoTreino();
}

/// O que aconteceu com o lance jogado em [SessaoDeTreino.responder].
sealed class RetornoDaResposta {
  const RetornoDaResposta();
}

/// Era um pendente: a linha andou e a pergunta entrou nas respostas.
class LanceRespondido extends RetornoDaResposta {
  const LanceRespondido(this.resposta);

  final LanceTreinado resposta;
}

/// Está guardado na posição, mas não falta (já respondido ou fora dos
/// alvos). Não conta e a pergunta continua.
class JaTreinado extends RetornoDaResposta {
  const JaTreinado(this.lance);

  final LanceDaArvore lance;
}

/// Lance legal que não está guardado na posição. A pergunta continua.
class ForaDoRepertorio extends RetornoDaResposta {
  const ForaDoRepertorio(this.san);

  final String san;
}

/// Lance ilegal, ou promoção sem a peça. Nada muda.
class LanceIlegal extends RetornoDaResposta {
  const LanceIlegal();
}
