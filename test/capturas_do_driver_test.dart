// A viagem das capturas dos cenários até o driver (test_driver/capturas.dart),
// com o JSON no meio, como no integration_test (R14d).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../test_driver/capturas.dart';

void main() {
  final todosOsBytes = [for (var i = 0; i < 256; i++) i];
  late Directory pasta;

  setUp(() => pasta = Directory.systemTemp.createTempSync('capturas'));
  tearDown(() => pasta.deleteSync(recursive: true));

  Map<String, dynamic> peloJson(Map<String, dynamic> dados) =>
      jsonDecode(jsonEncode(dados)) as Map<String, dynamic>;
  List<int> gravada(String nome) =>
      File('${pasta.path}/$nome.png').readAsBytesSync();

  test('a captura volta igual da viagem', () {
    for (final bytes in [todosOsBytes, todosOsBytes.sublist(1), <int>[]]) {
      expect(capturaDaViagem(capturaParaViagem(bytes)), bytes);
    }
  });

  test('os bytes do integration_test saem, e cada captura é gravada pelo '
      'nome', () async {
    final dados = <String, dynamic>{};
    for (final (nome, bytes) in [
      ('02-a', todosOsBytes),
      ('03-b', [1, 2]),
    ]) {
      // O que o takeScreenshot faz antes.
      ((dados['screenshots'] ??= <dynamic>[]) as List<dynamic>).add({
        'screenshotName': nome,
        'bytes': bytes,
      });
      guardarCaptura(dados, nome, bytes);
    }
    expect(dados.keys, [chaveDasCapturas]);
    await gravarCapturas(peloJson(dados), pasta: pasta.path);
    expect(gravada('02-a'), todosOsBytes);
    expect(gravada('03-b'), [1, 2]);
  });

  test('a que não decodifica ou não grava é dita pelo nome, e as outras são '
      'gravadas', () async {
    // Uma pasta no lugar do arquivo.
    Directory('${pasta.path}/03-b.png').createSync();
    final dados = {
      chaveDasCapturas: {
        '02-a': 'não é base64',
        '03-b': capturaParaViagem([1]),
        '04-c': capturaParaViagem([1, 2]),
      },
    };
    await expectLater(
      gravarCapturas(peloJson(dados), pasta: pasta.path),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'mensagem',
          allOf(contains('02-a'), contains('03-b'), isNot(contains('04-c'))),
        ),
      ),
    );
    expect(gravada('04-c'), [1, 2]);
  });

  test('sem captura nenhuma, nada acontece', () async {
    await gravarCapturas(null, pasta: pasta.path);
    await gravarCapturas({}, pasta: pasta.path);
    expect(pasta.listSync(), isEmpty);
  });
}
