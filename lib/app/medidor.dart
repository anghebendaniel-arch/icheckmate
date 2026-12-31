import 'package:flutter/animation.dart' show AlwaysStoppedAnimation;
import 'package:flutter/foundation.dart';

import '../dominio/calor_do_celular.dart';
import '../dominio/uso_do_dia.dart';
import '../dominio/vigia_do_processador.dart';

export '../dominio/calor_do_celular.dart';
export '../dominio/uso_do_dia.dart';
export '../dominio/vigia_do_processador.dart'
    show StockfishNoTrabalho, TrabalhoSemMotivo;

/// De quem não lê o calor: nada pausa.
const ValueListenable<CalorDoCelular> semCalor = AlwaysStoppedAnimation(
  CalorDoCelular.naoInforma,
);

/// Quanto o app inteiro usa agora, em porcentagem de um núcleo. As duas coisas
/// vazias: a 1ª conta ainda não chegou.
typedef AppAgora = ({double? porcento, bool falhou});

const AppAgora medindo = (porcento: null, falhou: false);

/// O que o app gasta do celular (TEC-10): o processador, o Stockfish de hoje, o
/// calor e o trabalho sem motivo. Um só para o app: no main.dart, o
/// MedidorDoAparelho; nos testes, um falso.
abstract interface class Medidor {
  ValueListenable<CalorDoCelular> get calor;

  /// Quanto o Stockfish calculou no dia do aparelho.
  ValueListenable<UsoDoDia> get hoje;

  /// O mais recente; nulo se não houve ou se a pessoa limpou.
  ValueListenable<TrabalhoSemMotivo?> get semMotivo;

  /// Só anda enquanto alguém olha ([olhando]).
  ValueListenable<AppAgora> get agora;

  /// O Diagnóstico está à vista.
  set olhando(bool olhando);

  /// O nome da aba aberta, para o trabalho sem motivo.
  set aba(String aba);

  /// Apaga o trabalho sem motivo. O Stockfish de hoje fica.
  void limpar();
}
