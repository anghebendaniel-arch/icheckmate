# Níveis por rating: 2026-11

Quanto erra, em cada medida, gente de cada rating, visto pelo Stockfish do app: 30.000 posições por busca, rede nn-61e7af4bb97d.nnue. Feito em 2026-12-28. As taxas são em 100 casos.

## Separa os ratings?

O nível de uma pessoa de 1500 com 300 partidas de blitz. Até 600 pontos de largura, a medida separa. O nível vai de 1000 a 2200.

| Medida | Taxa | Margem | Nível | Largura | Separa? |
| --- | --- | --- | --- | --- | --- |
| Abertura | 7,4 | 1,1 | 1403 a 1643 | 241 | sim |
| Meio-jogo | 17,0 | 1,6 | 1004 a 1832 | 828 | **não** |
| Final | 9,0 | 1,5 | 1000 a 2200 | 1200 | **não** |
| Erros graves | 7,2 | 0,7 | 1330 a 1790 | 460 | sim |
| Punir erros | 56,2 | 3,9 | 1015 a 2059 | 1044 | **não** |
| Converter vantagem | 71,8 | 6,8 | 1000 a 2200 | 1200 | **não** |
| Salvar posição perdida | 28,2 | 6,8 | 1000 a 2200 | 1200 | **não** |
| Relógio | 6,3 | 1,8 | 1000 a 2200 | 1200 | **não** |

> **Atenção: não separam os ratings: Meio-jogo, Final, Punir erros, Converter vantagem, Salvar posição perdida, Relógio.** Numa medida assim, quem fica fora da linha quase reta encosta na ponta da escala e receberia um nível sem base. O chat decide se ela aparece no app.

Salvar nunca tem nível no app, só a comparação com o normal: é 100 menos converter, as mesmas partidas vistas do outro lado, e por isso as duas separam ou não separam juntas.

## A execução

- Lidas: 3.000.000 partidas, de 2026.11.01 00:00:05 a 2026.11.01 23:21:18 (UTC); parou por: cota.
- Analisadas: 16.000 partidas; parou por: todas as sorteadas.
- Tempo: leitura 19 min 25 s; compilação do motor 19 s; análise 137 min 5 s, com 4 motores.
- Velocidade: 133 posições por segundo; 117 partidas por minuto.

| Célula | Válidas | Sorteadas | Analisadas |
| --- | --- | --- | --- |
| Blitz 800–999 | 44.263 | 1.000 | 1.000 |
| Blitz 1000–1199 | 93.179 | 1.000 | 1.000 |
| Blitz 1200–1399 | 145.203 | 1.000 | 1.000 |
| Blitz 1400–1599 | 195.050 | 1.000 | 1.000 |
| Blitz 1600–1799 | 216.290 | 1.000 | 1.000 |
| Blitz 1800–1999 | 182.910 | 1.000 | 1.000 |
| Blitz 2000–2199 | 93.423 | 1.000 | 1.000 |
| Blitz 2200–2399 | 29.195 | 1.000 | 1.000 |
| Rápida 800–999 | 31.248 | 1.000 | 1.000 |
| Rápida 1000–1199 | 52.767 | 1.000 | 1.000 |
| Rápida 1200–1399 | 69.862 | 1.000 | 1.000 |
| Rápida 1400–1599 | 80.575 | 1.000 | 1.000 |
| Rápida 1600–1799 | 73.101 | 1.000 | 1.000 |
| Rápida 1800–1999 | 47.539 | 1.000 | 1.000 |
| Rápida 2000–2199 | 16.313 | 1.000 | 1.000 |
| Rápida 2200–2399 | 2.514 | 1.000 | 1.000 |

