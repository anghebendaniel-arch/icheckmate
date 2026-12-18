# CLAUDE.md

Regras de toda sessão neste repositório. Teto: 120 linhas. Para entrar regra nova, outra sai ou se junta a ela.

## Projeto
- iCheckmate: app de preparação de aberturas de xadrez (repertório, nome da abertura, treino e Stockfish). App Flutter; pacote Android `app.icheckmate`.
- Android é o produto. A bancada de teste é o emulador Android no Actions, com capturas que o Claude do chat confere. Sem promessa para iOS, web ou desktop: os pacotes de xadrez usados não rodam na web.
- Código aberto, licença GPL-3 (arquivo `LICENSE`), repositório público. Tudo o que entra aqui pode ser lido por qualquer pessoa.
- Estado, fila e pendências: `docs/ESTADO.md`. Regras de comportamento do app: `docs/regras-do-app.md`. Onde fica cada coisa: `docs/mapa-do-codigo.md`. Lições por assunto: `docs/aprendizados.md` (leia só a parte do assunto da tarefa). Formato dos arquivos do Chess Prep: `docs/referencia/formato-chess-prep.md`, com amostras em `test/amostras/chess_prep/`.
- Escopo: https://claude.ai/artifact/Kao6NatZKczNsEYsQP2HgL (o prompt traz a linha da funcionalidade; abra só se faltar informação).

## Regras
1. **Português do Brasil** na interface, na conversa, nos commits e em `docs/`. Textos de tela em `lib/l10n/app_pt.arb` (gerados com `flutter gen-l10n`, arquivos gerados vão no commit), nunca escritos direto no código. Nomes de abertura vêm da base do Lichess, em inglês.
2. **Offline primeiro, sem servidor do desenvolvedor.** Tudo é gravado no aparelho e o app funciona sem internet e sem conta. No MVP não há saída de dados. Saídas previstas para depois, todas opcionais e ligadas pela pessoa: login no Lichess e partidas públicas do Lichess e do Chess.com pelo nome de usuário (V2), explorador de aberturas do Lichess (V2), backup no Drive da pessoa (V2). Qualquer outra saída de dados, permissão nova ou serviço novo: pare, pergunte e escreva a seção "Política e loja" no resumo.
3. **Uma sprint por sessão, salvo junção combinada.** Um ID por conversa. Dois IDs só quando o prompt traz os dois na 1ª linha (`T03 + B01 — …`) e diz o motivo (pedido do Daniel, mesmo fluxo ou mesmos arquivos, ou economia sem perder teste); aí, um resumo com uma seção por ID, CTs por ID e commit começando pelos IDs (`T03+B01: …`). Outra tarefa que chegue na mesma conversa sem isso: peça para dividir antes de começar.
4. **Plano antes do código** quando o prompt disser esforço Alto ou Extra: responda em até 10 linhas (o que entendeu, o que não vai fazer, onde o prompt contradiz o código, dúvidas) e espere o "ok".
5. **Regras de xadrez e de negócio em Dart puro** (`lib/dominio/`), com teste: árvore do repertório, transposições, treino, sorteio de lances, velocidade, reconhecimento de abertura, importação de PGN. Teste de efeito de plataforma diz por que o efeito é esperado. Serviço com dublê (Stockfish, arquivos) tem um teste de que o app instala o serviço real.
6. **Falha visível.** Erro ao falar com o sistema ou com um serviço (Stockfish, arquivos, notificação, login, rede) não fica só no log: grave `<area>_ultimo_erro` (data, hora, ação e mensagem) e mostre numa tela de Diagnóstico. Nunca `onError` ou `catchError` vazio: registre no capturador de erros do app; se ignorar for o certo, escreva `// erro-ignorado: <motivo>` (um teste de guarda confere).
7. **Licenças.** Dependência nova (pacote, base de dados, fonte, ícone, som) só com licença compatível com GPL-3; o resumo diz o nome e a licença, e a tela de licenças do app a mostra.
8. **Segredos e dados pessoais nunca no repositório** (senhas, chaves, tokens, keystores, `.env`, repertórios reais); use segredos do GitHub Actions. Única exceção: a chave de depuração do app de teste, só para ele instalar por cima do anterior. Nunca publicar com ela.
9. **Amostras sintéticas.** Os testes de importação usam `test/amostras/chess_prep/`. Os arquivos reais do Chess Prep são do Daniel e ficam fora do repositório.
10. **Commit começa pelo ID:** `R01: criar repertório`.

