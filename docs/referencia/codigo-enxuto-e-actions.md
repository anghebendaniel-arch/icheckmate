# Código enxuto e Actions rápido (lições do iCan, 18/12/2026)

O iCan corrigiu estes pontos tarde, em sprints próprias (TEC-06 a TEC-09, TEC-16, TEC-19). O iCheckmate aplica desde cedo: o pipeline básico veio na TEC-02; lints, guardas, suíte em 2 partes e medição vieram na TEC-02b. Leia a parte do assunto da tarefa.

## O que o iCan mediu
| Medida | iCan | Meta do iCheckmate |
| --- | --- | --- |
| Tempo do Actions, do envio ao APK publicado | 19 a 24 min (últimas 12 execuções; tudo num job só, em sequência) | até 10 min, medido a cada sprint que mexer no workflow |
| Onde foi o tempo (execução de 10/12) | testes 551 s, APK 316 s, testes do Kotlin 93 s, web 58 s, preparar Java e Flutter 80 s, análise 33 s | testes e APK em paralelo |
| Suíte de testes | 968 s num processo, 495 s em dois, antes da TEC-16; 525 s depois de juntar os arquivos em 2 partes | cada parte até 3 min no Actions |
| Testes de tela | 878 de 3.314 casos (26%), e o perfil mostrou ~85% da CPU em montar e desenhar telas | regra em teste de domínio; tela só para o fluxo |
| Arquivos grandes | tela principal com 1.793 linhas dividida em 12 na TEC-06; hoje 51 de 292 arquivos passam de 500 linhas, o maior com 2.679 | telas até 400 linhas; o resto de `lib/` até 500 |
| Erros engolidos | 9 `catchError` vazios e 23 `debugPrint` sem destino achados na TEC-09 | teste de guarda desde o 1º dia |
| Dependências diretas | 29 | cada nova justificada, com licença (`docs/dependencias.md`) |

## Pipeline
**Já feito na TEC-02 do iCheckmate (18/12):** `paths-ignore` de docs; `concurrency` com `cancel-in-progress`; `runs-on` fixo; `timeout-minutes` por job; Flutter fixo (3.50.3, igual à sessão do Code); cache do Gradle e do Flutter/pub; liberar disco; APK de teste arm64 + x64 publicado na pré-release `teste`; job `emulador` que instala esse mesmo APK num emulador x86_64 (API 34), roda `integration_test` e guarda as capturas por 3 dias.

**Já feito na TEC-02b (19/12):** `flutter analyze --fatal-infos` no Actions e na Entrega (TEC-02b); suíte em 2 partes (`test/suite/`) com as 6 guardas, `--concurrency=2` (TEC-02b); `flutter drive` com limite de 15 min no `rodar.sh` (TEC-02b); capturas também no branch `capturas`, um único commit trocado a cada execução, porque o chat não baixa artefato (TEC-02b); medir: o resumo de toda sprint que mexer no workflow diz o tempo de cada job antes e a meta do depois, e o chat mede o depois na conferência (TEC-02b). Meta: até 10 min do envio ao APK publicado (no iCan eram 19 a 24 min).

**Já feito na TEC-05 (25/12):** APK menor: um por processador (`--split-per-abi`), sem os sabores chess e variant do Stockfish e sem as peças e os tabuleiros do chessground que o app não usa; de 101,3 MB (um APK para tudo) para uns 37 MB no do celular e 38 MB no do emulador (esperado; o chat mede), com `ferramentas/apk/conferir.sh` antes de publicar.

**Já feito na TEC-09 (31/12):** testes e APK ao mesmo tempo, porque a suíte passou de 3 min (292 s; o APK, 251 s; 11,0 min do envio ao APK publicado, execução 52971692723): `testes` e `build` em paralelo, `publicar` só com os dois verdes e `emulador` depois dele. Os APKs vão do `build` ao `publicar` num artefato de 1 dia, sem compressão, apagado no fim, para não pesar na cota de 0,5 GB. Aviso de tamanho do APK do celular em 50 MB. Medido depois: 6,5 min do envio ao APK publicado (antes, 11,0). A suíte continua num job só: dividi-la em matriz só se `testes` passar do tempo do `build`.

**Já feito na TEC-10 (31/12):** o `rodar.sh` mede por 30 s o processador do APK de teste aberto e parado e falha acima de 20% de um núcleo; o cenário `parado_de_verdade` faz o mesmo por 20 s, depois de usar o app. O APK já saiu nessa hora: o vermelho avisa sem segurá-lo.

**Já feito na TEC-11 (02/01):** o job `emulador` em duas partes ao mesmo tempo (`matrix`), porque o passo dos cenários chegou a 20,6 min em 31/12 (execução 53056539542; o `flutter drive`, a 18,5 dos 20 min do limite): 470 s de cenários na parte 1 e 426 s na 2, mais uns 3,5 min de compilação em cada. As capturas das duas vão juntas ao branch pelo job `capturas`. Meta: até 14 min por parte; o chat mede.

