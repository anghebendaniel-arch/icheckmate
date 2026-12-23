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

class NaoEstaNoRepertorio extends MensagemDoTreino {
  const NaoEstaNoRepertorio(this.lance);

  final String lance;
}

class TambemEsta extends MensagemDoTreino {
  const TambemEsta(this.lance);

  final String lance;
}

class DicaPedida extends MensagemDoTreino {
  const DicaPedida();
}

class RespostaVista extends MensagemDoTreino {
  const RespostaVista(this.lance);

  final String lance;
}

class LinhaCompleta extends MensagemDoTreino {
  const LinhaCompleta(this.saiDe);

  /// O lance de onde sai a próxima linha; nulo na posição inicial.
  final String? saiDe;
}
