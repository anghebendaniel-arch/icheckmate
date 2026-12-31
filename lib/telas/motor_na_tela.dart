import 'package:flutter/widgets.dart';

import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import 'motor_controle.dart';
import 'tela_a_vista.dart';

/// Liga o [ControleDoMotor] à vida de uma tela (E01): o motor só calcula com a
/// aba dela escolhida, sem outra tela cheia por cima e com o app na frente.
/// Diálogo, menu ou folha por cima não o param.
mixin MotorNaTela<T extends StatefulWidget> on State<T> {
  MotorDeAnalise get motorDaTela;
  Preferencias get preferenciasDoMotor;

  /// Quem pede as buscas daqui.
  UsoDoMotor get usoDoMotor;

  /// O treino cria o dele (E01b).
  ControleDoMotor criarControleDoMotor() =>
      ControleDoMotor(motorDaTela, preferenciasDoMotor, uso: usoDoMotor);

  late final ControleDoMotor motor = criarControleDoMotor();
  late final AppLifecycleListener _ciclo;
  bool _naFrente = true;
  bool _descoberta = true;

  @override
  void initState() {
    super.initState();
    _naFrente = switch (WidgetsBinding.instance.lifecycleState) {
      null || AppLifecycleState.resumed || AppLifecycleState.inactive => true,
      _ => false,
    };
    _ciclo = AppLifecycleListener(
      onHide: () => _mudar(naFrente: false),
      onShow: () => _mudar(naFrente: true),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _descoberta = telaAVista(context);
    motor.aVista = _naFrente && _descoberta;
  }

  void _mudar({required bool naFrente}) {
    _naFrente = naFrente;
    motor.aVista = _naFrente && _descoberta;
  }

  @override
  void dispose() {
    _ciclo.dispose();
    motor.dispose();
    super.dispose();
  }
}