**Falta:**
- Antes da loja: rever o aviso de tamanho do APK (50 MB no de teste).
- Se o job `emulador` ficar lento: rodá-lo só quando `lib/`, `test/`, `integration_test/`, `android/`, `assets/` ou `pubspec.*` mudarem, e guardar o estado do emulador em cache.

## Código enxuto (o que os testes de guarda conferem)
| Guarda | Confere | Por quê (iCan) |
| --- | --- | --- |
| `test/suite/entradas_test.dart` | todo `*_test.dart` está em uma das 2 partes da suíte, uma vez só, num `group` com o próprio nome | TEC-16: juntar os arquivos cortou o tempo pela metade |
| `test/guarda_de_erros_test.dart` | nenhum `onError`/`catchError` vazio sem `// erro-ignorado: <motivo>` | TEC-09 |
| `test/guarda_de_tamanho_test.dart` | arquivos de `lib/telas/` até 400 linhas e o resto de `lib/` até 500, sem contar os gerados (`*.g.dart`, `*.steps.dart`, `lib/l10n/`) | TEC-06 a TEC-08 só dividiram depois de 1.793 linhas |
| `test/guarda_do_dominio_test.dart` | `lib/dominio/` não importa `package:flutter` nem pacotes de plataforma | regra em Dart puro roda rápido e é testável sem tela |
| `test/guarda_de_textos_test.dart` | nenhum texto de tela escrito direto no código em `lib/telas/` (`Text('…')` com literal) | no iCan, textos escaparam do `.arb` e uma sprint (V20) teve de levá-los de volta |
| `test/app/app_parado_test.dart` | o app inteiro parado, em qualquer aba e depois de sair de Aprender, do treino e do Conferir, não pede quadro, não lê o banco nem usa o Stockfish | o celular do Daniel esquentou em 31/12 (TEC-10) |
| `test/guarda_de_dependencias_test.dart` | toda dependência direta do `pubspec.yaml` tem linha em `docs/dependencias.md`, com licença | GPL-3: dependência nova precisa de licença compatível |

Limite só muda pelo post-mortem da semana, nunca dentro de uma sprint. Arquivo que passaria do limite é dividido na própria sprint (molde da TEC-06 do iCan: mover por script e conferir que nenhuma linha sumiu; ciclo de vida e ouvintes ficam na classe; `setState` chamado por um método da classe).

## Lints
- `analysis_options.yaml` da raiz do iCheckmate (TEC-02b): `flutter_lints` + `strict-casts`, `strict-inference`, `strict-raw-types` + `unawaited_futures`, `cancel_subscriptions`, `close_sinks` (os três da TEC-09 do iCan) e regras de `const` e `final`.
- O Actions roda `flutter analyze --fatal-infos` desde o 1º dia: começando limpo, nenhum aviso entra. No iCan isso não foi possível (125 avisos de "deprecated" vindos da diferença entre o Flutter da sessão e o do Actions); aqui, aviso de "deprecated" só aparece na sprint de troca de Flutter, que é própria.

## Desempenho do app (padrões que o iCan aprendeu na tela do hábito)
- Reconstruir só o pedaço que muda (`ValueListenableBuilder` por parte), nunca a tela inteira por um valor.
- Nada pesado antes da animação da rota terminar.
- Tabuleiro e grades em `RepaintBoundary`; um `GestureDetector` só, achando a casa pela posição.
- Stockfish nunca na thread da tela: a tela só lê o último resultado.
- Árvore do repertório consultada por posição (mapa de EPD para nó), não percorrida a cada lance; importar PGN grande em `Isolate.run`.
- Cálculo que passar de 8 ms vira candidato a otimizar ou a ir para um isolate.

## Limpeza periódica
A cada post-mortem semanal, o chat confere 4 números: maior arquivo de `lib/`, tempo da última execução do Actions, quantidade de dependências diretas e tamanho do APK de teste. Se algum piorou muito em uma semana, a mudança de regra (ou uma sprint `TEC` de limpeza) vem dali.

## Seção para o CLAUDE.md do iCheckmate (texto pronto; entra no lugar de uma regra se passar de 120 linhas)

```markdown
## Código enxuto (detalhes e motivos: `docs/referencia/codigo-enxuto-e-actions.md`)
- Testes de guarda conferem, em toda execução: arquivos de `lib/telas/` até 400 linhas e o resto de `lib/` até 500 (gerados fora); `lib/dominio/` sem Flutter; nenhum texto de tela fora do `.arb`; nenhum erro engolido; toda dependência em `docs/dependencias.md`; todo arquivo de teste numa das 2 partes de `test/suite/`.
- Arquivo que passaria do limite é dividido na própria sprint (mover por script, conferir que nenhuma linha sumiu). Limite só muda pelo post-mortem da semana.
- Teste de tela só para o fluxo; regra vai em teste de domínio, que roda sem montar tela.
- `flutter analyze --fatal-infos` sem nenhum aviso. Nada de `// ignore:` sem motivo na mesma linha.
```

E na Entrega, item 1: `flutter analyze --no-pub --fatal-infos` e o mesmo comando de testes do Actions (as 2 partes de `test/suite/`, com as guardas); arquivo de teste novo entra numa das partes (a guarda diz qual).
