# Formato dos arquivos exportados do Chess Prep Pro

Conferido em 18/12/2026 com 4 exports reais do Daniel (repertório de brancas com e sem comentários, repertório de pretas em PGN e em texto). Os arquivos reais são privados e ficam no Project do chat; este repositório tem amostras sintéticas no mesmo formato em `test/amostras/chess_prep/`.

## O que o Chess Prep exporta
- **PGN** (`.pgn`): cabeçalho de 7 linhas e a árvore de lances numa linha só. **Texto** (`.txt`): só a árvore de lances, sem cabeçalho. A árvore é a mesma nos dois.
- Os dois saem **com ou sem comentários**, à escolha de quem exporta. Sem comentários, a árvore é idêntica à versão com comentários.
- Cabeçalho: `Event` = nome do repertório (pode ter acento, ex. "Índia do Rei"); `Site` = `Chess Prep Pro repertoire` (identifica a origem); `Date` = dia do export; `Round`, `White`, `Black` = `?`; `Result` = `*`. **Não há cabeçalho com a cor do repertório.**
- Codificação: PGN em UTF-8; texto em ASCII com fim de linha do Windows (CRLF).
- Variantes entre parênteses com espaço por dentro, aninhadas em vários níveis: `1. c4 e5 ( 1... c5 2. g3 ( 2. Nc3 ... ) ) 2. g3`.
- Comentários entre chaves, logo depois do lance a que se referem (de brancas ou de pretas), às vezes com espaço sobrando antes da chave: `e5 {teste de comentários }`. Depois de um comentário, o lance seguinte das pretas repete o número: `3. Bg2 {teste 2} 3... Be7`.
- Não há setas nem marcações de casa (`[%cal]`, `[%csl]`), nem NAGs (`$1`) ou `!?`.
- Lances especiais vistos: roque dos dois lados, promoção com xeque (inclusive subpromoção nas amostras: `fxg1=N+`), mate (`Qg7#`), desambiguação (`Nbd7`, `N6h5`, `Neg4`).

## Números dos exports reais (para dimensionar)
| Repertório | Lances | Linhas | Maior linha | Bifurcações do adversário | Bifurcações do próprio lado | Transposições entre ramos |
| --- | --- | --- | --- | --- | --- | --- |
| Brancas (Inglesa) | 646 | 68 | 37 meios-lances | 47 | 2 | 0 |
| Pretas (Índia do Rei) | 985 | 117 | 49 meios-lances | 85 | 4 | 67 |

A tabela conta a árvore do arquivo. Juntada pelo app (contada pelo chat em 22/12):
| Repertório | Posições | Posições com mais de um lance (brancas / pretas) | Posições com mais de um caminho | Avisos |
| --- | --- | --- | --- | --- |
| Inglesa | 646 | 2 / 47 | 0 | nenhum |
| Índia do Rei | 918 | 78 / 4 | 4 | nenhum |

## O que o importador precisa fazer
1. Ler PGN e texto puro, com variantes aninhadas sem limite de nível; aceitar CRLF e UTF-8 (com ou sem BOM).
2. Usar `Event` como nome do repertório; sem cabeçalho (texto), pedir o nome.
3. Sugerir a cor do repertório pelo lado que ramifica menos (o adversário ramifica muito mais) e pedir confirmação. Empate ou repertório sem bifurcação: perguntar.
4. Aceitar mais de um lance do próprio lado na mesma posição. No treino, vale qualquer um deles ou só o principal (o 1º), conforme opção.
5. Guardar por posição e juntar transposições: a mesma posição vinda de ordens de lances diferentes é um nó só (para não treinar duas vezes nem ter duas cópias para editar).
6. Ler comentários e exportar com ou sem eles.
7. Aceitar "lances de espera": no repertório de pretas real há cerca de 30 idas e voltas do rei branco (`Kh1`, `Kg1`, `Kh1`…) que só mostram o plano das pretas. São lances legais. Na importação, com a chave "Trocar esperas por planos" ligada, viram planos (R08b); desligada, entram como lances normais do adversário. Na exportação, os planos voltam a ser idas e voltas do rei.
8. Exportar no mesmo formato, para o arquivo voltar ao Chess Prep sem perda (a ser conferido pelo Daniel com um arquivo exportado pelo iCheckmate).

## Amostras sintéticas (`test/amostras/chess_prep/`) e resultados esperados
| Arquivo | Lances | Linhas | Maior linha | Cor esperada | Bifurcações (adversário / próprio) | Transposições | Comentários | O que cobre |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `amostra-italiana-brancas.pgn` | 88 | 7 | 25 | Brancas | 3 / 1 | 0 | 0 | roque grande das brancas, mate (`Nd5#`), lance alternativo das brancas (`3. d4`), desambiguação (`Nbxd2`, `Nce7`) |
| `amostra-italiana-brancas-comentarios.pgn` | 88 | 7 | 25 | Brancas | 3 / 1 | 0 | 3 | mesma árvore; comentário com acento e espaço sobrando; número repetido depois do comentário (`3... Bc5`) |
| `amostra-albin-pretas.pgn` | 57 | 7 | 20 | Pretas | 3 / 1 | 8 | 0 | subpromoção com xeque (`fxg1=N+`), roque grande das pretas, transposição (`4. g3 Nc6 5. Nf3` = `4. Nf3 Nc6 5. g3`), idas e voltas do rei (`Kh1`, `Kg1`) |
| `amostra-albin-pretas-texto.txt` | 57 | 7 | 20 | Pretas | 3 / 1 | 8 | 0 | mesma árvore, sem cabeçalho, com CRLF |
| `amostra-empate-com-avisos.pgn` (P01b) | 9 na árvore juntada | — | — | nenhuma (empate) | brancas 1, pretas 1 | 0 | 3 | sem sugestão de cor; lance que repete (`3... Nb8`) e 2º jogo fora da posição inicial, com aviso |

A tabela acima conta a árvore do arquivo (python-chess, sem juntar). A árvore do app, juntada por posição (P01a, `test/dominio/leitor_de_pgn_test.dart`), dá: Italiana, com e sem comentários, 88 lances, 88 posições sem a inicial e 0 posições com mais de um caminho; Albin, `.pgn` e `.txt`, 50 lances, 49 posições sem a inicial e 1 posição com mais de um caminho.

Nomes de abertura esperados no fim da linha principal (base do Lichess, `lichess-org/chess-openings`, 3.865 aberturas em 18/12/2026):
- Italiana: `C54 Italian Game: Classical Variation, Greco Gambit, Traditional Line` (36 posições com nome no repertório).
- Albin: `D09 Queen's Gambit Declined: Albin Countergambit, Fianchetto Variation, Be6 Line` (9 posições com nome).

As contagens acima foram feitas com a biblioteca python-chess 2.0.0: "lances" = nós da árvore; "linhas" = folhas; "maior linha" em meios-lances; "transposições" = posições (EPD) que aparecem em ramos diferentes.
