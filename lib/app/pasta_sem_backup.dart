// A pasta que o Android deixa fora do backup (C02a), pelo canal do próprio app:
// o outro lado é o CanalDaPasta.kt.
import 'dart:io';

import 'package:flutter/services.dart';

import '../dominio/erro_de_arquivo.dart';

const _canal = MethodChannel('app.icheckmate/pasta');

/// Nem a de cache (o Android a esvazia) nem a de suporte (vai para o backup, que
/// tem limite de 25 MB e é dos repertórios).
Future<Directory> pastaSemBackupDoAparelho() async {
  try {
    return Directory((await _canal.invokeMethod<String>('semBackup'))!);
  } on PlatformException catch (erro, pilha) {
    Error.throwWithStackTrace(ErroDeArquivo(erro.code), pilha);
  }
}
