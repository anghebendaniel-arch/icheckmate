#!/usr/bin/env python3
"""Gera o ícone do iCheckmate (POL-02) a partir do mockup aprovado em 21/12.

Monta os SVG das camadas (unidades da camada de 108 dp do ícone adaptável)
com as peças cburnett de ferramentas/icone/pecas/, grava em
ferramentas/icone/svg/ e converte em PNG com rsvg-convert (ou cairosvg, se
não houver rsvg-convert):

- android/app/src/main/res/mipmap-*: ic_launcher_frente, ic_launcher_mono e
  ic_launcher (recorte central de 72 dp com cantos arredondados), do app.
- android/app/src/profile/res/mipmap-*: ic_launcher_frente e ic_launcher
  azuis, do APK de teste.
- android/app/src/{main,profile}/res/values/cores_do_icone.xml.
- docs/loja/icone-play-512.png: recorte central de 72 dp, sem cantos, em
  RGBA (regravado com o Pillow) e marcado como sRGB.

Rodar de novo não muda nenhum arquivo (mesma máquina, mesma fonte dos
números). Uso, na raiz do repositório: python3 ferramentas/icone/gerar_icone.py
"""

import pathlib
import re
import shutil
import struct
import subprocess
import zlib

RAIZ = pathlib.Path(__file__).resolve().parents[2]
PASTA = RAIZ / 'ferramentas' / 'icone'
PECAS = PASTA / 'pecas'
SVG = PASTA / 'svg'
RES_MAIN = RAIZ / 'android' / 'app' / 'src' / 'main' / 'res'
RES_TESTE = RAIZ / 'android' / 'app' / 'src' / 'profile' / 'res'
PLAY = RAIZ / 'docs' / 'loja' / 'icone-play-512.png'

TEMAS = {
    'app': {'fundo': '#7A5232', 'clara': '#F0D9B5', 'escura': '#B58863'},
    'teste': {'fundo': '#4E6470', 'clara': '#DEE3E6', 'escura': '#8CA2AD'},
}
DENSIDADES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
VERDE = '#15781B'
ESCALA = '0.68889'  # 31/45: o SVG da peça tem 45 × 45; a casa, 31 × 31.

# Casas: (x, y, cor); peças: (arquivo, x, y).
CASAS = [(23, 23, 'clara'), (54, 23, 'escura'), (23, 54, 'escura'),
         (54, 54, 'clara')]
PECAS_NO_TABULEIRO = [('wR', 23, 23), ('wR', 54, 54), ('wQ', 23, 54),
                      ('bK', 54, 23)]
SETAS = [
    ((38.50, 38.50), (57.15, 38.50),
     [(61.75, 38.50), (47.22, 48.19), (47.22, 28.81)]),
    ((69.50, 69.50), (69.50, 50.85),
     [(69.50, 46.25), (79.19, 60.78), (59.81, 60.78)]),
    ((38.50, 69.50), (58.50, 49.50),
     [(61.75, 46.25), (58.32, 63.38), (44.62, 49.68)]),
]


def _num(valor):
    return f'{valor:g}'


def miolo_da_peca(nome, mono):
    """O conteúdo de dentro do <svg> da peça, sem mudar nada (no mono, o
    branco de dentro das peças brancas vira preto)."""
    texto = (PECAS / f'{nome}.svg').read_text(encoding='utf-8')
    miolo = re.search(r'<svg[^>]*>(.*)</svg>', texto, re.S).group(1)
    if mono:
        miolo = miolo.replace('fill="#fff"', 'fill="#000"')
    return miolo


def camada_da_frente(tema):
    cores = TEMAS[tema]
    partes = []
    for x, y, cor in CASAS:
        partes.append(f'<rect x="{x}" y="{y}" width="31" height="31" '
                      f'fill="{cores[cor]}"/>')
    estilo = ('font-family="sans-serif" font-weight="bold" font-size="5.89" '
              'text-anchor="end"')
    partes.append(f'<text x="83.14" y="29.2" {estilo} '
                  f'fill="{cores["clara"]}">8</text>')
    partes.append(f'<text x="83.14" y="60.2" {estilo} '
                  f'fill="{cores["escura"]}">7</text>')
    partes += _pecas(mono=False)
    partes.append(_setas(cor=VERDE, opacidade='0.6'))
    return '\n'.join(partes)


def camada_mono():
    partes = []
    for x, y, cor in CASAS:
        if cor == 'escura':
            partes.append(f'<rect x="{x}" y="{y}" width="31" height="31" '
                          'fill="#000" fill-opacity="0.3"/>')
    partes += _pecas(mono=True)
    partes.append(_setas(cor='#000', opacidade=None))
    return '\n'.join(partes)


def _pecas(mono):
    return [f'<g transform="translate({x} {y}) scale({ESCALA})">'
            f'{miolo_da_peca(nome, mono)}</g>'
            for nome, x, y in PECAS_NO_TABULEIRO]


