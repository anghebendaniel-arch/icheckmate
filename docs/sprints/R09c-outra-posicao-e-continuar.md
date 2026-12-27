# R09c: Começar de outra posição e continuar um repertório

## O que foi feito
"Começar de outra posição" na lista de aberturas; "Montar com ajuda" no "⋮" do cartão e "Montar daqui com ajuda" no do estudo, com a tela do que falta; 4 sugestões à vista, com a da máquina; etiquetas com palavra e a janela do "?".

## Decisões
- Um tipo só, `ComecoDaMontagem` (nome, cor, linha e, se já existe, id e árvore), serve à lista, à outra posição e à continuação.
- Nada antigo muda: com comentários, plano e transposição, "Guardar os dois" e "Trocar" sorteados até a etapa 3 deixam iguais as linhas do banco.
- Lance que fecharia um círculo pelo caminho da pergunta sai também das sugestões.
- Reprovada uma das 3 da base, a próxima do "Mais N" sobe para o fim delas.
- Medido (1400 a 1699): 1. d4 Nf6 2. Bf4, 27.350 partidas e 11/21/45 lances; pretas de 1. d4 Nf6, 8 na etapa 1. Caro-Kann parte de 1. e4 c6; London, de 1. d4.
- Com 904 posições, nesta sessão: conta por lance, até 4 ms; o que falta, 10 ms; gravação, 12 a 17 ms.

## Banco
Não muda (versão 4). O começo de cada montagem fica nas preferências.

## Casos de teste
- CT-155 · ambos · Criar, "Montar com ajuda", "Começar de outra posição", brancas, 1. d4 Nf6 2. Bf4 · o nome vem preenchido; "Começar" abre a primeira pergunta
- CT-156 · ambos · "⋮" de um repertório, "Montar com ajuda" · o que falta, do mais comum ao mais raro; "Começar" abre a primeira
- CT-157 · ambos · continuar, guardar 2 lances, "Parar aqui" · tudo o que havia continua, com os novos
- CT-158 · ambos · no estudo, "⋮", "Montar daqui com ajuda", X · volta à mesma posição
- CT-159 · ambos · outra posição, guardar 1 lance, sair e continuar pelo cartão · parte da mesma posição
- CT-160 · emulador · as 4 sugestões inteiras, sem rolar, com a da máquina
- CT-161 · ambos · "?" da montagem · explica as etiquetas, a avaliação e a porcentagem
- CT-162 · celular · continuar um repertório de umas 900 posições · abre e segue sem travar
- No emulador: 107 a 112 novas e a 103; mudam a 100, a 102, a 104 e a 105.

## O que os testes não cobrem
O tempo no celular (CT-162), o teclado de verdade e o Stockfish nativo. Os cenários com o motor falso passaram num ensaio aqui, sem imagens.

## Política e loja
Nada sai do aparelho; nenhuma permissão ou licença nova. As preferências guardam de onde cada montagem partiu (site/privacidade.html).

## Post-mortem
- Custou mais: as rotas e os testes das quatro entradas.
- Evitaria: laço sem limite em teste de tela; dois travaram a execução.
- Ajudou: ensaiar os cenários no computador; achou um erro antes do Actions.
