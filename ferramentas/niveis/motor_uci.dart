/// Um processo do Stockfish (C02b1), do mesmo código e da mesma rede do app,
/// com a mesma conversa que o app vai ter: `go nodes`, 1 linha, 1 thread.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/dominio/posicao_no_motor.dart';
import 'package:icheckmate/dominio/regua_da_perda.dart';
import 'package:icheckmate/dominio/saida_do_motor.dart';

import 'comum.dart';

/// A prova do motor: esta posição, com [nosPorPosicao], acaba sempre nestes
/// números (28/12/2026, multistockfish_light 0.2.1).
const chaveDaProva =
    'r1bqkbnr/pp2pppp/2n5/2ppP3/3P4/5N2/PPP2PPP/RNBQKB1R b KQkq -';
const nosDaProva = 30027;
const lanceDaProva = 'c8g4';

class MotorUci {
  MotorUci._(this._processo, this._espera)
    : _linhas = StreamIterator(
        _processo.stdout
            .transform(const Utf8Decoder(allowMalformed: true))
            .transform(const LineSplitter()),
      );

  final Process _processo;
  final StreamIterator<String> _linhas;

  /// Quanto esperar por uma linha.
  final Duration _espera;
  var _fechado = false;

  /// Abre [programa] e o deixa pronto. Motor que não responde lança
  /// [ErroDosNiveis].
  static Future<MotorUci> abrir(
    String programa, {
    List<String> argumentos = const [],
    Duration espera = const Duration(seconds: 60),
  }) async {
    final processo = await Process.start(programa, argumentos);
    final motor = MotorUci._(processo, espera);
    // O que ele diz de erro sai no log; escrever num motor que morreu dá erro
    // aqui, e quem percebe e avisa é a leitura.
    unawaited(processo.stderr.forEach(stderr.add));
    unawaited(processo.stdin.done.then<void>((_) {}, onError: (_) {}));
    try {
      motor._dizer('uci');
      await motor._ate((l) => l == 'uciok');
      motor
        .._dizer('setoption name Threads value 1')
        .._dizer('setoption name Hash value 16')
        .._dizer('setoption name MultiPV value 1');
      await motor._pronto();
    } catch (_) {
      motor.fechar();
      rethrow;
    }
    return motor;
  }

  /// Zera o que o motor lembra. Uma vez no começo de cada partida: dentro dela,
  /// uma busca aproveita as anteriores, e por isso a ordem das posições conta.
  Future<void> partidaNova() async {
    _dizer('ucinewgame');
    await _pronto();
  }

  /// Avalia a posição de [chave]; nula se o Stockfish não a aceita.
  Future<PosicaoAvaliada?> avaliar(String chave) async {
    final (:situacao, :vez, lancesLegais: _) = posicaoNoMotor(chave);
    if (situacao == SituacaoNoMotor.naoAceita) return null;
    if (avaliacaoDoFim(situacao, vez) case final avaliacao?) {
      return (avaliacao: avaliacao, melhorLance: null);
    }
    final leitor = LeitorDeBlocos(vez: vez, quantas: 1);
    LinhaDoMotor? ultima;
    await _buscar(
      chave,
      (linha) => ultima = leitor.ler(linha)?.first ?? ultima,
    );
    final linha = ultima;
    if (linha == null) {
      throw ErroDosNiveis('O motor não avaliou a posição $chave');
    }
    return (avaliacao: linha.avaliacao, melhorLance: linha.lances.first);
  }

  /// Falha se este não é o motor do app.
  Future<void> provar() async {
    await partidaNova();
    var nos = 'nenhum';
    final fim = await _buscar(chaveDaProva, (linha) {
      nos = RegExp(r'^info .*\bnodes (\d+)').firstMatch(linha)?[1] ?? nos;
    });
    final lance = fim.split(' ').elementAtOrNull(1) ?? 'nenhum';
    if (nos != '$nosDaProva' || lance != lanceDaProva) {
      throw ErroDosNiveis(
        'A prova do motor deu nodes $nos e bestmove $lance; esperava '
        '$nosDaProva e $lanceDaProva. Não é o Stockfish do app.',
      );
    }
  }

  void fechar() {
    if (_fechado) return;
    _fechado = true;
    _processo.kill(ProcessSignal.sigkill);
    unawaited(_linhas.cancel());
  }

  /// Devolve a linha do bestmove.
  Future<String> _buscar(String chave, void Function(String) aCadaLinha) {
    _dizer(comandoDaPosicao(chave));
    _dizer('go nodes $nosPorPosicao');
    return _ate((linha) {
      if (ehFimDaBusca(linha)) return true;
      aCadaLinha(linha);
      return false;
    });
  }

  Future<void> _pronto() {
    _dizer('isready');
    return _ate((l) => l == 'readyok');
  }

  void _dizer(String comando) => _processo.stdin.writeln(comando);

  Future<String> _ate(bool Function(String) serve) async {
    while (true) {
      final bool veio;
      try {
        veio = await _linhas.moveNext().timeout(_espera);
      } on TimeoutException {
        throw ErroDosNiveis('O motor não respondeu em ${_espera.inSeconds} s');
      }
      if (!veio) {
        final codigo = await _processo.exitCode.timeout(
          _espera,
          onTimeout: () => -1,
        );
        throw ErroDosNiveis('O motor parou sozinho (código $codigo)');
      }
      if (serve(_linhas.current)) return _linhas.current;
    }
  }
}
