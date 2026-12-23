# Estado do iCheckmate
Atualizado em 23/12/2026 por P05. Teto: 80 linhas. O que foi validado sai daqui; o histórico é o git e docs/sprints/.
Sprint que entrou numa versão enviada à loja sai de "No main, esperando validação" e vira uma linha em "Versões" (versão, build, IDs); a validação dela passa a ser o roteiro de fumaça daquela versão.

## Versões
- Nenhuma versão publicada. Uso próprio pelo APK de teste até o MVP ficar estável (decisão do Daniel, 18/12).

## Em andamento (no máximo 2)
| ID | O que é | Sessão aberta em | Mexe em |
| --- | --- | --- | --- |

## No main, esperando validação
| ID | Commit | Emulador | Fumaça no celular | Observação |
| --- | --- | --- | --- | --- |
| R01+POL-01 | 31339dc | capturas 01-apk-aberto (Meus treinos vazio), 02 a 04 (Tabuleiro livre), 05-novo-repertorio, 06-meus-treinos, 07-filtro-pretas-escuro, 08-menu-do-cartao, 09-lixeira-desfazer, 10-configuracoes e 11-licencas; banco_real_abre e stockfish_responde verdes (CT-005 a CT-012) | instalar o APK por cima do anterior; criar, editar, pesquisar, filtrar, mover para a lixeira e desfazer; fechar e abrir o app e ver os repertórios; Configurações → Licenças; 22/12: no Tabuleiro livre, promoção, en passant e roque funcionam (Daniel) | Conferida pelo chat em 19/12. R01b (a2a781d, dd1d6bc): execução 50523716208 verde (build 5 min; emulador 7,7 min, 10 de 10 cenários); capturas 05 com os campos com contorno e 11 com a tela de licenças; a rolagem achou chessground, dartchess, drift e multistockfish. Revisão independente REV-R01 em 20/12: nada que bloqueie; correções na R01c. Falta a fumaça no celular. |
| R01c | 985a6da | nenhuma captura nova | repertório com emojis no nome; mover duas vezes; tocar fora do diálogo enquanto grava | Conferida pelo chat em 20/12: execução 50634262374 verde (build 6,7 min, 72 testes; emulador 7,5 min, 10 de 10). |
| R02a | 1350c77 | nenhuma captura nova; banco_real_abre grava 1.e4 e5, reabre e lê igual, confere o caminho do banco e a cascata (CT-013, CT-014) | instalar por cima da R01c: os repertórios ativos e os da lixeira continuam iguais | Conferida pelo chat em 20/12: execução 50661738018 verde (build 6,5 min, 126 testes, APK 97,4 MB; emulador 6,4 min, 10 de 10). Revisão independente REV-R02a em 20/12: nada que bloqueie; correções na R02c. |
| R02c | a8dae47 | igual à R02a; nenhuma captura nova | instalar por cima da R02a: os repertórios ativos e os da lixeira continuam iguais | Correções da REV-R02a: migração numa transação com a versão, desfazer do ramo só sem mudança depois, promoção sem peça ilegal, cópia trocada por rename, resumos agrupados. Nada muda na tela. Conferida pelo chat em 20/12: execução 50671600402 verde (build 4,5 min, 132 testes, APK 97,5 MB; emulador 7,1 min, 10 de 10). |
| R02b+R03+A01 | 3bec63e | capturas 12-meus-treinos-capas a 18-lance-repete; 05/06 voltam com ← do estudo (CT-015 a CT-021) | instalar por cima da R02c; CT-022 (criar, promoção, fechar e abrir) | Estudo do repertório, "↔", nome em 2 linhas e cartão com capa. Banco não muda (versão 2). Conferida pelo chat em 22/12: execução 50708382296 verde (build 7,8 min, 160 testes, APK 97,9 MB; emulador 6,7 min, 14 de 14); capturas 12 a 18 conferidas com o mockup. Ajustes na R02d. |
| POL-02 | 37ba4e9 | nenhuma captura nova; o chat confere os PNG gerados | CT-023 (APK de teste com o ícone azul) e CT-024 (ícones temáticos no Android 13+) | Ícone do app. Conferida pelo chat em 22/12: execução 51058220984 verde (build 5,7 min, 165 testes, APK 98,1 MB; emulador 7,3 min, 14 de 14); PNG conferidos com o mockup. Falta CT-023 e CT-024 no celular. |
| A03+R02d+R07 | 99d1159 | capturas 02-posicao-inicial, 03-italiana, 04-lance-anterior, 19-outra-linha e 20-virado (Tabuleiro livre novo); 16 e 17 com os ajustes da R02d; 21-bifurcacao-escuro (CT-025 a CT-028, CT-030 a CT-032) | CT-029 (ficha, trocar de aba e voltar); conferir no celular CT-025 a CT-032; 22/12: instalado por cima, repertório com 20 posições intacto (Daniel) | Tabuleiro livre com nome em 2 linhas, 5 botões e fichas, sem "Recomeçar"; "↔" virou ícone e a coluna do lance cresce; « e » no estudo. Junção a pedido do Daniel para economizar execuções do Actions; mesmos componentes. Banco não muda (versão 2). Conferida pelo chat em 22/12: execução 51085592425 verde na 2ª tentativa (a 1ª falhou por erro 429 do Maven Central; build 7,4 min, 180 testes, APK 98,1 MB; emulador 7,4 min, 14 de 14); capturas 02, 03, 04, 16, 17, 19, 20 e 21 conferidas com o mockup. Falta CT-029 no celular. |
| TEC-03+TEC-06 | 9f6373e | capturas 10-configuracoes (seção Ajuda), 22-diagnostico-sem-erros, 23-diagnostico-com-erro-escuro e 24-banco-mais-novo (CT-033, CT-034, CT-036, CT-037); 2ª execução sem baixar NDK nem pacotes do Gradle (CT-038) | CT-035 (Copiar tudo e colar numa conversa); CT-033 no celular | Diagnóstico com o último erro de cada área (fora do banco, sem nomes de repertórios) e "Atualize o iCheckmate" para banco de versão maior; cache do Gradle por job com o pubspec.lock na chave, NDK e CMake em cache. Junção a pedido do Daniel para economizar execuções do Actions. Banco não muda (versão 2). Conferida pelo chat em 22/12: execução 51127242031 verde (build 7,1 min, 220 testes, APK 98,3 MB; emulador 8,8 min, 17 de 17); capturas 10, 22, 23 e 24 conferidas com o mockup. A 1ª execução criou os caches; 2ª execução (51154189745): caches restaurados, sem baixar o NDK (CT-038 ok). |
| P01a | e278527 | nada novo; os cenários atuais continuam passando | nada muda na tela | Leitor de PGN em Dart puro (Chess Prep e outros), sem tela e sem banco: árvore juntada por posição, cor sugerida (regra da P02), avisos e erros com o lance numerado; conferência do texto de lances ("3. Cf3" é erro). Banco não muda (versão 2). A prova são os testes de domínio (test/dominio/leitor_de_pgn_test.dart). Conferida pelo chat em 22/12: execução 51154189745 verde na 1ª tentativa (build 6,7 min, 248 testes, APK 98,3 MB; emulador 6,2 min, 17 de 17); telas iguais às da execução anterior. |
| P03 | f294db0 | capturas novas 25-comentario-janela, 26-comentario-no-estudo, 27-comentario-no-menu e 28-comentario-comprido-escuro; 22 e 23 com "Versão 3"; 13 a 18 e 21 com o ícone novo; banco_real_abre grava um comentário (CT-039 a CT-044) | CT-045: instalar por cima da versão anterior, repertórios e posições iguais; comentar, fechar e abrir | Comentário por lance no estudo: ler, escrever, editar e apagar. Banco versão 3 (coluna `comentario` em `lances`), com cópia antes de migrar. Depois de instalar, um APK anterior não abre o banco. O teclado não encolhe mais o tabuleiro atrás das janelas do estudo. Conferida pelo chat em 22/12: execução 51170676020 verde na 1ª tentativa (build 5,6 min, 274 testes, APK 98,3 MB; emulador 7,2 min, 19 de 19); capturas 25 a 28 conferidas com o mockup. Revisão independente REV-P03 em 22/12: nada que bloqueie; correções junto com a P01b+P02. |
| P01b+P02+P03c | 3b87bb4 | capturas novas 29-menu-criar, 30-importar-pretas, 31-estudo-importado, 32-importar-empate-escuro, 33-importar-erro, 34-falha-ao-salvar-teclado e 35-descartar-comentario; 05 e 06 passam pelo menu (CT-046 a CT-049, CT-052, CT-053) | CT-050 (os 4 arquivos reais do Chess Prep) e CT-051 (voltar do seletor; foto); CT-052 e CT-053 | Importar PGN com a cor sugerida e correções da REV-P03. Junção: P01b e P02 são a mesma tela, e a P03c mexe no mesmo diálogo que ela reaproveita; correção de revisão vai com a próxima sprint. Banco não muda (versão 3). Dependência nova: file_selector (BSD-3). Conferida pelo chat em 23/12: execução 51237384960 (build 5,6 min, 316 testes, APK 98,8 MB; emulador 7,7 min, 24 de 25); capturas 29 a 35 conferidas com o mockup. O cenário 34 falhou depois da captura: o teclado do emulador apagou o texto que o teste digitou (defeito do teste); corrigido na P04 + P01c. Revisão independente REV-P01b em 23/12: nada que bloqueie; correções na P04 + P01c. CT-050 e CT-051 passam a ser cobertos pelo CT-060. |
| P04+P01c | 34e9e5f | capturas novas 36-exportar-menu-do-cartao, 37-exportar-janela, 38-exportar-salvo-escuro e 39-exportar-falhou; arquivos_reais verde; 08 com o item novo; 10 e 11 sem file_selector; 05, 06, 08, 25, 34 e 35 digitam pela `digitar` (CT-054 a CT-057, CT-061) | CT-058 (exportar "Índia do Rei Supi", importar no Chess Prep e reimportar), CT-059 (voltar do "Salvar") e CT-060 (os 4 arquivos reais e um vídeo) | Exportar PGN e canal próprio do Android para "Abrir" e "Salvar"; o file_selector saiu. Junção: mesmos arquivos, e correção de revisão vai com a próxima sprint. Banco não muda (versão 3). Conferida pelo chat em 23/12: execução 51347039817 verde na 1ª tentativa (build 5,0 min, 338 testes, APK 99,0 MB; emulador 7,0 min, todos os cenários); capturas 36 a 39 conferidas com o mockup; arquivos_reais verde. Falta CT-058 a CT-060 no celular. |
| P05 | (commit desta sprint; ver git log) | capturas novas 40-tabuleiro-livre-colar, 41-colar-janela, 42-colar-pgn, 43-colar-erro-escuro e 44-colar-fen; 02, 03, 04, 19 e 20 com o botão "Colar" (CT-062 a CT-065) | CT-066 (trocar de aba e voltar), CT-067 (FEN de um print pelo editor do Lichess) e CT-068 (área de transferência vazia e com texto de outro app) | Colar FEN ou PGN no Tabuleiro livre. Banco não muda (versão 3). |

