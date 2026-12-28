# C03+T22b: Seu repertório nas partidas e as setas da lista

## C03 · O que foi feito
Cartão no resumo de "Minhas partidas" com quem saiu primeiro do repertório; lista das posições em que a pessoa ou o adversário saiu; "Onde você demorou"; tela de cada posição (guardar, treinar, montar, estudo) e das partidas dela, que abrem no site. Botão "Fora do repertório (N)" em cada abertura.

## T22b · O que foi feito
Setas da mesma casa na mesma direção: a mais curta por cima.

## Decisões
- Uma conta só, fora da tela; o filtro por abertura só reagrupa o resultado. Nas partidas, "Continuar" segue no fim da etapa; muda só o "Voltar" (item 7).
- Resposta a lance raro na base entra pelo estudo (item 8).
- Partida que acaba logo após um lance guardado do adversário: "ninguém". Normal que arredonda para 0: "menos de 1 s" (item 9).
- Ajuste 1: na divisão, normal mínimo de 0,1 s; o piso de 5 s vale.
- Ajuste 2: a lista só troca com a conta pronta e sem tela por cima, no lugar; o toque em curso abre o item tocado ou nada.
- Partidas: um toque por segundo, porque o navegador responde antes de cobrir a tela.

## Banco
Não muda (versão 4), nem o arquivo das partidas.

## Casos de teste
- CT-179 · ambos · cartão "Seu repertório nas partidas" · os três números somam as que passaram
- CT-180 · ambos · "Ver as posições", guardar o lance e DESFAZER · entra e sai do repertório
- CT-181 · ambos · "Treinar daqui" · começa naquela posição, e a volta cai nela
- CT-182 · ambos · "O adversário saiu", montar, guardar, "Voltar às partidas" · a posição sai da lista
- CT-183 · celular · "Ver as partidas" e tocar numa · abre a certa no site, e o voltar devolve o app
- CT-184 · ambos · "Você acertou, mas demorou" · só lances do repertório, com tempo e partidas
- CT-185 · ambos · uma abertura, "Fora do repertório" · só as posições dela
- CT-186 · ambos · T22b: lista com dois lances da mesma peça na mesma direção · as duas setas aparecem
- No emulador: 128 a 136 novas; mudam 05, 06, 08, 09, 12, 29, 33, 34, 36, 39, 53, 55, 56, 79, 87, 88, 90, 99, 108, 120, 121, 122, 123, 126 e 127.

## O que os testes não cobrem
Nunca vistos com partidas de verdade: os limites de "demorou" e o tempo da comparação no celular (na sessão, 300 partidas e 8 repertórios: 0,15 s). O navegador de verdade (CT-183).

## Política e loja
Nenhuma permissão, serviço ou dado novo. A política diz que tocar numa partida abre a página dela (28/12).

## Post-mortem
- Custou mais: a troca da lista sem mexer no que a pessoa vê.
- Evitaria: dois toques protegidos só até a ação acabar; o navegador falso mostrou que não basta.
- Ajudou: ensaiar os cenários na sessão.
