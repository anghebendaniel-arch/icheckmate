# Aprendizados

Lições de sprints anteriores, por assunto. Uma linha cada. Leia só a parte do assunto da tarefa.
As primeiras vieram do iCan (Flutter, 10/2026 a 12/2026) e valem para o iCheckmate, que também é Flutter.

## Arquivos e textos
- Arquivo de teste ou de código novo: `ls`/`grep` antes de criar; `Write` sobrescreve sem avisar (no iCan, um arquivo de teste de outra sprint foi apagado assim).
- Chave repetida no arquivo de tradução não dá erro: a última vence e muda o texto de outra tela. Antes de criar, `grep '"chave"'` no arquivo.
- (Flutter) `flutter gen-l10n` regenera `lib/l10n/`, e esses arquivos vão no commit. Plural no `.arb`: em pt, 0 cai em `one`; escreva `=0{…}` explícito.

## Testes
- Botão novo com texto repetido na tela: liste antes (`grep`) os testes que procuram esse texto e ajuste-os de uma vez; prefira achar botões por chave (key), não por texto.
- O que o teste troca de estático (instâncias únicas, plataforma falsa, tratadores de erro globais) volta ao valor guardado no `setUp`, no `tearDown`: o arquivo seguinte pode rodar no mesmo processo.
- Arquivo em disco nos testes só em pasta temporária com nome único, nunca em caminho fixo.
- O tempo dos testes está no trabalho de tela, não nas esperas: prefira teste de domínio em código puro e abra o app só quando a tela é o que se confere.
- Quando a suíte ficar lenta (no iCan, 968 s), agregue os arquivos em poucas partes que compilam uma vez (no iCan, cerca de 500 s), com um teste de guarda que diz em qual parte entra cada arquivo novo.
- Antes de cada release, rode uma vez a suíte arquivo por arquivo, para achar teste que só passa por estado deixado por outro arquivo.
- Serviço com dublê nos testes: tenha um teste de que o app instala a implementação real (no iCan, testes verdes com o dublê e a leitura abortando no aparelho).
- Pacote externo de plataforma pode lançar exceção para "sem dados": trate o vazio como valor neutro numa função pura testada com a mensagem real do erro.
- O binding do integration_test é preparado na 1ª linha do main(), nunca numa variável de topo (em Dart, ela só roda no 1º uso, e aí o teste já criou outro binding; TEC-02b).
- No Android, convertFlutterSurfaceToImage() vale só até o fim do teste (o integration_test desfaz no tearDown): converta em cada cenário que captura (TEC-02c).
- O binding de teste (flutter_test) não registra as licenças dos pacotes; para conferir a tela de licenças no emulador, registre no cenário um coletor que lê o NOTICES.Z, como o ServicesBinding (R01b).
- (Flutter) Teste de tela com banco e stream aberto: uma gravação por `tester.runAsync`, com `pump` entre elas; rode arquivo de teste novo com `timeout`.
- (drift, R01) O toque vai no relógio falso; só a espera do banco vai no `runAsync`. Tocar dentro do `runAsync` deixa a animação do aviso terminar depois do fim do teste (`'mounted': is not true`). No fim, desmonte o app e feche o banco no `runAsync`.
- (drift, P03) Com o banco em memória, a gravação termina antes de o teste ver o "gravando". Para testar a tela nesse meio tempo, abra no teste uma `banco.transaction(() => soltar.future)`: o app espera até o `soltar.complete()`.
- (P03) A fonte do `flutter test` é mais larga que a do aparelho: texto que cabe numa linha no celular pode quebrar no teste. Meça com pouco texto.
- (R01) A tela de licenças no `flutter test` e no flutter-tester só tem o que o app registra; a lista dos pacotes só existe no APK (o cenário do emulador confere).
- (P01b) Trocar o `FlutterError.onError` num `testWidgets`: guarde o valor dentro do teste (`final doTeste = FlutterError.onError`) e devolva-o antes do `expect`. O do `setUp` é o de fora do teste: com ele, uma falha trava o executor em vez de aparecer.
- (P03c) Teste de dois toques no mesmo quadro: segure a gravação com um `Completer`. Se ela termina entre um toque e outro, o teste passa mesmo sem a correção.
- (P01b) Cenário novo do emulador pode ser ensaiado com `flutter test` numa cópia do projeto, com a captura desligada e os canais trocados.
- (T01b) Tela com esperas próprias (Timer): o `pumpAndSettle` volta antes delas. No teste, monte só a tela e ande com `pump(tempo)`; no cenário, espere o texto que só o próximo estado tem.
- (T01b) Medida de tela pequena: carregue a Roboto do SDK (bin/cache/artifacts/material_fonts) por `FontLoader`, com outro nome de família, para não mudar os outros testes do processo.
- (T01b) Ensaio de cenário: `LiveTestWidgetsFlutterBinding()` no lugar do binding do integration_test e a foto por `matchesGoldenFile`; os canais do path_provider e do package_info trocados.
- Cenário que toca num botão ligado só depois da conferência do motor: espere o botão acender; e `textoDe` devolve vazio num `Text.rich` com a própria chave: leia o `textSpan` (R09b).
- (Flutter) "Um toque segue" depois de um lance: a área do toque entra por cima só depois da resposta. Em volta do tabuleiro, o mesmo dedo que fez o lance já conta como o toque que segue (R12b).
- Cenário do emulador pode ser ensaiado no computador: um teste temporário, fora do commit, põe `IntegrationTestWidgetsFlutterBinding`, finge o canal `plugins.flutter.io/integration_test` e chama o grupo de cenários. Não vale para o que usa plugin de verdade (R12b).
- Na política de fábrica do integration_test, o quadro que o app pede sozinho é descartado, e um laço de quadros passa sem ser visto: para medir o app parado, `binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive`, e a de antes na volta (TEC-10).
- Item de lista preguiçosa fora da vista não existe para o `find`: seção nova no alto empurra as outras. No cenário, `scrollUntilVisible`; no teste de tela, uma tela mais alta (TEC-10).
- Conta em fatias: meça o maior passo, e não só o total. Um passo que chama outra conta com `deUmaVez` trava a tela do mesmo jeito (3,9 s na English); o teste conta quantas posições cada passo lê (R17).
- As capturas dos cenários viajam em base64 (test_driver/capturas.dart), nunca na lista de bytes do integration_test: eram uns 140 milhões de letras num JSON só, e o texto de uma falha num cenário, com letras fora do Latin-1, dobrava o tamanho, estourava a memória do app e perdia todas. O driver só grava com cenário falho por causa do `writeResponseOnFailure: true` (R14d).
- Mudou a ordem ou o lugar de algo na tela: procure com `grep` em integration_test/ os cenários que medem isso; a suíte não os roda (R14d).

