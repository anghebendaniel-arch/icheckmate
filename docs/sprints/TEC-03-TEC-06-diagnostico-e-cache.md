# TEC-03 + TEC-06: Diagnóstico e cache do Actions

Junção pedida pelo Daniel (22/12) para economizar execuções do Actions.

## TEC-03 · Diagnóstico
### O que foi feito
- Configurações → Ajuda → Diagnóstico: último erro de 4 áreas, versões, "Copiar tudo" e "Limpar". Meus treinos com banco de versão maior: "Atualize o iCheckmate", sem "Criar".
- `relatarErro(erro, pilha, AcaoDoApp)`; capturador no main.dart grava em `diagnostico.json` (pasta de suporte) e chama o tratador anterior.
- estudo.dart: o aviso com DESFAZER foi para estudo_aviso.dart (378 linhas).
### Decisões
- A mensagem técnica sai de `mensagemTecnica`, que só lê campos sem dados da pessoa; FEN vira `<posição>`.
- `erroOriginal` desembrulha em laço DriftRemoteException (vem dupla do onUpgrade), DriftWrappedException e CouldNotRollBackException.
- `BancoDeVersaoMaior` é lançada antes da transação: nada grava.
- O aviso às telas vai num pós-quadro.

## TEC-06 · cache do Actions
- `cache: gradle` do setup-java trocado por `actions/cache@v6` por job (`gradle-build-`, `gradle-emulador-`), chave com `.gradle*`, wrapper e `pubspec.lock`, com `restore-keys`; antes do `pub get`.
- NDK 28.2.13676358 (lido no FlutterExtension.kt da tag 3.50.3) e CMake 3.22.1 num cache só.

## Banco
Tabelas e versão iguais (2). Abrir banco de versão maior lança `BancoDeVersaoMaior` e o arquivo fica igual (teste com `user_version` 3, direto e no isolate).

## Casos de teste
CT-033 · ambos · Configurações → Diagnóstico, sem erros · 4 áreas com "Nenhum erro registrado", versão, "Versão 2" e "Limpar" apagado
CT-034 · emulador · erro de disco cheio ao gravar um repertório · cartão vermelho em Repertórios com data, ação e mensagem, sem o nome do repertório
CT-035 · celular · "Copiar tudo" e colar numa conversa · texto com a versão do app, a do banco e as 4 áreas
CT-036 · emulador · "Limpar" com um erro (teste de tela) · volta a "Nenhum erro registrado"; os repertórios continuam
CT-037 · emulador · abrir com banco de versão maior · "Atualize o iCheckmate", sem "Criar"; o banco não muda
CT-038 · emulador · 2ª execução do Actions depois desta sprint (o chat confere no log) · não baixa o NDK nem os pacotes do Gradle; tempo dos jobs menor que o de antes
No emulador: 10 mostra o item novo; 22, 23 e 24, os quadros B, C e D do mockup.

## O que os testes não cobrem
- Ganho dos caches: a 1ª execução cria, a 2ª mostra. Antes (execução 51085592425): build 7,4 min (APK 291 s; NDK e CMake 118 s), emulador 7,4 min.
- Gravar na pasta de suporte do Android real e o backup do arquivo.

## Política e loja
Sem permissão, serviço ou dependência nova. `diagnostico.json` entra no backup automático do Android, como o banco; não tem dado pessoal (sem nomes, descrições, posições nem pilha). Nada sai do aparelho sozinho.

## Post-mortem
- Custou mais: embrulhos do drift e mensagem sem dados da pessoa.
- Evitaria: ler o communication.dart do drift antes do plano.
- O aviso pós-quadro pede 2 pumps nos testes de tela.
