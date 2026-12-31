import 'dart:async';

import 'package:flutter/widgets.dart';

import '../dominio/diagnostico.dart';
import 'motor_de_analise.dart';
import 'relatar_erro.dart';

/// O único jeito de parar uma linha do Stockfish que não sai (TEC-10): acabar com
/// o processo do Android, e o app abre do começo na volta. Só com o app fora da
/// tela, e só depois das gravações em curso.
class EncerrarComOMotorPreso {
  /// [servicoLigado]: a análise segue fora do app; [aoMudarOServico] avisa.
  /// [gravacoes]: termina quando não há nada pela metade. [encerrar]: falso se o
  /// Android recusou; se aceitou, não volta.
  EncerrarComOMotorPreso({
    required this._motor,
    required this._servicoLigado,
    required Listenable aoMudarOServico,
    required this._gravacoes,
    required this._encerrar,
  }) : _mudancas = Listenable.merge([_motor.estado, aoMudarOServico]) {
    _ciclo = AppLifecycleListener(
      onHide: () {
        _escondido = true;
        _recusou = false;
        unawaited(_tentar());
      },
      onShow: () => _escondido = false,
    );
    _mudancas.addListener(_aoMudar);
  }

  final MotorDeAnalise _motor;
  final bool Function() _servicoLigado;
  final Listenable _mudancas;
  final Future<void> Function() _gravacoes;
  final Future<bool> Function() _encerrar;
  late final AppLifecycleListener _ciclo;

  bool _escondido = false;

  /// Tenta de novo na próxima vez que o app sair da tela.
  bool _recusou = false;
  bool _tentando = false;

  bool get _deve =>
      _escondido &&
      !_recusou &&
      !_servicoLigado() &&
      _motor.estado.value.processo == ProcessoAgora.naoFechou;

  void _aoMudar() => unawaited(_tentar());

  Future<void> _tentar() async {
    if (_tentando || !_deve) return;
    _tentando = true;
    try {
      await _gravacoes();
      // Enquanto gravava, ele pode ter saído, ou a pessoa, voltado.
      _motor.relerSeSaiu();
      if (_deve) _recusou = !await _encerrar();
    } catch (erro, pilha) {
      _recusou = true;
      relatarErro(erro, pilha, AcaoDoApp.medirProcessador);
    } finally {
      _tentando = false;
    }
  }

  /// Fim do teste.
  void fechar() {
    _ciclo.dispose();
    _mudancas.removeListener(_aoMudar);
  }
}