## Build, SDK e Actions
- A versão do SDK só muda em sprint própria, longe de release, com o build do Actions como prova: a sessão do Code não tem tudo o que o build tem (no iCan, a sessão não tinha Android SDK e a versão nova pedia Gradle mais novo, o que só apareceu no Actions).
- Fixe no Actions a versão do SDK do último build verde, não "a versão desta sessão".
- O hook de início pode desfazer arquivos travados que o SDK da sessão altera ao instalar dependências; se a sprint muda as dependências de propósito, instale de novo e mande o arquivo de travas novo no commit.
- Workflow alterado: valide o YAML antes do commit (`python3 -c "import yaml,sys; yaml.safe_load(open(sys.argv[1]))" <arquivo>`).
- (R09a) `curl | zstd | ferramenta` que para no meio: o código de saída dos dois primeiros muda com o SIGPIPE (vistos: 23, 141 e 70). Decida pelo que a ferramenta diz, e exija 0 nos três só no fim do arquivo.
- Commit só em `docs/**`, `*.md` ou `.claude/**` não deve rodar o Actions (`paths-ignore`): poupa minutos da conta.
- (iCheckmate, TEC-02) A sessão do Code e o Actions usavam a mesma versão do Flutter (3.50.3); em 22/12 a sessão veio com a 3.50.4: vale o resultado do Actions. Só o que precisa do Android SDK (APK, Gradle, Stockfish nativo) fica para o Actions provar.
- O chat não baixa artefato do Actions (o download vai para um servidor que a rede dele não alcança): o que ele precisa conferir vai para um branch ou para a pré-release (TEC-02b).
- (Flutter 3.50) O Material saiu do SDK para o pacote `material_ui` (`flutter/material.dart` está obsoleto). Use `package:material_ui/material_ui.dart` e os delegates de `AppLocalizations.localizationsDelegates`, que já trazem a `GlobalMaterialLocalizations` do `material_ui`; a do `flutter_localizations` é de outro tipo e a tela não a acha.
- (Android) O tipo `profile` é criado pelo plugin Gradle do Flutter com `initWith(debug)`; no `build.gradle.kts` dá para configurá-lo com `getByName("profile")` dentro de `buildTypes`.
- (Android, TEC-08) Esse `initWith(debug)` também faz o CMake dos pacotes compilar em Debug, sem otimização: o Stockfish do APK de teste saía muitas vezes mais lento. Código nativo se confere no APK (procure o texto que só os asserts deixam), não pelo nome do tipo.
- (Code, TEC-08) Com `dl.google.com` liberado no ambiente, a sessão instala o SDK e o NDK na pasta temporária e compila um pacote nativo numa cópia do projeto (`:<pacote>:externalNativeBuildProfile`). Erro 429 do Maven Central: troque-o num roteiro `-I` por `https://maven-central.storage-download.googleapis.com/maven2/`, com o portal do Gradle só para `org.gradle.*`.
- (Code, C02b3) O mesmo caminho compila o Kotlin do app em 3 min (`:app:compileProfileKotlin`, `:app:lintProfile`), com o Gradle baixado de services.gradle.org e `android/local.properties` só na cópia.
- (Android, C02b3) Serviço em primeiro plano ligado com o app na tela: `startService`, e a resposta ao Dart só no `onStartCommand`, depois do `startForeground`. Com `startForegroundService`, parar logo em seguida derruba o app.

