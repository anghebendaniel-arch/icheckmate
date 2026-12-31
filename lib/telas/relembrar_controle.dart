import 'dart:async';

import 'package:dartchess/dartchess.dart' show Move;
import 'package:flutter/foundation.dart';

import '../dominio/relembrar.dart';
import 'montagem_espera.dart' show RitmoDaMontagem;

/// Conduz o relembrar na tela da montagem (R14b): os lances do app no ritmo dela
/// e o que a tela mostra. Nada é gravado.
class ControleDoRelembrar extends ChangeNotifier {
  ControleDoRelembrar(this.passagem, {required this.aoAcabar});

  final Relembrar passagem;

  /// A linha chegou à pergunta, com a última peça parada.
  final VoidCallback aoAcabar;

  final Duration _andar = RitmoDaMontagem.atual.andar;
  Timer? _relogio;
  bool _parado = false;

  /// A frase "Nesta linha, jogue" e, relembrando, a seta verde: a pessoa errou ou
  /// pediu. Ensinando, a seta está sempre à vista (R14e).
  bool get mostrando => _mostrando;
  bool _mostrando = false;

  /// Ela jogou outro lance que também está guardado.
  bool get tambemGuardado => _tambemGuardado;
  bool _tambemGuardado = false;

  /// A peça volta sem animação: ela já está na casa.
  bool get voltou => _voltou;
  bool _voltou = false;

  bool get suaVez => !_parado && passagem.vezDaPessoa && _relogio == null;

  /// Espera o tempo de um lance antes do 1º do app.
  void comecar() => _seguir();

  void _seguir() {
    if (passagem.vezDaPessoa) return;
    _depois(() {
      if (passagem.acabou) {
        _parado = true;
        return aoAcabar();
      }
      passagem.jogarDoAdversario();
      _seguir();
    });
  }

  /// Zero não espera, e quem chamou avisa a tela.
  void _depois(VoidCallback fazer) {
    if (_andar == Duration.zero) return fazer();
    _relogio = Timer(_andar, () {
      _relogio = null;
      fazer();
      if (!_parado) notifyListeners();
    });
  }

  void jogar(Move lance) {
    if (!suaVez) return;
    final resposta = passagem.responder(lance);
    if (resposta == LanceRelembrado.certo) {
      _mostrando = false;
      _tambemGuardado = false;
      _voltou = false;
      _seguir();
      if (_parado) return;
    } else {
      _voltou = true;
      if (resposta != null) {
        _mostrando = true;
        _tambemGuardado = resposta == LanceRelembrado.tambemGuardado;
      }
    }
    notifyListeners();
  }

  void mostrarOLance() {
    if (!suaVez || _mostrando) return;
    _mostrando = true;
    notifyListeners();
  }

  /// A pessoa saiu.
  void parar() {
    _parado = true;
    _relogio?.cancel();
    _relogio = null;
  }

  @override
  void dispose() {
    parar();
    super.dispose();
  }
}
