import '../dominio/consulta_da_base.dart';
import '../dominio/repertorio.dart';

/// A mensagem do painel do treino. Os lances já vêm numerados ("5… exf6").
sealed class MensagemDoTreino {
  const MensagemDoTreino();
}

class SemMensagem extends MensagemDoTreino {
  const SemMensagem();
}

/// "Qual é o seu lance?", com o lance de antes, se há.
class Pergunta extends MensagemDoTreino {
  const Pergunta(this.anterior, this.quemJogou);

  final String? anterior;
  final CorDoRepertorio quemJogou;
}

/// "Plano, passo 2 de 4. As brancas esperam. Qual é o seu lance?" (R08a).
class PerguntaDoPlano extends MensagemDoTreino {
  const PerguntaDoPlano(this.passo, this.total, this.quemEspera);

  final int passo;
  final int total;
  final CorDoRepertorio quemEspera;
}

/// "Indo até a próxima pergunta. Toque no tabuleiro para pular." (R14c).
class IndoAteAPergunta extends MensagemDoTreino {
  const IndoAteAPergunta();
}

class NaoEstaNoRepertorio extends MensagemDoTreino {
  const NaoEstaNoRepertorio(this.lance, {this.avaliado});

  final String lance;

  /// O que o Stockfish avalia embaixo da mensagem (T22); nulo: sem avaliação.
  final LanceDaMontagem? avaliado;
}

class TambemEsta extends MensagemDoTreino {
  const TambemEsta(this.lance);

  final String lance;
}

class DicaPedida extends MensagemDoTreino {
  const DicaPedida();
}

/// "Com o motor aberto, este lance conta como “com dica”. Qual é o seu
/// lance?" (E01b).
class ComOMotorAberto extends MensagemDoTreino {
  const ComOMotorAberto();
}

class RespostaVista extends MensagemDoTreino {
  const RespostaVista(this.lance);

  final String lance;
}

class LinhaCompleta extends MensagemDoTreino {
  const LinhaCompleta(this.saiDe, {this.doComeco = false});

  /// O lance de onde sai a próxima linha; nulo na posição inicial.
  final String? saiDe;

  /// O app repete a linha do começo do treino até ali (T20).
  final bool doComeco;
}

/// "Variante completa", na parada antes do resultado (R14b).
class TreinoAcabou extends MensagemDoTreino {
  const TreinoAcabou();
}

/// "Repetindo até 5. Nxf6+." (T20).
class Repetindo extends MensagemDoTreino {
  const Repetindo(this.ate);

  final String ate;
}
