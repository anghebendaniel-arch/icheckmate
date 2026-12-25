// O lado Dart do canal de páginas (POL-04), com o canal do Android trocado: o
// que ele pede e os códigos de erro. O navegador de verdade abre só no
// celular (CT-130).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/pagina_no_navegador.dart';
import 'package:icheckmate/dominio/erro_de_pagina.dart';

const _canal = MethodChannel('app.icheckmate/paginas');
const _codigos = ['endereco_recusado', 'sem_navegador', 'nao_abriu'];

void main() {
  final mensageiro =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  tearDown(() => mensageiro.setMockMethodCallHandler(_canal, null));

  test('abrir: manda o endereço inteiro', () async {
    final chamadas = <MethodCall>[];
    mensageiro.setMockMethodCallHandler(_canal, (chamada) async {
      chamadas.add(chamada);
      return null;
    });
    await abrirPaginaNoNavegador(enderecoDaPolitica);
    expect(chamadas.single.method, 'abrir');
    expect(chamadas.single.arguments, {
      'endereco':
          'https://anghebendaniel-arch.github.io/icheckmate/privacidade.html',
    });
  });

  test('cada código vira ErroDePagina, cujo texto é só o código', () async {
    for (final codigo in _codigos) {
      mensageiro.setMockMethodCallHandler(
        _canal,
        (_) async => throw PlatformException(code: codigo, message: 'x'),
      );
      await expectLater(
        abrirPaginaNoNavegador(enderecoDaPolitica),
        throwsA(isA<ErroDePagina>().having((e) => '$e', 'texto', codigo)),
      );
    }
  });

  test('canal que não responde ao método também é falha', () async {
    await expectLater(
      abrirPaginaNoNavegador(enderecoDaPolitica),
      throwsA(isA<MissingPluginException>()),
    );
  });

  test('o lado Android usa o mesmo canal, método e códigos, só aceita https e '
      'não escreve no log', () {
    const pasta = 'android/app/src/main/kotlin/app/icheckmate';
    final kotlin = File('$pasta/CanalDePaginas.kt').readAsStringSync();
    for (final texto in [
      _canal.name,
      'abrir',
      'endereco',
      'https',
      ..._codigos,
    ]) {
      expect(kotlin, contains('"$texto"'));
    }
    expect(kotlin, isNot(contains('Log.')));
    expect(kotlin, isNot(contains('println')));
    expect(kotlin, isNot(contains('printStackTrace')));
    expect(
      File('$pasta/MainActivity.kt').readAsStringSync(),
      contains('CanalDePaginas(this, '),
    );
  });
}
