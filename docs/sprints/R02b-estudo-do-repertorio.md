# R02b + R03 + A01: estudo do repertório, nome em 2 linhas e cartão com capa

## R02b: O que foi feito
- Estudo em tela cheia (lib/telas/estudo*.dart): tabuleiro com setas, 5 botões, fichas, lances guardados, 🗑 com confirmação, DESFAZER, capa e editar. Cartão abre o estudo; "Criar" também.
- Cartão com capa e "N posições" (`observarResumos`).
## R03: O que foi feito
- "↔ Também se chega aqui por …"; tocar troca a linha atual.
## A01: O que foi feito
- Nome em 2 linhas (lib/telas/nome_da_abertura.dart; `NomeEmDuasLinhas`).

## Decisões
- Linha atual em Dart puro (lib/dominio/linha_do_estudo.dart), cortada a cada árvore. Lance novo: tabuleiro no destino, travado, até a árvore com o `lanceId` chegar. DESFAZER volta à origem só se a linha passa pelo lance (Daniel, 21/12).
- `StateError` do desfazer: "Não deu para desfazer…"; outro erro: "Não foi possível salvar…".
- Base carregada uma vez no ICheckmateApp. Resumos carregando: só a cor.

## Banco
Não muda (versão 2).

## Casos de teste
CT-015 · ambos · cartão da Italiana; ← · estudo sem barra de baixo; volta com filtro e pesquisa
CT-016 · ambos · Italiana até 3… Bc5 · "C50 Italian Game"/"Giuoco Piano", setas c3 e d3, itens 4. c3 e 4. d3
CT-017 · ambos · jogar 4. b4; DESFAZER · "4. b4 entrou no repertório"; volta a 3… Bc5
CT-018 · ambos · 🗑 4. c3, Apagar, DESFAZER · "Apagar 4. c3 e as 2 posições depois dele?"; some e volta
CT-019 · ambos · Caro-Kann escura até 5. Nxf6+, ficha 3. Nc3, "↔" · pretas embaixo, xeque, "Main Line"; "↔" troca as fichas
CT-020 · ambos · 1. Nf3 Nf6 2. Ng1, jogar Ng8 · aviso de repetição; nada grava
CT-021 · ambos · voltar depois de gravar; ⋮ → capa · cartões com capa e contagem; capa muda
CT-022 · celular · criar, 1. e4 e5, promoção, reabrir · "Criar" abre o estudo; pede a peça; lances ficam
No emulador: 12-meus-treinos-capas, 13-estudo-brancas, 14-lance-novo, 15-confirmar-apagar, 16-estudo-pretas-escuro, 17-transposicao-escuro e 18-lance-repete (quadros A, E e F); 06-meus-treinos depois de ← no estudo.

## O que os testes não cobrem
- Promoção pela escolha da peça e lances depois de reabrir (CT-022).
- Arrastar peças; a aparência (só nas capturas).

## Post-mortem
- Custou mais: leituras em transação travavam escritas feitas no `runAsync` do teste.
- Evitaria: no teste, escrever no banco na zona do app (`_noBanco`).
- Tela passou de 400 linhas: dividir desde o início em barra, corpo e vista.
