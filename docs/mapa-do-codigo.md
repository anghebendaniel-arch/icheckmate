# Mapa do código

Onde fica cada coisa no iCheckmate. Leia só a linha do assunto que vai mexer. Uma linha (ou poucas) por assunto: pasta, arquivos e as funções que importam. A sprint que cria ou move arquivo atualiza a linha no mesmo commit.

Formato de uma linha: `- Árvore do repertório e transposições: lib/dominio/arvore.dart (Dart puro, testável).`

## App
- Entrada e app: lib/main.dart (passa `carregarAberturasDosAssets` ao app); lib/app/icheckmate_app.dart (`ICheckmateApp`: MaterialApp do pacote material_ui, tema padrão claro e escuro, textos em pt).
- Tela inicial provisória (tabuleiro, nome da abertura, Recomeçar): lib/telas/tela_inicial.dart (`TelaInicial`; chaves `tabuleiro`, `nome-da-abertura`, `recomecar`).
- Textos de tela: lib/l10n/app_pt.arb, com l10n.yaml na raiz; `flutter gen-l10n` gera lib/l10n/app_localizations*.dart (no commit).

## Domínio (Dart puro, lib/dominio/)
- Nome da abertura pela posição: lib/dominio/aberturas.dart (`BaseDeAberturas.deTsv`, `daLinha`, `chaveDaPosicao`, `posicoesDaLinha`); carregamento dos assets com compute em lib/app/carregar_aberturas.dart.
- Linha jogada no tabuleiro (lance legal, roque, fim de partida): lib/dominio/linha_jogada.dart (`LinhaJogada.jogar`).
- Base de aberturas do Lichess (CC0): assets/aberturas/a.tsv a e.tsv, origem e SHA-256 em assets/aberturas/ORIGEM.md.

## Testes e bancada
- Testes de domínio e de tela: test/dominio/, test/telas/.
- Suíte em 2 partes: test/suite/parte_1.dart e parte_2.dart (import + group de cada `*_test.dart`, com `// tempo-medido`); test/suite/entradas_test.dart confere que cada arquivo está em uma parte só e diz onde pôr o novo.
- Testes de guarda do código enxuto: test/guarda_de_erros_test.dart, guarda_de_tamanho_test.dart (limites no topo), guarda_do_dominio_test.dart, guarda_de_textos_test.dart, guarda_de_dependencias_test.dart; apoio comum em test/apoio_das_guardas.dart. Lints: analysis_options.yaml na raiz.
- Dependências, versões e licenças: docs/dependencias.md (a guarda de dependências confere contra o pubspec.yaml).
- Cenários do emulador: integration_test/cenarios_test.dart; driver que grava as capturas: test_driver/integration_test.dart; roteiro do job: ferramentas/emulador/rodar.sh (flutter drive com limite de 15 min).
- Workflow: .github/workflows/android.yml (jobs build e emulador; capturas também no branch capturas; detalhes no CLAUDE.md, seção Pipeline).

## Android
- android/app/build.gradle.kts: tipo profile = APK de teste (`.teste`, "iCheckmate teste"), chave android/app/debug.keystore (versionada, regra 8); nome do app no manifest por `${nomeDoApp}`.
