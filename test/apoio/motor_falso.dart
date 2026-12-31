// O Stockfish dos testes e dos cenários do emulador (E01): um falso com as
// respostas prontas para as telas, e um processo falso para o serviço de
// verdade.
import 'dart:async';

import 'package:dartchess/dartchess.dart' show NormalMove;
import 'package:flutter/foundation.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/dominio/analise_guardada.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/erro_do_motor.dart';
import 'package:icheckmate/dominio/posicao_no_motor.dart';
import 'package:icheckmate/dominio/saida_do_motor.dart';

/// (centipeões do ponto de vista das brancas, os lances em UCI).
typedef RespostaDoMotor = (int, String);

/// Responde na hora, com números fixos ([respostas], pela chave da posição) e
/// só as linhas pedidas. Posição sem resposta: o pedido fica aberto, sem
/// resultado. Com [falhar], todo pedido falha. [segurar]: nada responde, e o
/// teste manda por [mandar]. [responderTudo]: posição sem resposta vale 0, com o
/// 1º lance legal. [segurarDesde]: a partir do 1º pedido dessa posição, nada
/// responde até o [soltar]. A análise das partidas (C02b2) tem as respostas dela
/// em [centipeoes] e é segurada por [partidasAteSegurar].
class MotorFalso implements MotorDeAnalise {
  MotorFalso({
    Map<String, List<RespostaDoMotor>>? respostas,
    this.profundidade = 22,
    this.falhar = false,
    this.segurar = false,
    this.responderTudo = false,
    this.segurarDesde,
    this.centipeoes,
    this.partidasAteSegurar,
  }) : respostas = {...?respostas};

  final Map<String, List<RespostaDoMotor>> respostas;
  final int profundidade;
  bool falhar;
  bool segurar;
  final bool responderTudo;
  String? segurarDesde;

  /// O tempo pedido em cada um dos [pedidos], sem arredondar.
  final List<Duration> tempos = [];

  /// Quem pediu cada um.
  final List<UsoDoMotor> usos = [];

  /// O teste diz o que o Diagnóstico mostra do processo.
  @override
  final ValueNotifier<EstadoDoMotor> estado = ValueNotifier(motorFechado);
  int vezesRelido = 0;
  @override
  void relerSeSaiu() => vezesRelido++;

  /// Todos os pedidos, na ordem: a chave, as linhas e os segundos.
  final List<({String chave, int linhas, int segundos})> pedidos = [];

  /// Os que ainda escutam.
  final List<(String, StreamController<ResultadoDoMotor>)> abertos = [];
  int vezesDesligado = 0;
  int vezesSemUso = 0;

  /// A avaliação de cada posição de uma partida, pelas chaves dela, do lado das
  /// brancas; nula: vale 0 a que não está em [respostas]. O lance é sempre o 1º
  /// legal, ou o de [respostas].
  final List<int> Function(List<String> chaves)? centipeoes;

  /// Quantas partidas ainda responder; depois, a pedida espera o
  /// [soltarPartidas]. Nulo: todas.
  int? partidasAteSegurar;

  /// Todas as pedidas, na ordem, e a que espera.
  final List<List<String>> partidasPedidas = [];
  PedidoDePartida? partidaAberta;

  @override
  PedidoDePartida avaliarPartida(List<String> chaves) {
    partidasPedidas.add(chaves);
    final pedido = PedidoDePartida(chaves, aoCancelar: (_) {});
    if (falhar) {
      return pedido..falhar(const ErroDoMotor.naoAbriu(), StackTrace.current);
    }
    if (partidasAteSegurar case final quantas?) {
      if (quantas == 0) return partidaAberta = pedido;
      partidasAteSegurar = quantas - 1;
    }
    _entregar(pedido);
    return pedido;
  }

