# TEC-05: APK menor

## O que foi feito
- Uma compilação, dois APKs (`--split-per-abi`): `icheckmate-teste.apk` (arm64-v8a, celular; mesmo nome e link) e `icheckmate-emulador-x86_64.apk` (job emulador). O texto da pré-release diz qual instalar.
- Fora dos dois: os sabores chess e variant do Stockfish (`packaging`) e, do chessground, 40 conjuntos de peças e os tabuleiros (`doLast` da copyFlutterAssets).
- `force-version-code-ignoring-abi=true`: o versionCode continua o do pubspec (1), e o APK instala por cima.
- "Medir o APK" chama `ferramentas/apk/conferir.sh`, que falha antes de publicar se algo sobrar, faltar ou mudar.
- `test/guarda_do_apk_test.dart`: falha se o app passar a desenhar o que saiu do APK.

## Decisões
- O conferir.sh mostra todos os problemas de uma vez, e o passo confere os dois APKs mesmo que o 1º falhe. MB = 1.000.000 bytes, também no aviso de 45 MB.
- Falha também se não achar o aapt2: sem ele, o versionCode ficaria sem conferência.
- A fonte da sessão (Flutter 3.50.4) bate com o prompt; a 3.50.3 não está na sessão para comparar.

## Banco
Não muda (versão 4).

## Casos de teste
CT-126 · emulador · job build do Actions · a pré-release com os 2 APKs; o do celular só com arm64-v8a, sem os sabores chess e variant, com versionCode 1 e até 45 MB
CT-127 · emulador · job emulador com o APK x86_64 · o APK de verdade abre com as peças no tabuleiro pequeno (captura 01), motor_de_verdade verde só com o sabor light, e as peças aparecem nas capturas 02, 06 e 76
CT-128 · celular · instalar o APK novo por cima do atual · repertórios e posições iguais, "Versão" com build 1, peças no tabuleiro e o Stockfish calculando
No emulador: as mesmas capturas de antes, sem diferença.

## O que os testes não cobrem
- O Gradle com o plugin do Android (split, `packaging`, versionCode): só o Actions prova. Na sessão, ensaiei o trecho dos assets no Gradle 9.5.0 com uma cópia da tarefa (48 peças; 2ª vez sem refazer, com cache de configuração) e o conferir.sh com APKs montados e aapt2 falso (o certo e um por falha).
- Tamanho: antes, 101,3 MB; esperado, 37 (celular) e 38 (emulador). Quem mede é o chat.
- Tempo, antes (execução 51813731293): build 7,1 min (187 s no passo do APK), emulador 10,7 min. O depois é conferido pelo chat; o cache do Gradle ganha chave nova nesta execução.

## Post-mortem
- Custou mais: ensaiar o conferir.sh, um APK por falha.
- Evitaria: nada a refazer; as fontes já vinham conferidas no prompt.
- O Gradle do projeto roda na sessão para trechos sem o plugin do Android (anotado em aprendizados).