## Próximas, em ordem
| # | ID | O que é | Modelo / esforço | Não rodar junto de |
| --- | --- | --- | --- | --- |
| 1 | (sem ID ainda) | Bloco 3: treino (árvore toda ou ramo, velocidade 1x/2x/3x, dica) | a definir | — |
Depois: R08, Bloco 4 (Stockfish: avaliação e 3 melhores lances). V2 e V3 no doc de escopo.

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
- 20/12: manter o backup automático do Android (o banco vai para a conta Google da pessoa); a política de privacidade cita isso.
- 20/12: estudo dividido em R02a (banco e regras da árvore, sem tela) e R02b (tela do estudo); lista de lances do estudo com o título "LANCES GUARDADOS" nas duas vezes; lance que repete posição anterior não é gravado e mostra aviso; apagar ramo pede confirmação e depois mostra DESFAZER por 5 s.
- 21/12: no estudo, o DESFAZER do lance novo volta à posição de onde ele saiu só se a linha atual ainda passa por ele; se a pessoa já andou, fica onde está.
- 21/12: ícone do app aprovado (tabuleiro 2x2 no tema marrom, peças cburnett, dama e duas torres dando mate no rei preto, três setas verdes até o rei; APK de teste no tema azul; mockup claude/mockup-POL-02.html no Project).
- 22/12: sem limite de mudanças de regra por semana; o chat avalia se cada sugestão é viável antes.
- 22/12: mockup do Diagnóstico aprovado (TEC-03): último erro por área, fora do banco, sem nomes de repertórios; nada é enviado sozinho.
- 22/12: botões « e » no estudo para ir à bifurcação anterior e à próxima (R07), com 7 botões na fileira; o Tabuleiro livre perde o "Recomeçar" (⏮ e um lance novo fazem isso).
- 22/12: R06 em espera; Bloco 2 na ordem P01a, P03, P01b + P02, P04, P05; R08 depois do Bloco 3, e até lá as idas e voltas do rei entram como lances normais na importação.
- 22/12: modelo do projeto: Opus 5.6 no chat e no Code; a P01a rodou no 5.5 e a P03 é a 1ª sprint medida no 5.6 (comparação no post-mortem).
- 22/12: mockup da P03 aprovado (claude/mockup-P03.html, no Project do chat): além de importar e mostrar, dá para escrever, editar e apagar o comentário no app, pelo ícone no fim da linha de lances, pelo quadro e pelo ⋮; a lista mostra o começo do comentário.
- 22/12: correção de revisão ou de conferência vai sempre junto com a próxima sprint, para economizar sessões e execuções; só vai sozinha se bloquear a instalação ou perder dados, ou se as duas mudarem o esquema ou a migração do banco.
- 22/12: mockup da P01b+P02+P03c aprovado (claude/mockup-P01b-P02-P03c.html, no Project do chat): "＋ Criar" vira menu; depois de importar, abre o estudo; símbolos soltos de avaliação de outros programas são aceitos e ignorados; limites de 2 MB e 10.000 lances por arquivo; o voltar do Android pergunta antes de descartar um comentário mudado; o aviso de falha ao salvar fica dentro do diálogo.
- 23/12: exportar e importar por um canal próprio do Android (Salvar e Abrir do sistema), sem o file_selector; "Exportar PGN" no estudo e no cartão; a janela pergunta se inclui os comentários; mockup aprovado (claude/mockup-P04-P01c.html, no Project do chat).
- 23/12: contra falhas do emulador: texto dos cenários só pela função `digitar`, com teste de guarda; o prompt lista o que cada cenário novo usa do Android de verdade.
- 23/12: mockup da P05 aprovado (claude/mockup-P05.html, no Project do chat): "Colar" no Tabuleiro livre; o campo vem com a área de transferência; FEN põe o lado que joga embaixo; PGN abre no fim da linha principal, sem as variantes, com aviso; "Posição colada" quando a posição não tem nome.

