// O seletor real (P01b) em volta do file_selector: limite de 2 MB, a cópia do
// cache apagada depois de ler e a falha de apagar, que não para a importação.
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/escolher_arquivo.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';

void main() {
  late Directory pasta;
  late File copia;
  late FlutterExceptionHandler? anterior;
  late List<FlutterErrorDetails> relatados;

  setUp(() {
    pasta = Directory.systemTemp.createTempSync('escolher_arquivo');
    copia = File('${pasta.path}/Índia do Rei.pgn')
      ..writeAsStringSync('1. d4 Nf6 *');
    anterior = FlutterError.onError;
    relatados = [];
    FlutterError.onError = relatados.add;
  });
  tearDown(() {
    FlutterError.onError = anterior;
    pasta.deleteSync(recursive: true);
  });

  /// Como o file_selector_android responde: os bytes e o caminho da cópia.
  Future<XFile?> escolhido({int? tamanho}) async => XFile.fromData(
    tamanho == null ? copia.readAsBytesSync() : Uint8List(tamanho),
    path: copia.path,
  );

  test('devolve o nome e os bytes, e apaga a cópia do cache', () async {
    final arquivo = await escolherArquivoDoAparelho(
      abrir: escolhido,
      caminhoEhCopia: true,
    );
    expect(arquivo!.nome, 'Índia do Rei.pgn');
    expect(String.fromCharCodes(arquivo.bytes), '1. d4 Nf6 *');
    expect(copia.existsSync(), isFalse);
    expect(relatados, isEmpty);
  });

  test('voltar sem escolher: nulo', () async {
    expect(
      await escolherArquivoDoAparelho(
        abrir: () async => null,
        caminhoEhCopia: true,
      ),
      isNull,
    );
  });

  test('não deu para apagar a cópia: vai ao Diagnóstico e o arquivo é '
      'devolvido', () async {
    final arquivo = await escolherArquivoDoAparelho(
      abrir: () async {
        final x = await escolhido();
        copia.deleteSync();
        return x;
      },
      caminhoEhCopia: true,
    );
    expect(arquivo!.bytes, hasLength(11));
    final relatado = relatados.single as DetalhesDoErroDoApp;
    expect(relatado.acao, AcaoDoApp.abrirArquivo);
    expect(relatado.exception, isA<FileSystemException>());
  });

  test('mais de 2 MB: arquivoGrande, e a cópia também sai', () async {
    await expectLater(
      escolherArquivoDoAparelho(
        abrir: () => escolhido(tamanho: limiteDeBytesDoPgn + 1),
        caminhoEhCopia: true,
      ),
      throwsA(
        isA<ErroDePgn>().having(
          (e) => e.tipo,
          'tipo',
          TipoDeErroDePgn.arquivoGrande,
        ),
      ),
    );
    expect(copia.existsSync(), isFalse);
  });

  test('fora do Android, o arquivo é o da pessoa: nunca é apagado', () async {
    await escolherArquivoDoAparelho(abrir: escolhido);
    expect(copia.existsSync(), isTrue);
  }, skip: Platform.isAndroid);
}
