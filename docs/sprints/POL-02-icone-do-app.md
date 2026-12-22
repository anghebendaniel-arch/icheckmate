# POL-02: ícone do app (tabuleiro 2x2 com mate)

## O que foi feito
- Ícone adaptável (Android 8+): `mipmap-anydpi-v26/ic_launcher.xml` com fundo `@color/icone_fundo`, frente `ic_launcher_frente` e camada `monochrome` `ic_launcher_mono` (ícones temáticos, Android 13+). `ic_launcher.png` (recorte central de 72 dp, cantos de 18%) substitui o ícone padrão do Flutter nos aparelhos antigos.
- APK de teste: `src/profile/res` troca só a frente, o `ic_launcher.png` e a cor do fundo (azul); XML e mono vêm do main.
- `docs/loja/icone-play-512.png`: 512 × 512, RGBA, sRGB, sem cantos.
- Gerador `ferramentas/icone/gerar_icone.py`: monta os 5 SVG (`ferramentas/icone/svg/`) a partir do mockup e das peças cburnett (`ferramentas/icone/pecas/`, origem em `ORIGEM.md`) e converte com `rsvg-convert`. Rodar de novo não muda nenhum arquivo (conferido com `diff -r`).
- Configurações → Licenças: entrada nova das peças do ícone.

## Decisões
- Peças: lichess-org/lila @d956509, `public/piece/cburnett/` (wR, wQ, bK), sem mudança.
- Conversor: `rsvg-convert` (librsvg2-bin, instalado na sessão por apt); `cairosvg` fica como alternativa no script. A imagem da Play é regravada em RGBA com o Pillow (o rsvg grava RGB quando tudo é opaco) e recebe o bloco sRGB.
- Os números "8" e "7" usam a fonte sans-serif da máquina (aqui, DejaVu Sans Bold); em outra máquina os PNG podem mudar alguns pixels.
- Teste novo na parte 1 da suíte (menor tempo-medido).

## Banco
Não muda.

## Casos de teste
CT-023 · celular · instalar o APK de teste por cima do anterior e olhar a tela inicial e a gaveta de apps · "iCheckmate teste" com o tabuleiro 2x2 azul, as três setas e o rei preto no canto de cima à direita
CT-024 · celular · Android 13 ou mais novo: ligar os ícones temáticos (Papel de parede e estilo) e olhar o ícone na tela inicial · aparece o tabuleiro de uma cor só, com as peças e as setas
No emulador: nenhuma captura nova; igual à R02b.

## O que os testes não cobrem
- O desenho em si (o chat confere os PNG no repositório) e o recorte de cada fabricante.
- Se o Gradle junta os recursos do profile por cima do main: só o APK de teste instalado mostra (CT-023).

## Política e loja
Muda só o ícone; nenhuma permissão, dado ou serviço novo. A imagem de 512 px fica pronta para o 1º envio à Play. Licença nova: peças cburnett de Colin M. L. Burnett, GPLv2+ (compatível com a GPL-3), na tela de licenças e em `docs/dependencias.md`. O gerador e o rsvg-convert/Pillow não entram no app.

## Post-mortem
- Custou mais: a sessão não tinha conversor de SVG e o rsvg corta o alfa da imagem opaca.
- Evitaria: dizer no prompt que o apt e o Pillow estão disponíveis.
- O resto saiu como o prompt descreveu.
