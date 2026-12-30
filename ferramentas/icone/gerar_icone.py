#!/usr/bin/env python3
"""Gera o ícone do iCheckmate (POL-02b) a partir das três camadas de
ferramentas/icone/camadas/ (fundo.png, frente.png e mono.png), com 1296 × 1296:
a camada de 108 dp do ícone adaptável, com 12 px por dp. Só reduz, com o Pillow
(LANCZOS): não redesenha nem muda cor.

- android/app/src/main/res/mipmap-*: ic_launcher_fundo (RGB), ic_launcher_frente
  e ic_launcher_mono (RGBA), de 108 dp, e ic_launcher (48 dp: fundo e frente
  juntos, recorte central de 72 dp, cantos arredondados).
- docs/loja/icone-play-512.png: o mesmo recorte, sem cantos, em RGBA e marcado
  como sRGB.
- site/icone.png: igual ao ic_launcher, com 192 × 192.

As imagens saem sem o selo de origem (bloco C2PA) das camadas. Rodar de novo não
muda nenhum arquivo (com a mesma versão do Pillow). Uso, na raiz do repositório:
python3 ferramentas/icone/gerar_icone.py
"""

import pathlib

from PIL import Image, ImageChops, ImageDraw
from PIL.PngImagePlugin import PngInfo

RAIZ = pathlib.Path(__file__).resolve().parents[2]
CAMADAS = RAIZ / 'ferramentas' / 'icone' / 'camadas'
RES = RAIZ / 'android' / 'app' / 'src' / 'main' / 'res'
PLAY = RAIZ / 'docs' / 'loja' / 'icone-play-512.png'
SITE = RAIZ / 'site' / 'icone.png'

DENSIDADES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
PX_POR_DP = 12
LADO = 108 * PX_POR_DP
CANTOS = 0.18  # do lado do recorte de 72 dp


def camada(nome, modo):
    with Image.open(CAMADAS / f'{nome}.png') as imagem:
        if imagem.size != (LADO, LADO) or imagem.mode != modo:
            raise SystemExit(f'{nome}.png: esperado {LADO} × {LADO} em {modo}, '
                             f'veio {imagem.size} em {imagem.mode}')
        return imagem.copy()


def recorte_central(fundo, frente):
    """Os 72 dp do meio, com as duas camadas juntas, no tamanho original."""
    junto = Image.alpha_composite(fundo.convert('RGBA'), frente)
    de, ate = 18 * PX_POR_DP, 90 * PX_POR_DP
    return junto.crop((de, de, ate, ate))


def com_cantos(imagem):
    """Os cantos, desenhados 4 vezes maiores, para a borda sair suave."""
    lado = imagem.width
    mascara = Image.new('L', (lado * 4, lado * 4), 0)
    ImageDraw.Draw(mascara).rounded_rectangle(
        (0, 0, lado * 4 - 1, lado * 4 - 1), radius=lado * 4 * CANTOS, fill=255)
    mascara = mascara.resize((lado, lado), Image.Resampling.LANCZOS)
    pronta = imagem.copy()
    pronta.putalpha(ImageChops.multiply(imagem.getchannel('A'), mascara))
    return pronta


def gravar(imagem, destino, lado, srgb=False):
    destino.parent.mkdir(parents=True, exist_ok=True)
    reduzida = imagem.resize((lado, lado), Image.Resampling.LANCZOS)
    reduzida.info.clear()
    blocos = PngInfo()
    if srgb:
        blocos.add(b'sRGB', b'\x00')  # intenção perceptual
    reduzida.save(destino, format='PNG', optimize=True, pnginfo=blocos)


def main():
    fundo = camada('fundo', 'RGB')
    frente = camada('frente', 'RGBA')
    mono = camada('mono', 'RGBA')
    quadrado = recorte_central(fundo, frente)
    arredondado = com_cantos(quadrado)

    for densidade, fator in DENSIDADES.items():
        pasta = RES / f'mipmap-{densidade}'
        for nome, imagem in (('fundo', fundo), ('frente', frente),
                             ('mono', mono)):
            gravar(imagem, pasta / f'ic_launcher_{nome}.png',
                   round(108 * fator))
        gravar(arredondado, pasta / 'ic_launcher.png', round(48 * fator))
    gravar(quadrado, PLAY, 512, srgb=True)
    gravar(arredondado, SITE, 192)


if __name__ == '__main__':
    main()
