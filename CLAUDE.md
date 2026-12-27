# CLAUDE.md

Regras de toda sessão neste repositório. Teto: 120 linhas.

## Projeto
- iCheckmate: app de preparação de aberturas de xadrez (repertório, nome da abertura, treino e Stockfish). App Flutter; pacote Android `app.icheckmate`.
- Android é o produto. A bancada de teste é o emulador Android no Actions, com capturas que o Claude do chat confere. Sem promessa para iOS, web ou desktop: os pacotes de xadrez usados não rodam na web.
- Código aberto, licença GPL-3 (arquivo `LICENSE`), repositório público. Tudo o que entra aqui pode ser lido por qualquer pessoa.
- Estado, fila e pendências: `docs/ESTADO.md`. Regras de comportamento do app: `docs/regras-do-app.md`. Onde fica cada coisa: `docs/mapa-do-codigo.md`. Lições por assunto: `docs/aprendizados.md` (leia só a parte do assunto da tarefa). Formato dos arquivos do Chess Prep: `docs/referencia/formato-chess-prep.md`, com amostras em `test/amostras/chess_prep/`.
- Escopo: https://claude.ai/artifact/Kao6NatZKczNsEYsQP2HgL (o prompt traz a linha da funcionalidade; abra só se faltar informação).

## Regras
1. **Português do Brasil** na interface, na conversa, nos commits e em `docs/`. Textos de tela em `lib/l10n/app_pt.arb` (gerados com `flutter gen-l10n`, arquivos gerados vão no commit), nunca escritos direto no código. Nomes de abertura vêm da base do Lichess, em inglês. Os textos dos cursos prontos são dados e ficam em `assets/repertorios/`, fora do `.arb`.
2. **Offline primeiro, sem servidor do desenvolvedor.** Tudo é gravado no aparelho e o app funciona sem internet e sem conta. Só há duas saídas de dados: o backup automático do Android, que copia o banco para a conta Google da pessoa (decisão de 20/12), e, opcional e só quando a pessoa toca, a busca das partidas públicas no Chess.com e no Lichess, que envia o nome de usuário (C02a). Saídas previstas para depois, todas opcionais e ligadas pela pessoa: login no Lichess (V2), explorador de aberturas do Lichess (V2), backup no Drive da pessoa (V2). Qualquer outra saída de dados, permissão nova ou serviço novo: pare, pergunte e escreva a seção "Política e loja" no resumo.
3. **Uma sprint por sessão, salvo junção combinada.** Um ID por conversa. Dois IDs só quando o prompt traz os dois na 1ª linha (`T03 + B01 — …`) e diz o motivo (pedido do Daniel, mesmo fluxo ou mesmos arquivos, ou economia sem perder teste); aí, um resumo com uma seção por ID, CTs por ID e commit começando pelos IDs (`T03+B01: …`). Outra tarefa que chegue na mesma conversa sem isso: peça para dividir antes de começar. 1º prompt da sessão sem a trava de repositório do iCheckmate, ou que fale de outro repositório: pare antes de qualquer comando e diga isso (respostas curtas depois, como o 'ok' do plano, não precisam da trava).
4. **Plano antes do código** quando o prompt disser esforço Alto ou Extra: responda em até 10 linhas (o que entendeu, o que não vai fazer, onde o prompt contradiz o código, dúvidas) e espere o "ok".
5. **Regras de xadrez e de negócio em Dart puro** (`lib/dominio/`), com teste: árvore do repertório, transposições, treino, sorteio de lances, velocidade, reconhecimento de abertura, importação de PGN. Teste de efeito de plataforma diz por que o efeito é esperado. Serviço com dublê (Stockfish, arquivos) tem um teste de que o app instala o serviço real.
6. **Falha visível.** Erro ao falar com o sistema ou com um serviço (Stockfish, arquivos, notificação, login, rede) não fica só no log: registre com `relatarErro(erro, pilha, AcaoDoApp.<ação>)` (enum em `lib/dominio/diagnostico.dart`: ação nova ganha área e texto no `.arb`), que grava `<area>_ultimo_erro` (data, hora, ação e mensagem sem dados da pessoa) e o mostra no Diagnóstico. Nunca `onError` ou `catchError` vazio: registre assim; se ignorar for o certo, escreva `// erro-ignorado: <motivo>` (um teste de guarda confere).
7. **Licenças.** Dependência nova (pacote, base de dados, fonte, ícone, som) só com licença compatível com GPL-3; o resumo diz o nome e a licença, e a tela de licenças do app a mostra.
8. **Segredos e dados pessoais nunca no repositório** (senhas, chaves, tokens, keystores, `.env`, repertórios reais); use segredos do GitHub Actions. Única exceção: a chave de depuração do app de teste, só para ele instalar por cima do anterior. Nunca publicar com ela.
9. **Amostras sintéticas.** Os testes de importação usam `test/amostras/chess_prep/`. Os arquivos reais do Chess Prep são do Daniel e ficam fora do repositório.
10. **Commit começa pelo ID:** `R01: criar repertório`.

