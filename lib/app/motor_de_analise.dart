import 'dart:async';

import 'package:flutter/foundation.dart';

import '../dominio/erro_do_motor.dart';
import '../dominio/saida_do_motor.dart';
import '../dominio/uso_do_motor.dart';
import 'pedido_de_partida.dart';

export 'conversa_com_o_motor.dart' show AbrirProcesso, ProcessoDoMotor;
export 'pedido_de_partida.dart';
export 'servico_do_motor.dart';
export '../dominio/uso_do_motor.dart';

/// Um resultado de [MotorDeAnalise.analisar], sempre com a posição pedida.
class ResultadoDoMotor {
  const ResultadoDoMotor({
    required this.chave,
    required this.linhas,
    required this.terminou,
  });

  final String chave;

  /// Um bloco completo (LeitorDeBlocos), da melhor para a pior.
  final List<LinhaDoMotor> linhas;

  /// O cálculo acabou: é o último resultado.
  final bool terminou;
}

/// O Stockfish para as telas (E01) e para a análise das partidas (C02b2). Um só
/// para o app inteiro: no app, o [ServicoDoMotor] criado no main.dart; nos
/// testes, um falso.
abstract interface class MotorDeAnalise {
  /// Analisa a posição de [chave] (chaveDaPosicao, nunca o FEN colado) por
  /// [tempo], com os [linhas] melhores lances. Começa ao escutar a Stream, que
  /// acaba com o resultado final ou com um [ErroDoMotor]; cancelar a
  /// assinatura para o motor. Quem pede por último tira o anterior, que volta
  /// do começo se ainda escutar quando o último acabar ou cancelar.
  /// [uso]: quem pede, para o Diagnóstico (TEC-10).
  Stream<ResultadoDoMotor> analisar(
    String chave, {
    required int linhas,
    required Duration tempo,
    required UsoDoMotor uso,
  });

  /// Avalia as posições de uma partida, em ordem, com a mesma conversa da tabela
  /// por rating (ferramentas/niveis/). Espera a vez: qualquer pedido de tela
  /// passa na frente, e ela só volta depois de [folgaDasTelas] sem nenhum;
  /// interrompida, a partida recomeça do início. Em segundo plano, para, a não ser
  /// com [segundoPlano]. Uma por vez: a nova cancela a anterior. Partida com
  /// posição que o motor não aceita acaba com [ErroDoMotor.posicaoRecusada], sem
  /// chegar a ele. É sempre [UsoDoMotor.analise].
  PedidoDePartida avaliarPartida(List<String> chaves);

  /// O serviço do Android está ligado (C02b3): com o app fora da tela, ele não é
  /// congelado, e tudo corre como na tela. As telas param as buscas delas ao
  /// sair.
  set segundoPlano(bool permitido);

  /// Acaba com os pedidos das telas e fecha o motor. Com uma partida em curso
  /// ([avaliarPartida]), também na espera da vez, ele segue aberto, e o Future
  /// termina na hora. Um pedido novo o abre de novo, depois de ele fechar.
  Future<void> desligar();

  /// Fecha o motor, se ninguém pede nada.
  Future<void> desligarSemUso();

  /// O processo e quem calcula agora (TEC-10). Sem pedido, o processo fecha
  /// sozinho; o próximo pedido abre outro.
  ValueListenable<EstadoDoMotor> get estado;

  /// Se o motor não tinha fechado ([ProcessoAgora.naoFechou]), olha de novo: ele
  /// pode ter saído depois.
  void relerSeSaiu();
}
