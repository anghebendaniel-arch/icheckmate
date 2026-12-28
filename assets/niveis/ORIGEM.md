# Origem da tabela por rating

A tabela é feita por `ferramentas/niveis/`, no workflow "Níveis por rating", e publicada no branch `niveis-por-rating`. São somas por medida, ritmo e faixa de rating; nenhuma partida ou nome de jogador entra nela. Ela sai sob a GPL-3, a licença do iCheckmate (arquivo `LICENSE`).

| Fonte | O que entra | Licença |
| --- | --- | --- |
| [Partidas do Lichess](https://database.lichess.org/#standard_games) | quantos lances e partidas, de uma amostra sorteada num mês, entram em cada medida | CC0 1.0 (domínio público) |
| [Stockfish](https://stockfishchess.org), pelo pacote `multistockfish_light`, o mesmo do app | a avaliação de cada posição; o motor e a rede não são publicados | GPL-3 |

## Esta execução

- Partidas: https://database.lichess.org/standard/lichess_db_standard_rated_2026-11.pgn.zst, lidas até a parada "cota".
- Entradas: mes 2026-11, partidas_lidas 3000000, partidas_por_celula 1000.
- Motor: multistockfish_light 0.2.1.
- Rede: nn-61e7af4bb97d.nnue, SHA-256 `61e7af4bb97d51eeeb25d322916f86513b5cd3a827ce189c98c6e31946f99e5b`.
- Ferramenta: commit abd55ec3e6ca063e58ff4244fa364e962812430f.
- Feita em 28/12/2026 19:24 UTC.
- SHA-256 da tabela publicada: `f16b679e2a0106308cfb9b7bcac69a5ee5ad918e6a6e254b473456b2758be6eb`.

## O que mudou no app (C02b2, 28/12/2026)

A tabela mostrou que jogar com pouco tempo aumenta com o rating, e a ferramenta alisava essa medida como se diminuísse: as 8 faixas viravam um número só. O sentido foi corrigido em `MedidaDaPartida.relogio`, e só a coluna `alisada` das 16 linhas do relógio foi refeita, com a função `alisar` da ferramenta, a partir de `soma_x` e `soma_n`. Todo o resto é o arquivo publicado.

- SHA-256 da tabela daqui: `07b0708e3270a2b9c3dab370237f9c868a416791044998d7895f91d912fd15ec`.
