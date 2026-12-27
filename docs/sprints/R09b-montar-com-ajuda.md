# R09b: Montar o repertório com ajuda (telas)

## O que foi feito
"Montar com ajuda" no "Criar": lista de aberturas, rating dos adversários (uma vez), perguntas em 3 etapas com sugestões conferidas pelo Stockfish, troca de lance e fim da etapa. A base de lances entra no app (1 em 50.000; 5,73 MB, 4,46 comprimida).

## Decisões
- A fila é recalculada da árvore gravada a cada lance; nada da montagem vai ao banco.
- Lances até o fim das etapas (1400 a 1699, medido): Caro-Kann 14/30/65, London 11/24/45, Italian 15/40/69, King's Indian 7/25/50.
- Conta por lance na etapa 3 (nesta sessão): mediana até 1,1 ms, pior 8 ms; a 1ª, até 90 ms, depois da tela desenhada.
- Lance já guardado não sai da lista, mesmo reprovado.
- Com dois guardados, a troca vale para o último.
- Sem o Stockfish, lance jogado no tabuleiro é gravado sem conferência.
- Deitado, as sugestões ficam ao lado do tabuleiro.

## Banco
Não muda (versão 4). `gravacao_da_montagem.dart`: guardar e trocar, cada um numa transação.

## Casos de teste
- CT-147 · ambos · Criar, "Montar com ajuda", pretas, Caro-Kann Defense · 1ª vez pergunta o rating; depois, vai direto
- CT-148 · ambos · "+" da 1ª sugestão · grava, o adversário responde e vem a próxima pergunta
- CT-149 · emulador · até 1400, Queen's Pawn Game, 2. Bf4 · 2… Nc6 com pessoas, sem livrinho, depois da teoria
- CT-150 · ambos · jogar um lance ruim · selo da perda; "Escolher outro" não grava
- CT-151 · ambos · "Voltar", outro lance, "Guardar os dois" · o estudo mostra os dois
- CT-152 · ambos · "Voltar", outro lance, "Trocar por …" · o antigo e o que vinha depois somem
- CT-153 · ambos · ir ao fim da etapa 1 · "Etapa 1 pronta" com a conta certa; "Continuar" abre a 2
- CT-154 · celular · montar a etapa 1 inteira · avaliações sem travar; anote o tempo por lance
- No emulador: capturas 99 a 106 novas, avaliações do motor falso; 10 mudada (seção nova). CT-152 sem captura.

## O que os testes não cobrem
O tempo no celular (CT-154) e o Stockfish nativo (`montar_de_verdade`, só no Actions). Os cenários 99 a 106 foram ensaiados aqui, sem as imagens.

## Política e loja
Nada sai do aparelho, nenhuma permissão. Guarda o rating dos adversários (política de 27/12). Licenças novas: partidas do Lichess (CC0), transmissões (CC BY-SA 4.0), lista do Scid (GPL).

## Post-mortem
- Custou mais: a tela da montagem com o motor ainda calculando.
- Evitaria: tocar no "+" num cenário sem esperar ele acender; o ensaio local pegou.
- Ajudou: a fila em Dart puro, testada com a base de verdade.
