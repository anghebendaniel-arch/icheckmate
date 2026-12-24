// A Roboto do SDK do Flutter, para medir o que cabe na tela: a fonte de teste
// é quadrada, muito mais larga que a do aparelho.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Outro nome, para não vazar para os outros testes.
const robotoDosTestes = 'RobotoDoTreino';

Future<void> carregarRoboto(WidgetTester tester) => tester.runAsync(() async {
  final fontes = FontLoader(robotoDosTestes);
  for (final peso in ['Regular', 'Medium', 'Bold']) {
    fontes.addFont(_roboto(peso));
  }
  await fontes.load();
});

/// Do SDK do Flutter, que já a baixa para o ícone do Material.
Future<ByteData> _roboto(String peso) async {
  // O Dart do Flutter fica em bin/cache/dart-sdk; o flutter_tester, em
  // bin/cache/artifacts/engine/<plataforma>.
  var pasta = File(Platform.resolvedExecutable).parent;
  while (!Directory('${pasta.path}/material_fonts').existsSync()) {
    pasta = pasta.parent;
  }
  final bytes = File('${pasta.path}/material_fonts/Roboto-$peso.ttf')
      .readAsBytesSync();
  return ByteData.sublistView(bytes);
}