## Pendências fora do código (loja, política, GitHub)
- [ ] Antes do 1º envio à Play: e-mail de contato público, política de privacidade publicada e nome conferido na Play; imagem do ícone pronta em docs/loja/icone-play-512.png (POL-02). (no escopo, a política de privacidade e o e-mail de contato passaram a ser POL-04 em 22/12; a POL-02 é o ícone)
- [ ] Restaurar a cópia de antes da migração (icheckmate-antes-da-migracao.sqlite): sem tela; hoje só manual (R02a).
- [ ] Política de privacidade: citar o backup automático do Android (R01c).
- [ ] Flutter da sessão do Code (3.50.4) diferente do Actions (3.50.3), visto em 22/12 (TEC-03): o Actions continua no 3.50.3 e vale o resultado dele; mudar só em sprint própria.

## Decisões em aberto (dependem do Daniel)
- (nada)

## Ideias sem ID (passam pelo critério de entrada antes de virar sprint)
- APK de teste menor (tirar armeabi-v7a e os sabores do Stockfish que não servem, encolher o código): TEC-05 no escopo (depois do MVP) (medido em 22/12: 98,1 MB, dos quais x86_64 36,8, só para o emulador, e armeabi-v7a 6,8, sem uso).
- Tela inicial com quadrados de temas, 2 por linha (mates, aberturas, finais, estrutura de peões); reavaliar depois do MVP em uso: hoje não passa no critério de entrada (ninguém além do Daniel pediu e muda a tarefa principal).

## Em stand by
- R06 · Lixeira de 30 dias: em espera por decisão do Daniel (22/12); rascunho 1 do mockup no Project do chat (claude/mockup-R06-rascunho.html), não aprovado.

## Travas de build
| Chave | Padrão | O que liga | O que exige na loja |
| --- | --- | --- | --- |
