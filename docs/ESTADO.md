# Estado do iCheckmate
Atualizado em 30/12/2026 por R12+C02d. Teto: 80 linhas. O que foi validado sai daqui; o histórico é o git e docs/sprints/.
Sprint que entrou numa versão enviada à loja sai de "No main, esperando validação" e vira uma linha em "Versões" (versão, build, IDs); a validação dela passa a ser o roteiro de fumaça daquela versão.

## Versões
- Nenhuma versão publicada. Uso próprio pelo APK de teste até o MVP ficar estável (decisão do Daniel, 18/12).

## Em andamento (no máximo 2)
| ID | O que é | Sessão aberta em | Mexe em |
| --- | --- | --- | --- |

## No main, esperando validação
Banco na versão 4 desde a T06: depois de instalar o APK atual, um anterior não abre o banco. Os números de cada conferência estão no histórico do git deste arquivo.

| ID | Commit | O que é | Emulador | Falta no celular |
| --- | --- | --- | --- | --- |
| R01+POL-01 e R02b+R03+A01 | 31339dc e 3bec63e | Meus treinos, banco e licenças; estudo do repertório | ok 19/12 e 22/12 | CT-022 (os da R01 estão cobertos por ele e pelo CT-045) |
| POL-02 e POL-04 | 37ba4e9 e c14a3bc | Ícone do app; política de privacidade publicada e item em Configurações | ok 22/12 e 25/12 | CT-023, CT-024; CT-130 |
| A03+R02d+R07 e TEC-03+TEC-06 | 99d1159 e 9f6373e | Tabuleiro livre e bifurcações; Diagnóstico e cache do Actions | ok 22/12 | CT-029; CT-035 |
| P03 | f294db0 | Comentário por lance | ok 22/12 | CT-045 |
| P01b+P02+P03c | 3b87bb4 | Importar PGN | ok 23/12 | CT-050, CT-051 |
| P04+P01c e P05 | 34e9e5f e d5f4960 | Exportar PGN e canal de arquivos; colar FEN ou PGN | ok 23/12 | CT-058 a CT-060; CT-066 a CT-068 |
| T01b+T02+T03+T04+T12+T14+T15 | 8a6d650 | Tela do treino | ok 24/12 | CT-076 |
| T06+T13+T17+T18 e T08+T11+T16+T19+T06b | de45161 e 0ad4cc0 | Treinos guardados; escolher o que treinar | ok 24/12 | CT-083, CT-084; CT-091, CT-092 |
| R08b+T20+R08c+T16c | bf3a1a2 | Planos no PGN e próxima linha | ok 24/12 | CT-102 |
| E01+E02+E05 e E01b+E02b+E03 | 530ef11 e f3faf64 | Stockfish no Tabuleiro livre, no estudo e no treino; Montar posição | ok 25/12 | CT-111, CT-112; CT-118, CT-119 |
| R05 | db54a67 | Repertórios prontos | ok 25/12 | adicionar um curso e treinar um plano |
| TEC-05 | 29873db | APK menor (36,3 MB no celular) | ok 25/12 | CT-128 |
| T07 | 5dccbb1 | Revisão do dia (repetição espaçada) | ok 26/12 | CT-138 |
| E06 | 4c5dee1 | Conferir o repertório com o Stockfish | ok 26/12 | CT-146 |
| R09b e R09c | fb7c52d e 482ac2f | Montar com ajuda; começar de outra posição e continuar um repertório | ok 27/12 | CT-154; CT-162 |
| T22 | ff17b21 | Aviso no lance fora do repertório e tratar no fim do treino | ok 27/12 | CT-170 |
| C02a | 23deb33 | Minhas partidas: contas, resultado, relógio, aberturas e teoria | ok 27/12 | busca com contas de verdade e sem internet ok 28/12 (CT-178); falta comparar 3 partidas com o site |
| R09d+T03b+TEC-07 | 01a7f4f | Ritmo da montagem e aviso "não é recomendado"; treino mais calmo; tema claro de fábrica | ok 28/12 | CT-187 a CT-191 e CT-194 |
| C02b2+R09e | aa25432 | Análise completa das partidas e nível por rating; fim das listas acima da barra do Android; nome da abertura em "Agora, outra linha." | ok 29/12, `analise_de_verdade` com a TEC-08 (00a5e45) | CT-197 a CT-199, CT-201 e CT-202 (CT-195, CT-196 e CT-200 ok 29/12) |
| C02b5 | 7830d98 | As oito medidas da análise num quadro só, com a mesma régua; no alto, quantas partidas são de cada site | ok 29/12 | CT-205 (CT-203 e CT-204 ok 29/12) |
| C02b3 | fb3fbb2 | A análise completa continua com o app fora da tela, com notificação do andamento, da pronta e da parada | ok 29/12 | CT-206 (CT-207 a CT-212 ok 29/12) |
| R12+C02d | (commit desta sprint; ver git log) | Rating dos adversários em sete faixas, nas escalas do Chess.com e do Lichess, com a base de lances refeita; "Minhas partidas" vira a aba Análise, com relevo nos cartões. Juntas a pedido do Daniel: as duas preparam a trilha do repertório | esperando: 101, 103, 153, 100 a 110, 120 a 136 e 142 a 152 (CT-214 a CT-216, CT-218, CT-219) | CT-217 |

