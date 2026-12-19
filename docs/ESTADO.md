# Estado do iCheckmate
Atualizado em 19/12/2026 por TEC-02c. Teto: 80 linhas. O que foi validado sai daqui; o histórico é o git e docs/sprints/.
Sprint que entrou numa versão enviada à loja sai de "No main, esperando validação" e vira uma linha em "Versões" (versão, build, IDs); a validação dela passa a ser o roteiro de fumaça daquela versão.

## Versões
- Nenhuma versão publicada. Uso próprio pelo APK de teste até o MVP ficar estável (decisão do Daniel, 18/12).

## Em andamento (no máximo 2)
| ID | O que é | Sessão aberta em | Mexe em |
| --- | --- | --- | --- |

## No main, esperando validação
| ID | Commit | Emulador | Fumaça no celular | Observação |
| --- | --- | --- | --- | --- |
| TEC-02 | 2e6211a | capturas 01-apk-aberto, 02-posicao-inicial, 03-italiana e 04-recomecar e o cenário stockfish_responde (CT-001 a CT-004), artefato capturas-emulador | instalar o APK da pré-release teste; jogar a Italiana e Recomeçar; instalar o próximo APK por cima | Conferida pelo chat em 18/12: build verde em 7 min (6,4 min do envio ao APK publicado; APK de teste 86 MB, commit 24648b1 na pré-release teste); no emulador, 01-apk-aberto salva e stockfish_responde verde; 02 a 04 falharam (binding preparado tarde) e o flutter drive parou até o limite de 40 min. Correção na TEC-02b; a TEC-02 sai daqui quando as capturas da TEC-02b passarem. |
| TEC-02b | 7729e39 | capturas 01-apk-aberto, 02-posicao-inicial, 03-italiana e 04-recomecar no branch capturas e no artefato capturas-emulador; stockfish_responde verde; flutter drive termina sozinho | nada muda no app | Conferida pelo chat em 19/12 (execução 50416011781): job build 5,1 min (antes 7,1), emulador 5,5 min (antes cancelado aos 40); --fatal-infos limpo; guardas e suíte em 2 partes verdes; branch capturas com 01-apk-aberto e 02-posicao-inicial conferidas; stockfish_responde verde; o cenário 03/04 falhou na captura (conversão desfeita no fim de cada teste). Correção na TEC-02c; TEC-02 e TEC-02b saem daqui quando 03 e 04 passarem. |
| TEC-02c | 5365861 | capturas 03-italiana e 04-recomecar (e 01, 02) no branch capturas | nada muda no app | Conferir que o cenário 03/04 passa e que as 4 capturas aparecem |

## Próximas, em ordem
| # | ID | O que é | Modelo / esforço | Não rodar junto de |
| --- | --- | --- | --- | --- |
| 1 | Bloco 1 do MVP | Repertório e aberturas (mockup antes) | a definir pelo chat | — |
Depois: Bloco 2 (PGN: importar o Chess Prep e exportar), Bloco 3 (treino: árvore toda ou ramo, velocidade 1x/2x/3x, dica), Bloco 4 (Stockfish: avaliação e 3 melhores lances). V2 e V3 no doc de escopo.

## Decisões do Daniel (18/12, briefing em https://claude.ai/artifact/S28L5mLGLJjJH5djz9UQnM)
- D1: código aberto, GPL-3, repositório público (Stockfish e os pacotes de xadrez do Lichess são GPL-3).
- D2: bancada de teste = emulador Android no Actions com capturas (dartchess e chessground não rodam na web).
- D3: MVP de 4 blocos; o resto em V2 e V3.
- D4: uso próprio primeiro; Play depois do MVP, na conta "Angheben Apps".
- D5: nome iCheckmate; pacote `app.icheckmate`, confirmado em 18/12 (não muda depois do 1º envio à Play).
- Siglas dos módulos dos IDs (18/12): R repertório, A aberturas, P PGN, T treino, E engine (Stockfish), C contas e nuvem, TEC técnica, POL política e loja, B bug, REV revisão independente.
- Arquivos reais do Chess Prep ficam no Project do chat (privados); o repositório tem amostras sintéticas.
- Flutter 3.50.3 no Actions, igual à sessão do Code (18/12): sem versão diferente entre a sessão e o build.

## Pendências fora do código (loja, política, GitHub)
- [ ] Antes do 1º envio à Play: e-mail de contato público, política de privacidade publicada e nome conferido na Play.
- [ ] TEC-03: gravar `aberturas_ultimo_erro` e mostrar no Diagnóstico (na TEC-02, a falha ao carregar a base só vai para o `FlutterError.reportError`).
- [ ] POL-01: a tela de licenças tem de listar dartchess, chessground, multistockfish (e light, chess, variant), material_ui, cupertino_ui e a base de aberturas do Lichess (CC0).

## Decisões em aberto (dependem do Daniel)
- Jeito próprio de anotar "plano" no repertório, no lugar dos lances de espera do rei (visto nos arquivos do Chess Prep, 18/12): avaliar no Bloco 1 ou 2.

## Ideias sem ID (passam pelo critério de entrada antes de virar sprint)
- APK de teste com 86 MB (Flutter 24 MB nas 2 arquiteturas; Stockfish 26 MB nos 3 sabores, contando armeabi-v7a, que o APK não usa; código sem encolher no modo profile). Avaliar depois do Bloco 4: tirar as bibliotecas armeabi-v7a e os sabores do Stockfish que o app não usar.

## Em stand by
- (nada)

## Travas de build
| Chave | Padrão | O que liga | O que exige na loja |
| --- | --- | --- | --- |
