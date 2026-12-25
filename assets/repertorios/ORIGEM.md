# Origem dos repertórios prontos

- Oito cursos vêm do OpenRep, de mje07: https://github.com/mje07/openrep, commit `10aa162` (06/12/2026), pasta `content/courses`. Textos com a licença CC BY-SA 4.0 (https://creativecommons.org/licenses/by-sa/4.0/). As linhas foram conferidas pelo autor com o livro Chess Opening Theory, do Wikibooks (CC BY-SA 4.0).
- Dois cursos são do iCheckmate: `najdorf.pgn` e `french.pgn` (linhas e textos próprios).
- Todos os textos desta pasta, inclusive a tradução, os planos e os dois cursos próprios, têm a licença CC BY-SA 4.0. O código do app continua GPL-3.
- O OpenRep não participa do iCheckmate nem o recomenda.

## O que mudou em relação ao OpenRep
- Textos traduzidos para o português do Brasil, em tom neutro, e encurtados. O mesmo lance com textos diferentes em linhas diferentes ficou com um só.
- Sem setas, casas coloridas, testes, estudos narrados, vídeos e porcentagens de erros. O curso "Punish It!" ficou de fora.
- Planos acrescentados no fim das linhas, escritos para o iCheckmate. No PGN, o rei do adversário vai e volta enquanto o plano é jogado; o app troca essas idas e voltas por esperas.
- Trechos do original que não batiam com a posição foram corrigidos. Exemplos: Caro-Kann, Advance, 7… cxd4 (a troca não impede a cadeia com c3); London, 10. f4 (com o bispo em g3, a torre não chega a h3 por f3); Italian, 7… a5 (a casa que se abre é a7); Italian, 10. Bb5 (o cavalo de c6 não está cravado); Dragon, 10… Qc8 (as torres não ficam ligadas).

## Conferência (25/12/2026)
- Lances legais, sem avisos e com todos os planos convertidos, pelas regras de `lib/dominio/leitor_de_pgn.dart` e `lib/dominio/esperas_do_rei.dart` refeitas em Python.
- Lances da pessoa e planos conferidos com o Stockfish 18 Lite, profundidade 15.
- Os números de cada curso estão em `catalogo.json`, no campo `conferencia`, depois da troca pelos planos.

SHA-256:

```
873c1b236c8fc30e0a10a18401f00fbb2003353e0318f5be0f9a4d92b3c45925  italian.pgn
1bbf4a94734108aad20111e50521b122d2de2c3d162509a8a5128c205f373f77  queens-gambit.pgn
20da9a021965bd3d6dcfa6a69cb1e0c2d1dd6eec9f9c2fa29491b3f0f6777b39  london.pgn
46f1b5e80b2ba70c31063ae57576b3319cb3322c439e403d68e78c1b46850ae2  vienna.pgn
8004f9f86fada4e2ebe9aecb911e0af68f6a33a6a3d828358dab351eb328a7d3  najdorf.pgn
f6cb290d0e91a5ce2f2906e70209db4f6d608e4cfeaa59a674e1b0bcd304df17  french.pgn
2ae5d2742957e9155b667da1ceac618bbc9bfdd7a1ccdac5c03451e4f623fa09  scandinavian.pgn
f2189dea39b29d768d2b891d70e191e7acccb85e64647ffd2a36c7699bfbc98f  caro-kann.pgn
df99f5dbd2288f9ce909e007a3b172dc9966dc0d7881a1f583d9e83d9a79f88f  kings-indian.pgn
52b728acbc0cd8dd32b2ae6b31353353c0568299da263cf42e3c3a1b423d394e  sicilian-dragon.pgn
be09d8bc044038bde80c20432caccecf85bc4f074cfbf6ec2a9ef1a6a62d3e1c  catalogo.json
```
