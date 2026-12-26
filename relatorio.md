# Base de lances: relatório

Partidas comuns de 2026-11; até 50.000 por faixa; corte de 1 em 100.000. Data: 20261226.

## Partidas

| | Comuns | Mestres |
| --- | ---: | ---: |
| Lidas | 721.470 | 1.335.883 |
| Contadas, abaixo de 1400 | 50.000 | |
| Contadas, 1400 a 1699 | 50.000 | |
| Contadas, 1700 a 1999 | 50.000 | |
| Contadas, 2000 ou mais | 50.000 | |
| Contadas, mestres | | 275.301 |
| Fora: posição de saída própria ou variante | 0 | 17.382 |
| Fora: com BOT | 4.833 | 0 |
| Fora: sem rating numérico | 0 | 261.227 |
| Fora: rating abaixo de 2200 | 0 | 774.575 |
| Fora: correspondência ou sem ritmo | 764 | 0 |
| Fora: bala e ultrabala (menos de 180 s) | 255.770 | 0 |
| Fora: lances de menos | 616 | 7.398 |
| Fora: faixa já cheia | 259.487 | 0 |
| Com lance recusado | 0 | 19 |
| Nós | 132.653 | 6.593.779 |
| Tempo de leitura | 5 min 17 s | 11 s |
| Pico de memória | 291,89 MB | 367,42 MB |

A leitura das comuns parou pela cota: as quatro faixas encheram.
Montagem: 40 s, pico de 763,92 MB, 5.754.918 posições vistas.
Exemplos de lance recusado (o último de cada): `d4 d5 Nc3 c6 e4 dxe4 Nxe4 Bb6`; `e4 e5 f3 f6 b3 c5 Bc4 Be6`; `e4 c5 Nf3 e6 d4 cxd4 Nxd4 Nc6 Nc3 Qc7 Be3 a6 Qf3 Nf6 O-O-O Ne5 Qg3 b5 Bf4 d6 Bxe5 dxe5 Bxb5 axb5 Ncxb5 Qc5 b4 Qc4 Qxe5 Rxa2 Nc7 Kd7 Kb1 Ra4 Nb3 Kc6 Rd4 Kd5`; `e4 c6 d4 d5 e5 c5 Nf3 cxd4 Qxd4 Nc6 Qf4 g6 Nc3 d4 Bc4 Bf5 e6 f6 Nb5 Rc8 O-O Bh6 Qh4 Bxc1 Rxc1`; `e4 e6 Nc3 Nc6 b3 b6 Bb2 Bb7 Be2 Bf6`.

## Arquivos

| Arquivo | Corte | Posições | Lances | Tamanho |
| --- | ---: | ---: | ---: | ---: |
| base_de_lances.bin | 100.000 | 137.467 | 38.855 | 1,55 MB |
| base_completa.bin | 300.000 | 137.467 | 38.855 | 1,55 MB |
| (só o tamanho) | 50.000 | | | 1,55 MB |
| (só o tamanho) | 100.000 | | | 1,55 MB |
| (só o tamanho) | 200.000 | | | 1,55 MB |

## Posições das listas

| Lista | Na base | Esperado | |
| --- | ---: | ---: | --- |
| Scid | 12.324 | 12.324 | ok |
| Lichess | 7.983 | 7.983 | ok |
| As duas juntas | 15.123 | 15.123 | ok |

## Teoria

Onde cada linha tem de acabar:

1. `d4 d5 Bf4 Nf6 Nf3 Bf5 e3 Nc6 Bd3` → 7
2. `d4 Nf6 Bf4 g6 Nf3 d6 e3 Bg7 Bd3` → 8
3. `d4 Nf6 c4 g6 Nc3 Bg7 e4 d6 Nf3 O-O h3 e5 dxe5 dxe5 Bg5` → 14
4. `e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ exf6 Nf3 Bd6 Bd3 O-O O-O Re8 c4` → 15

A regra do app é 1 em 28.000 com só Scid. Em negrito, a linha que não deu certo.

