// Ícone do app (POL-02): os recursos gerados por ferramentas/icone/gerar_icone.py
// existem com os tamanhos certos no main e no APK de teste (profile), o XML
// adaptável liga fundo, frente e camada monocromática, e a imagem da Play tem
// 512 × 512 em RGBA. O desenho em si o chat confere nos PNG do repositório.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

const _main = 'android/app/src/main/res';
const _teste = 'android/app/src/profile/res';
const _densidades = {
  'mdpi': 1.0,
  'hdpi': 1.5,
  'xhdpi': 2.0,
  'xxhdpi': 3.0,
  'xxxhdpi': 4.0,
};

const _assinaturaPng = [137, 80, 78, 71, 13, 10, 26, 10];

/// Largura, altura, profundidade e tipo de cor, lidos do IHDR do PNG.
({int largura, int altura, int bits, int tipoDeCor}) _cabecalho(
  String caminho,
) {
  final bytes = File(caminho).readAsBytesSync();
  expect(bytes.sublist(0, 8), _assinaturaPng, reason: '$caminho não é PNG');
  expect(String.fromCharCodes(bytes.sublist(12, 16)), 'IHDR');
  final dados = ByteData.sublistView(bytes);
  return (
    largura: dados.getUint32(16),
    altura: dados.getUint32(20),
    bits: bytes[24],
    tipoDeCor: bytes[25],
  );
}

void _confereLado(String caminho, int lado) {
  final c = _cabecalho(caminho);
  expect((c.largura, c.altura), (lado, lado), reason: caminho);
}

String _cor(String res) =>
    RegExp(r'<color name="icone_fundo">(#[0-9A-F]{6})<')
        .firstMatch(File('$res/values/cores_do_icone.xml').readAsStringSync())!
        .group(1)!;

void main() {
  test('main: frente e mono de 108 dp e ícone de 48 dp em cada densidade', () {
    _densidades.forEach((densidade, fator) {
      final pasta = '$_main/mipmap-$densidade';
      _confereLado('$pasta/ic_launcher_frente.png', (108 * fator).round());
      _confereLado('$pasta/ic_launcher_mono.png', (108 * fator).round());
      _confereLado('$pasta/ic_launcher.png', (48 * fator).round());
    });
  });

  test('APK de teste: só frente e ícone azuis; mono e XML vêm do main', () {
    _densidades.forEach((densidade, fator) {
      final pasta = '$_teste/mipmap-$densidade';
      _confereLado('$pasta/ic_launcher_frente.png', (108 * fator).round());
      _confereLado('$pasta/ic_launcher.png', (48 * fator).round());
      expect(File('$pasta/ic_launcher_mono.png').existsSync(), isFalse);
    });
    expect(Directory('$_teste/mipmap-anydpi-v26').existsSync(), isFalse);
  });

  test('ic_launcher.xml tem fundo, frente e camada monocromática', () {
    final xml = File('$_main/mipmap-anydpi-v26/ic_launcher.xml')
        .readAsStringSync();
    expect(xml, contains('<adaptive-icon'));
    expect(xml, contains('<background android:drawable="@color/icone_fundo"'));
    expect(
      xml,
      contains('<foreground android:drawable="@mipmap/ic_launcher_frente"'),
    );
    expect(
      xml,
      contains('<monochrome android:drawable="@mipmap/ic_launcher_mono"'),
    );
  });

  test('cor do fundo: marrom no app e azul no APK de teste', () {
    expect(_cor(_main), '#7A5232');
    expect(_cor(_teste), '#4E6470');
  });

  test('imagem da Play: 512 × 512, RGBA de 8 bits por canal', () {
    final c = _cabecalho('docs/loja/icone-play-512.png');
    expect((c.largura, c.altura), (512, 512));
    expect(c.bits, 8);
    expect(c.tipoDeCor, 6, reason: 'tipo 6 = RGBA (32 bits por pixel)');
  });
}