- (material_ui, R01) SnackBar com ação não some sozinho (`persist` padrão = `action != null`): passe `persist: false` quando o aviso tem prazo.
- (drift, R01) Na versão 1, o `make-migrations` só exporta o JSON; os auxiliares do teste de esquema saem de `dart run drift_dev schema generate drift_schemas/banco/ test/drift/banco/generated/`.
- (Actions, TEC-06) Cache com chave que não muda nunca é regravado: o `cache: gradle` do setup-java só olhava os .gradle e parou em 18/12, com os pacotes novos baixados a cada build. Ponha na chave o que muda o conteúdo (pubspec.lock) e use `restore-keys` para aproveitar o anterior.
- (Android, TEC-05) Com `--split-per-abi`, o plugin do Flutter soma 1000 x o número do processador ao versionCode (o arm64 viraria 2001), e um APK posterior com número menor não instala por cima: a pessoa teria de desinstalar e perder os dados. O `force-version-code-ignoring-abi=true` em `android/gradle.properties` mantém o do pubspec; não tirar.
- (Flutter 3.50, TEC-05) Para tirar do APK um asset de pacote, apague no `doLast` da tarefa `copyFlutterAssets<Tipo>`: ela não é mais uma `Copy` (não aceita `exclude`), e o `androidResources.ignoreAssetsPattern` não a alcança. O AssetManifest continua listando a imagem: só falha quem a pedir.
- (Gradle na sessão, TEC-05) Sem SDK do Android, dá para ensaiar um trecho do build.gradle.kts que só mexe numa tarefa: o Gradle do projeto baixa de services.gradle.org, e a tarefa do Flutter pode ser copiada para um projeto à parte.

## Erros e Diagnóstico
- Tratamento de erro vazio registra no capturador de erros; ignorar só com `// erro-ignorado: <motivo>` na linha ou na de cima, e um teste de guarda falha sem a marca.
- (sqlite3, TEC-03) O `toString()` do SqliteException traz o comando SQL e os parâmetros (nome e descrição do repertório); o do ArgumentError.value, o valor recusado. Para o Diagnóstico, só `mensagemTecnica` (código e message). O drift embrulha o erro do isolate em DriftRemoteException, às vezes duas vezes (erro do onUpgrade): desembrulhe em laço (`erroOriginal`).

