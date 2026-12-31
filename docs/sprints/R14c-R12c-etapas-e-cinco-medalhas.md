# R14c + R12c: Etapas à vista e cinco medalhas

## O que foi feito
- R14c: trilho e faixa das etapas, cartão "Agora, testar", "Corrigir"; o app anda até a pergunta, e um toque pula; ordem nova das sugestões; adversário animado na prova; velocidade de Aprender; barra e títulos; linha roxa; botões com fundo, sombra e negrito.
- R12c: de Bronze a Diamante, "Parabéns!" e o "?" das medalhas.

## Decisões
- O banco guarda a chave antiga ("latao" é o Bronze): nada migra.
- A sombra dos botões é desenhada: a `elevation` saía mais dura que a do cartão.
- Conta da duração, neste computador: Caro-Kann 60 ms, Siciliana 140, posição inicial 1,0 s (1,6 s em 2200+) e uns 2 s em passos de 8 ms por quadro. Limite de 2 s: num celular mais lento, a 1ª pergunta dela sai sem a duração.
- Duração conferida com os valores do prompt: diferença de até 0,1.
- Tabuleiro em 411 × 914 (emulador): não encolheu, nem na montagem nem no treino. Encolhe só em tela mais baixa.
- Na prova, a pergunta vale quando a peça do adversário começa a andar.

## Banco
Não muda (versão 4).

## Casos de teste
- CT-238 · ambos · Aprender, variante que volta mais funda, até o fim · trilho e faixa certos em cada etapa; o cartão segura o treino
- CT-239 · ambos · errar no treino da variante e tocar "Corrigir 1 lance" · o app anda até o lance; um toque pula; "Para corrigir."
- CT-240 · celular · lances novos em duas variantes · os "+" acendem juntos; seta forte na 1ª linha, de teoria se houver; a lista não se mexe depois
- CT-241 · ambos · fazer uma prova · o lance do adversário anda antes de cada pergunta; "Parabéns!" e o nome novo
- CT-242 · celular · Aprender com medalha de antes · o Latão virou Bronze; o "?" explica as cinco
- CT-243 · ambos · as cinco abas · ordem e títulos novos inteiros; abre em Treinar
- CT-244 · celular · mudar a velocidade em Aprender e em Treinar, fechar e abrir · cada aba lembra a sua
- CT-245 · celular · Revisão do dia com lances fundos · o app anda até a pergunta, e o toque pula
- No emulador: 170 a 173 novas; mudam as 154 a 160, 162, 163, 165 a 169 e as da barra, das sugestões, de botões e do fim do treino.

## O que os testes não cobrem
A fluidez no celular e a ordem com o Stockfish de verdade. O caminho dos cenários 170 a 172 passou num ensaio no computador; os cenários não rodaram.

## Post-mortem
- Custou mais: os testes que mudaram juntos (corrida, prova, títulos) e a sombra dos botões.
- Evitaria: medir o tabuleiro com a fonte de teste, mais larga que a do celular.
- Ajudou: gerar imagens das telas, que mostraram o trilho sem traços com a letra a 2,0.