## Próximas, em ordem
| # | ID | O que é | Modelo / esforço | Não rodar junto de |
| --- | --- | --- | --- | --- |
| 1 | R14 + R12b | Repertório por etapas, com medalhas (mockup em revisão; regras das medalhas aprovadas pelo Daniel em 28/12, em claude/referencia-R12-medalhas.md, no Project do chat) | a definir | |
| 2 | C02b4 | "O que descobrimos" (cruzamentos) | a definir | |
| 3 | C02c | Em duas (aprovado em 28/12): c1, motivos táticos no detalhe de "Punir erros", conferidos com os exercícios do Lichess (CC0); c2, treinar os próprios erros; falta o mockup | a definir | |
| 4 | R10 e T21, uma sprint cada | Descobrir a abertura; táticas da abertura | a definir | |
| 5 | R11 + R13 | Tela inicial com quadrados; Assistente: caminho guiado, com uma dica por tela e "Seu próximo passo" na aba Início (aprovado em 28/12; pesquisa em claude/referencia-R13-assistente.md, no Project do chat; falta o mockup) | a definir | |
Depois: A02+R04 (explorador do Lichess, buraco e poda), com mockup antes; correções da rodada de testes no celular (adiada pelo Daniel em 25/12, por falta de tempo; o roteiro de fumaça está pronto desde 25/12, claude/fumaca-teste-25-12.md, no Project do chat, e roda com o APK mais novo do main: falta o Daniel ter tempo); V2 e V3 no doc de escopo.