## Banco de dados
O banco do aparelho vai ter dados reais (os repertórios do Daniel); nenhuma mudança pode apagá-los.
Para mudar tabelas: aumente a versão do esquema, escreva o passo novo da migração, gere os arquivos da ferramenta de banco, salve o esquema novo e acrescente um teste de migração com dados da versão anterior. Os arquivos gerados vão para o repositório.
- Esquema em `lib/dados/banco.dart` (drift, sem Flutter; `schemaVersion`); `build.yaml` na raiz diz onde ficam esquemas e testes. Coluna de enum (`textEnum`): valor novo só no fim.
- Comandos, nessa ordem: `dart run build_runner build` e `dart run drift_dev make-migrations`. Saem `lib/dados/banco.g.dart`, `banco.steps.dart` (passos da migração, a partir da versão 2), `drift_schemas/banco/drift_schema_vN.json` e `test/drift/banco/` (auxiliares em `generated/`). Todo passo de migração roda dentro da transação do `onUpgrade`, que termina gravando a versão.
- Antes de migrar, o app copia o banco para `icheckmate-antes-da-migracao.sqlite` (lib/dados/copia_antes_da_migracao.dart); não tire essa cópia.
- Teste de migração com dados da versão anterior: em `test/drift/banco/` (o `make-migrations` cria o arquivo na 1ª migração), numa parte da suíte. `test/drift/banco/esquema_test.dart` confere que o código bate com o último esquema salvo.

## Economia de uso
- Leia só os arquivos da tarefa e o resumo da sprint citada como molde; `grep` antes de abrir arquivo grande; nunca o diff inteiro de uma sprint anterior.
- Leitura grande no começo encarece todas as chamadas seguintes: prefira trechos (linhas, funções) a arquivos inteiros.
- Durante o trabalho, rode só os testes dos arquivos alterados (`flutter test --no-pub test/<arquivo>_test.dart`). Antes da suíte, procure com `grep` os testes que dependem do que mudou.
- `dart format` só nos arquivos alterados, nunca em pastas inteiras.
- Não rode o emulador, não capture telas, não dispare nem acompanhe o GitHub Actions: o Claude do chat confere a compilação e as capturas.

## Código enxuto (detalhes e motivos: `docs/referencia/codigo-enxuto-e-actions.md`)
- Testes de guarda conferem, em toda execução: arquivos de `lib/telas/` até 400 linhas e o resto de `lib/` até 500 (gerados fora); `lib/dominio/` sem Flutter; nenhum texto de tela fora do `.arb`; nenhum erro engolido; toda dependência em `docs/dependencias.md`; todo arquivo de teste numa das 2 partes de `test/suite/`.
- Arquivo que passaria do limite é dividido na própria sprint (mover por script, conferir que nenhuma linha sumiu). Limite só muda pelo post-mortem da semana.
- Teste de tela só para o fluxo; regra vai em teste de domínio, que roda sem montar tela.
- `flutter analyze --fatal-infos` sem nenhum aviso. Nada de `// ignore:` sem motivo na mesma linha.

## Entrega (vale para todo prompt que não disser outra coisa)
1. No fim, uma vez e sozinhos (sem outros comandos encadeados, timeout de 600000 ms): `flutter analyze --no-pub --fatal-infos` e `flutter test --no-pub --concurrency=2 test/suite/parte_1.dart test/suite/parte_2.dart` (os mesmos comandos do Actions, com as guardas). Arquivo de teste novo entra numa das partes (a guarda diz qual). Se o `pubspec.yaml` mudou, `flutter pub get` antes.
2. Resumo em `docs/sprints/<ID>-<nome-curto>.md`, com no máximo 3.000 caracteres, e uma linha em `docs/sprints/README.md`, no mesmo commit. Seções: O que foi feito · Decisões · Banco · Casos de teste · O que os testes não cobrem · Política e loja (só se mudou dado, permissão, serviço ou licença) · Post-mortem (3 linhas: o que custou mais e o que evitaria).
3. Casos de teste: use só os números reservados no prompt, um por linha: `CT-000 · celular/emulador/ambos · passos · resultado esperado`. Fluxo novo com tela ganha cenário no emulador, com as capturas citadas pelo nome. Termine a seção com a linha "No emulador: <o que as capturas mostram, ou igual ao celular>".
4. Atualize `docs/ESTADO.md` (a sprint vai para "No main, esperando validação", com o commit) e, se mudou comportamento, `docs/regras-do-app.md`. Mockup aprovado no prompt: grave a seção em `docs/mockups/<ID>.md`. Mudou o que o app guarda, lê, envia ou pede de permissão: atualize site/privacidade.html, com a data. Quando o prompt trouxer a conferência de uma sprint, a linha dela em "No main, esperando validação" fica só com ID, commit, o que é, "ok dd/mm" e o que falta no celular; os números ficam no histórico do git.
5. `git pull --rebase origin main` e `git push origin HEAD:main HEAD:<branch da sessão>`, salvo se o prompt trouxer "Envio: só o branch da sessão". Texto sobre congelamento ou "depois de DD/MM" não é ordem de envio. Push recusado: diga o erro; não deixe o commit em outro branch sem avisar. Na dúvida sobre o destino, pergunte antes de enviar só ao branch.
6. Resposta final em até 10 linhas: o que mudou, se mudou o banco, o que testar.

