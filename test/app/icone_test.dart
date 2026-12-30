// Ícone do app (POL-02b): os recursos gerados por ferramentas/icone/gerar_icone.py
// a partir das três camadas existem com os tamanhos certos, o XML adaptável liga
// fundo, frente e uma cor só, o APK de teste não tem ícone próprio, e as imagens
// da Play e do site têm o tamanho certo. O desenho em si o chat confere nos PNG
// do repositório.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

const _main = 'android/app/src/main/res';
const _profile = 'android/app/src/profile';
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

/// Os tipos de cor do PNG, com 8 bits por canal.
const _rgb = 2;
const _rgba = 6;

void _confereLado(String caminho, int lado, {int tipoDeCor = _rgba}) {
  expect(_cabecalho(caminho), (
    largura: lado,
    altura: lado,
    bits: 8,
    tipoDeCor: tipoDeCor,
  ), reason: caminho);
}

void main() {
  test('fundo, frente e uma cor só de 108 dp e ícone de 48 dp em cada '
      'densidade', () {
    _densidades.forEach((densidade, fator) {
      final pasta = '$_main/mipmap-$densidade';
      for (final camada in ['fundo', 'frente', 'mono']) {
        _confereLado(
          '$pasta/ic_launcher_$camada.png',
          (108 * fator).round(),
          tipoDeCor: camada == 'fundo' ? _rgb : _rgba,
        );
      }
      _confereLado('$pasta/ic_launcher.png', (48 * fator).round());
    });
  });

  test('ic_launcher.xml tem fundo, frente e uma cor só, em @mipmap', () {
    final xml = File('$_main/mipmap-anydpi-v26/ic_launcher.xml')
        .readAsStringSync();
    expect(xml, contains('<adaptive-icon'));
    for (final (camada, imagem) in [
      ('background', 'fundo'),
      ('foreground', 'frente'),
      ('monochrome', 'mono'),
    ]) {
      expect(
        xml,
        contains('<$camada android:drawable="@mipmap/ic_launcher_$imagem"'),
      );
    }
  });

  test('o APK de teste usa o ícone do main: o profile não tem res', () {
    expect(File('$_profile/AndroidManifest.xml').existsSync(), isTrue);
    expect(Directory('$_profile/res').existsSync(), isFalse);
  });

  test('imagem da Play: 512 × 512, RGBA de 8 bits por canal', () {
    _confereLado('docs/loja/icone-play-512.png', 512);
  });

  test('imagem do site: 192 × 192', () {
    _confereLado('site/icone.png', 192);
  });

  test('as três camadas de origem: 1296 × 1296, 12 px por dp', () {
    for (final camada in ['fundo', 'frente', 'mono']) {
      _confereLado(
        'ferramentas/icone/camadas/$camada.png',
        1296,
        tipoDeCor: camada == 'fundo' ? _rgb : _rgba,
      );
    }
  });
}
