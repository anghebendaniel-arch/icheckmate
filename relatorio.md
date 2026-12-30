# Base de lances: relatório

Partidas comuns de 2026-11; até 5.000.000 por faixa; corte de 1 em 50.000. Data: 20261230.

## ⚠️ Atenção

- **A base do app passou de 9 MB: 9,97 MB.**
- **A faixa 2000 a 2199 não encheu: 4.229.710 de 5.000.000 partidas.**
- **A faixa 2200 ou mais não encheu: 1.676.690 de 5.000.000 partidas.**

## Partidas

| | Comuns | Mestres |
| --- | ---: | ---: |
| Lidas | 86.745.209 | 1.335.883 |
| Contadas, abaixo de 1200 | 5.000.000 | |
| Contadas, 1200 a 1399 | 5.000.000 | |
| Contadas, 1400 a 1599 | 5.000.000 | |
| Contadas, 1600 a 1799 | 5.000.000 | |
| Contadas, 1800 a 1999 | 5.000.000 | |
| Contadas, 2000 a 2199 | 4.229.710 | |
| Contadas, 2200 ou mais | 1.676.690 | |
| Contadas, mestres | | 275.301 |
| Fora: posição de saída própria ou variante | 0 | 17.382 |
| Fora: com BOT | 479.989 | 0 |
| Fora: sem rating numérico | 0 | 261.227 |
| Fora: rating abaixo de 2200 | 0 | 774.575 |
| Fora: correspondência ou sem ritmo | 90.943 | 0 |
| Fora: bala e ultrabala (menos de 180 s) | 31.025.298 | 0 |
| Fora: lances de menos | 118.615 | 7.398 |
| Fora: faixa já cheia | 24.123.964 | 0 |
| Com lance recusado | 0 | 19 |
| Nós | 20.369.953 | 6.593.779 |
| Tempo de leitura | 300 min 0 s | 9 s |
| Pico de memória | 2004,72 MB | 366,87 MB |

A leitura das comuns parou pelo limite de tempo, depois de 300 min 0 s.
Montagem: 3 min 22 s, pico de 3003,77 MB, 13.812.811 posições vistas.
Exemplos de lance recusado (o último de cada): `d4 d5 Nc3 c6 e4 dxe4 Nxe4 Bb6`; `e4 e5 f3 f6 b3 c5 Bc4 Be6`; `e4 c5 Nf3 e6 d4 cxd4 Nxd4 Nc6 Nc3 Qc7 Be3 a6 Qf3 Nf6 O-O-O Ne5 Qg3 b5 Bf4 d6 Bxe5 dxe5 Bxb5 axb5 Ncxb5 Qc5 b4 Qc4 Qxe5 Rxa2 Nc7 Kd7 Kb1 Ra4 Nb3 Kc6 Rd4 Kd5`; `e4 c6 d4 d5 e5 c5 Nf3 cxd4 Qxd4 Nc6 Qf4 g6 Nc3 d4 Bc4 Bf5 e6 f6 Nb5 Rc8 O-O Bh6 Qh4 Bxc1 Rxc1`; `e4 e6 Nc3 Nc6 b3 b6 Bb2 Bb7 Be2 Bf6`.

## Arquivos

| Arquivo | Corte | Posições | Lances | Tamanho |
| --- | ---: | ---: | ---: | ---: |
| base_de_lances.bin | 50.000 | 202.133 | 883.267 | 9,97 MB |
| base_completa.bin | 300.000 | 592.871 | 2.435.896 | 26,20 MB |
| (só o tamanho) | 30.000 | | | 7,64 MB |
| (só o tamanho) | 40.000 | | | 8,86 MB |
| (só o tamanho) | 50.000 | | | 9,97 MB |
| (só o tamanho) | 100.000 | | | 14,62 MB |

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
| abaixo de 1200 | 5.000.006 | e4 66,7% · d4 21,0% · Nf3 2,7% · e3 2,5% · c4 1,4% · g3 1,0% · f4 0,7% · b3 0,6% |
| 1200 a 1399 | 5.000.004 | e4 65,3% · d4 23,1% · Nf3 2,5% · e3 2,0% · c4 1,9% · g3 1,1% · b3 0,9% · f4 0,8% |
| 1400 a 1599 | 5.000.004 | e4 63,4% · d4 24,4% · Nf3 2,5% · c4 2,4% · e3 1,7% · g3 1,2% · b3 1,0% · f4 1,0% |
| 1600 a 1799 | 5.000.001 | e4 61,3% · d4 25,7% · c4 3,1% · Nf3 2,8% · e3 1,3% · f4 1,2% · g3 1,2% · b3 1,1% |
| 1800 a 1999 | 5.000.003 | e4 58,0% · d4 27,7% · c4 3,9% · Nf3 3,6% · f4 1,4% · b3 1,1% · g3 1,1% · e3 1,0% |
| 2000 a 2199 | 4.229.713 | e4 54,0% · d4 29,6% · Nf3 5,3% · c4 4,8% · f4 1,3% · b3 1,2% · g3 0,9% · e3 0,7% |
| 2200 ou mais | 1.676.696 | e4 48,5% · d4 31,9% · Nf3 8,6% · c4 5,9% · b3 1,3% · g3 0,9% · f4 0,8% · e3 0,5% |

