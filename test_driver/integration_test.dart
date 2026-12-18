// Driver dos cenários do emulador (ferramentas/emulador/rodar.sh): grava cada
// captura de binding.takeScreenshot('<nome>') em capturas/<nome>.png.
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  await integrationDriver(
    onScreenshot:
        (String nome, List<int> bytes, [Map<String, Object?>? _]) async {
          final arquivo = File('capturas/$nome.png');
          await arquivo.create(recursive: true);
          await arquivo.writeAsBytes(bytes);
          return true;
        },
  );
}
