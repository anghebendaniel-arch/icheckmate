# Estado do iCheckmate
Atualizado em 19/12/2026 por R01+POL-01. Teto: 80 linhas. O que foi validado sai daqui; o histórico é o git e docs/sprints/.
Sprint que entrou numa versão enviada à loja sai de "No main, esperando validação" e vira uma linha em "Versões" (versão, build, IDs); a validação dela passa a ser o roteiro de fumaça daquela versão.

## Versões
- Nenhuma versão publicada. Uso próprio pelo APK de teste até o MVP ficar estável (decisão do Daniel, 18/12).

## Em andamento (no máximo 2)
| ID | O que é | Sessão aberta em | Mexe em |
| --- | --- | --- | --- |

## No main, esperando validação
| ID | Commit | Emulador | Fumaça no celular | Observação |
| --- | --- | --- | --- | --- |
| R01+POL-01 | 31339dc | capturas 01-apk-aberto (Meus treinos vazio), 02 a 04 (Tabuleiro livre), 05-novo-repertorio, 06-meus-treinos, 07-filtro-pretas-escuro, 08-menu-do-cartao, 09-lixeira-desfazer, 10-configuracoes e 11-licencas; banco_real_abre e stockfish_responde verdes (CT-005 a CT-012) | instalar o APK por cima do anterior; criar, editar, pesquisar, filtrar, mover para a lixeira e desfazer; fechar e abrir o app e ver os repertórios; Configurações → Licenças | Banco criado (versão 1, tabela repertorios). Conferir no "Medir o APK" o tamanho com o SQLite e as bibliotecas nativas novas (sqlite3, jni). Conferida pelo chat em 19/12 (execução 50517276851): build verde em 5 min (61 testes); emulador 7,4 min, 9 de 10 cenários verdes, banco_real_abre verde; capturas 01 a 10 conferem com o mockup, salvo os campos do diálogo sem contorno; 11-licencas sem pacotes (o binding de teste não registra licenças). Correções na R01b. |

## Próximas, em ordem
| # | ID | O que é | Modelo / esforço | Não rodar junto de |
| --- | --- | --- | --- | --- |
| 1 | R02 + R03 + A01 | Estudo do repertório (mapear lances, capa); 1ª migração do banco | a definir pelo chat | — |
| 2 | R06 | Lixeira de 30 dias em Configurações | a definir pelo chat | — |
| 3 | A03 | Tabuleiro livre completo | a definir pelo chat | — |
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
- 19/12: nome de repertório pode repetir; lance novo grava na hora, com Desfazer; sem principal/alternativo (a ordem de gravação fica só para o PGN; a T05 saiu do escopo); nome da abertura em 2 linhas acima do tabuleiro; Descrição no repertório; tela inicial "Meus treinos" com mini tabuleiro; barra de baixo Meus treinos · Tabuleiro livre · Configurações; Tabuleiro livre (A03) com análise do Stockfish no Bloco 4; Lixeira de 30 dias (R06) em Configurações; mockup do Bloco 1 aprovado (claude/mockup-R01.html, no Project do chat).

## Pendências fora do código (loja, política, GitHub)
- [ ] Antes do 1º envio à Play: e-mail de contato público, política de privacidade publicada e nome conferido na Play.
- [ ] TEC-03: gravar `aberturas_ultimo_erro` e `banco_ultimo_erro` e mostrar no Diagnóstico (hoje a falha ao carregar a base e ao abrir ou gravar no banco só vai para o `FlutterError.reportError`).
- [ ] R02: copiar o banco antes da 1ª migração, como no iCan (P07c).

## Decisões em aberto (dependem do Daniel)
- Jeito próprio de anotar "plano" no repertório, no lugar dos lances de espera do rei (visto nos arquivos do Chess Prep, 18/12): avaliar no Bloco 1 ou 2.

## Ideias sem ID (passam pelo critério de entrada antes de virar sprint)
- APK de teste com 86 MB (Flutter 24 MB nas 2 arquiteturas; Stockfish 26 MB nos 3 sabores, contando armeabi-v7a, que o APK não usa; código sem encolher no modo profile). Avaliar depois do Bloco 4: tirar as bibliotecas armeabi-v7a e os sabores do Stockfish que o app não usar.
- O APK de teste foi de 86 para 97,3 MB na R01 + POL-01 (entraram sqlite3, jni e path_provider); ver as bibliotecas nativas no resumo da etapa Medir o APK.

## Em stand by
- (nada)

## Travas de build
| Chave | Padrão | O que liga | O que exige na loja |
| --- | --- | --- | --- |