  void _entregar(PedidoDePartida pedido) {
    final situacoes = [for (final c in pedido.chaves) posicaoNoMotor(c)];
    if (situacoes.any((s) => s.situacao == SituacaoNoMotor.naoAceita)) {
      return pedido.falhar(
        const ErroDoMotor.posicaoRecusada(),
        StackTrace.current,
      );
    }
    final valores = centipeoes?.call(pedido.chaves);
    PosicaoVista posicao(int i) {
      final chave = pedido.chaves[i];
      final (:situacao, :vez, lancesLegais: _) = situacoes[i];
      if (avaliacaoDoFim(situacao, vez) case final fim?) {
        return (avaliacao: fim, linha: const []);
      }
      final (cp, lances) =
          respostas[chave]?.first ?? (valores?[i] ?? 0, _primeiroLance(chave));
      return (avaliacao: Avaliacao.centipeoes(cp), linha: lances.split(' '));
    }

    pedido.entregar((
      posicoes: [for (var i = 0; i < situacoes.length; i++) posicao(i)],
      gasto: const Duration(seconds: 2),
    ));
  }

  /// Responde à partida que espera e às próximas, todas ou [quantas].
  void soltarPartidas([int? quantas]) {
    partidasAteSegurar = quantas == null ? null : quantas - 1;
    final aberta = partidaAberta;
    partidaAberta = null;
    if (aberta != null && !aberta.acabou) _entregar(aberta);
  }

  @override
  Future<void> desligarSemUso() async => vezesSemUso++;

  @override
  bool segundoPlano = false;

  @override
  Stream<ResultadoDoMotor> analisar(
    String chave, {
    required int linhas,
    required Duration tempo,
    required UsoDoMotor uso,
  }) {
    late final StreamController<ResultadoDoMotor> saida;
    saida = StreamController(
      onListen: () {
        pedidos.add((chave: chave, linhas: linhas, segundos: tempo.inSeconds));
        tempos.add(tempo);
        usos.add(uso);
        abertos.add((chave, saida));
        if (chave == segurarDesde) segurar = true;
        if (falhar) {
          saida.addError(const ErroDoMotor.naoAbriu(), StackTrace.current);
          unawaited(saida.close());
          return;
        }
        if (!segurar) _responder(chave, saida, linhas);
      },
      onCancel: () => abertos.removeWhere((a) => identical(a.$2, saida)),
    );
    return saida.stream;
  }

  void _responder(
    String chave,
    StreamController<ResultadoDoMotor> saida,
    int linhas,
  ) {
    final resposta =
        respostas[chave] ??
        (responderTudo ? [(0, _primeiroLance(chave))] : null);
    if (resposta == null) return;
    saida.add(
      ResultadoDoMotor(
        chave: chave,
        linhas: linhasFalsas(resposta.take(linhas), profundidade),
        terminou: true,
      ),
    );
    unawaited(saida.close());
  }

  /// Responde aos que esperam, com uma linha, e aos próximos.
  void soltar() {
    segurar = false;
    segurarDesde = null;
    for (final (chave, saida) in [...abertos]) {
      _responder(chave, saida, 1);
    }
  }

  /// Acaba com os que esperam, sem resultado, como o [desligar] de verdade.
  void interromper() {
    for (final (_, saida) in [...abertos]) {
      unawaited(saida.close());
    }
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

String _primeiroLance(String chave) {
  final MapEntry(key: de, value: casas) = posicaoDaChave(chave)
      .legalMoves
      .entries
      .firstWhere((e) => e.value.isNotEmpty);
  return NormalMove(from: de, to: casas.first!).uci;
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

  /// O "quit" não o faz sair: o [fechar] falha, como o de verdade.
  bool preso = false;
  @override
  bool get saiu => fechado && !preso;

  @override
  void escrever(String comando) {
    if (escritaFalha) throw StateError('Stockfish is not ready');
    comandos.add(comando);
  }

  @override
  Future<void> fechar() async {
    await fechando?.future;
    fechado = true;
    if (preso) throw const ErroDoMotor.naoFechou();
  }

  /// Os comandos desde a última vez.
  List<String> tirarComandos() {
    final antes = [...comandos];
    comandos.clear();
    return antes;
  }
}
