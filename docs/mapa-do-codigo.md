# Mapa do código

Onde fica cada coisa no iCheckmate. Leia só a linha do assunto que vai mexer. Uma linha (ou poucas) por assunto: pasta, arquivos e as funções que importam. A sprint que cria ou move arquivo atualiza a linha no mesmo commit.

Formato de uma linha: `- Árvore do repertório e transposições: lib/dominio/arvore.dart (Dart puro, testável).`

## App
- Entrada e app: lib/main.dart (registro do Diagnóstico e capturador antes de tudo, `registrarLicencas`, cópia e banco do aparelho, `lerVersaoDoAparelho`); lib/app/icheckmate_app.dart (`ICheckmateApp`: recebe base, banco, leitor de versão e registro de erros; cria os repositórios; carrega a base uma vez só e a divide entre o Tabuleiro livre e o estudo; MaterialApp do material_ui, tema padrão claro e escuro, textos em pt).
- Serviços do app: lib/app/licencas.dart (`registrarLicencas`: base do Lichess na tela de licenças); lib/app/versao.dart (`VersaoDoApp`, `lerVersaoDoAparelho`, package_info_plus); lib/app/relatar_erro.dart (`relatarErro(erro, pilha, AcaoDoApp)` → `FlutterError.reportError` com `DetalhesDoErroDoApp`; `instalarCapturadorDeErros`: FlutterError.onError e PlatformDispatcher.onError, mantém o tratador anterior e devolve quem o põe de volta).
- Barra de baixo: lib/telas/tela_principal.dart (`TelaPrincipal`: NavigationBar, IndexedStack, PopScope; chaves `aba-meus-treinos`, `aba-tabuleiro-livre`, `aba-configuracoes`).
- Meus treinos: lib/telas/meus_treinos.dart (`TelaMeusTreinos`: pesquisa, filtro, lista com os resumos da árvore, lixeira com DESFAZER, abre o estudo); cartão e mini tabuleiro com a capa em lib/telas/cartao_de_repertorio.dart; diálogo Novo/Editar em lib/telas/dialogo_de_repertorio.dart. Chaves `criar-repertorio`, `pesquisa`, `filtro-<todos|brancas|pretas>`, `cartao-<id>`, `menu-<id>`, `campo-nome`, `campo-descricao`, `cor-<brancas|pretas>`, `confirmar-dialogo`.
- Estudo do repertório (R02b, R03, A01, R07): lib/telas/estudo.dart (`TelaDoEstudo`: estado, linha atual que segue a árvore, gravar, apagar, desfazer, capa); barra de cima em estudo_barra.dart; avisos com DESFAZER em estudo_aviso.dart; nome da abertura, tabuleiro, botões e painel em estudo_corpo.dart; os botões em estudo_navegacao.dart (7 no estudo, com « e »; 5 no Tabuleiro livre); fichas em fichas_da_linha.dart (o Tabuleiro livre reusa); "↔", lances guardados e a confirmação do 🗑 em estudo_painel.dart; o que a tela mostra, calculado uma vez por árvore ou linha (nomes, setas, `GameData`), em estudo_vista.dart; nome em 2 linhas em nome_da_abertura.dart (o A03 reusa). Chaves `estudo-tabuleiro`, `estudo-nome-1`, `estudo-nome-2`, `estudo-virar`, `estudo-inicio`, `estudo-voltar`, `estudo-avancar`, `estudo-fim`, `estudo-bifurcacao-anterior`, `estudo-bifurcacao-proxima`, `estudo-menu`, `estudo-capa`, `ficha-<i>`, `outro-caminho`, `lance-<id>`, `apagar-<id>`, `confirmar-apagar`.
- Configurações: lib/telas/configuracoes.dart (`TelaConfiguracoes`, `TituloDaSecao`; chaves `diagnostico`, `licencas`, `versao`).
- Diagnóstico (TEC-03): registro em lib/app/registro_de_erros.dart (`RegistroDeErros`: `diagnostico.json` na pasta de suporte, gravação com temporário e rename, uma por vez, aviso depois do quadro; `abrirRegistroDoAparelho`); áreas, ações e JSON em lib/dominio/diagnostico.dart (`AreaDoDiagnostico`, `AcaoDoApp`, `ErroRegistrado`); mensagem sem dados da pessoa em lib/dados/mensagem_tecnica.dart (`mensagemTecnica`); tela em lib/telas/diagnostico.dart (`TelaDiagnostico`; chaves `area-<area>`, `diagnostico-versao`, `copiar-tudo`, `limpar-diagnostico`); nomes na tela e texto copiado em lib/telas/diagnostico_textos.dart (`textoDoDiagnostico`).
- Tabuleiro livre (nome em 2 linhas, tabuleiro, 5 botões e fichas; A03): lib/telas/tabuleiro_livre.dart (`TelaTabuleiroLivre`; reusa `NomeDaAbertura`, `NavegacaoDoEstudo` e `FichasDaLinha`; chaves `tabuleiro`, `estudo-nome-1`, `estudo-nome-2`, `estudo-*` dos botões e `ficha-<i>`).

