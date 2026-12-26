#!/usr/bin/env python3
"""Gera os ícones do treino (T01b), desenhados para o iCheckmate, do mockup
aprovado em 23/12: assets/icones/<nome>.png, 192 x 192 (48 dp a 4x).
Uso, na raiz do repositório: python3 ferramentas/icones_do_treino/gerar.py"""

import pathlib
import re
import shutil
import subprocess

RAIZ = pathlib.Path(__file__).resolve().parents[2]
DESTINO = RAIZ / 'assets' / 'icones'
LADO = 192

CORES = {
    'roxo': ('#9A7FE0', '#5B3FA8'),
    'verde': ('#5CC48A', '#1F7A47'),
    'ambar': ('#FFC04D', '#D97A00'),
    'azul': ('#5DB3F5', '#1565B8'),
    'vermelho': ('#F47C74', '#B3261E'),
    'turquesa': ('#4FC9C4', '#13807F'),
    'rosa': ('#F48FB1', '#AD1457'),
}
# Traço branco, com pontas e cantos redondos.
B = 'fill="none" stroke="#fff" stroke-linecap="round" stroke-linejoin="round"'

ICONES = {
    'repertorio': ('roxo', f'''
<path d="M23.4 15C19.5 12.6 14.6 12.4 10.8 13.4V31C14.6 30 19.5 30.3 23.4 32.8Z" fill="#fff"/>
<path d="M24.6 15C28.5 12.6 33.4 12.4 37.2 13.4V31C33.4 30 28.5 30.3 24.6 32.8Z" fill="#EDE4FF"/>
<path d="M13.6 17.6C16 17.2 18.6 17.5 20.8 18.6M13.6 21.4C16 21 18.6 21.3 20.8 22.4M13.6 25.2C16 24.8 18.6 25.1 20.8 26.2" fill="none" stroke="#A992DC" stroke-width="1.4" stroke-linecap="round"/>
<path d="M29.6 12.8H33.6V22.6L31.6 20.8L29.6 22.6Z" fill="#F2A93B"/>'''),
    'ramo': ('verde', f'''
<path d="M23 37V31C23 24.5 13 24.5 13 16" {B} stroke-width="3.6" stroke-opacity=".55"/>
<circle cx="13" cy="14" r="3" fill="#2F9159" stroke="#fff" stroke-opacity=".6" stroke-width="2"/>
<path d="M23 37.4V31C23 24.5 33 25.5 33 17" {B} stroke-width="6"/>
<path d="M33 6.8L40 17H26Z" fill="#fff" stroke="#fff" stroke-width="1.6" stroke-linejoin="round"/>
<path d="M33 9.6L36.8 15.2H29.2Z" fill="#FFD54A"/>
<circle cx="23" cy="31" r="2" fill="#1F7A47"/>'''),
    'certo': ('verde', f'''
<path d="M14.4 23.8L21.2 30.4L34 16.2" {B} stroke-width="4.8"/>'''),
    'errado': ('vermelho', f'''
<path d="M16.6 15.6L31.4 30.4M31.4 15.6L16.6 30.4" {B} stroke-width="4.8"/>'''),
    'dica': ('ambar', f'''
<path d="M24 9.6A9.4 9.4 0 0 1 29.6 26.5C28.3 27.5 27.8 28.5 27.8 29.8H20.2C20.2 28.5 19.7 27.5 18.4 26.5A9.4 9.4 0 0 1 24 9.6Z" fill="#fff"/>
<path d="M20.8 20L22.6 22.4L24 20L25.4 22.4L27.2 20M22.6 22.4V29M25.4 22.4V29" fill="none" stroke="#E08A00" stroke-width="1.3" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M20.6 32H27.4M21.6 34.8H26.4" {B} stroke-width="2"/>'''),
    'resposta': ('azul', f'''
<path d="M8.6 23C13.6 14.2 34.4 14.2 39.4 23C34.4 31.8 13.6 31.8 8.6 23Z" fill="#fff"/>
<circle cx="24" cy="23" r="6" fill="#1B6FC2"/>
<circle cx="24" cy="23" r="2.9" fill="#0B2F55"/>
<circle cx="26.2" cy="20.8" r="1.6" fill="#fff"/>'''),
    'continuar': ('roxo', f'''
<path d="M15 14.6L23.4 23L15 31.4" {B} stroke-width="4.4" stroke-opacity=".6"/>
<path d="M25 14.6L33.4 23L25 31.4" {B} stroke-width="4.8"/>'''),
    'lista': ('turquesa', f'''
<rect x="13" y="11" width="22" height="25" rx="3" fill="#fff"/>
<rect x="19" y="8.6" width="10" height="5" rx="2" fill="#FFD27A"/>
<circle cx="17.8" cy="19" r="1.7" fill="#E2574E"/>
<circle cx="17.8" cy="24.6" r="1.7" fill="#F0A020"/>
<circle cx="17.8" cy="30.2" r="1.7" fill="#2E86D8"/>
<path d="M22 19H31M22 24.6H31M22 30.2H28.6" fill="none" stroke="#8AA6A6" stroke-width="1.9" stroke-linecap="round"/>'''),
    'novos': ('azul', f'''
<path d="M21.6 9.6C23 17.6 25 19.8 33 21.4C25 23 23 25.2 21.6 33.4C20.2 25.2 18.2 23 10.2 21.4C18.2 19.8 20.2 17.6 21.6 9.6Z" fill="#fff"/>
<path d="M33.4 9.4C34 12.6 34.8 13.4 37.8 14C34.8 14.6 34 15.4 33.4 18.6C32.8 15.4 32 14.6 29 14C32 13.4 32.8 12.6 33.4 9.4Z" fill="#FFE27A"/>
<path d="M32 26.6C32.5 29.2 33.1 29.8 35.6 30.3C33.1 30.8 32.5 31.4 32 34C31.5 31.4 30.9 30.8 28.4 30.3C30.9 29.8 31.5 29.2 32 26.6Z" fill="#FFE27A"/>'''),
    'alvo': ('vermelho', f'''
<circle cx="22.6" cy="24.4" r="12" fill="#fff"/>
<circle cx="22.6" cy="24.4" r="8.4" fill="#E2574E"/>
<circle cx="22.6" cy="24.4" r="4.8" fill="#fff"/>
<circle cx="22.6" cy="24.4" r="1.9" fill="#B3261E"/>
<path d="M22.6 24.4L34 13" fill="none" stroke="#4A2A00" stroke-width="2.2" stroke-linecap="round"/>
<path d="M32 15L32.8 10.4L36.4 7L36.9 10.2L40 10.7L36.6 14.2Z" fill="#FFC04D" stroke="#fff" stroke-width=".9" stroke-linejoin="round"/>'''),
    'revisao': ('rosa', f'''
<rect x="13" y="13.4" width="22" height="21" rx="3" fill="#fff"/>
<path d="M13 19.6V16.4A3 3 0 0 1 16 13.4H32A3 3 0 0 1 35 16.4V19.6Z" fill="#FFD27A"/>
<path d="M18.4 10.8V15.4M29.6 10.8V15.4" {B} stroke-width="2.6"/>
<path d="M18.8 26.8L22.6 30.4L29.4 23" fill="none" stroke="#AD1457" stroke-width="2.9" stroke-linecap="round" stroke-linejoin="round"/>'''),
}


