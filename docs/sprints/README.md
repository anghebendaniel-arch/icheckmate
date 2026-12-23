# Resumos das sprints

Um arquivo por funcionalidade entregue, com o que foi feito, as decisões, o que mudou no banco, os testes e o que testar no aparelho. O escopo fica no documento de escopo (link no `CLAUDE.md`).

| Data | ID | Resumo |
|---|---|---|
| 18/12/2026 | TEC-01 | [Esqueleto do processo](TEC-01-esqueleto-do-processo.md): regras do Code, ESTADO e documentos do processo no lugar, vindos de `modelos-do-processo/`. |
| 18/12/2026 | TEC-02 | [Esqueleto do app e pipeline](TEC-02-esqueleto-do-app.md): app Flutter com tabuleiro e nome da abertura, APK de teste na pré-release `teste` e job de emulador com capturas. |
| 19/12/2026 | TEC-02b | [Cenários do emulador, capturas e código enxuto](TEC-02b-cenarios-e-codigo-enxuto.md): binding do integration_test no lugar certo, flutter drive com limite de 15 min, capturas no branch `capturas`, lints com `--fatal-infos`, suíte em 2 partes e 6 testes de guarda. |
| 19/12/2026 | TEC-02c | [Captura em todos os cenários](TEC-02c-captura-em-todos-os-cenarios.md): a conversão da superfície é refeita a cada cenário que captura. |
| 19/12/2026 | R01+POL-01 | [Meus treinos, banco e licenças](R01-meus-treinos-e-licencas.md): Meus treinos com repertórios (criar, editar, pesquisar, filtrar, lixeira com desfazer), barra de baixo, banco drift versão 1, Configurações com Licenças e Versão. |
| 19/12/2026 | R01b | [Licenças no cenário e campos](R01b-licencas-no-cenario-e-campos.md): cenário do emulador registra as licenças dos pacotes (NOTICES.Z) e confere a lista; campos do diálogo de repertório com contorno. |
| 20/12/2026 | R01c | [Correções da revisão](R01c-correcoes-da-revisao.md): limites contados com emojis, backup do Android declarado, lixeira só do ativo, diálogo travado ao gravar. |
| 20/12/2026 | R02a | [Árvore do repertório no banco](R02a-arvore-no-banco.md): banco versão 2 (posições e lances), cópia antes de migrar, regras da árvore e repositório para a R02b; nada muda na tela. |
| 20/12/2026 | R02c | [Correções da revisão](R02c-correcoes-da-revisao.md): migração numa transação com a versão, desfazer do ramo só sem mudança depois, promoção sem peça ilegal, cópia trocada por rename. |
| 21/12/2026 | R02b+R03+A01 | [Estudo do repertório](R02b-estudo-do-repertorio.md): estudo em tela cheia (tabuleiro com setas, botões, lances guardados, apagar com confirmação, DESFAZER, capa), "↔" do outro caminho, nome da abertura em 2 linhas e cartão com capa e contagem. |
| 22/12/2026 | POL-02 | [Ícone do app](POL-02-icone-do-app.md): ícone adaptável com camada monocromática (tabuleiro 2x2 com mate, peças cburnett), versão azul no APK de teste, imagem de 512 px para a Play e licença das peças. |
| 22/12/2026 | A03+R02d+R07 | [Tabuleiro livre e bifurcações](A03-R02d-R07-tabuleiro-livre-e-bifurcacoes.md): Tabuleiro livre com nome em 2 linhas, 5 botões e fichas (sem "Recomeçar"); "↔" como ícone e coluna do lance que cresce; « e » no estudo. |
| 22/12/2026 | TEC-03+TEC-06 | [Diagnóstico e cache do Actions](TEC-03-TEC-06-diagnostico-e-cache.md): tela de Diagnóstico com o último erro de cada área (fora do banco, sem dados da pessoa), aviso "Atualize o iCheckmate" para banco de versão maior; caches do Gradle por job que se renovam com o pubspec.lock, NDK e CMake em cache. |
| 22/12/2026 | P01a | [Leitor de PGN](P01a-leitor-de-pgn.md): leitor de PGN do Chess Prep e de outros lugares em Dart puro, sem tela: árvore juntada por posição, cor sugerida, avisos e erros com o lance numerado, conferência do texto de lances. |
| 22/12/2026 | P03 | [Comentário por lance](P03-comentario-por-lance.md): banco versão 3 (coluna `comentario` em `lances`); no estudo, ler, escrever, editar e apagar o comentário pelo ícone, pelo quadro e pelo "⋮", com o começo dele em "LANCES GUARDADOS". |
| 23/12/2026 | P01b+P02+P03c | [Importar PGN](P01b-P02-P03c-importar-pgn.md): menu no "＋ Criar", seletor do Android, tela "Importar repertório" com a cor sugerida e gravação numa transação só; correções da revisão do comentário (reabrir, dois toques, log sem dados, aviso dentro do diálogo, voltar pergunta). |
| 23/12/2026 | P04+P01c | [Exportar PGN e canal de arquivos](P04-P01c-exportar-pgn-e-canal-de-arquivos.md): "Exportar PGN" no cartão e no estudo, no formato do Chess Prep, com ou sem comentários; "Abrir" e "Salvar" do Android por um canal próprio, sem o file_selector; tela coberta do toque ao fim; Diagnóstico só com o tipo do erro; cenários digitam pela `digitar`. |
| 23/12/2026 | P05 | [Colar FEN ou PGN](P05-colar-fen-ou-pgn.md): "Colar" no Tabuleiro livre abre um FEN ou a linha principal do 1º jogo de um PGN, já com o texto da área de transferência; erros com o lance numerado; "Posição colada". |
| 23/12/2026 | T01a | [Motor do treino](T01a-motor-do-treino.md): regras do treino em Dart puro, sem tela: o app joga o adversário, cada lance é pedido uma vez só, a próxima linha sai da bifurcação que falta, e o placar com dica, erro e resposta. |
| 23/12/2026 | T01b+T02+T03+T04+T12+T14+T15 | [Tela do treino](T01b-tela-do-treino.md): "Treinar" no estudo, do começo ou da posição na tela; acerto, erro, dica, resposta e comentário; velocidade guardada; fim com porcentagem, "Repetir os N" e a lista para rever. |
