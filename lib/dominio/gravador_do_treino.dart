/// O que a tela do treino precisa de quem guarda as respostas (T06): no app,
/// RepositorioDeTreinos.comecar.
library;

import 'treino.dart';

/// Guarda as respostas de UM treino, uma gravação por vez, na ordem. Cada
/// gravação tenta antes as respostas que não deram certo, de qualquer treino
/// (T06b): [treinoId], [primeiraRespostaEm] e [faltaGravar] podem mudar pela
/// mão de outro.
abstract interface class GravadorDoTreino {
  /// O treino no banco; nulo enquanto nenhuma resposta foi gravada.
  int? get treinoId;

  /// A hora da 1ª resposta; nula enquanto nenhuma foi gravada.
  DateTime? get primeiraRespostaEm;

  /// Alguma resposta ainda não está no banco.
  bool get faltaGravar;

  /// Grava [resposta] com a hora de agora. [linhas] e [pedidos]: quantas linhas
  /// e quantos lances a sessão tem depois dela. Termina quando a tentativa
  /// acaba; com erro se ficou alguma resposta deste treino, que espera a
  /// próxima tentativa.
  Future<void> responder(
    LanceTreinado resposta, {
    required int linhas,
    required int pedidos,
  });

  /// Tenta de novo o que falta, de qualquer treino (ao abrir o fim). Também
  /// espera a gravação em curso.
  Future<void> gravarOQueFalta();
}