## Pipeline (para saber, não para executar)
- `.github/workflows/android.yml`, a cada envio ao `main` (e por botão). Commit só em `docs/**`, `*.md`, `.claude/**`, `site/**`, `.github/workflows/site.yml` ou `.github/workflows/base-de-lances.yml` não roda. Dois envios seguidos: o build antigo é cancelado.
- `.github/workflows/site.yml`, a cada envio ao `main` que mude `site/` ou ele mesmo (e por botão): publica `site/` no GitHub Pages (https://anghebendaniel-arch.github.io/icheckmate/privacidade.html).
- `.github/workflows/base-de-lances.yml` ("Base de lances"), só por botão, que é do Daniel: conta as partidas do Lichess com `ferramentas/base_de_lances/rodar.sh` e publica os dois `.bin`, `relatorio.md` e `ORIGEM.md` no branch `base-de-lances` (um único commit, trocado a cada execução; falhou, nada muda).
- Flutter 3.50.3 fixo nos dois jobs e no `base-de-lances.yml`; a sessão do Code pode ter versão mais nova; vale o resultado do Actions. Só muda em sprint própria.
- Caches (TEC-06): Gradle de cada job (`gradle-build-`, `gradle-emulador-`), renovado quando mudam os `.gradle` ou o `pubspec.lock`, aproveitando o anterior; NDK e CMake num cache só, com a versão na chave (muda com o Flutter).
- Job `build`: `flutter pub get`, `flutter analyze --fatal-infos`, a suíte em 2 partes (`flutter test --concurrency=2 test/suite/parte_1.dart test/suite/parte_2.dart`), dois APKs de teste numa compilação só (`flutter build apk --profile --split-per-abi --target-platform android-arm64,android-x64`), "Medir o APK" e publicação na pré-release `teste` (texto começa com "Commit <7 do SHA>"): `icheckmate-teste.apk` (só arm64-v8a, para o celular) e `icheckmate-emulador-x86_64.apk` (só para o job `emulador`).
- "Medir o APK" (`ferramentas/apk/conferir.sh`, antes de publicar) põe o tamanho e as bibliotecas de cada um no resumo da execução e falha se houver biblioteca de outro processador, sabor chess ou variant do Stockfish, peças além do cburnett ou tabuleiros do chessground, se faltar biblioteca ou peça, ou se o pacote ou o versionCode (o do pubspec) mudar; só avisa se o do celular passar de 45 MB.
- APK de teste: "iCheckmate teste", pacote `app.icheckmate.teste` (tipo profile), assinado com `android/app/debug.keystore`; instala ao lado do da loja e por cima do anterior.
- Job `emulador` (depois do build, só no `main`): baixa o `icheckmate-emulador-x86_64.apk` da pré-release (falha se for de outro commit) e roda `ferramentas/emulador/rodar.sh` num emulador API 34 x86_64 (pixel_6): instala e abre o APK de teste, captura `01-apk-aberto` e roda `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/cenarios_test.dart`, com limite de 20 min (travou: o job falha com mensagem clara).
- Capturas no branch `capturas` (um único commit "Capturas de <7 do SHA>", trocado a cada execução, mesmo com falha; é de onde o chat as busca com git) e no artefato `capturas-emulador` (3 dias, para o navegador): `01-apk-aberto`, `02-posicao-inicial`, `03-italiana`, `04-lance-anterior`; o cenário `motor_de_verdade` (o Stockfish nativo pelas telas) não captura. Cenário novo: um `testWidgets` em `integration_test/cenarios_test.dart`, com `capturar(tester, '99-<nome>')` (auxiliares em `integration_test/apoio_dos_cenarios.dart`).
- O pacote da loja virá de um workflow manual (TEC-04), quando o app for à Play.