def svg(cor, desenho):
    alto, baixo = CORES[cor]
    # Sombra suave sem filtro (o cairosvg não tem): o desenho em preto,
    # 4 vezes, cada vez mais abaixo.
    preto = re.sub(r'(fill|stroke)="#[0-9A-Fa-f]+"', r'\1="#000"', desenho)
    sombra = ''.join(
        f'<g transform="translate(0 {dy})" opacity=".09">{preto}</g>'
        for dy in ('.6', '1.2', '1.8', '2.4'))
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
<defs><linearGradient id="f" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{alto}"/><stop offset="1" stop-color="{baixo}"/></linearGradient></defs>
<ellipse cx="24" cy="44.6" rx="14" ry="2.2" fill="#000" opacity=".16"/>
<circle cx="24" cy="23" r="20" fill="url(#f)"/>
<circle cx="24" cy="23" r="19.3" fill="none" stroke="#fff" stroke-opacity=".28" stroke-width="1.2"/>
<path d="M7.5 19A17 17 0 0 1 40.5 19C34 13.5 14 13.5 7.5 19Z" fill="#fff" opacity=".2"/>
{sombra}{desenho}
</svg>'''


# Sem o círculo dos outros: vai ao lado do texto, a 18 dp (T17).
FOGO = '''<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">
<defs><linearGradient id="f" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FF9A3D"/><stop offset="1" stop-color="#E2451B"/></linearGradient></defs>
<path d="M12.4 1.6C13.4 6.4 19.6 8.8 19.6 15A7.6 7.6 0 0 1 4.4 15C4.4 11.6 6.4 10 7.6 7.6C8.4 9.6 9.4 10.6 10.4 11C11.6 7.6 10.6 4.6 12.4 1.6Z" fill="url(#f)"/>
<path d="M12.2 11.6C12.8 14 15.4 15 15.4 18A3.4 3.4 0 0 1 8.6 18C8.6 15.6 11 14.6 12.2 11.6Z" fill="#FFE27A"/>
</svg>'''


def main():
    DESTINO.mkdir(parents=True, exist_ok=True)
    desenhos = {nome: svg(*icone) for nome, icone in ICONES.items()}
    desenhos['fogo'] = FOGO
    for nome, desenho in desenhos.items():
        dados = desenho.encode()
        png = DESTINO / f'{nome}.png'
        if shutil.which('rsvg-convert'):
            subprocess.run(['rsvg-convert', '-w', str(LADO), '-h', str(LADO),
                            '-o', str(png)], input=dados, check=True)
        else:
            import cairosvg  # pip install cairosvg
            cairosvg.svg2png(bytestring=dados, write_to=str(png),
                             output_width=LADO, output_height=LADO)
        print(png.relative_to(RAIZ))


main()
