# POL-02: ícone do app

O ícone vale pela POL-02b (docs/mockups/POL-02b.md): este desenho saiu do app.

Aprovado pelo Daniel em 21/12/2026. Desenho no Project do chat: claude/mockup-POL-02.html. Gerado por `ferramentas/icone/gerar_icone.py`.

## Mockup aprovado
- Tudo abaixo está em unidades da camada de 108 dp do ícone adaptável (0 a 108 nos dois eixos; y cresce para baixo).
- Fundo (camada de fundo, cor lisa): app #7A5232; APK de teste #4E6470.
- Tabuleiro (camada da frente): 4 casas de 31 × 31, com o canto de cima à esquerda em (23, 23). Cima à esquerda (g8): clara, em (23, 23). Cima à direita (h8): escura, em (54, 23). Baixo à esquerda (g7): escura, em (23, 54). Baixo à direita (h7): clara, em (54, 54). Cores: app clara #F0D9B5 e escura #B58863; APK de teste clara #DEE3E6 e escura #8CA2AD.
- Números da coluna h, em negrito, sans-serif, tamanho 5,89, alinhados pela direita em x = 83,14: "8" com a linha de base em y = 29,2, na cor da casa clara; "7" com a linha de base em y = 60,2, na cor da casa escura.
- Peças: os SVG do conjunto cburnett, que têm 45 × 45. Cada um é posto no canto de cima à esquerda da casa, com escala 31/45 (translate(x y) scale(0.68889)). Torre branca (wR) em (23, 23) e em (54, 54); dama branca (wQ) em (23, 54); rei preto (bK) em (54, 23). As cores e os traços são os do arquivo original.
- Setas: cor #15781B. As três ficam num grupo com opacidade 0,6, aplicada ao grupo inteiro (onde as setas se sobrepõem, a cor não escurece). Cada seta tem duas partes: uma linha de espessura 4,84, com ponta redonda, e um triângulo cheio.
  · Torre g8 → rei: linha de (38,50; 38,50) a (57,15; 38,50); triângulo (61,75; 38,50), (47,22; 48,19), (47,22; 28,81).
  · Torre h7 → rei: linha de (69,50; 69,50) a (69,50; 50,85); triângulo (69,50; 46,25), (79,19; 60,78), (59,81; 60,78).
  · Dama g7 → rei: linha de (38,50; 69,50) a (58,50; 49,50); triângulo (61,75; 46,25), (58,32; 63,38), (44,62; 49,68).
- Camada monocromática (mesma para o app e o APK de teste; só o alfa conta): casas escuras em preto com opacidade 0,3; casas claras vazias; sem os números; as peças em preto (o branco de dentro das peças brancas vira preto; os traços claros do rei ficam como estão); as setas em preto com opacidade 1.
- Registro do mockup: claude/mockup-POL-02.html, no Project do chat.