def _setas(cor, opacidade):
    linhas = []
    for (x1, y1), (x2, y2), triangulo in SETAS:
        linhas.append(f'<line x1="{_num(x1)}" y1="{_num(y1)}" '
                      f'x2="{_num(x2)}" y2="{_num(y2)}" stroke="{cor}" '
                      'stroke-width="4.84" stroke-linecap="round"/>')
        pontos = ' '.join(f'{_num(a)},{_num(b)}' for a, b in triangulo)
        linhas.append(f'<polygon points="{pontos}" fill="{cor}"/>')
    abre = f'<g opacity="{opacidade}">' if opacidade else '<g>'
    return abre + '\n' + '\n'.join(linhas) + '\n</g>'


def documento(miolo, caixa='0 0 108 108', recorte=None):
    lado = caixa.split()[2]
    definicoes = ''
    corpo = miolo
    if recorte is not None:
        x, y, _, _ = caixa.split()
        definicoes = (f'<defs><clipPath id="cantos"><rect x="{x}" y="{y}" '
                      f'width="{lado}" height="{lado}" rx="{recorte}"/>'
                      '</clipPath></defs>\n')
        corpo = f'<g clip-path="url(#cantos)">\n{miolo}\n</g>'
    return ('<svg xmlns="http://www.w3.org/2000/svg" '
            f'width="{lado}" height="{lado}" viewBox="{caixa}">\n'
            f'{definicoes}{corpo}\n</svg>\n')


def completo(tema):
    return (f'<rect width="108" height="108" fill="{TEMAS[tema]["fundo"]}"/>'
            f'\n{camada_da_frente(tema)}')


def converter(svg, destino, lado):
    destino.parent.mkdir(parents=True, exist_ok=True)
    dados = svg.encode('utf-8')
    if shutil.which('rsvg-convert'):
        subprocess.run(['rsvg-convert', '-w', str(lado), '-h', str(lado),
                        '-f', 'png', '-o', str(destino)],
                       input=dados, check=True)
    else:
        try:
            import cairosvg
        except ImportError as erro:
            raise SystemExit('Falta rsvg-convert ou cairosvg (pip).') from erro
        cairosvg.svg2png(bytestring=dados, write_to=str(destino),
                         output_width=lado, output_height=lado)


def em_rgba(caminho):
    """A Play pede PNG de 32 bits; o rsvg-convert grava RGB quando a imagem
    é toda opaca."""
    from PIL import Image  # Pillow (pip), só para este passo.
    with Image.open(caminho) as imagem:
        rgba = imagem.convert('RGBA')
    rgba.save(caminho, format='PNG')


def marcar_srgb(caminho):
    """Põe o bloco sRGB (intenção perceptual) logo depois do IHDR."""
    dados = caminho.read_bytes()
    if b'sRGB' in dados[:64]:
        return
    tipo_e_dados = b'sRGB' + b'\x00'
    bloco = (struct.pack('>I', 1) + tipo_e_dados +
             struct.pack('>I', zlib.crc32(tipo_e_dados) & 0xFFFFFFFF))
    fim_do_ihdr = 8 + 8 + 13 + 4
    caminho.write_bytes(dados[:fim_do_ihdr] + bloco + dados[fim_do_ihdr:])


def gravar_cor(pasta_res, cor):
    destino = pasta_res / 'values' / 'cores_do_icone.xml'
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<!-- Gerado por ferramentas/icone/gerar_icone.py (POL-02). -->\n'
        '<resources>\n'
        f'    <color name="icone_fundo">{cor}</color>\n'
        '</resources>\n', encoding='utf-8')


def main():
    SVG.mkdir(parents=True, exist_ok=True)
    svgs = {
        'frente-app': documento(camada_da_frente('app')),
        'frente-teste': documento(camada_da_frente('teste')),
        'mono': documento(camada_mono()),
        'completo-app': documento(completo('app')),
        'completo-teste': documento(completo('teste')),
    }
    for nome, texto in svgs.items():
        (SVG / f'{nome}.svg').write_text(texto, encoding='utf-8')

    # Recorte central de 72 dp (de 18 a 90); cantos em 18% do lado.
    central = '18 18 72 72'
    cantos = _num(round(72 * 0.18, 2))
    for tema, res in (('app', RES_MAIN), ('teste', RES_TESTE)):
        legado = documento(completo(tema), caixa=central, recorte=cantos)
        for densidade, fator in DENSIDADES.items():
            pasta = res / f'mipmap-{densidade}'
            converter(svgs[f'frente-{tema}'], pasta / 'ic_launcher_frente.png',
                      round(108 * fator))
            converter(legado, pasta / 'ic_launcher.png', round(48 * fator))
            if tema == 'app':
                converter(svgs['mono'], pasta / 'ic_launcher_mono.png',
                          round(108 * fator))
        gravar_cor(res, TEMAS[tema]['fundo'])

    converter(documento(completo('app'), caixa=central), PLAY, 512)
    em_rgba(PLAY)
    marcar_srgb(PLAY)


if __name__ == '__main__':
    main()