- (arquivos, P01c) O file_selector saiu: no Android ele lê o arquivo inteiro para a memória, deixa uma cópia no cache e não tem "Salvar". No canal próprio, exceção que escapa do `onMethodCall` vai ao log do Android com a mensagem (que traz o `content://…` com o nome): o CanalDeArquivos.kt pega todas e responde só um código. O erro do `dart:io` traz o caminho: `mensagemTecnica` tira.
- (Kotlin na sessão, P01c) Sem SDK do Android, dá para conferir se o Kotlin compila com jars do Maven Central: kotlin-compiler-embeddable, org.robolectric:android-all e o flutter_embedding_debug de storage.googleapis.com/download.flutter.io, com o hash de bin/cache/engine.stamp (um arquivo por vez: em paralelo, erro 429).
- (testes, P04) Dois `flutter test` ao mesmo tempo na mesma pasta podem corromper `build/test_cache`: o compilador consome toda a memória e o comando trava. Rode um por vez (vários arquivos no mesmo comando); se acontecer, apague essa pasta.
- (cenários, P04) O teclado do emulador, ao abrir, pode apagar o texto que o `enterText` pôs antes dele: use `digitar`.

## Rede e serviços externos
- A sessão do Code não alcança sites externos: guarde respostas reais de amostra em `test/` e rode o teste de contrato agendado no Actions.

## Xadrez (iCheckmate, 18/12)
- `dartchess` e `chessground` (Lichess, GPL-3) não rodam na web: não há versão web do app; a bancada é o emulador Android.
- Arquivos do Chess Prep: PGN padrão, sem a cor do repertório no arquivo, com lances alternativos do próprio lado e transposições entre ramos. Detalhes em `docs/referencia/formato-chess-prep.md`; amostras em `test/amostras/chess_prep/`.
- Nomes de abertura: base do Lichess (`lichess-org/chess-openings`, CC0, arquivos a.tsv a e.tsv), busca pela posição (EPD), não pela sequência de lances, para pegar transposições.
- Chave da posição = 4 primeiros campos do `Position.fen` do dartchess: ele só escreve a casa de en passant quando a captura é legal, como a base; FEN montado à mão faz 1. e4 perder o nome (TEC-02).
- O `PgnGame.parsePgn` do dartchess não para no 2º jogo (só o `parseMultiGamePgn` corta, e só com linha em branco antes do "["): os lances dele entram na linha do 1º. Corte o texto antes (P05).
- O dartchess exporta uma classe `File` (coluna do tabuleiro): em arquivo que usa `dart:io`, importe com `hide File` (TEC-02).
- Roque vindo do chessground pode chegar como rei para a casa final (e1g1) ou para a torre (e1h1): normalize com `Position.normalizeMove` antes de jogar (TEC-02).
- `multistockfish` traz os três sabores (light, chess e variant) e os três compilam; só o light vai no APK (os outros saem no `packaging` do build.gradle.kts, TEC-05: o pacote só abre a biblioteca do sabor pedido). Só o light baixa a rede (de tests.stockfishchess.org) e só na compilação, com conferência de SHA-256 (TEC-02).
- Stockfish: FEN com peças demais (o dartchess aceita) faz o motor chamar `exit(1)`, que fecha o app inteiro: confira a contagem antes de mandar. O `Stockfish.create` tem prazo próprio de 5 s, que corre também em segundo plano (E01).
- `multistockfish` 0.7.1: `dispose()` manda "quit", espera 5 s e volta como se tivesse fechado mesmo quando o motor não sai; o aviso fica só no log do pacote. Quem diz é `diagnostics.phase`, que continua valendo depois do `dispose()`: `exited`, `failed`, `idle` e `unknown` contam como fechado. O app pode ser congelado no meio dos 5 s: decida pela fase, nunca pelo tempo (TEC-10).
- O Stockfish parado, com o processo aberto, dorme (até 0,002% de um núcleo no computador); buscando, usa um núcleo por thread. O sabor light compila para Linux e serve ao ensaio dos cenários de verdade: um programa que liga a entrada e a saída às funções `stockfish_light_*` (TEC-10).
- Cenário com o motor de verdade: sem `pumpAndSettle`, porque os números não param; e a 1ª linha nova pode chegar antes de o teste olhar: espere por ela, nunca pelo sumiço da velha (E01).
- `ChessboardEditor` do chessground: no arraste rápido o `onEditedSquare` só começa depois de uns 36 dp e pula a casa de onde o dedo saiu; e um toque cancelado pelo Android chega como peça solta fora (`onDiscardedPiece`). Os dois se resolvem com um `Listener` por fora (E03).