### Depois de e4

| Faixa | Partidas | Lances |
| --- | ---: | --- |
| abaixo de 1200 | 3.334.381 | e5 58,7% · d5 11,4% · e6 6,3% · c5 6,1% · c6 5,7% · d6 3,6% · Nf6 2,0% · Nc6 1,9% |
| 1200 a 1399 | 3.264.367 | e5 52,4% · d5 10,5% · c5 10,0% · e6 8,2% · c6 7,6% · d6 3,6% · g6 2,3% · b6 1,7% |
| 1400 a 1599 | 3.168.053 | e5 46,5% · c5 13,4% · d5 10,3% · e6 9,3% · c6 8,5% · d6 3,7% · g6 2,8% · b6 2,1% |
| 1600 a 1799 | 3.067.137 | e5 39,1% · c5 17,9% · e6 10,6% · d5 10,3% · c6 9,4% · d6 4,1% · g6 3,1% · b6 2,2% |
| 1800 a 1999 | 2.900.367 | e5 30,5% · c5 23,5% · e6 11,8% · c6 10,7% · d5 9,7% · d6 4,7% · g6 3,2% · b6 1,9% |
| 2000 a 2199 | 2.284.526 | c5 29,0% · e5 23,7% · e6 12,5% · c6 12,0% · d5 7,9% · d6 5,4% · g6 3,2% · Nf6 2,9% |
| 2200 ou mais | 813.300 | c5 35,5% · e5 19,0% · e6 13,0% · c6 12,4% · d5 5,6% · d6 5,2% · g6 3,2% · Nf6 3,1% |

### Depois de d4

| Faixa | Partidas | Lances |
| --- | ---: | --- |
| abaixo de 1200 | 1.050.982 | d5 54,4% · e5 9,6% · Nf6 8,6% · e6 8,5% · d6 3,8% · c6 3,3% · Nc6 3,1% · g6 2,7% |
| 1200 a 1399 | 1.155.132 | d5 52,1% · Nf6 11,1% · e6 9,3% · e5 8,6% · g6 3,8% · c6 3,7% · d6 3,4% · c5 2,5% |
| 1400 a 1599 | 1.222.065 | d5 48,8% · Nf6 13,5% · e6 9,6% · e5 8,0% · g6 4,4% · c6 3,9% · d6 3,3% · c5 2,9% |
| 1600 a 1799 | 1.283.798 | d5 45,0% · Nf6 17,3% · e6 9,7% · e5 6,6% · g6 4,7% · c6 4,1% · d6 3,5% · c5 3,3% |
| 1800 a 1999 | 1.382.613 | d5 39,5% · Nf6 23,9% · e6 9,1% · e5 5,0% · g6 4,4% · c6 4,4% · c5 4,1% · d6 3,8% |
| 2000 a 2199 | 1.252.431 | Nf6 34,1% · d5 32,7% · e6 8,1% · c5 4,8% · d6 4,2% · c6 4,0% · g6 3,9% · e5 2,9% |
| 2200 ou mais | 534.205 | Nf6 45,7% · d5 28,7% · e6 6,0% · c5 4,1% · d6 4,0% · g6 3,5% · c6 2,5% · f5 2,3% |

### Depois de d4 d5 Bf4

| Faixa | Partidas | Lances |
| --- | ---: | --- |
| abaixo de 1200 | 141.707 | Nc6 38,0% · Nf6 19,4% · e6 14,0% · Bf5 13,0% · f6 3,2% · c5 2,5% · c6 2,4% · e5 1,2% |
| 1200 a 1399 | 156.667 | Nc6 32,3% · Nf6 22,2% · e6 16,1% · Bf5 15,4% · c5 4,0% · c6 2,8% · f6 1,9% · g6 0,9% |
| 1400 a 1599 | 139.175 | Nc6 25,8% · Nf6 24,9% · e6 17,6% · Bf5 16,8% · c5 5,0% · c6 3,6% · f6 1,2% · g6 1,0% |
| 1600 a 1799 | 118.034 | Nf6 28,5% · Nc6 18,9% · e6 18,6% · Bf5 16,4% · c5 6,1% · c6 5,7% · g6 1,3% · Bg4 1,1% |
| 1800 a 1999 | 95.426 | Nf6 32,2% · e6 19,2% · Bf5 14,3% · Nc6 12,3% · c6 8,5% · c5 8,1% · g6 1,1% · Bg4 1,0% |
| 2000 a 2199 | 56.301 | Nf6 36,5% · e6 17,9% · c5 13,2% · c6 12,2% · Bf5 9,8% · Nc6 6,3% · g6 0,8% · Bg4 0,7% |
| 2200 ou mais | 15.686 | Nf6 40,3% · c5 21,3% · e6 15,0% · c6 11,9% · Bf5 5,2% · Nc6 3,3% · g6 0,6% · e5 0,3% |

