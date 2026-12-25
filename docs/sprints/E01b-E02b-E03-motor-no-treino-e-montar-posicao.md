# E01b + E02b + E03: motor no treino e Montar posição

## O que foi feito
- Treino: ícone que abre o Stockfish, com barra e até 3 linhas, sem seta nem toque. Aberto na pergunta, vale "com dica"; fecha-se antes da seguinte.
- "Montar posição", pelo lápis do Tabuleiro livre: peças, quem joga, roques e o motivo quando a posição não vale.

## Decisões
- O painel guarda altura para a pergunta com o motor aberto; no comentário e no fim da linha, o bloco pode rolar. Em pé, a coluna do ícone não é usada pelas fichas nem pelo comentário.
- Deitado, o painel inteiro rola, com a mensagem: sem isso, o ícone sumia com a fonte grande.
- "Quem joga" fica na linha dos botões, para caber em 360 × 780.
- Arraste interrompido pelo Android não tira a peça. Arraste rápido não pula a 1ª casa (o editor do chessground pulava).
- A barra de cima do treino não muda mais de cor quando o painel rola.
- FEN colado e posição montada usam a mesma limpeza (`posicaoDePartida`).

## Banco
Não muda (versão 4).

## Casos de teste
- CT-113 · emulador · no treino, ligar o motor antes de responder · 3 linhas, barra, mensagem "com dica", ✗ sobe 1; sem seta
- CT-114 · emulador · responder, seguir até um lance com comentário e ligar o motor ali · fechou sozinho na pergunta seguinte; no comentário não conta; "Seguir" o fecha
- CT-115 · emulador · montar uma posição e "Abrir" · "Posição montada", o motor analisa, e tocar na linha joga "1. Rh7+"
- CT-116 · emulador · montar sem o rei preto · "Abrir" apagado e "Falta o rei das pretas."; com o rei, liga
- CT-117 · emulador · voltar com mudança · pergunta; "Continuar editando" fica, "Descartar" volta com o Tabuleiro livre como estava
- CT-118 · celular · treinar um repertório de verdade ligando o motor em 5 perguntas; sair e abrir o estudo com o motor ligado e depois desligado · as linhas aparecem logo, tudo cabe na tela, o estudo volta a calcular, e nenhum erro no Diagnóstico
- CT-119 · celular · montar uma posição arrastando peças com a mão, inclusive da coluna a, perto da borda · a peça vai para a casa certa; se o gesto de voltar disparar, aparece a pergunta e a posição não se perde
- No emulador: capturas 10 e 74 a 78, comparadas pelo chat com o mockup.

## O que os testes não cobrem
O Stockfish nativo no treino e o gesto de voltar de verdade durante o arraste (CT-118 e CT-119).

## Post-mortem
- Custou mais: a altura do painel do treino, com três momentos e telas pequenas.
- Evitaria: testar o arraste só no fim; o salto da 1ª casa apareceu tarde.
- Ajudou: rodar os cenários novos aqui, com um binding de teste, antes do envio.
