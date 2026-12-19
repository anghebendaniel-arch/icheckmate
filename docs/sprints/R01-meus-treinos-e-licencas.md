# R01 + POL-01: Meus treinos, banco e licenças (19/12/2026)

## R01: O que foi feito
- App abre em Meus treinos com a barra de baixo (`tela_principal.dart`); criar, editar, pesquisar, filtrar, lixeira com DESFAZER. A tela da TEC-02 virou `TelaTabuleiroLivre`.
- Banco drift v1 (`lib/dados/`), repositório com Stream; regras em `lib/dominio/repertorio.dart`. Esquema em `drift_schemas/`, travado por `test/drift/banco/esquema_test.dart`.
- TEC-02, 02b e 02c saíram do ESTADO (chat, 19/12, execução 50418029810).

## POL-01: O que foi feito
- Configurações → Sobre: Licenças (GPL-3, versão, pacotes) e Versão (package_info_plus).
- `registrarLicencas()` (base do Lichess, CC0) no `main()` e nos cenários.

## Decisões
- Versões: drift e drift_dev 2.36.0, drift_flutter 0.3.1, sqlite3 3.9.3, package_info_plus 10.2.2, build_runner 2.17.2.
- Datas em segundos; desempate pelo id. Tela vazia sem pesquisa e filtro.
- Gravação que falha: aviso e diálogo aberto (aprovado). SnackBar com `persist: false` (com ação, o padrão não some).

## Banco
v1: `repertorios` (id, nome 1–60, descricao padrão '', cor textEnum, capa_fen nula, criado_em, atualizado_em, apagado_em nula = fora da lixeira). Aparelho: `driftDatabase(name: 'icheckmate')`. Sem migração.

## Casos de teste
- CT-005 · emulador · 1ª abertura · Meus treinos vazio e a barra de 3 botões (01)
- CT-006 · emulador · Criar "Caro-Kann", descrição, Pretas · cartão de pretas com "Pretas · nenhum lance ainda" (05, 06)
- CT-007 · emulador · nome vazio ou só espaços · "Criar" desligado
- CT-008 · emulador · 3 repertórios, Pretas, "india" · ordem certa; só pretas; acha Índia do Rei (06, 07)
- CT-009 · emulador · ⋮ → Editar → Salvar · texto novo na ordem certa (08)
- CT-010 · emulador · ⋮ → lixeira → DESFAZER · some com aviso e volta (09)
- CT-011 · emulador · gravar, fechar e reabrir o banco do aparelho · continua lá (banco_real_abre)
- CT-012 · emulador · Configurações → Licenças · iCheckmate, versão, GPL-3, chessground, dartchess, drift, multistockfish e a base do Lichess (10, 11)

No emulador: 01 Meus treinos vazio; 02 a 04 o Tabuleiro livre; 05 a 11 os quadros A, A2, B, C e H.

## O que os testes não cobrem
- APK com as bibliotecas nativas novas (sqlite3, jni, path_provider, package_info_plus): sem Android SDK aqui, só o Actions prova.
- Lista de pacotes e versão real: só no emulador. Os cenários 02 a 09 rodaram aqui, no flutter-tester, sem captura.
- Instalar por cima sem perder dados: só no celular.

## Política e loja
Nada muda: os dados ficam no aparelho; nenhuma permissão nova. Licenças: MIT (drift, drift_flutter, drift_dev, sqlite3), BSD-3 (package_info_plus, build_runner, path_provider, jni, jni_flutter; cabeçalho JNI Apache-2.0); SQLite em domínio público.

## Post-mortem
- Custou mais: toque dentro do `runAsync` e o `persist` do SnackBar.
- Evitaria: as lições estão em `docs/aprendizados.md`.
- Cenários no flutter-tester, sem captura, acham erro antes do Actions.