## Decisões do Daniel (18/12, briefing em https://claude.ai/artifact/S28L5mLGLJjJH5djz9UQnM)
- D1: código aberto, GPL-3, repositório público (Stockfish e os pacotes de xadrez do Lichess são GPL-3). · D2: bancada de teste = emulador Android no Actions com capturas (dartchess e chessground não rodam na web).
- D3: MVP de 4 blocos; o resto em V2 e V3. · D4: uso próprio primeiro; Play depois do MVP, na conta "Angheben Apps". · D5: nome iCheckmate; pacote `app.icheckmate`, confirmado em 18/12 (não muda depois do 1º envio à Play).
- Siglas dos módulos dos IDs (18/12): R repertório, A aberturas, P PGN, T treino, E engine (Stockfish), C contas e nuvem, TEC técnica, POL política e loja, B bug, REV revisão independente.
- Arquivos reais do Chess Prep ficam no Project do chat (privados); o repositório tem amostras sintéticas. · Flutter 3.50.3 no Actions, igual à sessão do Code (18/12): sem versão diferente entre a sessão e o build.
- 19/12: nome de repertório pode repetir; lance novo grava na hora, com Desfazer; sem principal/alternativo (a ordem de gravação fica só para o PGN; a T05 saiu do escopo); nome da abertura em 2 linhas acima do tabuleiro; Descrição no repertório; tela inicial "Meus treinos" com mini tabuleiro; barra de baixo Meus treinos · Tabuleiro livre · Configurações; Tabuleiro livre (A03) com análise do Stockfish no Bloco 4; Lixeira de 30 dias (R06) em Configurações; mockup do Bloco 1 aprovado (claude/mockup-R01.html, no Project do chat). · 20/12: manter o backup automático do Android (o banco vai para a conta Google da pessoa); a política de privacidade cita isso. · estudo dividido em R02a (banco e regras da árvore, sem tela) e R02b (tela do estudo); lista de lances do estudo com o título "LANCES GUARDADOS" nas duas vezes; lance que repete posição anterior não é gravado e mostra aviso; apagar ramo pede confirmação e depois mostra DESFAZER por 5 s. · 21/12: no estudo, o DESFAZER do lance novo volta à posição de onde ele saiu só se a linha atual ainda passa por ele; se a pessoa já andou, fica onde está.
- 22/12: sem limite de mudanças de regra por semana; o chat avalia se cada sugestão é viável antes. · modelo do projeto: Opus 5.6 no chat e no Code; a P01a rodou no 5.5 e a P03 é a 1ª sprint medida no 5.6 (comparação no post-mortem). · correção de revisão ou de conferência vai sempre junto com a próxima sprint, para economizar sessões e execuções; só vai sozinha se bloquear a instalação ou perder dados, ou se as duas mudarem o esquema ou a migração do banco.
- 23/12: exportar e importar por um canal próprio do Android (Salvar e Abrir do sistema), sem o file_selector; "Exportar PGN" no estudo e no cartão; a janela pergunta se inclui os comentários; mockup aprovado (claude/mockup-P04-P01c.html, no Project do chat). · contra falhas do emulador: texto dos cenários só pela função `digitar`, com teste de guarda; o prompt lista o que cada cenário novo usa do Android de verdade. · mockup do treino aprovado (claude/mockup-T01.html, no Project do chat), com ícones próprios; T15 a T19 entram no Bloco 3, e a T08 e a T11 vêm da V2; a próxima linha do treino sai da bifurcação que falta, não da posição inicial. O “Continuar” do treino interrompido entra na T01b; o do treino por tamanho fica na T16. 24/12: a repetição não conta como treino (número, gráfico e lista), mas vale para os certos do cartão e os dias seguidos, que somam todos os repertórios.
- 24/12: mockup da R08 aprovado (claude/mockup-R08.html, no Project do chat): o adversário espera e a pessoa joga os passos; o treino cobra cada passo; "Continuar" volta depois do ramo mais fraco. · mockup da T20 aprovado (claude/mockup-T20.html, no Project do chat): a próxima linha sai da bifurcação (de fábrica) ou do começo, uma escolha para todos os repertórios; o app joga os lances repetidos. · mockup do Bloco 4 aprovado (claude/mockup-E01.html, no Project do chat): barra em pé; no estudo, + grava com DESFAZER; tempo e linhas em Configurações; no treino, abrir o motor antes de responder conta como "com dica" e ele se fecha na pergunta seguinte, com até 3 linhas; em Montar posição, voltar com mudança pergunta antes de descartar, e posição com peças demais para o Stockfish abre assim mesmo.
- 25/12: mockup da R05 aprovado (claude/mockup-R05.html, no Project do chat): 10 cursos, 8 do OpenRep traduzidos e 2 nossos (French e Najdorf), por ordem de popularidade; planos em todos os cursos, um dos diferenciais do app; "já tenho" pelo nome e pela cor, sem mudar o banco. · ESTADO enxuto, e prompt que mexe em build ou pacote de fora só sai depois que o chat lê a fonte na versão exata (post-mortem de 23 a 25/12). · política de privacidade e item em Configurações aprovados (POL-04); contato ican.app.contato@gmail.com, o mesmo do iCan; página no GitHub Pages deste repositório. · sem lançamento por enquanto, só uso pessoal, sem pressa (POL-03 e TEC-04 paradas); fila da V2: T07, E06, R09 (pedida em 26/12), C02+C03, A02+R04; R06 para bem mais para a frente. GitHub Pages ligado, com a página da política no ar. O explorador do Lichess (A02) exige login.
- 26/12: mockup da T07 aprovado (claude/mockup-T07.html, no Project do chat): 'Revisão do dia' no lugar de 'A rever'; lances novos só em 'Novos'. · mockup da E06 aprovado (claude/mockup-E06.html, no Project do chat): 0,2 s por posição e 3 s nos suspeitos; régua do Lichess; as imprecisões aparecem sempre; sem botão de trocar. · R09: o adversário joga os lances mais jogados; a origem deles e a ordem das sugestões ficam para a sprint. · mockup da R09 aprovado (claude/mockup-R09.html, rascunho 4, no Project do chat): sem pergunta de tamanho, montagem em etapas, do mais comum ao mais raro; rating dos adversários perguntado só na 1ª vez; estilo da abertura (sólida, equilibrada, agressiva) escrito à mão. · a teoria segue o conceito de "Livro" da Revisão do Chess.com e acaba no primeiro lance fora dela, da pessoa ou do adversário; base própria, nada copiado de lá. · limite dos cenários do emulador: 20 min. · R10, R11 e T21 entraram na V2; as provas de mates e de finais ficam na V3 (T10 e T09). · 27/12: esboço da C02 aprovado (claude/mockup-C02.html, no Project do chat). · corte da base no app: 1 em 50.000 (a etapa 3 fica uns 2% mais curta do que com 1 em 100.000). · a API pública do Chess.com pode ser usada, inclusive em produto comercial, dizendo que o app não é ligado a eles. · mockup da R09c aprovado. · mockup da T22 aprovado (claude/mockup-T22.md, no Project do chat), numa sprint própria, depois da R09c. · base de lances: revisto, fica 1 em 50.000. · mockup da C02a e da C03 aprovado (claude/mockup-C02a-C03.md, no Project do chat). · C02a e C03 em duas sprints. · as 300 partidas mais novas dos dois sites, num arquivo fora do backup, sem o nome dos adversários. · primeiro completar as funções; o que é grátis e o que é pago fica para uma conversa própria. · na C03 entram os lances em que a pessoa acertou mas demorou. · "seguiu o repertório" mês a mês fica para depois, quando houver partidas de depois dos repertórios. · a lista começa pelo que mais se repete. · mockup da C03 aprovado (claude/mockup-C02a-C03.md, no Project do chat).
- 28/12: a C02b em 4 sprints: b1, tabela por rating; b2, tela; b3, segundo plano e notificação; b4, cruzamentos. · análise no próprio celular, sem servidor. · o nível é dito em centenas redondas ("1800 a 2000"). · salvar posição perdida não tem nível, só a comparação com o normal; quais das outras medidas têm, o chat decide depois de ver a tabela. · correções da barra do Android e do atualizar junto com a C02b2, sem sprint própria. · ritmo da montagem, pergunta no lance que não está à vista e aviso "não é recomendado" (mockup em claude/mockup-ritmo-aviso-e-tema.md, no Project do chat). · avaliação sempre com sinal, de antes e de depois. · velocidades do treino 900/600, 600/400 e 300/200 ms. · tema claro de fábrica, com escuro e igual ao celular em Configurações. · C02b1 validada: ensaio e execução completa (52340231710, 16.000 partidas) verdes e conferidos. · só abertura e erros graves têm nível; as outras seis, só a comparação com gente do mesmo rating. · mockup da C02b2 aprovado, com o quadro 4 atualizado. · R13 aprovada: sai junto com a R11, depois da C02b e da R10. · 29/12: as medidas da análise num quadro só, com uma régua (mockup em docs/mockups/C02b5.md); 300 partidas é o total dos dois sites, e a tela diz quantas são de cada um; nível que contradiz a cor não aparece. · 29/12: a análise em segundo plano é um serviço próprio, sem pacote; "Análise pronta" só com o app fora da tela; com o serviço ligado, a tela do aparelho apaga normalmente; a notificação que a pessoa arrasta só volta ao começar ou continuar. · 29/12: rating dos adversários em sete faixas, nas escalas do Chess.com e do Lichess. · "Minhas partidas" vira a aba Análise. · cartões com relevo na aba. · 30/12: a base de lances fica no corte de 1 em 50.000, com 9,97 MB, acima dos 9 MB previstos: com 40.000 teria 8,86 MB, mas, em 16 aberturas e 3 faixas, as posições sem dados até 1 em 200 subiriam de 9% para 12%; são uns 3,5 MB a mais no APK, que deve ficar perto dos 45 MB do aviso.

