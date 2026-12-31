/// Falha do Stockfish (E01). [codigo] é um dos códigos curtos daqui, com o
/// tipo do erro de origem em [causa] quando há um: nunca traz a posição nem o
/// texto do erro, e por isso o Diagnóstico o mostra como veio.
class ErroDoMotor implements Exception {
  /// O motor não abriu.
  const ErroDoMotor.naoAbriu([this.causa]) : codigo = 'motor_nao_abriu';

  /// O motor acabou sozinho ou ficou em estado de erro.
  const ErroDoMotor.morreu() : codigo = 'motor_morreu', causa = null;

  /// O motor não recebeu um comando.
  const ErroDoMotor.naoRecebeu([this.causa]) : codigo = 'motor_nao_recebeu';

  /// O fim do cálculo não chegou no prazo.
  const ErroDoMotor.naoRespondeu()
    : codigo = 'motor_nao_respondeu',
      causa = null;

  /// O cálculo acabou sem nenhuma linha.
  const ErroDoMotor.semLinhas() : codigo = 'motor_sem_linhas', causa = null;

  /// Uma posição que fecharia o app chegou ao serviço: não foi ao motor.
  const ErroDoMotor.posicaoRecusada()
    : codigo = 'motor_posicao_recusada',
      causa = null;

  /// O motor não saiu depois do "quit": uma linha dele pode seguir calculando
  /// (TEC-10).
  const ErroDoMotor.naoFechou() : codigo = 'motor_nao_fechou', causa = null;

  final String codigo;
  final Type? causa;

  @override
  String toString() => causa == null ? codigo : '$codigo ($causa)';
}