| Mestres, 1 em | Lista | Certas | 1 | 2 | 3 | 4 | Posições de teoria |
| ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 15.000 | só Scid | 3 de 4 | 7 | **6** | 14 | 15 | 35.151 |
| 15.000 | Scid e Lichess | 3 de 4 | 7 | **6** | 14 | 15 | 37.252 |
| 15.000 | nenhuma | 2 de 4 | 7 | **6** | **12** | 15 | 28.898 |
| 20.000 | só Scid | 3 de 4 | 7 | **6** | 14 | 15 | 45.481 |
| 20.000 | Scid e Lichess | 3 de 4 | 7 | **6** | 14 | 15 | 47.481 |
| 20.000 | nenhuma | 2 de 4 | 7 | **6** | **12** | 15 | 39.934 |
| 28.000 | só Scid | 4 de 4 | 7 | 8 | 14 | 15 | 61.712 |
| 28.000 | Scid e Lichess | 3 de 4 | 7 | **9** | 14 | 15 | 63.601 |
| 28.000 | nenhuma | 4 de 4 | 7 | 8 | 14 | 15 | 56.870 |
| 40.000 | só Scid | 3 de 4 | 7 | 8 | 14 | **16** | 87.741 |
| 40.000 | Scid e Lichess | 2 de 4 | 7 | **9** | 14 | **16** | 89.508 |
| 40.000 | nenhuma | 3 de 4 | 7 | 8 | 14 | **16** | 83.693 |
| 60.000 | só Scid | 3 de 4 | 7 | 8 | 14 | **16** | 128.033 |
| 60.000 | Scid e Lichess | 2 de 4 | 7 | **9** | 14 | **16** | 129.668 |
| 60.000 | nenhuma | 3 de 4 | 7 | 8 | 14 | **16** | 124.595 |

## Respostas mais jogadas

Posição que se repete na mesma partida conta de novo: a inicial pode passar um pouco das partidas contadas.

### Posição inicial

| Faixa | Partidas | Lances |
| --- | ---: | --- |
| abaixo de 1400 | 50.000 | e4 63,8% · d4 23,7% · Nf3 2,9% · e3 2,2% · c4 1,9% · g3 1,0% · b3 0,8% · f4 0,7% |
| 1400 a 1699 | 50.000 | e4 61,4% · d4 25,7% · c4 3,0% · Nf3 2,6% · e3 1,5% · b3 1,3% · g3 1,2% · f4 1,0% |
| 1700 a 1999 | 50.000 | e4 59,4% · d4 26,9% · c4 3,7% · Nf3 3,3% · f4 1,3% · g3 1,1% · e3 1,0% · b3 1,0% |
| 2000 ou mais | 50.000 | e4 52,8% · d4 29,5% · Nf3 6,4% · c4 5,3% · f4 1,2% · b3 1,1% · g3 0,9% · e3 0,6% |

### Depois de e4

| Faixa | Partidas | Lances |
| --- | ---: | --- |
| abaixo de 1400 | 31.913 | e5 52,9% · d5 11,0% · c5 9,0% · c6 7,3% · e6 6,7% · d6 3,6% · g6 2,2% · Nc6 2,1% |
| 1400 a 1699 | 30.703 | e5 43,8% · c5 15,2% · d5 10,1% · e6 9,2% · c6 8,8% · d6 4,1% · g6 3,1% · b6 2,2% |
| 1700 a 1999 | 29.688 | e5 32,5% · c5 23,0% · c6 10,6% · e6 10,6% · d5 9,7% · d6 4,6% · g6 3,1% · b6 2,0% |
| 2000 ou mais | 26.416 | c5 30,4% · e5 22,8% · c6 12,6% · e6 12,2% · d5 7,2% · d6 5,2% · Nf6 3,2% · g6 3,0% |

### Depois de d4

| Faixa | Partidas | Lances |
| --- | ---: | --- |
| abaixo de 1400 | 11.869 | d5 51,7% · Nf6 10,4% · e6 8,8% · e5 8,2% · c6 4,1% · d6 4,0% · g6 3,6% · c5 2,4% |
| 1400 a 1699 | 12.828 | d5 46,4% · Nf6 15,5% · e6 9,6% · e5 7,0% · g6 4,7% · c6 4,2% · d6 3,5% · c5 3,4% |
| 1700 a 1999 | 13.460 | d5 41,8% · Nf6 22,0% · e6 8,5% · g6 4,8% · c6 4,7% · e5 4,7% · c5 4,1% · d6 3,5% |
| 2000 ou mais | 14.732 | Nf6 38,0% · d5 30,7% · e6 7,8% · c5 4,7% · d6 4,4% · c6 4,0% · g6 3,5% · e5 2,3% |

### Depois de d4 d5 Bf4

| Faixa | Partidas | Lances |
| --- | ---: | --- |
| abaixo de 1400 | 1.680 | Nc6 34,6% · Nf6 19,2% · e6 15,8% · Bf5 14,6% · c5 3,8% · f6 3,0% · c6 2,7% · h6 1,1% |
| 1400 a 1699 | 1.352 | Nf6 26,0% · Nc6 22,7% · e6 20,8% · Bf5 15,9% · c5 4,9% · c6 3,3% · f6 1,0% · g6 1,0% |
| 1700 a 1999 | 1.141 | Nf6 31,9% · e6 19,4% · Nc6 13,9% · Bf5 13,1% · c6 7,8% · c5 7,4% · Bg4 1,8% · g6 1,2% |
| 2000 ou mais | 589 | Nf6 36,0% · c5 17,8% · e6 17,5% · c6 12,7% · Bf5 9,0% · Nc6 4,2% · g6 0,8% · Bg4 0,5% |

