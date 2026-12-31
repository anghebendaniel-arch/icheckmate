// O processador que o app usa e o calor do celular (TEC-10), pelo canal do
// próprio app: o outro lado é o CanalDoProcessador.kt.
import 'package:flutter/services.dart';

import '../dominio/calor_do_celular.dart';
import '../dominio/erro_do_medidor.dart';
import '../dominio/vigia_do_processador.dart';

/// O que o medidor lê do aparelho; no app, [CanalDoProcessadorDoAndroid]. Tudo
/// lança [ErroDoMedidor] se não der.
abstract interface class CanalDoProcessador {
  /// O tempo de processador do app inteiro, com o Stockfish.
  Future<LeituraDoProcessador> medir();

  /// O de agora. Da 1ª vez em diante, [aoMudar] recebe cada mudança.
  Future<CalorDoCelular> calor({
    required void Function(CalorDoCelular) aoMudar,
  });

  /// Acaba com o processo do Android, e então não volta. Falso: agora não pode
  /// (o app está na tela, o "Abrir" ou o "Salvar" do Android está por cima, ou o
  /// serviço da análise está ligado).
  Future<bool> encerrar();
}

class CanalDoProcessadorDoAndroid implements CanalDoProcessador {
  static const _canal = MethodChannel('app.icheckmate/processador');

  @override
  Future<LeituraDoProcessador> medir() async {
    final lido = await _pedir<Map<Object?, Object?>>('medir');
    if ((lido?['usado'], lido?['relogio']) case (
      final int usado,
      final int relogio,
    )) {
      return (
        usado: Duration(milliseconds: usado),
        relogio: Duration(milliseconds: relogio),
      );
    }
    throw const ErroDoMedidor('nao_mediu');
  }

  @override
  Future<CalorDoCelular> calor({
    required void Function(CalorDoCelular) aoMudar,
  }) async {
    _canal.setMethodCallHandler((pedido) async {
      if (pedido.method == 'calor') {
        aoMudar(CalorDoCelular.doAndroid(pedido.arguments as int?));
      }
    });
    return CalorDoCelular.doAndroid(await _pedir<int>('calor'));
  }

  @override
  Future<bool> encerrar() async => await _pedir<bool>('encerrar') ?? false;

  static Future<T?> _pedir<T>(String metodo) async {
    try {
      return await _canal.invokeMethod<T>(metodo);
    } on PlatformException catch (erro, pilha) {
      Error.throwWithStackTrace(ErroDoMedidor(erro.code), pilha);
    }
  }
}