## Pendências fora do código (loja, política, GitHub)
- [ ] Antes do 1º envio à Play: nome conferido na Play; imagem do ícone pronta em docs/loja/icone-play-512.png (POL-02).
- [ ] TEC-04: conferir que o pacote da loja só pede as cinco permissões que a política diz (internet, notificações, serviço em primeiro plano, o tipo dataSync e processador acordado). Na Play Console, declarar o serviço em primeiro plano (dataSync, processamento local pedido pela pessoa), com descrição e vídeo (C02b3). A declaração de dados da Play cita o nome de usuário (C02a).
- [ ] Restaurar a cópia de antes da migração (icheckmate-antes-da-migracao.sqlite): sem tela; hoje só manual (R02a).
- [ ] Flutter da sessão do Code (3.50.4) diferente do Actions (3.50.3), visto em 22/12 (TEC-03): o Actions continua no 3.50.3 e vale o resultado dele; mudar só em sprint própria.

## Decisões em aberto (dependem do Daniel)
- (nada)

## Ideias sem ID (passam pelo critério de entrada antes de virar sprint)
- Como ganhar dinheiro com o app (Daniel, 26/12), para quando houver lançamento: usar de graça e pagar depois (Daniel, 27/12); conferir a licença da cobrança da Play · "Jogue contra a sua faixa": o app responde com os lances da base de lances (quadrado da tela inicial, 26/12) · "seguiu o repertório nas partidas, mês a mês".

## Em stand by
- R06 · Lixeira de 30 dias: em espera por decisão do Daniel (22/12); rascunho 1 do mockup no Project do chat (claude/mockup-R06-rascunho.html), não aprovado.

## Travas de build
| Chave | Padrão | O que liga | O que exige na loja |
| --- | --- | --- | --- |