| Fora do sorteio | Partidas |
| --- | --- |
| posição de saída própria ou variante | 0 |
| com BOT | 16.600 |
| sem rating numérico | 0 |
| rating fora de 800 a 2399 | 161.169 |
| ratings em faixas diferentes | 695.696 |
| ritmo fora da tabela | 748.054 |
| sem resultado | 0 |
| interrompida ou com infração | 36 |
| lances de menos | 5.013 |
| sem relógio em algum lance | 0 |
| sorteada, mas com lance ilegal ou relógio que não se lê | 0 |
| sorteada, mas com posição que o Stockfish não aceita | 0 |

## Abertura

Em 100: lances que perdem 10 pontos ou mais, entre os 10 primeiros.

| Rating | Blitz | Alisada | Rápida | Alisada |
| --- | --- | --- | --- | --- |
| 800–999 | 14,8 ± 0,6 | 14,8 | 17,2 ± 0,6 | 17,2 |
| 1000–1199 | 11,3 ± 0,5 | 11,3 | 13,4 ± 0,5 | 13,4 |
| 1200–1399 | 9,7 ± 0,5 | 9,7 | 10,8 ± 0,5 | 10,8 |
| 1400–1599 | 7,4 ± 0,4 | 7,4 | 8,6 ± 0,5 | 8,6 |
| 1600–1799 | 5,8 ± 0,4 | 5,8 | 6,8 ± 0,4 | 6,8 |
| 1800–1999 | 4,9 ± 0,4 | 4,9 | 5,0 ± 0,4 | 5,0 |
| 2000–2199 | 3,4 ± 0,3 | 3,4 | 2,9 ± 0,3 | 2,9 |
| 2200–2399 | 2,0 ± 0,2 | 2,0 | 1,7 ± 0,2 | 1,7 |

## Meio-jogo

Em 100: lances que perdem 10 pontos ou mais, do 11º em diante, fora do final.

| Rating | Blitz | Alisada | Rápida | Alisada |
| --- | --- | --- | --- | --- |
| 800–999 | 19,3 ± 0,8 | 19,3 | 18,7 ± 0,8 | 18,9 |
| 1000–1199 | 17,9 ± 0,7 | 17,9 | 19,2 ± 0,7 | 18,9 |
| 1200–1399 | 17,1 ± 0,6 | 17,1 | 17,1 ± 0,7 | 17,1 |
| 1400–1599 | 17,0 ± 0,6 | 17,0 | 15,6 ± 0,6 | 15,6 |
| 1600–1799 | 16,5 ± 0,6 | 16,5 | 15,5 ± 0,5 | 15,5 |
| 1800–1999 | 14,8 ± 0,5 | 14,8 | 14,4 ± 0,5 | 14,4 |
| 2000–2199 | 13,6 ± 0,5 | 13,6 | 12,0 ± 0,5 | 12,0 |
| 2200–2399 | 11,5 ± 0,4 | 11,5 | 9,7 ± 0,4 | 9,7 |

## Final

Em 100: lances que perdem 10 pontos ou mais, do 11º em diante, com 6 peças ou menos.

| Rating | Blitz | Alisada | Rápida | Alisada |
| --- | --- | --- | --- | --- |
| 800–999 | 9,1 ± 0,8 | 9,1 | 7,6 ± 0,8 | 8,5 |
| 1000–1199 | 7,9 ± 0,6 | 9,0 | 8,9 ± 0,6 | 8,5 |
| 1200–1399 | 9,3 ± 0,6 | 9,0 | 8,9 ± 0,6 | 8,5 |
| 1400–1599 | 8,9 ± 0,6 | 9,0 | 8,3 ± 0,6 | 8,5 |
| 1600–1799 | 9,4 ± 0,6 | 9,0 | 8,7 ± 0,6 | 8,5 |
| 1800–1999 | 9,4 ± 0,6 | 9,0 | 8,3 ± 0,5 | 8,3 |
| 2000–2199 | 8,8 ± 0,5 | 8,8 | 7,5 ± 0,5 | 7,5 |
| 2200–2399 | 8,1 ± 0,5 | 8,1 | 6,1 ± 0,4 | 6,1 |