## Banco de dados
O banco do aparelho vai ter dados reais (os repertórios do Daniel); nenhuma mudança pode apagá-los.
Para mudar tabelas: aumente a versão do esquema, escreva o passo novo da migração, gere os arquivos da ferramenta de banco, salve o esquema novo e acrescente um teste de migração com dados da versão anterior. Os arquivos gerados vão para o repositório. A sprint que criar o banco detalha aqui os comandos.

## Economia de uso
- Leia só os arquivos da tarefa e o resumo da sprint citada como molde; `grep` antes de abrir arquivo grande; nunca o diff inteiro de uma sprint anterior.
- Leitura grande no começo encarece todas as chamadas seguintes: prefira trechos (linhas, funções) a arquivos inteiros.
- Durante o trabalho, rode só os testes dos arquivos alterados (`flutter test --no-pub test/<arquivo>_test.dart`). Antes da suíte, procure com `grep` os testes que dependem do que mudou.
- `dart format` só nos arquivos alterados, nunca em pastas inteiras.
- Não rode o emulador, não capture telas, não dispare nem acompanhe o GitHub Actions: o Claude do chat confere a compilação e as capturas.

## Entrega (vale para todo prompt que não disser outra coisa)
1. No fim, uma vez e sozinhos (sem outros comandos encadeados, timeout de 600000 ms): `flutter analyze --no-pub` e o mesmo comando de testes do Actions. Se o `pubspec.yaml` mudou, `flutter pub get` antes.
2. Resumo em `docs/sprints/<ID>-<nome-curto>.md`, com no máximo 3.000 caracteres, e uma linha em `docs/sprints/README.md`, no mesmo commit. Seções: O que foi feito · Decisões · Banco · Casos de teste · O que os testes não cobrem · Política e loja (só se mudou dado, permissão, serviço ou licença) · Post-mortem (3 linhas: o que custou mais e o que evitaria).
3. Casos de teste: use só os números reservados no prompt, um por linha: `CT-000 · celular/emulador/ambos · passos · resultado esperado`. Fluxo novo com tela ganha cenário no emulador, com as capturas citadas pelo nome. Termine a seção com a linha "No emulador: <o que as capturas mostram, ou igual ao celular>".
4. Atualize `docs/ESTADO.md` (a sprint vai para "No main, esperando validação", com o commit) e, se mudou comportamento, `docs/regras-do-app.md`. Mockup aprovado no prompt: grave a seção em `docs/mockups/<ID>.md`.
5. `git pull --rebase origin main` e `git push origin HEAD:main HEAD:<branch da sessão>`, salvo se o prompt trouxer "Envio: só o branch da sessão". Texto sobre congelamento ou "depois de DD/MM" não é ordem de envio. Push recusado: diga o erro; não deixe o commit em outro branch sem avisar. Na dúvida sobre o destino, pergunte antes de enviar só ao branch.
6. Resposta final em até 10 linhas: o que mudou, se mudou o banco, o que testar.

## Pipeline (para saber, não para executar)
A TEC-02 escreve esta seção. Plano: a cada envio para o `main`, o GitHub Actions roda os testes, gera o APK de teste (pacote próprio de teste, instala ao lado do da loja) e o publica na pré-release `teste`; depois, um job abre o APK num emulador Android, roda os cenários de tela e guarda as capturas por 3 dias. Commit só em `docs/**`, `*.md` ou `.claude/**` não roda o Actions. O pacote da loja virá de um workflow manual, quando o app for à Play.
