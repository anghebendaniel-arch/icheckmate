// Guarda do APK (TEC-05): o build tira do APK as peças, os tabuleiros e os
// sabores do Stockfish que o app não usa. Se o chessground trocar o conjunto
// padrão, ou se alguma tela escolher outro, o app ficaria sem peças; este
// teste falha antes. O APK pronto é conferido no Actions, por
// ferramentas/apk/conferir.sh.
import 'dart:io';

import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio_das_guardas.dart';

final _outraAparencia = RegExp(
  r'\bPieceSet\.\w+|\bChessboardColorScheme\.(?!brown\b)\w+',
);

void main() {
  // Sem os comentários: linha desligada com // não conta.
  final gradle = File('android/app/build.gradle.kts')
      .readAsStringSync()
      .replaceAll(RegExp('//.*'), '');

  const tabuleiro = ChessboardSettings();
  const parado = StaticChessboardSettings();

  test('as peças padrão do chessground são as que ficam no APK', () {
    final conjunto = RegExp(r'val pecasDoApp = "([^"]+)"')
        .firstMatch(gradle)
        ?.group(1);
    expect(
      conjunto,
      isNotNull,
      reason: 'Falta o pecasDoApp em android/app/build.gradle.kts.',
    );
    for (final pecas in [tabuleiro.pieceAssets, parado.pieceAssets]) {
      expect(pecas, hasLength(12));
      for (final imagem in pecas.values) {
        expect(
          imagem.keyName,
          startsWith('packages/chessground/assets/piece_sets/$conjunto/'),
          reason:
              'O APK só leva o conjunto "$conjunto" (pecasDoApp, em '
              'android/app/build.gradle.kts), e o app desenha outro: ficaria '
              'sem peças. Troque o pecasDoApp e o ferramentas/apk/conferir.sh.',
        );
      }
    }
  });

  test('o tabuleiro padrão do chessground é de cor lisa, sem imagem', () {
    for (final cores in [tabuleiro.colorScheme, parado.colorScheme]) {
      for (final fundo in [
        cores.background,
        cores.whiteCoordBackground,
        cores.blackCoordBackground,
      ]) {
        expect(
          fundo,
          isA<SolidColorChessboardBackground>(),
          reason:
              'O build.gradle.kts tira do APK as imagens de tabuleiro '
              '(pasta boards).',
        );
      }
    }
  });

  test('lib/ não escolhe outras peças nem outro tabuleiro', () {
    final problemas = <String>[];
    for (final caminho in arquivosDart('lib')) {
      final texto = File(caminho).readAsStringSync();
      for (final m in _outraAparencia.allMatches(texto)) {
        problemas.add(
          '$caminho:${linhaDe(texto, m.start)}: usa ${m.group(0)}. O APK só '
          'leva as peças do pecasDoApp e nenhum tabuleiro de imagem '
          '(android/app/build.gradle.kts).',
        );
      }
    }
    expect(problemas, isEmpty, reason: problemas.join('\n'));
  });

  test('o APK leva só o sabor light do Stockfish', () {
    final exclui = RegExp(r'jniLibs\s*\{\s*excludes\s*\+=\s*setOf\(([^)]*)\)')
        .firstMatch(gradle)
        ?.group(1);
    expect(
      exclui,
      isNotNull,
      reason: 'Falta o jniLibs { excludes += setOf(...) } no build.gradle.kts.',
    );
    expect(exclui, contains('"**/libmultistockfish_chess.so"'));
    expect(exclui, contains('"**/libmultistockfish_variant.so"'));
    expect(
      exclui,
      isNot(contains('light')),
      reason: 'O app usa o sabor light (lib/app/processo_do_stockfish.dart).',
    );
  });

  test('o Stockfish vai otimizado em todo tipo de compilação', () {
    expect(
      File('android/stockfish_otimizado.cmake').readAsLinesSync(),
      contains('set(CMAKE_BUILD_TYPE Release)'),
      reason: 'Sem isto o Stockfish do APK de teste sai sem otimização.',
    );
    final raiz = File('android/build.gradle.kts')
        .readAsStringSync()
        .replaceAll(RegExp('//.*'), '');
    final trecho = RegExp(
      r'if \(name == "multistockfish_light"\) \{(.*?)\n    \}',
      dotAll: true,
    ).firstMatch(raiz)?.group(1);
    expect(
      trecho,
      allOf(
        isNotNull,
        contains('cmake.arguments +='),
        contains('-DCMAKE_PROJECT_multistockfish_light_library_INCLUDE='),
        contains('rootProject.file("stockfish_otimizado.cmake")'),
      ),
      reason:
          'O android/build.gradle.kts tem de passar o '
          'stockfish_otimizado.cmake ao CMake do multistockfish_light.',
    );
  });

  test('o versionCode é o do pubspec também com --split-per-abi', () {
    expect(
      File('android/gradle.properties').readAsLinesSync(),
      contains('force-version-code-ignoring-abi=true'),
      reason:
          'Sem isto o APK do celular viraria versionCode 2001, e um posterior '
          'com número menor não instalaria por cima dele.',
    );
  });
}