## Erros graves

Em 100: lances que perdem 15 pontos ou mais.

| Rating | Blitz | Alisada | Rápida | Alisada |
| --- | --- | --- | --- | --- |
| 800–999 | 10,2 ± 0,4 | 10,2 | 10,5 ± 0,4 | 10,5 |
| 1000–1199 | 8,4 ± 0,3 | 8,4 | 9,4 ± 0,3 | 9,4 |
| 1200–1399 | 8,0 ± 0,3 | 8,0 | 8,1 ± 0,3 | 8,1 |
| 1400–1599 | 7,2 ± 0,3 | 7,2 | 7,1 ± 0,3 | 7,1 |
| 1600–1799 | 6,7 ± 0,2 | 6,7 | 6,7 ± 0,2 | 6,7 |
| 1800–1999 | 6,2 ± 0,2 | 6,2 | 5,7 ± 0,2 | 5,7 |
| 2000–2199 | 5,4 ± 0,2 | 5,4 | 4,7 ± 0,2 | 4,7 |
| 2200–2399 | 4,5 ± 0,2 | 4,5 | 3,5 ± 0,2 | 3,5 |

## Punir erros

Em 100: respostas que perdem menos de 5 pontos, depois de um erro grave do adversário.

| Rating | Blitz | Alisada | Rápida | Alisada |
| --- | --- | --- | --- | --- |
| 800–999 | 50,7 ± 1,4 | 50,7 | 50,3 ± 1,5 | 50,3 |
| 1000–1199 | 53,6 ± 1,5 | 53,6 | 53,9 ± 1,4 | 53,9 |
| 1200–1399 | 54,5 ± 1,5 | 54,5 | 56,0 ± 1,5 | 56,0 |
| 1400–1599 | 56,2 ± 1,5 | 56,2 | 56,8 ± 1,6 | 56,8 |
| 1600–1799 | 56,8 ± 1,5 | 56,8 | 58,8 ± 1,5 | 58,8 |
| 1800–1999 | 58,4 ± 1,6 | 58,4 | 60,7 ± 1,6 | 60,7 |
| 2000–2199 | 60,5 ± 1,6 | 60,5 | 64,5 ± 1,7 | 64,5 |
| 2200–2399 | 63,2 ± 1,8 | 63,2 | 69,3 ± 2,0 | 69,3 |

## Converter vantagem

Em 100: vitórias, entre as partidas com +3.0 ou mais.

| Rating | Blitz | Alisada | Rápida | Alisada |
| --- | --- | --- | --- | --- |
| 800–999 | 67,5 ± 2,6 | 67,5 | 69,2 ± 2,6 | 69,2 |
| 1000–1199 | 71,1 ± 2,6 | 71,1 | 70,0 ± 2,6 | 70,0 |
| 1200–1399 | 71,4 ± 2,6 | 71,4 | 72,6 ± 2,5 | 72,6 |
| 1400–1599 | 71,9 ± 2,6 | 71,8 | 76,8 ± 2,5 | 76,4 |
| 1600–1799 | 71,7 ± 2,6 | 71,8 | 76,0 ± 2,5 | 76,4 |
| 1800–1999 | 76,1 ± 2,5 | 76,1 | 77,3 ± 2,5 | 77,3 |
| 2000–2199 | 76,2 ± 2,6 | 76,2 | 79,0 ± 2,5 | 79,0 |
| 2200–2399 | 77,2 ± 2,6 | 77,2 | 83,9 ± 2,3 | 83,9 |

## Salvar posição perdida

Em 100: vitórias e empates, entre as partidas com −3.0 ou menos.

