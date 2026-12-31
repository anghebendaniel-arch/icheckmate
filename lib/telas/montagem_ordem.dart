import 'dart:async';

import 'package:flutter/scheduler.dart';

import '../app/relatar_erro.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/diagnostico.dart';
import '../dominio/duracao_da_teoria.dart';

/// A 1ª conta de quanto a teoria dura (R14c), da posição de partida, em passos,
/// com o quadro andando: é ela que põe as sugestões em ordem. A montagem abre
/// quando a conta acaba ou, se ela demora, no [limite]; aí, a conta segue.
class ContagemDaDuracao {
  ContagemDaDuracao(
    ConsultaDaBase consulta,
    String chave, {
    required bool daPessoa,
    required this.fatia,
    required this.aoAbrir,
    required this.aoAcabar,
  }) : _conta = consulta.duracao.conta(chave, daPessoa: daPessoa);

  /// Quanto a montagem espera por ela.
  static const limite = Duration(seconds: 2);

  final ContaDaDuracao _conta;

  /// De cada quadro.
  final Duration fatia;

  /// Uma vez só.
  final VoidCallback aoAbrir;

  /// Só se ela acabou depois de abrir.
  final VoidCallback aoAcabar;

  bool get pronta => _pronta;
  bool _pronta = false;

  bool _aberta = false;
  bool _parada = false;
  Timer? _relogio;

  void comecar() {
    if (!_umaFatia()) return _acabar();
    _relogio = Timer(limite, _abrir);
    unawaited(_seguir());
  }

  /// Falso: acabou. Ao menos um passo.
  bool _umaFatia() {
    final relogio = Stopwatch()..start();
    do {
      if (!_conta.passo()) return false;
    } while (relogio.elapsed < fatia);
    return true;
  }

  Future<void> _seguir() async {
    try {
      do {
        // O fim do quadro pede um quadro: a conta anda também com a tela parada.
        await SchedulerBinding.instance.endOfFrame;
        if (_parada) return;
      } while (_umaFatia());
    } catch (erro, pilha) {
      // As sugestões ficam sem a duração.
      relatarErro(erro, pilha, AcaoDoApp.abrirBaseDeLances);
      if (!_parada) _abrir();
      return;
    }
    _acabar();
  }

  void _acabar() {
    _pronta = true;
    _aberta ? aoAcabar() : _abrir();
  }

  void _abrir() {
    _relogio?.cancel();
    if (_aberta) return;
    _aberta = true;
    aoAbrir();
  }

  /// A pessoa saiu.
  void parar() {
    _parada = true;
    _relogio?.cancel();
  }
}

/// Quanto uma pergunta espera pela ordem das sugestões (R14c): conta só o tempo
/// em que ela [vale], e não o da espera, o do relembrar nem o do segundo plano.
class RelogioDaOrdem {
  RelogioDaOrdem({required this.vale, required this.aoPassar});

  static const limite = Duration(seconds: 3);
  static const _passo = Duration(milliseconds: 250);

  final bool Function() vale;
  final VoidCallback aoPassar;

  Timer? _relogio;
  Duration _passou = Duration.zero;

  /// De novo, do zero.
  void comecar() {
    parar();
    _passou = Duration.zero;
    _relogio = Timer.periodic(_passo, (_) {
      if (!vale()) return;
      _passou += _passo;
      if (_passou < limite) return;
      parar();
      aoPassar();
    });
  }

  void parar() {
    _relogio?.cancel();
    _relogio = null;
  }
}
