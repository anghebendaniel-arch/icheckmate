// O Stockfish dos testes e dos cenários do emulador (E01): um falso com as
// respostas prontas para as telas, e um processo falso para o serviço de
// verdade.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/dominio/erro_do_motor.dart';
import 'package:icheckmate/dominio/saida_do_motor.dart';

/// (centipeões do ponto de vista das brancas, os lances em UCI).
typedef RespostaDoMotor = (int, String);

/// Responde na hora, com números fixos ([respostas], pela chave da posição) e
/// só as linhas pedidas. Posição sem resposta: o pedido fica aberto, sem
/// resultado. Com [falhar], todo pedido falha. [segurar]: nada responde, e o
/// teste manda por [mandar].
class MotorFalso implements MotorDeAnalise {
  MotorFalso({
    this.respostas = const {},
    this.profundidade = 22,
    this.falhar = false,
    this.segurar = false,
  });

  final Map<String, List<RespostaDoMotor>> respostas;
  final int profundidade;
  bool falhar;
  bool segurar;

  /// Todos os pedidos, na ordem: a chave, as linhas e os segundos.
  final List<({String chave, int linhas, int segundos})> pedidos = [];

  /// Os que ainda escutam.
  final List<(String, StreamController<ResultadoDoMotor>)> abertos = [];
  int vezesDesligado = 0;

  @override
  Stream<ResultadoDoMotor> analisar(
    String chave, {
    required int linhas,
    required Duration tempo,
  }) {
    late final StreamController<ResultadoDoMotor> saida;
    saida = StreamController(
      onListen: () {
        pedidos.add((chave: chave, linhas: linhas, segundos: tempo.inSeconds));
        abertos.add((chave, saida));
        if (falhar) {
          saida.addError(const ErroDoMotor.naoAbriu(), StackTrace.current);
          unawaited(saida.close());
          return;
        }
        final resposta = respostas[chave];
        if (segurar || resposta == null) return;
        saida.add(
          ResultadoDoMotor(
            chave: chave,
            linhas: linhasFalsas(resposta.take(linhas), profundidade),
            terminou: true,
          ),
        );
        unawaited(saida.close());
      },
      onCancel: () => abertos.removeWhere((a) => identical(a.$2, saida)),
    );
    return saida.stream;
  }

  /// Um resultado para quem escuta agora, na posição de [chave] (a pedida, se
  /// nula).
  void mandar(
    List<RespostaDoMotor> resposta, {
    String? chave,
    int profundidade = 9,
    bool terminou = false,
  }) {
    final (pedida, saida) = abertos.last;
    saida.add(
      ResultadoDoMotor(
        chave: chave ?? pedida,
        linhas: linhasFalsas(resposta, profundidade),
        terminou: terminou,
      ),
    );
    if (terminou) unawaited(saida.close());
  }

  @override
  Future<void> desligar() async => vezesDesligado++;
}

List<LinhaDoMotor> linhasFalsas(
  Iterable<RespostaDoMotor> resposta,
  int profundidade,
) => [
  for (final (i, (cp, lances)) in resposta.indexed)
    LinhaDoMotor(
      ordem: i + 1,
      profundidade: profundidade,
      avaliacao: Avaliacao.centipeoes(cp),
      lances: lances.split(' '),
    ),
];

/// Um Stockfish que só anota os comandos: o teste escreve por ele.
class ProcessoFalso implements ProcessoDoMotor {
  ProcessoFalso({required this.aoLer, required this.aoMorrer});

  final void Function(String linha) aoLer;
  final VoidCallback aoMorrer;
  final List<String> comandos = [];
  bool escritaFalha = false;
  bool fechado = false;

  /// Segura o fim do [fechar].
  Completer<void>? fechando;

  @override
  void escrever(String comando) {
    if (escritaFalha) throw StateError('Stockfish is not ready');
    comandos.add(comando);
  }

  @override
  Future<void> fechar() async {
    await fechando?.future;
    fechado = true;
  }

  /// Os comandos desde a última vez.
  List<String> tirarComandos() {
    final antes = [...comandos];
    comandos.clear();
    return antes;
  }
}
