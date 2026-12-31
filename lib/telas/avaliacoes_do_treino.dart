import 'dart:async';

import 'package:flutter/widgets.dart';

import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dominio/diagnostico.dart';
import '../dominio/lances_a_conferir.dart';
import 'avaliar_lance.dart';

/// O que o treino sabe dos lances que a pessoa jogou fora do repertório (T22):
/// um por tela de treino, também a do antigo. Calcula os pedidos um por vez, na
/// ordem, e guarda os resultados até a tela sair; não passa pelo motor do bloco.
/// Em segundo plano, para, e continua na volta.
class AvaliacoesDoTreino {
  AvaliacoesDoTreino(this._motor, this._preferencias, {required UsoDoMotor uso})
    : _avaliador = AvaliadorDeLances(
        _motor,
        uso: uso,
        curto: tempoCurto,
        longo: tempoLongo,
      ) {
    _ciclo = AppLifecycleListener(
      onHide: () => _mudarParada(escondido: true),
      onShow: () => _mudarParada(escondido: false),
    );
  }

  /// O lance não tem avaliação: a posição não vai ao motor, ou ele falhou.
  static const semAvaliacao = (avaliacao: null, perda: null);

  final MotorDeAnalise _motor;
  final Preferencias _preferencias;
  final AvaliadorDeLances _avaliador;
  late final AppLifecycleListener _ciclo;

  /// Cada lance avisa sozinho, para a lista só redesenhar o item dele.
  final Map<ChaveDoLance, ValueNotifier<LanceAvaliado?>> _feitos = {};

  /// Sem avaliação porque o Stockfish falhou: um pedido novo tenta de novo.
  final Set<ChaveDoLance> _falharam = {};

  /// Os que faltam calcular; o 1º é o de agora.
  final List<ChaveDoLance> _fila = [];

  bool _escondido = false;

  /// Outra tela, com o motor dela, está por cima.
  bool _coberto = false;

  /// Só o último cálculo começado vale; nulo, nenhum em curso.
  Object? _calculo;

  /// A avaliação de [lance]; nula enquanto ela não chega.
  ValueNotifier<LanceAvaliado?> de(ChaveDoLance lance) =>
      _feitos.putIfAbsent(lance, () => ValueNotifier(null));

  /// Passa a calcular só estes, nesta ordem, os que ainda não têm resultado.
  void pedir(Iterable<ChaveDoLance> lances) {
    _interromper();
    _fila.clear();
    for (final lance in lances) {
      if (_falharam.remove(lance)) de(lance).value = null;
      if (de(lance).value == null && !_fila.contains(lance)) _fila.add(lance);
    }
    _comecar();
  }

  void parar() => pedir(const []);

  /// [lance], se ainda falta, é o próximo.
  void passarNaFrente(ChaveDoLance lance) {
    if (_fila.firstOrNull == lance || !_fila.remove(lance)) return;
    _interromper();
    _fila.insert(0, lance);
    _comecar();
  }

  /// O bloco do motor acabou de pedir uma análise e passou na frente: pede de
  /// novo, para o cálculo em curso voltar a ser o primeiro.
  void refazer() {
    if (_calculo == null) return;
    _interromper();
    _comecar();
  }

  /// Nada calcula enquanto [tela] está aberta: o motor é dela.
  Future<T> cobertoPor<T>(Future<T> Function() tela) async {
    _mudarParada(coberto: true);
    try {
      return await tela();
    } finally {
      _mudarParada(coberto: false);
    }
  }

  void _mudarParada({bool? escondido, bool? coberto}) {
    _escondido = escondido ?? _escondido;
    _coberto = coberto ?? _coberto;
    _escondido || _coberto ? _interromper() : _comecar();
  }

  void _interromper() {
    _calculo = null;
    _avaliador.interromper();
  }

  void _comecar() {
    if (_calculo != null || _escondido || _coberto || _fila.isEmpty) return;
    unawaited(_calcular(_calculo = Object()));
  }

  Future<void> _calcular(Object este) async {
    try {
      while (_fila.firstOrNull != null) {
        final lance = _fila.first;
        final resultado = await _avaliador.avaliar(lance);
        if (!identical(este, _calculo)) return;
        // O motor foi desligado no meio: este lance, de novo.
        if (resultado == null) continue;
        _fila.removeAt(0);
        de(lance).value = resultado;
        // Quem ouviu pode ter pedido outros.
        if (!identical(este, _calculo)) return;
      }
      _calculo = null;
    } catch (erro, pilha) {
      if (!identical(este, _calculo)) return;
      relatarErro(erro, pilha, AcaoDoApp.analisarPosicao);
      _calculo = null;
      final semResultado = [..._fila];
      _fila.clear();
      _falharam.addAll(semResultado);
      for (final lance in semResultado) {
        de(lance).value = semAvaliacao;
      }
    }
  }

  /// Ao sair da tela. Como no bloco do motor: o processo que só o treino abriu
  /// não fica parado.
  void dispose() {
    _interromper();
    _fila.clear();
    _ciclo.dispose();
    if (_avaliador.usouOMotor && !_preferencias.motorLigado) {
      unawaited(_motor.desligar());
    }
  }
}
