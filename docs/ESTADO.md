# Estado do iCheckmate
Atualizado em 18/12/2026 por TEC-01. Teto: 80 linhas. O que foi validado sai daqui; o histórico é o git e docs/sprints/.
Sprint que entrou numa versão enviada à loja sai de "No main, esperando validação" e vira uma linha em "Versões" (versão, build, IDs); a validação dela passa a ser o roteiro de fumaça daquela versão.

## Versões
- Nenhuma versão publicada. Uso próprio pelo APK de teste até o MVP ficar estável (decisão do Daniel, 18/12).

## Em andamento (no máximo 2)
| ID | O que é | Sessão aberta em | Mexe em |
| --- | --- | --- | --- |

## No main, esperando validação
| ID | Commit | Emulador | Fumaça no celular | Observação |
| --- | --- | --- | --- | --- |
| TEC-01 | (este envio) | não se aplica (só documentação) | não se aplica | Conferir no GitHub: CLAUDE.md, docs/, test/amostras/chess_prep/ e .claude/ no lugar; modelos-do-processo/ apagada |

## Próximas, em ordem
| # | ID | O que é | Modelo / esforço | Não rodar junto de |
| --- | --- | --- | --- | --- |
| 1 | TEC-02 | Esqueleto do app (Flutter, dartchess, chessground, multistockfish), workflow com APK de teste e job de emulador com capturas | Opus / Alto | qualquer outra |
| 2 | Bloco 1 do MVP | Repertório e aberturas (mockup antes) | a definir pelo chat | — |
Depois: Bloco 2 (PGN: importar o Chess Prep e exportar), Bloco 3 (treino: árvore toda ou ramo, velocidade 1x/2x/3x, dica), Bloco 4 (Stockfish: avaliação e 3 melhores lances). V2 e V3 no doc de escopo.

## Decisões do Daniel (18/12, briefing em https://claude.ai/artifact/S28L5mLGLJjJH5djz9UQnM)
- D1: código aberto, GPL-3, repositório público (Stockfish e os pacotes de xadrez do Lichess são GPL-3).
- D2: bancada de teste = emulador Android no Actions com capturas (dartchess e chessground não rodam na web).
- D3: MVP de 4 blocos; o resto em V2 e V3.
- D4: uso próprio primeiro; Play depois do MVP, na conta "Angheben Apps".
- D5: nome iCheckmate; pacote `app.icheckmate`, confirmado em 18/12 (não muda depois do 1º envio à Play).
- Siglas dos módulos dos IDs (18/12): R repertório, A aberturas, P PGN, T treino, E engine (Stockfish), C contas e nuvem, TEC técnica, POL política e loja, B bug, REV revisão independente.
- Arquivos reais do Chess Prep ficam no Project do chat (privados); o repositório tem amostras sintéticas.

## Pendências fora do código (loja, política, GitHub)
- [ ] Antes do 1º envio à Play: e-mail de contato público, política de privacidade publicada e nome conferido na Play.

## Decisões em aberto (dependem do Daniel)
- Jeito próprio de anotar "plano" no repertório, no lugar dos lances de espera do rei (visto nos arquivos do Chess Prep, 18/12): avaliar no Bloco 1 ou 2.

## Ideias sem ID (passam pelo critério de entrada antes de virar sprint)
- (nenhuma)

## Em stand by
- (nada)

## Travas de build
| Chave | Padrão | O que liga | O que exige na loja |
| --- | --- | --- | --- |
