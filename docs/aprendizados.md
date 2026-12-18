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
- (Flutter) Teste de tela com banco e stream aberto: uma gravação por `tester.runAsync`, com `pump` entre elas; rode arquivo de teste novo com `timeout`.

## Build, SDK e Actions
- A versão do SDK só muda em sprint própria, longe de release, com o build do Actions como prova: a sessão do Code não tem tudo o que o build tem (no iCan, a sessão não tinha Android SDK e a versão nova pedia Gradle mais novo, o que só apareceu no Actions).
- Fixe no Actions a versão do SDK do último build verde, não "a versão desta sessão".
- O hook de início pode desfazer arquivos travados que o SDK da sessão altera ao instalar dependências; se a sprint muda as dependências de propósito, instale de novo e mande o arquivo de travas novo no commit.
- Workflow alterado: valide o YAML antes do commit (`python3 -c "import yaml,sys; yaml.safe_load(open(sys.argv[1]))" <arquivo>`).
- Commit só em `docs/**`, `*.md` ou `.claude/**` não deve rodar o Actions (`paths-ignore`): poupa minutos da conta.

## Erros e Diagnóstico
- Tratamento de erro vazio registra no capturador de erros; ignorar só com `// erro-ignorado: <motivo>` na linha ou na de cima, e um teste de guarda falha sem a marca.

## Rede e serviços externos
- A sessão do Code não alcança sites externos: guarde respostas reais de amostra em `test/` e rode o teste de contrato agendado no Actions.

## Xadrez (iCheckmate, 18/12)
- `dartchess` e `chessground` (Lichess, GPL-3) não rodam na web: não há versão web do app; a bancada é o emulador Android.
- Arquivos do Chess Prep: PGN padrão, sem a cor do repertório no arquivo, com lances alternativos do próprio lado e transposições entre ramos. Detalhes em `docs/referencia/formato-chess-prep.md`; amostras em `test/amostras/chess_prep/`.
- Nomes de abertura: base do Lichess (`lichess-org/chess-openings`, CC0, arquivos a.tsv a e.tsv), busca pela posição (EPD), não pela sequência de lances, para pegar transposições.
