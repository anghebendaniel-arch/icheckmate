// Driver dos cenários do emulador (ferramentas/emulador/rodar.sh): no fim,
// também quando um cenário falha, grava em capturas/<nome>.png as capturas que
// chegam em base64 (capturas.dart, R14d). Com falha num cenário ou numa
// captura, termina com erro.
import 'package:integration_test/integration_test_driver_extended.dart';

import 'capturas.dart';

Future<void> main() => integrationDriver(
  responseDataCallback: gravarCapturas,
  writeResponseOnFailure: true,
);
