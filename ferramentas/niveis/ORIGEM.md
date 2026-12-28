# Origem da tabela por rating

A tabela é feita por `ferramentas/niveis/`, no workflow "Níveis por rating", e publicada no branch `niveis-por-rating`. São somas por medida, ritmo e faixa de rating; nenhuma partida ou nome de jogador entra nela. Ela sai sob a GPL-3, a licença do iCheckmate (arquivo `LICENSE`).

| Fonte | O que entra | Licença |
| --- | --- | --- |
| [Partidas do Lichess](https://database.lichess.org/#standard_games) | quantos lances e partidas, de uma amostra sorteada num mês, entram em cada medida | CC0 1.0 (domínio público) |
| [Stockfish](https://stockfishchess.org), pelo pacote `multistockfish_light`, o mesmo do app | a avaliação de cada posição; o motor e a rede não são publicados | GPL-3 |
