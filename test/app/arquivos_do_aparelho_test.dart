// O lado Dart do canal de arquivos (P01c, P04), com o canal do Android
// trocado: o que ele pede, o que devolve e os códigos de erro. O canal de
// verdade, o cenário arquivos_reais do emulador prova.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/arquivos_do_aparelho.dart';
import 'package:icheckmate/dominio/erro_de_arquivo.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';

const _canal = MethodChannel('app.icheckmate/arquivos');

void main() {
  final mensageiro =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late List<MethodCall> chamadas;

  void responder(Object? Function() resposta) =>
      mensageiro.setMockMethodCallHandler(_canal, (chamada) async {
        chamadas.add(chamada);
        return resposta();
      });

  setUp(() => chamadas = []);
  tearDown(() => mensageiro.setMockMethodCallHandler(_canal, null));

  final bytes = Uint8List.fromList('1. d4 *'.codeUnits);

  test('abrir: pede no máximo 2 MB e devolve o nome e os bytes', () async {
    responder(() => {'nome': 'Índia do Rei.pgn', 'bytes': bytes});
    final arquivo = await escolherArquivoDoAparelho();
    expect(arquivo!.nome, 'Índia do Rei.pgn');
    expect(arquivo.bytes, bytes);
    expect(chamadas.single.method, 'abrir');
    expect(chamadas.single.arguments, {'limite': 2 * 1024 * 1024});
  });

  test('salvar: manda o nome e os bytes', () async {
    responder(() => true);
    expect(await salvarArquivoNoAparelho('Índia.pgn', bytes), isTrue);
    expect(chamadas.single.method, 'salvar');
    expect(chamadas.single.arguments, {'nome': 'Índia.pgn', 'bytes': bytes});
  });

  test('voltar sem escolher: nulo ao abrir, falso ao salvar', () async {
    responder(() => null);
    expect(await escolherArquivoDoAparelho(), isNull);
    responder(() => false);
    expect(await salvarArquivoNoAparelho('a.pgn', bytes), isFalse);
  });

  test('mais de 2 MB: arquivoGrande', () async {
    responder(() => throw PlatformException(code: 'passou_do_limite'));
    await expectLater(
      escolherArquivoDoAparelho(),
      throwsA(
        isA<ErroDePgn>().having(
          (e) => e.tipo,
          'tipo',
          TipoDeErroDePgn.arquivoGrande,
        ),
      ),
    );
  });

  test('outros códigos: ErroDeArquivo cujo texto é só o código', () async {
    for (final codigo in ['nao_abriu', 'ocupado', 'interrompido']) {
      responder(() => throw PlatformException(code: codigo, message: 'x'));
      await expectLater(
        escolherArquivoDoAparelho(),
        throwsA(isA<ErroDeArquivo>().having((e) => '$e', 'texto', codigo)),
      );
    }
    responder(() => throw PlatformException(code: 'nao_gravou'));
    await expectLater(
      salvarArquivoNoAparelho('a.pgn', bytes),
      throwsA(
        isA<ErroDeArquivo>().having((e) => e.codigo, 'codigo', 'nao_gravou'),
      ),
    );
  });

  test('o lado Android usa o mesmo canal, os mesmos métodos e códigos, e não '
      'escreve no log', () {
    const pasta = 'android/app/src/main/kotlin/app/icheckmate';
    final kotlin = File('$pasta/CanalDeArquivos.kt').readAsStringSync();
    for (final texto in [
      _canal.name,
      'abrir',
      'salvar',
      'lerDoEndereco',
      'gravarNoEndereco',
      'limite',
      'nome',
      'bytes',
      'endereco',
      'passou_do_limite',
    ]) {
      expect(kotlin, contains('"$texto"'));
    }
    expect(kotlin, isNot(contains('Log.')));
    expect(kotlin, isNot(contains('println')));
    expect(kotlin, isNot(contains('printStackTrace')));
    expect(
      File('$pasta/MainActivity.kt').readAsStringSync(),
      contains('CanalDeArquivos(this, '),
    );
  });
}
