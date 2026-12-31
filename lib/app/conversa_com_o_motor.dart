import 'dart:async';

import 'package:flutter/foundation.dart';

import '../dominio/erro_do_motor.dart';

/// Um Stockfish aberto, que recebe comandos.
abstract interface class ProcessoDoMotor {
  /// Lança se o motor não recebe mais comandos.
  void escrever(String comando);

  /// Lança [ErroDoMotor.naoFechou] se ele não sai.
  Future<void> fechar();

  /// Lido na hora: já saiu, também depois de um [fechar] que falhou.
  bool get saiu;
}

/// Abre um Stockfish, pronto para comandos: [aoLer] recebe cada linha que ele
/// escreve, e [aoMorrer] diz que ele acabou ou falhou sozinho.
typedef AbrirProcesso = Future<ProcessoDoMotor> Function({
  required void Function(String linha) aoLer,
  required VoidCallback aoMorrer,
});

/// Quanto se espera pelo fim de uma busca depois do "stop" ou do tempo dela.
const prazoDoMotor = Duration(seconds: 5);

/// Um comando do motor, do envio à resposta.
class PedidoAoMotor {
  const PedidoAoMotor({
    required this.comandos,
    required this.acabou,
    required this.prazo,
    this.aoLer,
    this.comStop = true,
  });

  final List<String> comandos;

  /// A linha que acaba a resposta.
  final bool Function(String linha) acabou;

  /// Quanto esperar por ela, com o app acordado.
  final Duration prazo;

  /// As outras, só enquanto o pedido vale.
  final void Function(String linha)? aoLer;

  /// O "stop" a encurta (uma busca); sem ele, só se espera.
  final bool comStop;
}

/// O que muda enquanto o motor responde, contado pelo dono dele.
abstract interface class SituacaoDaConversa {
  /// Completa quando algo muda (pedido, desligar, segundo plano).
  Future<void> get mudou;

  /// O Android não congela o app: ele está na tela, ou o serviço da análise está
  /// ligado (C02b3).
  bool get acordado;

  /// O motor vai fechar: não se espera por nada.
  bool get desligando;
}

/// A conversa com um processo aberto: as opções em vigor e um pedido por vez.
class MotorAberto {
  late final ProcessoDoMotor processo;
  bool morreu = false;

  /// As opções em vigor; nulas antes do 1º uso.
  int? _threads;
  int? _linhas;

  /// De quem espera; nulos sem pedido.
  void Function(String linha)? _aoLer;
  void Function(ErroDoMotor erro)? _aoFalhar;

  void ler(String linha) => _aoLer?.call(linha);

  /// O processo acabou. Falso: ninguém esperava por ele.
  bool morrer() {
    morreu = true;
    final falhar = _aoFalhar;
    falhar?.call(const ErroDoMotor.morreu());
    return falhar != null;
  }

  void escrever(String comando) {
    try {
      processo.escrever(comando);
    } catch (erro, pilha) {
      Error.throwWithStackTrace(
        ErroDoMotor.naoRecebeu(erro.runtimeType),
        pilha,
      );
    }
  }

  /// As telas usam 2 threads e a análise das partidas, 1: trocar de um uso para
  /// o outro manda as opções de novo.
  void porOpcoes({required int threads, required int linhas}) {
    if (_threads != threads) {
      escrever('setoption name Threads value $threads');
      if (_threads == null) escrever('setoption name Hash value 16');
      _threads = threads;
      _linhas = null;
    }
    if (_linhas != linhas) {
      escrever('setoption name MultiPV value $linhas');
      _linhas = linhas;
    }
  }

  /// Manda [pedido] e espera a resposta inteira. Se [vale] fica falso no meio,
  /// manda "stop" e espera do mesmo jeito; ao desligar, sai na hora. Verdadeiro
  /// se a resposta serve.
  Future<bool> pedir(
    PedidoAoMotor pedido, {
    required bool Function() vale,
    required SituacaoDaConversa situacao,
  }) async {
    // Mudou entre um pedido e o seguinte.
    if (situacao.desligando || !vale()) return false;
    final fim = Completer<void>();
    var parando = false;
    bool serve() => !parando && vale();
    void falhar(ErroDoMotor erro) {
      if (!fim.isCompleted) fim.completeError(erro, StackTrace.current);
    }

    _aoFalhar = falhar;
    _aoLer = (linha) {
      if (fim.isCompleted) return;
      if (pedido.acabou(linha)) return fim.complete();
      if (serve()) pedido.aoLer?.call(linha);
    };
    Timer? prazo;
    // Em segundo plano o Android pode congelar o app: o prazo só corre com ele
    // acordado, e recomeça inteiro na volta.
    void contar(Duration quanto) {
      prazo?.cancel();
      prazo = !situacao.acordado
          ? null
          : Timer(quanto, () => falhar(const ErroDoMotor.naoRespondeu()));
    }

    try {
      pedido.comandos.forEach(escrever);
      contar(pedido.prazo);
      var acordado = situacao.acordado;
      while (!fim.isCompleted) {
        await Future.any([fim.future, situacao.mudou]);
        if (fim.isCompleted) break;
        if (situacao.desligando) return false;
        if (serve() || parando) {
          if (acordado != situacao.acordado) {
            contar(parando ? prazoDoMotor : pedido.prazo);
          }
        } else {
          parando = true;
          if (pedido.comStop) escrever('stop');
          contar(prazoDoMotor);
        }
        acordado = situacao.acordado;
      }
      await fim.future;
    } finally {
      prazo?.cancel();
      _aoFalhar = null;
      _aoLer = null;
    }
    return serve();
  }
}
