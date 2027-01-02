# R17 + TEC-11: aba Livro e emulador em duas partes

## R17

### O que foi feito
Aba Livro na abertura, com os nove itens do mockup (docs/mockups/R17.md): a teoria inteira por variante, com a % das partidas de mestres, sessões de até 8 lances e "O Livro abriu" na prova.

### Decisões
- % = partidas de mestres do destino sobre a soma dos destinos de teoria.
- Conta neste computador: Danish 0,05 s; London 1,0; Caro-Kann 1,0; English 6,9 a 7,9 (1.964 lances). Com um lance novo, até 0,07 s. Um passo fazia 3,9 s de conta de uma vez na English; agora o maior leva 8 ms.
- Números: Danish 3 lances, London 227, Caro-Kann 395, sem nada guardado; mudam com os lances escolhidos.
- Junto, um defeito da virada do ano que deixava a suíte vermelha: a data de um treino de outro ano não cabia em 360 com a letra a 1,3; agora quebra a linha.
- O Livro também grava as ligações entre posições guardadas; as medalhas e o treino do repertório não mudam (testado em todas as aberturas da lista).

### Casos de teste
- CT-260 · emulador · antes do Bronze, tocar em Livro e em "Abrir mesmo assim" · 179-livro-antes-do-bronze; o Livro abre
- CT-261 · emulador · London, Livro aberto · 180-livro: cartão do alto, lista e cartão de baixo
- CT-262 · emulador · aprender um lance do Livro e "Parar aqui" · 181-livro-lance-novo, com "dos mestres"; volta à aba Livro
- CT-263 · emulador · passar na prova do Bronze e tocar em "O Livro abriu" · 167 com o cartão; cai na aba Livro
- CT-264 · emulador · Danish Gambit no escuro · 182-livro-completa-escuro, com uma variante completa
- CT-265 · celular · abrir o Livro da London e o da maior abertura em Aprender · a tela não trava; anotar os segundos de cada conta
- CT-266 · celular · aprender 8 lances do Livro e treinar · "Treino completo"; o total sobe, e Medalhas diz quantos faltam no livro
- No emulador: 179 a 182 novas; mudam 155, 157, 158, 160, 165, 167 e 173.

## TEC-11

### O que foi feito
Cenários em duas partes, em dois emuladores ao mesmo tempo; o job `capturas` junta as duas. O 39 rola o Diagnóstico. Antes, os cenários levavam 20,6 min; a meta é até 14 por parte.

### Casos de teste
- CT-267 · emulador · a execução do Actions · as duas partes verdes, o 39 ok e as capturas de 01 a 182 no branch
- No emulador: as mesmas capturas, vindas das duas partes.

## Banco
Não muda (versão 4).

## O que os testes não cobrem
O tempo da conta no celular e o workflow novo, que não rodou. Ensaio no computador, verde: 39, 154 a 161, 162 a 174, 179 a 182, e os de montagem, continuar e ritmo; não os que usam plugin ou Stockfish de verdade.

## Post-mortem
- Custou mais: dividir a montagem e o fluxo, já no limite de linhas.
- Evitaria: medir só o total; o maior passo mostrou a trava, no fim.
- Ajudou: ver as telas em imagem antes dos testes.
