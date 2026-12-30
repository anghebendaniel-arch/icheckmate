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

- Partidas comuns: 2026-11, lidas por 300 min 0 s até a parada "tempo"; até 5000000 por faixa.
- Transmissões: 2020-01 a 2026-11 (83 meses).
- Corte da base do app: 1 em 50000; o da completa: 1 em 300000.
- Ferramenta: commit 4bc6c6689899f4c499a31a0553c5eb9038fcceb4.
- Feita em 30/12/2026 05:30 UTC.

SHA-256:

```
b57ce1b7c7ca30856e51af7a9375eac37d45249f0a31cd7f703705dc7d41778e  base_de_lances.bin
0b289ce8988653901ea05a65c70a0fd5a5d7734954999b136a29fa6bbdbac9fe  base_completa.bin
```