## Banco (lib/dados/)
- Esquema: lib/dados/banco.dart (`BancoDoApp`, `versaoDoEsquema`, tabelas `Repertorios` → `LinhaDeRepertorio`, `Posicoes` → `LinhaDePosicao`, `Lances` → `LinhaDeLance`; migração `stepByStep` e chaves estrangeiras ligadas); gerados banco.g.dart e banco.steps.dart; esquemas salvos em drift_schemas/banco/; build.yaml na raiz; comandos no CLAUDE.md.
- Erros do banco: lib/dados/erros_do_banco.dart (`BancoDeVersaoMaior`, lançada no onUpgrade; `erroOriginal` tira os embrulhos do drift, em laço; `ehBancoDeVersaoMaior`).
- Abrir no aparelho: lib/dados/conexao.dart (`abrirBancoDoAparelho`, arquivo `icheckmate`; `caminhoDoBancoDoAparelho`, `copiarBancoAntesDeAbrir`); testes usam `NativeDatabase.memory()`.
- Cópia antes de migrar (sem Flutter): lib/dados/copia_antes_da_migracao.dart (`copiarAntesDeMigrar`, `ResultadoDaCopia`).
- Árvore no banco: lib/dados/repositorio_da_arvore.dart (`observarArvore`, `observarResumos`, `gravarLance`, `apagarRamo`, `restaurarRamo`, `escolherCapa`).
- Repertórios: lib/dados/repositorio_de_repertorios.dart (`observarAtivos`, `criar`, `editar`, `moverParaALixeira`, `desfazerLixeira`).
- Textos de tela: lib/l10n/app_pt.arb, com l10n.yaml na raiz; `flutter gen-l10n` gera lib/l10n/app_localizations*.dart (no commit).

## Domínio (Dart puro, lib/dominio/)
- Nome da abertura pela posição: lib/dominio/aberturas.dart (`BaseDeAberturas.deTsv`, `daLinha`, `chaveDaPosicao`, `posicoesDaLinha`); carregamento dos assets com compute em lib/app/carregar_aberturas.dart.
- Árvore do repertório (transposição, caminho mais curto, outro caminho, capa, lance que repete, plano de apagar): lib/dominio/arvore.dart (`ArvoreDoRepertorio`, `chaveInicial`, `posicaoDaChave`).
- Linha jogada no Tabuleiro livre (lance legal, roque, fim de partida, posição mostrada e navegação, corte da linha): lib/dominio/linha_jogada.dart (`LinhaJogada`). Bifurcações do estudo: `LinhaDoEstudo.bifurcacaoAnterior` e `proximaBifurcacao` em lib/dominio/linha_do_estudo.dart (R07).
- Linha atual do estudo (voltar, ficha, ▶, ⏭, outro caminho, corte depois de mudar a árvore), numeração dos lances, nome em 2 linhas e o R − 1 do 🗑: lib/dominio/linha_do_estudo.dart (`LinhaDoEstudo`, `lanceNumerado`, `textoDoCaminho`, `NomeEmDuasLinhas`, `posicoesDepoisDoLanceApagado`).
- Repertório (limites, espaços, nome válido, pesquisa sem acento, filtro e ordem): lib/dominio/repertorio.dart (`Repertorio`, `CorDoRepertorio`, `normalizar`, `filtrarEOrdenar`).
- Base de aberturas do Lichess (CC0): assets/aberturas/a.tsv a e.tsv, origem e SHA-256 em assets/aberturas/ORIGEM.md.

## Testes e bancada
- Testes de domínio, banco e tela: test/dominio/, test/dados/, test/telas/ (app inteiro com banco em memória: test/apoio/app_de_teste.dart; árvores pelo repositório: test/apoio/arvore_de_teste.dart, `gravarLinha`); esquema e migrações do banco: test/drift/banco/ (`esquema_test.dart`, `migration_test.dart`); serviços reais no main.dart: test/app/servicos_reais_test.dart.
- Suíte em 2 partes: test/suite/parte_1.dart e parte_2.dart (import + group de cada `*_test.dart`, com `// tempo-medido`); test/suite/entradas_test.dart confere que cada arquivo está em uma parte só e diz onde pôr o novo.
- Testes de guarda do código enxuto: test/guarda_de_erros_test.dart, guarda_de_tamanho_test.dart (limites no topo), guarda_do_dominio_test.dart, guarda_de_textos_test.dart, guarda_de_dependencias_test.dart; apoio comum em test/apoio_das_guardas.dart. Lints: analysis_options.yaml na raiz.
- Dependências, versões e licenças: docs/dependencias.md (a guarda de dependências confere contra o pubspec.yaml).
- Cenários do emulador: integration_test/cenarios_test.dart, com os auxiliares em integration_test/apoio_dos_cenarios.dart (`abrirApp` devolve banco e repositórios, `capturar`, `esperar`, `jogar` com orientação, `criarComArvore`); driver que grava as capturas: test_driver/integration_test.dart; roteiro do job: ferramentas/emulador/rodar.sh (flutter drive com limite de 15 min).
- Workflow: .github/workflows/android.yml (jobs build e emulador; capturas também no branch capturas; detalhes no CLAUDE.md, seção Pipeline).

## Android
- android/app/build.gradle.kts: tipo profile = APK de teste (`.teste`, "iCheckmate teste"), chave android/app/debug.keystore (versionada, regra 8); nome do app no manifest por `${nomeDoApp}`.
- Ícone (POL-02): ferramentas/icone/gerar_icone.py gera, a partir de ferramentas/icone/pecas/ (cburnett, ORIGEM.md), os SVG de ferramentas/icone/svg/, os PNG de android/app/src/main/res/mipmap-* (frente, mono, ic_launcher) e de src/profile/res/mipmap-* (azuis), as cores `icone_fundo` (values/cores_do_icone.xml) e docs/loja/icone-play-512.png; o XML adaptável é mipmap-anydpi-v26/ic_launcher.xml.
