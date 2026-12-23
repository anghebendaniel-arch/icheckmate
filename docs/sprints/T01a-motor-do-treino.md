# T01a · Motor do treino

## O que foi feito
- `lib/dominio/treino.dart` (Dart puro): `SessaoDeTreino` (árvore, cor, começo, alvos, sorteio), com `vez` (`VezDoApp`, `SuaVez`, `FimDaLinha`, `FimDoTreino`), `jogarDoApp`, `responder`, `dica`, `verResposta`, `proximaLinha` e o placar; `ResultadoDoLance` e `LanceTreinado`.
- `lib/dominio/pendentes_do_treino.dart`: o que falta pedir e, por posição, quantas saídas ainda levam a um pendente.
- `test/apoio/arvore_do_pgn.dart`: `arvoreDoPgn`, `muitasTransposicoes` e `pgnDe3000Lances`, tirados dos testes do escritor e do leitor, sem mudar expectativa.
- Nada muda na tela.

## Decisões
- Contador de saídas no lugar da busca repetida: uma saída conta uma vez, se está pendente ou se o destino ainda tem saída aberta. Ao zerar uma posição, desconta nas anteriores só o que não está pendente. Só entram as posições que se alcançam do começo.
- Os lances que voltam (círculo) são marcados uma vez, na ordem de gravação, e não na sorteada. A linha só acaba num deles se ele foi jogado na sessão: o último lance do começo também pode ser um.
- `FimDaLinha` traz os meios-lances da próxima (0 = posição inicial).
- Dica, erro e depois resposta = `comDica`. `jogadoNoLugar` é guardado em qualquer resultado.
- `totalDeLinhas` joga o resto numa cópia dos contadores, no começo e quando a pessoa escolhe um pendente que não é o 1º.

## Banco
Não muda (versão 3).

## Casos de teste
Nenhum CT: sprint sem tela. A prova são os 32 testes de `test/dominio/treino_test.dart` (parte 1). Todos os números do protótipo do chat bateram: Italiana 45 lances e 7 linhas; Albin 25 e 7; os dois começos no meio; 2 alvos; 50 lances e 25 linhas nos 65.536 caminhos; 200 sementes; o círculo, também com o começo dentro dele. As saídas abertas são comparadas, a cada resposta, com uma busca simples. Custo com 3.000 lances: 0,17 s (sempre o 1º), 0,37 s (sempre o último) e 0,01 s (10 alvos).
No emulador: nada novo.

## O que os testes não cobrem
- Repertórios reais do Daniel e o tempo no celular (medido só na sessão).
- Árvore com mais de um círculo: o app não grava nenhum.
- A sessão com a árvore mudando no meio: fica fora por decisão; a T01b não pode deixar editar durante o treino.

## Post-mortem
- O que custou mais: a árvore do círculo montada à mão e a conferência independente das saídas.
- O protótipo do chat com números prontos poupou idas e voltas: tudo bateu na 1ª execução.
- Evitaria: o 1º teste do começo cortado comparava o código com ele mesmo; foi refeito com lances fixos.
