# Origem da base de lances

A base é feita por `ferramentas/base_de_lances/`, no workflow "Base de lances", e publicada no branch `base-de-lances`. São contagens de lances por posição; nenhuma partida, nome de jogador ou comentário entra nela. Ela sai sob a GPL-3, a licença do iCheckmate (arquivo `LICENSE`).

| Fonte | O que entra | Licença |
| --- | --- | --- |
| [Partidas do Lichess](https://database.lichess.org/#standard_games) | quantas partidas, em cada faixa de rating, passaram por cada posição e lance, num mês | CC0 1.0 (domínio público) |
| [Transmissões do Lichess](https://database.lichess.org/#broadcasts) | quantas partidas de mestres (os dois com 2200 ou mais) passaram por cada posição, de 2020-01 até o mês | CC BY-SA 4.0 |
| [scid.eco, do Scid](https://github.com/benini/scid/blob/4a0d935680980ef135db089d7292bac18f76b1ca/scid.eco) | quais posições estão na lista de aberturas | GPL (sem número de versão) |
| Base de aberturas do Lichess (`assets/aberturas/ORIGEM.md`) | quais posições estão na lista de aberturas | CC0 1.0 |

Créditos:

- Transmissões: Lichess (https://lichess.org/broadcast), [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/deed.pt-br). As partidas foram transformadas em contagens. A CC BY-SA 4.0 permite levar a adaptação para a GPL-3 ([compatibilidade](https://creativecommons.org/compatiblelicenses/)).
- Scid: Copyright (C) 1999-2003 Shane Hudson. O arquivo é baixado do commit `4a0d935680980ef135db089d7292bac18f76b1ca`, com SHA-256 `acd73837668a0791aa4d1b174fdfe8b19efa361ac2437b45735b397b0e20c4a7`, e não fica no repositório.

## Esta execução

- Partidas comuns: 2026-11, lidas até a parada "tempo"; até 5000000 por faixa.
- Transmissões: 2020-01 a 2026-11 (83 meses).
- Corte da base do app (este arquivo): 1 em 50000, com 185.340 posições, 590.306 lances e 5.733.741 bytes, feito do `base_completa.bin` do branch `base-de-lances` com `dart run ferramentas/base_de_lances/gerar.dart cortar --de=base_completa.bin --para=base_de_lances.bin --corte=50000`; o da completa: 1 em 300000.
- Ferramenta: commit ea5eb01b11d5835449b8acae9a93d59851436f14.
- Feita em 27/12/2026 02:40 UTC.

SHA-256:

```
52f581cb3ebb40d1ba877e99b9959a336510b19fb6b6082b26067e7daffa2b79  base_de_lances.bin
1883d7e21f830f0b077b03620f039aac502a095c3cccebbfa9256ae368ac69fd  base_completa.bin (só no branch `base-de-lances`)
```
