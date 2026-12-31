import 'dart:async';

import 'package:dartchess/dartchess.dart' show Move, Side;

import '../app/motor_de_analise.dart';
import '../dominio/arvore.dart';
import '../dominio/lances_a_conferir.dart';
import '../dominio/lances_conferidos.dart';
import '../dominio/posicao_no_motor.dart';
import '../dominio/regua_da_perda.dart';
import '../dominio/saida_do_motor.dart';

/// O que o Stockfish disse de um lance. [avaliacao]: a de depois dele, nula se a
/// posição não vai ao motor. [perda]: a da busca longa, nula se o lance não é
/// suspeito.
typedef LanceAvaliado = ({Avaliacao? avaliacao, PerdaDoLance? perda});

/// Os tempos da montagem (R09b) e do treino (T22): 0,2 s por posição; os lances
/// suspeitos, de novo com 1 s.
const tempoCurto = Duration(milliseconds: 200);
const tempoLongo = Duration(seconds: 1);

/// Nula se a perda é menor que a de uma imprecisão.
Gravidade? gravidadeDe(ChaveDoLance lance, LanceAvaliado r) =>
    switch (r.perda) {
      null => null,
      final perda => Gravidade.de(perda.pontos(lance)),
    };

/// Confere lances com o Stockfish (E06, R09b), uma busca por vez: a posição de
/// antes e a de depois, por [curto]; com perda de [corteDaSuspeita] ou mais, as
/// duas de novo, por [longo]. Só vale o resultado final de cada busca.
class AvaliadorDeLances {
  AvaliadorDeLances(
    this._motor, {
    required this.uso,
    required this.curto,
    required this.longo,
  });

  final MotorDeAnalise _motor;
  final UsoDoMotor uso;
  final Duration curto;
  final Duration longo;

  StreamSubscription<ResultadoDoMotor>? _busca;

  /// Já pediu alguma busca ao motor.
  bool get usouOMotor => _usouOMotor;
  bool _usouOMotor = false;

  /// As buscas da posição de onde sai o lance de agora, pelo tempo: ela pode
  /// ter outros lances, que vêm logo depois.
  String? _origem;
  final Map<Duration, LinhaDoMotor> _daOrigem = {};

  /// A linha da busca mais longa já feita na posição [origem]; sem nenhuma, faz
  /// a curta. Nulo se ela acabou sem resultado.
  Future<LinhaDoMotor?> melhorEm(String origem) async =>
      (origem == _origem ? _daOrigem[longo] : null) ??
      await _buscarAOrigem(origem, curto);

  /// Para a busca em curso. O [avaliar] que a pediu não termina: quem chama já
  /// não o espera.
  void interromper() {
    unawaited(_busca?.cancel());
    _busca = null;
  }

  /// Nulo se uma busca acabou sem resultado (alguém desligou o motor).
  Future<LanceAvaliado?> avaliar(ChaveDoLance lance) async {
    const semAvaliacao = (avaliacao: null, perda: null);
    if (posicaoNoMotor(lance.origem).situacao != SituacaoNoMotor.analisa) {
      return semAvaliacao;
    }
    final jogado = normalizarLance(
      posicaoDaChave(lance.origem),
      Move.parse(lance.uci)!,
    );
    if (jogado == null) return semAvaliacao;
    final depois = posicaoNoMotor(jogado.chaveDeDestino).situacao;
    if (depois == SituacaoNoMotor.naoAceita) return semAvaliacao;
    if (depois == SituacaoNoMotor.xequeMate) {
      final sinal = ladoDoLance(lance) == Side.white ? 1 : -1;
      return (avaliacao: Avaliacao.mate(sinal), perda: null);
    }
    Avaliacao? avaliacao;
    for (final tempo in [curto, longo]) {
      final antes = await _buscarAOrigem(lance.origem, tempo);
      if (antes == null) return null;
      if (_ehOLance(antes, lance)) {
        return (avaliacao: antes.avaliacao, perda: null);
      }
      avaliacao = depois == SituacaoNoMotor.empate
          ? const Avaliacao.centipeoes(0)
          : (await _buscar(jogado.chaveDeDestino, tempo))?.avaliacao;
      if (avaliacao == null) return null;
      final perda = PerdaDoLance(
        antes: antes.avaliacao,
        depois: avaliacao,
        linha: antes.lances,
      );
      if (tempo == longo) return (avaliacao: avaliacao, perda: perda);
      if (perda.pontos(lance) < corteDaSuspeita) break;
    }
    return (avaliacao: avaliacao, perda: null);
  }

  /// O melhor lance do motor é [lance].
  bool _ehOLance(LinhaDoMotor linha, ChaveDoLance lance) {
    final melhor = Move.parse(linha.lances.first);
    return melhor != null &&
        normalizarLance(posicaoDaChave(lance.origem), melhor)?.uci == lance.uci;
  }

  Future<LinhaDoMotor?> _buscarAOrigem(String chave, Duration tempo) async {
    if (chave != _origem) {
      _origem = chave;
      _daOrigem.clear();
    }
    if (_daOrigem[tempo] case final linha?) return linha;
    final linha = await _buscar(chave, tempo);
    if (linha != null && chave == _origem) _daOrigem[tempo] = linha;
    return linha;
  }

  /// O resultado final; nulo se a busca acabou sem ele.
  Future<LinhaDoMotor?> _buscar(String chave, Duration tempo) {
    final fim = Completer<LinhaDoMotor?>();
    _usouOMotor = true;
    _busca = _motor
        .analisar(chave, linhas: 1, tempo: tempo, uso: uso)
        .listen(
          (resultado) {
            if (resultado.terminou && !fim.isCompleted) {
              fim.complete(resultado.linhas.first);
            }
          },
          onError: (Object erro, StackTrace pilha) {
            if (!fim.isCompleted) fim.completeError(erro, pilha);
          },
          onDone: () {
            if (!fim.isCompleted) fim.complete(null);
          },
        );
    return fim.future;
  }
}
