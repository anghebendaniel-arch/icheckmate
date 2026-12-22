# P01a · Leitor de PGN

## O que foi feito
- `lib/dominio/leitor_de_pgn.dart` (Dart puro): `lerPgn(texto)` e `lerPgnDosBytes(bytes)` (UTF-8, senão Latin-1; sem BOM; CRLF = LF) devolvem `PgnLido` (nome, `LanceLido` na ordem do texto, posições, cor sugerida, bifurcações por cor, posições com mais de um caminho, `AvisoDoPgn`) ou lançam `ErroDePgn` (`lanceIlegal`, `semLances`, com jogo e lance numerado).
- `lib/dominio/conferencia_do_pgn.dart`: confere o texto de lances palavra a palavra antes do dartchess, que pula sem avisar o que não tem forma de lance (`3. Cf3` viraria `f3`).
- `lib/dominio/arvore.dart`: `normalizarLance(Position, Move)` sai de `oQueAconteceAoJogar` (lance legal, promoção sem peça, roque com o rei na casa final, SAN e chave de destino); o estudo e o leitor usam a mesma função. `arvore_test` sem mudança.
- Regra da cor sugerida (P02) como regra de domínio. Nada muda na tela.

## Decisões
- Percurso com pilha explícita, na ordem do texto: o lance principal, cada variante inteira, depois a continuação. Mapas por chave (lances que saem, por uci; quantos chegam); a busca do "repete" só roda quando o destino de um lance novo já existe.
- Plano aprovado: comentário de lance que repete fica de fora, com aviso `comentarioIgnorado`; nome = 1º Event válido do arquivo, mesmo de jogo que ficou de fora; `Variant` que não é xadrez = `posicaoInicialDiferente`; comentário que só tinha comandos não gera aviso; número do lance = meio-lance no texto.
- Conferência (pedido do Daniel): só o texto de lances (fora do cabeçalho, das chaves e das linhas com `;` ou `%`); vale número de lance (`3.`, `3...`, `1.e4`, `1...e5`), sinais grudados, NAG, resultado e parênteses grudados.
- O erro do lance ilegal mostra o texto do arquivo (`5. bxa8`); os avisos, o SAN padrão.
- `ErroDePgn` mora na conferência e sai pelo leitor (`export`).

## Banco
Não muda (versão 2).

## Casos de teste
Nenhum CT: sprint sem tela. A prova são os 28 testes de `test/dominio/leitor_de_pgn_test.dart` (parte 1): as 4 amostras com os números da árvore juntada (Italiana 88/88/0, bifurcações 1 e 3, Brancas; Albin 50/49/1, bifurcações 3 e 1, Pretas), a mesma árvore entre .pgn e .txt e com e sem comentários, a transposição da Albin, os casos de borda, a conferência e o custo (3.000 lances em 6 jogos com variantes de 250 níveis).
No emulador: nada novo.

## O que os testes não cobrem
- Arquivos reais do Chess Prep (ficam fora do repositório): a P01b confere com eles no celular.
- Variantes com mais de 250 níveis: o percurso não usa recursão, mas o teste não passa disso.
- Jogo com cabeçalho e sem linha em branco antes do próximo: a numeração dos jogos segue o dartchess, e a da conferência pode diferir.

## Post-mortem
- O que custou mais: o gerador do teste de custo (o sorteio travava em xeque e repetia posições).
- Expectativas erradas no 1º rascunho (lances juntados contados duas vezes).
- Evitaria: contar à mão os lances juntados na amostra antes de escrever o teste.
