import 'dart:async';

import 'package:dartchess/dartchess.dart' show Move;
import 'package:flutter/widgets.dart';

import '../app/motor_de_analise.dart';
import '../app/relatar_erro.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/diagnostico.dart';
import '../dominio/regua_da_perda.dart';
import '../dominio/saida_do_motor.dart';
import '../dominio/sugestoes_da_montagem.dart';
import 'avaliar_lance.dart';

/// Por posição: 0,2 s; os lances suspeitos, de novo com 1 s.
const _tempoCurto = Duration(milliseconds: 200);
const _tempoLongo = Duration(seconds: 1);

/// O melhor lance do Stockfish numa posição e a avaliação dela.
typedef MelhorDaPosicao = ({LanceDaMontagem lance, Avaliacao avaliacao});

/// Confere com o Stockfish os lances da pergunta na tela (R09b), um por vez: o
/// que a pessoa acabou de jogar, as linhas à vista, o melhor da posição e, no
/// fim, os do "Mais N". O resultado vale até sair da tela. Em segundo plano, a
/// busca para, e a conferência da posição continua na volta.
class ConferenciaDaMontagem {
  ConferenciaDaMontagem(MotorDeAnalise motor, {required this.aoMudar})
    : _avaliador = AvaliadorDeLances(
        motor,
        curto: _tempoCurto,
        longo: _tempoLongo,
      ) {
    _ciclo = AppLifecycleListener(
      onHide: () {
        _escondido = true;
        _interromper();
      },
      onShow: () {
        _escondido = false;
        if (!_pausada) _comecar();
      },
    );
  }

  final VoidCallback aoMudar;
  final AvaliadorDeLances _avaliador;
  late final AppLifecycleListener _ciclo;
  bool _escondido = false;

  /// Ver [pausar].
  bool _pausada = false;

  /// Os resultados de cada posição, pelo UCI.
  final Map<String, Map<String, LanceAvaliado>> _feitos = {};

  /// O melhor de cada posição, fixado quando as linhas à vista acabam: o que vem
  /// depois não muda o chip de lugar. Nulo se o motor não deu um lance legal.
  final Map<String, MelhorDaPosicao?> _melhores = {};

  /// A posição na tela; nula, nada a conferir.
  String? _origem;
  List<LanceDaMontagem> _aVista = const [];
  List<LanceDaMontagem> _mais = const [];
  ({LanceDaMontagem lance, void Function(LanceAvaliado?) aoConferir})? _jogado;

  /// O Stockfish falhou nesta posição: as sugestões ficam sem avaliação.
  bool get falhou => _falhou;
  bool _falhou = false;

  /// Só o último cálculo começado vale; nulo, nenhum em curso.
  Object? _calculo;

  /// Passa a conferir os lances que saem de [origem]: os [aVista], o melhor da
  /// posição e os do "Mais N", nesta ordem.
  void mostrar(
    String origem, {
    required List<LanceDaMontagem> aVista,
    required List<LanceDaMontagem> mais,
  }) {
    parar();
    _origem = origem;
    _aVista = aVista;
    _mais = mais;
    _falhou = false;
    _comecar();
  }

  /// Para, até a próxima posição, e a de agora sai da tela. O lance jogado que
  /// esperava já não tem resposta.
  void parar() {
    pausar();
    _origem = null;
    _pausada = false;
  }

  /// Para, até a próxima posição, com o que já se sabe da de agora ainda na
  /// tela: um lance grava, ou a janela da troca está aberta (R09c). A volta do
  /// segundo plano não recomeça a busca.
  void pausar() {
    _interromper();
    _jogado = null;
    _pausada = true;
  }

  /// Confere [lance], que sai da posição na tela, antes de todos os outros.
  /// [aoConferir] recebe nulo se o motor falhou, e não é chamado se a tela
  /// mudou antes.
  void conferirJogado(
    LanceDaMontagem lance,
    void Function(LanceAvaliado?) aoConferir,
  ) {
    if (_falhou) return aoConferir(null);
    if (_feitos[_origem]?[lance.uci] case final feito?) {
      return aoConferir(feito);
    }
    _interromper();
    _jogado = (lance: lance, aoConferir: aoConferir);
    _comecar();
  }

  /// O resultado de um lance da posição na tela; nulo se ainda não chegou.
  LanceAvaliado? resultadoDe(LanceDaMontagem lance) =>
      _falhou ? null : _feitos[lance.origem]?[lance.uci];

  /// O melhor da posição na tela; nulo se ainda não se sabe, ver
  /// [melhorSabido], ou se não há.
  MelhorDaPosicao? get melhor => _falhou ? null : _melhores[_origem];

  /// O melhor já se sabe, ou não vem mais: o motor falhou.
  bool get melhorSabido => _falhou || _melhores.containsKey(_origem);

  Map<String, LanceConferido> get conferidos => {
    if (!_falhou)
      for (final MapEntry(key: uci, value: r)
          in (_feitos[_origem] ?? const <String, LanceAvaliado>{}).entries)
        uci: (
          avaliacao: r.avaliacao,
          gravidade: gravidadeDe((origem: _origem!, uci: uci), r),
        ),
  };

  void _comecar() {
    if (_calculo != null || _escondido || _origem == null || _falhou) return;
    unawaited(_calcular(_calculo = Object()));
  }

  void _interromper() {
    _calculo = null;
    _avaliador.interromper();
  }

  Future<void> _calcular(Object este) async {
    final origem = _origem!;
    final feitos = _feitos.putIfAbsent(origem, () => {});
    LanceDaMontagem? primeiroSemResultado(List<LanceDaMontagem> lances) =>
        lances.where((l) => !feitos.containsKey(l.uci)).firstOrNull;
    try {
      while (identical(este, _calculo)) {
        final jogado = _jogado;
        var lance = jogado?.lance ?? primeiroSemResultado(_aVista);
        if (lance == null && !_melhores.containsKey(origem)) {
          final linha = await _avaliador.melhorEm(origem);
          if (!identical(este, _calculo)) return;
          if (linha == null) continue;
          _fixarOMelhor(origem, linha);
          aoMudar();
          continue;
        }
        lance ??= primeiroSemResultado(_mais);
        if (lance == null) {
          _calculo = null;
          return;
        }
        final resultado = await _avaliador.avaliar((
          origem: origem,
          uci: lance.uci,
        ));
        if (!identical(este, _calculo)) return;
        // O motor foi desligado no meio: este lance, de novo.
        if (resultado == null) continue;
        feitos[lance.uci] = resultado;
        if (jogado != null) {
          _jogado = null;
          jogado.aoConferir(resultado);
        }
        aoMudar();
      }
    } catch (erro, pilha) {
      if (!identical(este, _calculo)) return;
      relatarErro(erro, pilha, AcaoDoApp.analisarPosicao);
      _calculo = null;
      _falhou = true;
      final jogado = _jogado;
      _jogado = null;
      jogado?.aoConferir(null);
      aoMudar();
    }
  }

  void _fixarOMelhor(String origem, LinhaDoMotor linha) {
    final lance = Move.parse(linha.lances.first);
    final melhor = lance == null ? null : lanceDaMontagem(origem, lance);
    _melhores[origem] = melhor == null
        ? null
        : (lance: melhor, avaliacao: linha.avaliacao);
  }

  void dispose() {
    _interromper();
    _ciclo.dispose();
  }
}

/// Nula se a perda é menor que a de uma imprecisão.
Gravidade? gravidadeDe(({String origem, String uci}) lance, LanceAvaliado r) =>
    switch (r.perda) {
      null => null,
      final perda => Gravidade.de(perda.pontos(lance)),
    };
