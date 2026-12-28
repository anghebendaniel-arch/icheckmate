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
- SHA-256 da tabela: `f16b679e2a0106308cfb9b7bcac69a5ee5ad918e6a6e254b473456b2758be6eb`.
