/// O que a tela do treino precisa de quem guarda as respostas (T06): no app,
/// RepositorioDeTreinos.comecar.
library;

import 'treino.dart';

/// Guarda as respostas de UM treino, uma gravação por vez, na ordem.
abstract interface class GravadorDoTreino {
  /// O treino no banco; nulo enquanto nenhuma resposta foi gravada.
  int? get treinoId;

  /// A hora da 1ª resposta; nula enquanto nenhuma foi gravada.
  DateTime? get primeiraRespostaEm;

  /// Alguma resposta ainda não está no banco.
  bool get faltaGravar;

  /// Grava [resposta] com a hora de agora, mais as que não deram certo antes.
  /// [linhas]: quantas linhas a sessão tem depois dela. Termina quando a
  /// tentativa acaba; com erro se ela falhou, e a resposta espera a próxima.
  Future<void> responder(LanceTreinado resposta, {required int linhas});

  /// Tenta de novo o que falta (ao abrir o fim). Também espera a gravação em
  /// curso.
  Future<void> gravarOQueFalta();
}