| Rating | Blitz | Alisada | Rápida | Alisada |
| --- | --- | --- | --- | --- |
| 800–999 | 32,5 ± 2,6 | 32,5 | 30,8 ± 2,6 | 30,8 |
| 1000–1199 | 28,9 ± 2,6 | 28,9 | 30,0 ± 2,6 | 30,0 |
| 1200–1399 | 28,6 ± 2,6 | 28,6 | 27,4 ± 2,5 | 27,4 |
| 1400–1599 | 28,1 ± 2,6 | 28,2 | 23,2 ± 2,5 | 23,6 |
| 1600–1799 | 28,3 ± 2,6 | 28,2 | 24,0 ± 2,5 | 23,6 |
| 1800–1999 | 23,9 ± 2,5 | 23,9 | 22,7 ± 2,5 | 22,7 |
| 2000–2199 | 23,8 ± 2,6 | 23,8 | 21,0 ± 2,5 | 21,0 |
| 2200–2399 | 22,8 ± 2,6 | 22,8 | 16,1 ± 2,3 | 16,1 |

## Relógio

Em 100: lances pensados com menos de 10% do tempo inicial.

| Rating | Blitz | Alisada | Rápida | Alisada |
| --- | --- | --- | --- | --- |
| 800–999 | 4,3 ± 0,6 | 6,3 | 1,6 ± 0,4 | 3,6 |
| 1000–1199 | 4,5 ± 0,6 | 6,3 | 1,6 ± 0,4 | 3,6 |
| 1200–1399 | 5,2 ± 0,7 | 6,3 | 2,0 ± 0,4 | 3,6 |
| 1400–1599 | 5,3 ± 0,7 | 6,3 | 2,1 ± 0,5 | 3,6 |
| 1600–1799 | 5,6 ± 0,6 | 6,3 | 2,8 ± 0,5 | 3,6 |
| 1800–1999 | 5,6 ± 0,6 | 6,3 | 3,8 ± 0,6 | 3,6 |
| 2000–2199 | 8,0 ± 0,7 | 6,3 | 5,0 ± 0,7 | 3,6 |
| 2200–2399 | 10,3 ± 0,8 | 6,3 | 7,9 ± 0,9 | 3,6 |

## Ao lado da bancada do chat

Em cada casa, a bancada e, depois da barra, esta execução; blitz e rápida juntos. A bancada usou as mesmas definições e o mesmo motor, com umas 150 partidas antigas do Lichess por linha, sem relógio e sem a regra do melhor lance. Nela, abertura, meio-jogo, graves e punir separaram; final, converter e salvar, não. A última linha desta execução vai até 2399.

| Rating | Abertura | Meio-jogo | Final | Erros graves | Punir erros | Converter vantagem | Salvar posição perdida |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1000 a 1199 | 16,2 / 12,3 | 20,0 / 18,5 | 5,7 / 8,4 | 10,3 / 8,9 | 49,0 / 53,8 | 70,0 / 70,5 | 30,0 / 29,5 |
| 1200 a 1399 | 12,7 / 10,2 | 17,4 / 17,1 | 6,6 / 9,1 | 8,4 / 8,0 | 54,0 / 55,2 | 73,0 / 72,0 | 27,0 / 28,0 |
| 1400 a 1599 | 8,3 / 8,0 | 14,4 / 16,3 | 9,0 / 8,6 | 6,7 / 7,1 | 60,0 / 56,5 | 72,0 / 74,4 | 28,0 / 25,6 |
| 1600 a 1799 | 6,3 / 6,3 | 15,1 / 16,0 | 7,6 / 9,0 | 6,3 / 6,7 | 56,0 / 57,8 | 77,0 / 73,9 | 23,0 / 26,1 |
| 1800 a 1999 | 3,4 / 4,9 | 11,7 / 14,6 | 6,6 / 8,8 | 4,4 / 6,0 | 66,0 / 59,5 | 79,0 / 76,7 | 21,0 / 23,3 |
| 2000 a 2300 | 2,6 / 2,5 | 8,7 / 11,7 | 5,4 / 7,6 | 3,2 / 4,5 | 66,0 / 63,9 | 80,0 / 79,0 | 20,0 / 21,0 |
