# R14b + R12b: Aprender mais fundo, prova e medalhas

## O que foi feito
- R14b: cada variante desce até o lance mínimo do nível; relembrar do lance 1 antes do lance novo; um efeito para todo resultado; bolinhas claras no escuro.
- R12b: prova de até 12 posições por nível, medalha no trilho, no caminho e no resultado.

## Decisões
- Medalha lida junto dos lances treinados: treino `prova`, nível em `desde`, 80% de `pedidos`.
- O centro do disco nas imagens fica a 65,6% da altura, e não a 68%: linha, anel e disco usam o medido.
- O toque que segue depois de um erro é uma camada por cima: em volta do tabuleiro, o toque do lance errado já pulava a espera.
- Variantes por nível (respostas), iguais às do prompt: Caro-Kann 3, 5, 7, 14, 7 (14, 20, 26, 51, 35); London 4, 3, 5, 7, 9 (16, 5, 21, 24, 35); King's Indian 2, 1, 8, 7, 9 (8, 2, 29, 23, 29); Italian 5, 6, 9, 6, 10 (14, 10, 30, 33, 58); Siciliana 3, 6, 8, 9, 14 (14, 27, 23, 25, 55).
- Conta inteira, neste computador: Caro-Kann 15 ms, English 14, a pior (King's Pawn Game) 24.
- Montagem presa, sem fatias, por lance guardado: 1ª sugestão, até 6,5 ms; sempre desviando (1.741 lances), mediana 1,5 e pior 25 ms (Scotch, platina sem nada montado). No celular, não medido.

## Banco
Não muda (versão 4). `TipoDeTreino` ganha `prova` no fim.

## Casos de teste
- CT-230 · emulador · Caro-Kann nova em Aprender · latão até o lance 6, três variantes, medalha em cinza
- CT-231 · ambos · treinar variante que volta mais funda · do lance 1, e a faixa avisa no lance novo
- CT-232 · celular · errar e "Mostrar o lance" no relembrar · a seta mostra, segue, e o erro não conta
- CT-233 · ambos · terminar treino, repetição e Revisão do dia · parada com ✓, resultado subindo, anel enchendo
- CT-234 · ambos · completar o latão e passar na prova · medalha no trilho, bronze aberto
- CT-235 · celular · não passar, repetir os errados e fazer de novo · nada se perde, outro sorteio
- CT-236 · celular · abrir a Caro-Kann com o latão já completo · reabre só com os lances novos
- CT-237 · emulador · Aprender no escuro · peças pretas e medalhas bem visíveis
- No emulador: as capturas 162 a 169; mudam as 155 a 160 e as do fim do treino.

## O que os testes não cobrem
Os tempos e a fluidez no celular. Os cenários 154 a 169 passaram num ensaio no computador, sem imagens nem medir o tempo do emulador.

## Política e loja
Nada muda no que o app guarda, envia ou pede. Licença nova: as peças das medalhas são do cburnett (GPL-2 ou posterior), na tela de licenças.

## Post-mortem
- Custou mais: a descida com a montagem presa e os testes de tela que mudaram juntos.
- Evitaria: testar a prova na base pequena, em que nem toda variante fecha.
- Ajudou: ensaiar os cenários no computador.
