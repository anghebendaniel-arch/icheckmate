# A03 + R02d + R07: Tabuleiro livre completo, ajustes do estudo e bifurcações

Junção pedida pelo Daniel para economizar execuções do Actions; as três partes mexem nos mesmos componentes.

## A03 · Tabuleiro livre completo
### O que foi feito
- `LinhaJogada` guarda lances, SAN e o índice da posição mostrada; voltar, avançar, início, fim e ir para i; `jogar` vale da posição mostrada (mesmo lance avança, outro corta).
- Tela: nome em 2 linhas, tabuleiro, 5 botões do estudo e painel só com as fichas; "Recomeçar" saiu. Fichas num widget próprio (lib/telas/fichas_da_linha.dart), usado pelas duas telas.
### Decisões
- Botão sem efeito apagado: a tela compara a linha de destino com a atual (as operações devolvem a mesma linha quando nada muda).
- Mesmo lance comparado depois de normalizar o roque (e1h1 = e1g1).
- Texto `recomecar` saiu do .arb.

## R02d · ajustes do estudo
- "↔" virou o ícone swap_horiz de 14 dp; o texto do .arb perdeu o "↔ ".
- Coluna do lance com mínimo de 58 dp, cresce com o lance, 8 dp até o nome.

## R07 · bifurcações
- `bifurcacaoAnterior` e `proximaBifurcacao` na `LinhaDoEstudo` (nulas sem bifurcação; a mostrada não conta; a próxima não repete posição).
- `NavegacaoDoEstudo` com `comBifurcacoes`: 7 botões de 46 dp no estudo, 5 de 50 dp no Tabuleiro livre. As duas ações passam por `_seLivre`. estudo.dart não mudou (397 linhas).

## Banco
Não muda (versão 2).

## Casos de teste
CT-025 · ambos · Tabuleiro livre: 1. e4 e5 2. Nf3 Nc6 3. Bc4 · "C50 Italian Game", fichas até "3. Bc4", a última destacada
CT-026 · ambos · daí ◀ ◀ · "C40 King's Knight Opening", ficha "2. Nf3" destacada, ▶ e ⏭ ligados
CT-027 · ambos · daí jogar 2… d6 · "C41 Philidor Defense"; a linha antiga some
CT-028 · ambos · ⇅ · pretas embaixo; ⇅ de novo volta
CT-029 · celular · tocar na ficha "1. e4"; trocar para Meus treinos e voltar · vai para a posição depois de 1. e4; a linha, a posição e o lado continuam
CT-030 · ambos · estudo da Caro-Kann depois de 3. Nc3 (o "↔") e 3… dxe4 nos lances guardados · ícone cinza no lugar do emoji; "3… dxe4" separado do nome
CT-031 · ambos · estudo da Caro-Kann em 5. Nxf6+, tocar « · vai para depois de 1… c6, com 2. d4 e 2. Nc3; « apagado
CT-032 · ambos · daí tocar » · volta a 5. Nxf6+ pelo 1º ramo, com 5… exf6 e 5… gxf6; » apagado
No emulador: 02, 03, 04-lance-anterior, 19-outra-linha e 20-virado mostram o Tabuleiro livre novo; 16 e 17, os ajustes do estudo; 21-bifurcacao-escuro, a bifurcação anterior.

## O que os testes não cobrem
- Aparência do ícone e da coluna do lance (só nas capturas 16 e 17).
- Trocar de aba mantendo o lado e a posição mostrada (o teste da tela principal confere só a linha).

## Post-mortem
- Custou mais: montar os auxiliares dos testes de tela (nome em 2 linhas, ficha destacada, botão ligado).
- Conflito de `File` entre dart:io e dartchess no teste custou uma rodada.
- Evitaria: auxiliares de chave/texto num arquivo comum de teste.
