# R14d: capturas do emulador e cenário 103

## O que foi feito
- O cenário `103-popular-nao-e-teoria` espera a ordem da R14c: e7e6, c7c5, g8f6 e b8c6. Mede só depois de os quatro "+" acenderem, o que só acontece com a ordem decidida.
- As capturas viajam em base64, pelo nome, em `reportData['capturas']`; a lista de bytes do integration_test é esvaziada a cada foto.
- O driver as grava no fim também com um cenário falho (`writeResponseOnFailure: true`). A que não decodifica ou não grava é dita pelo nome, as outras saem, e o driver termina com erro.
- Guarda nova: `takeScreenshot` só aparece em `capturar`.

## Decisões
- A ida e a volta da captura ficam em `test_driver/capturas.dart`, em Dart puro, que os dois lados usam: é só da bancada, não entra em `lib/`.
- Nenhum outro cenário confere a ordem das sugestões (procurado com grep).
- Correção sozinha, sem esperar a próxima sprint: sem as capturas, a R14c e a R12c não têm conferência.

## Banco
Não muda (versão 4).

## Casos de teste
- Nenhum CT novo. A conferência é a execução do Actions: job `emulador` verde e as capturas no branch, da 01 à 173.
- No emulador: 103 na ordem nova; 170 a 173 e as que a R14c+R12c mudou, que a execução 52891350615 perdeu.

## O que os testes não cobrem
O 103, o cenário 99 a 105 e a gravação das capturas passaram num ensaio no computador, com a foto falsa. O `flutter drive` de verdade, a memória do app com todas as capturas e a gravação com um cenário falho só se veem no Actions.

## Post-mortem
- Custou mais: nada fora do previsto.
- Evitaria: mudar uma ordem na tela sem procurar os cenários que a medem; a suíte não os roda.
- Ajudou: o ensaio do cenário no computador.
