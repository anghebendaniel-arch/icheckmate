# TEC-08: Stockfish otimizado no APK de teste e no emulador

## O que foi feito
- `android/stockfish_otimizado.cmake` põe o CMake em Release, e o `android/build.gradle.kts` o passa só ao `multistockfish_light`: -O3 e -DNDEBUG em debug, profile e release.
- `ferramentas/apk/conferir.sh` recusa o APK se a biblioteca do Stockfish tiver o texto que só os asserts deixam (`StockfishLight/src/`).
- `test/guarda_do_apk_test.dart` confere que o arquivo existe e que o Gradle o usa.

## Decisões
- O arquivo incluído, e não `-DCMAKE_BUILD_TYPE=Release`: o Gradle já passa Debug, e a documentação não diz qual dos dois vale.
- chess e variant ficam como estão: não vão no APK.
- Os símbolos de depuração (-g do NDK) também trazem aquele texto. O Gradle os tira ao montar o APK (o publicado não tem nenhum); se um dia parar de tirar, o conferir.sh acusará à toa.
- Para a prova, o Daniel liberou `dl.google.com` e `tests.stockfishchess.org` no ambiente do Code.

## Banco
Não muda (versão 4). As análises guardadas continuam valendo.

## Casos de teste
Nenhum novo. No celular, a prova é o CT-195 (minutos da análise) com o APK novo.
No emulador: `analise_de_verdade` tem de passar; as capturas são as mesmas.

## O que os testes não cobrem
- Provado na sessão, numa cópia do projeto, com Gradle 9.5.0, plugin do Android 9.3.1, NDK 28.2 e Flutter 3.50.4: `externalNativeBuildProfile` compila; o argumento chega só ao light; o Gradle pede Debug, e os 26 arquivos saem com -O3 e -DNDEBUG em arm64-v8a, x86_64 e armeabi-v7a. A rede neural era de mentira (o host dela é bloqueado), o que não muda as opções.
- Provado no conferir.sh: acusa o APK publicado de aa25432; não acusa as bibliotecas novas (arm64 e x86_64) sem os símbolos.
- Só o Actions prova: o APK inteiro com o Flutter 3.50.3, o tempo do build (até 10 min; antes 7,6), o tamanho do APK, a velocidade da análise e `analise_de_verdade` verde.

## Post-mortem
- Custou mais: fazer o Gradle rodar na sessão (hosts bloqueados e o Maven Central recusando pedidos demais, erro 429).
- Evitaria: usar desde o começo o espelho do Google para o Maven Central e uma rede de mentira.
- O Gradle com o plugin do Android agora roda na sessão (anotado em aprendizados).
