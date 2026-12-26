// A tela do aparelho acesa enquanto o Stockfish confere um repertório (E06),
// pelo canal do próprio app: o outro lado é o CanalDaTela.kt.
import 'package:flutter/services.dart';

import '../dominio/erro_da_tela_acesa.dart';

/// Impede a tela de apagar sozinha, ou volta ao normal; lança se não der. No
/// app, [manterTelaAcesaNoAparelho].
typedef ManterTelaAcesa = Future<void> Function({required bool acesa});

const _canal = MethodChannel('app.icheckmate/tela');

/// A janela do Android. Não pede permissão, e o sistema só a respeita com o app
/// na frente.
Future<void> manterTelaAcesaNoAparelho({required bool acesa}) async {
  try {
    await _canal.invokeMethod<void>('manterAcesa', {'acesa': acesa});
  } on PlatformException catch (erro, pilha) {
    Error.throwWithStackTrace(ErroDaTelaAcesa(erro.code), pilha);
  }
}
