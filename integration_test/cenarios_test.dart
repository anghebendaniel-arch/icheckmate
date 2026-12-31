// Cenários de tela do emulador (TEC-02). Rodam no job "emulador" do
// .github/workflows/android.yml, por ferramentas/emulador/rodar.sh:
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/cenarios_test.dart
// Cada capturar(tester, '<nome>') vira capturas/<nome>.png, no artefato
// capturas-emulador e no branch capturas, mesmo se um cenário falhar. Cenário novo: um testWidgets a mais
// neste arquivo (ou em cenarios_de_importar.dart, cenarios_de_exportar.dart,
// cenarios_de_colar.dart, cenarios_do_treino.dart, cenarios_dos_treinos.dart,
// cenarios_de_escolher.dart, cenarios_do_plano.dart, cenarios_do_motor.dart,
// cenarios_de_montar.dart, cenarios_dos_prontos.dart, cenarios_da_revisao.dart,
// cenarios_de_conferir.dart, cenarios_da_montagem.dart, cenarios_de_continuar.dart
// cenarios_de_rever.dart, cenarios_das_partidas.dart, cenarios_das_saidas.dart,
// cenarios_da_analise.dart, cenarios_do_ritmo.dart, cenarios_de_aprender.dart e
// cenario_do_app_parado.dart,
// chamados pelo main() daqui), com o nome da captura começando pelo número
// seguinte (179-…). Texto só pela função digitar.
// Os auxiliares (abrirApp, capturar, esperar, jogar…) ficam em
// apoio_dos_cenarios.dart. Cada cenário abre o app num banco em memória novo,
// fechado no fim; só o banco_real_abre usa o banco do aparelho (o
// 24-banco-mais-novo usa um arquivo próprio, apagado no fim).
import 'dart:io' as io;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/medidor.dart';
import 'package:icheckmate/app/pagina_no_navegador.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/conexao.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/uso_do_motor.dart';
import 'package:icheckmate/telas/barra_de_baixo.dart';
import 'package:icheckmate/telas/diagnostico.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../test/apoio/medidor_falso.dart';
import '../test/apoio/treinos_de_teste.dart';
import 'apoio_dos_cenarios.dart';
import 'cenario_do_app_parado.dart';
import 'cenarios_da_analise.dart';
import 'cenarios_da_montagem.dart';
import 'cenarios_da_prova.dart';
import 'cenarios_da_revisao.dart';
import 'cenarios_das_partidas.dart';
import 'cenarios_das_saidas.dart';
import 'cenarios_de_aprender.dart';
import 'cenarios_de_colar.dart';
import 'cenarios_de_conferir.dart';
import 'cenarios_de_continuar.dart';
import 'cenarios_de_escolher.dart';
import 'cenarios_de_exportar.dart';
import 'cenarios_de_importar.dart';
import 'cenarios_de_montar.dart';
import 'cenarios_de_rever.dart';
import 'cenarios_do_motor.dart';
import 'cenarios_do_plano.dart';
import 'cenarios_do_ritmo.dart';
import 'cenarios_do_treino.dart';
import 'cenarios_dos_prontos.dart';
import 'cenarios_dos_treinos.dart';

void main() {
  binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUp(reiniciarCaptura);

  testWidgets('02-posicao-inicial', (tester) async {
    await abrirApp(tester);
    await abrirTabuleiroLivre(tester);
    expect(nomeNaTela(tester), 'Posição inicial');
    expect(chave('estudo-fim'), findsOneWidget);
    expect(chave('estudo-bifurcacao-anterior'), findsNothing);
    expect(fichas(tester), isEmpty);
    await capturar(tester, '02-posicao-inicial');
  });

  testWidgets('03-italiana, 04-lance-anterior, 19-outra-linha e 20-virado', (
    tester,
  ) async {
    await abrirApp(tester);
    await abrirTabuleiroLivre(tester);
    bool ligado(String c) =>
        tester.widget<IconButton>(chave(c)).onPressed != null;
    bool destacada(int i) =>
        tester
            .widget<Text>(
              find.descendant(
                of: chave('ficha-$i'),
                matching: find.byType(Text),
              ),
            )
            .style
            ?.fontWeight ==
        FontWeight.w600;
    // 1. e4 e5 2. Nf3 Nc6 3. Bc4
    await jogar(tester, 'e2', 'e4');
    await jogar(tester, 'e7', 'e5');
    await jogar(tester, 'g1', 'f3');
    await jogar(tester, 'b8', 'c6');
    await jogar(tester, 'f1', 'c4');
    await esperarNome(tester, 'C50 Italian Game');
    expect(fichas(tester), ['1. e4', 'e5', '2. Nf3', 'Nc6', '3. Bc4']);
    expect(destacada(4), isTrue);
    await capturar(tester, '03-italiana');

    // ◀ ◀: a linha fica, a ficha de 2. Nf3 fica destacada.
    await tester.tap(chave('estudo-voltar'));
    await tester.pumpAndSettle();
    await tester.tap(chave('estudo-voltar'));
    await tester.pumpAndSettle();
    expect(nomeNaTela(tester), "C40 King's Knight Opening");
    expect(fichas(tester), hasLength(5));
    expect(destacada(2), isTrue);
    expect(ligado('estudo-avancar'), isTrue);
    expect(ligado('estudo-fim'), isTrue);
    await capturar(tester, '04-lance-anterior');

    // 2… d6: a linha antiga some.
    await jogar(tester, 'd7', 'd6');
    expect(nomeNaTela(tester), 'C41 Philidor Defense');
    expect(fichas(tester), ['1. e4', 'e5', '2. Nf3', 'd6']);
    await capturar(tester, '19-outra-linha');

    await tester.tap(chave('estudo-virar'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Chessboard>(chave('tabuleiro')).orientation,
      Side.black,
    );
    await capturar(tester, '20-virado');
  });

  testWidgets('05-novo-repertorio e 06-meus-treinos', (tester) async {
    final repo = (await abrirApp(tester)).repertorios;
    expect(find.text('Nenhum repertório ainda'), findsOneWidget);

    await tester.tap(chave('criar-repertorio'));
    await tester.pumpAndSettle();
    await tester.tap(chave('menu-novo-repertorio'));
    await tester.pumpAndSettle();
    await digitar(tester, chave('campo-nome'), 'Caro-Kann');
    await digitar(tester, chave('campo-descricao'), descricaoDaCaro);
    // O teclado cobriria os botões da cor.
    await fecharTeclado(tester);
    await tester.tap(chave('cor-pretas'));
    await capturar(tester, '05-novo-repertorio');

    // "Criar" abre o estudo do repertório novo (R02b); ← volta.
    await tester.tap(chave('confirmar-dialogo'));
    await esperar(tester, chave('estudo-tabuleiro'));
    expect(find.text('Novo repertório'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await esperar(tester, find.text('Pretas · nenhum lance ainda'));

    await repo.criar(
      nome: 'Abert. Inglesa',
      descricao: 'Sistema com g3 e Bg2 contra tudo',
      cor: CorDoRepertorio.brancas,
    );
    await repo.criar(
      nome: 'Índia do Rei',
      descricao: 'Contra d4, c4 e Nf3',
      cor: CorDoRepertorio.pretas,
    );
    await esperar(tester, find.text('Índia do Rei'));
    FocusManager.instance.primaryFocus?.unfocus();
    expect(nomesNaTela(tester, nomes), [
      'Abert. Inglesa',
      'Caro-Kann',
      'Índia do Rei',
    ]);
    await capturar(tester, '06-meus-treinos');

    await digitar(tester, chave('pesquisa'), 'india');
    await tester.pumpAndSettle();
    expect(nomesNaTela(tester, nomes), ['Índia do Rei']);
  });

  testWidgets('07-filtro-pretas-escuro', (tester) async {
    temaEscuro(tester);
    final repo = (await abrirApp(tester)).repertorios;
    await tresRepertorios(tester, repo);
    await tester.tap(chave('filtro-pretas'));
    await tester.pumpAndSettle();
    expect(nomesNaTela(tester, nomes), ['Caro-Kann', 'Índia do Rei']);
    await capturar(tester, '07-filtro-pretas-escuro');
  });

  testWidgets('08-menu-do-cartao', (tester) async {
    final repo = (await abrirApp(tester)).repertorios;
    final ids = await tresRepertorios(tester, repo);
    await tester.tap(chave('menu-${ids['Abert. Inglesa']}'));
    await tester.pumpAndSettle();
    expect(find.text('Editar nome e descrição'), findsOneWidget);
    expect(find.text('Mover para a lixeira'), findsOneWidget);
    await capturar(tester, '08-menu-do-cartao');

    // Editar: o nome novo muda a ordem.
    await tester.tap(find.text('Editar nome e descrição'));
    await tester.pumpAndSettle();
    await digitar(tester, chave('campo-nome'), 'Inglesa');
    await tester.tap(chave('confirmar-dialogo'));
    await esperar(tester, find.text('Inglesa'));
    expect(nomesNaTela(tester, nomes), [
      'Caro-Kann',
      'Índia do Rei',
      'Inglesa',
    ]);
  });

  testWidgets('09-lixeira-desfazer', (tester) async {
    final repo = (await abrirApp(tester)).repertorios;
    final ids = await tresRepertorios(tester, repo);
    final caro = ids['Caro-Kann']!;
    await tester.tap(chave('menu-$caro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mover para a lixeira'));
    await esperar(tester, find.text('DESFAZER'));
    expect(chave('cartao-$caro'), findsNothing);
    expect(find.text('“Caro-Kann” foi para a lixeira'), findsOneWidget);
    await capturar(tester, '09-lixeira-desfazer');

    await tester.tap(find.text('DESFAZER'));
    await esperar(tester, chave('cartao-$caro'));
    expect(nomesNaTela(tester, nomes), [
      'Abert. Inglesa',
      'Caro-Kann',
      'Índia do Rei',
    ]);
  });

  testWidgets('10-configuracoes, 11-licencas e 86-licenca-dos-prontos', (
    tester,
  ) async {
    final paginas = <Uri>[];
    await abrirApp(tester, abrirPagina: (uri) async => paginas.add(uri));
    await tester.tap(chave('aba-configuracoes'));
    await tester.pumpAndSettle();
    expect(chave('motor-tempo'), findsOneWidget);
    expect(chave('motor-linhas'), findsOneWidget);
    expect(find.text('Minhas partidas'), findsOneWidget);
    // Do topo, sem rolar: o resto da lista fica embaixo da dobra.
    await capturar(tester, '10-configuracoes');

    await rolarConfiguracoes(tester, 'diagnostico');
    expect(find.text('Ajuda'), findsOneWidget);
    expect(find.text('Nenhum erro registrado'), findsOneWidget);
    // Versão lida do APK instalado (package_info_plus).
    await rolarConfiguracoes(tester, 'versao');
    await esperar(
      tester,
      find.descendant(
        of: chave('versao'),
        matching: find.textContaining('(build '),
      ),
    );

    // CT-129: a política, com o navegador falso (POL-04).
    await tester.ensureVisible(chave('politica'));
    await tester.pumpAndSettle();
    await tester.tap(chave('politica'));
    await tester.pumpAndSettle();
    expect(paginas, [enderecoDaPolitica]);

    String notices;
    try {
      notices = await lerNotices();
    } catch (_) {
      fail('o app não tem o NOTICES.Z');
    }
    for (final pacote in [
      'chessground',
      'dartchess',
      'drift',
      'multistockfish',
    ]) {
      if (!notices.contains(pacote)) {
        fail('o arquivo de licenças do app não tem $pacote');
      }
    }

    await tester.ensureVisible(chave('licencas'));
    await tester.pumpAndSettle();
    await tester.tap(chave('licencas'));
    await tester.pumpAndSettle();
    expect(find.text('iCheckmate'), findsWidgets);
    expect(find.textContaining('(build '), findsWidgets);
    expect(
      find.textContaining('Código aberto sob a licença GPL-3'),
      findsOneWidget,
    );
    await esperar(tester, find.textContaining('Base de aberturas do Lichess'));
    await capturar(tester, '11-licencas');

    final lista = find.byType(Scrollable).last;
    for (final pacote in [
      'chessground',
      'dartchess',
      'drift',
      'multistockfish',
    ]) {
      await tester.scrollUntilVisible(
        find.text(pacote),
        300,
        scrollable: lista,
      );
      expect(find.text(pacote), findsOneWidget);
    }

    // CT-124: os textos dos repertórios prontos (R05).
    final prontos = find.text('Repertórios prontos (OpenRep, commit 10aa162)');
    await tester.scrollUntilVisible(prontos, 300, scrollable: lista);
    await tester.pumpAndSettle();
    await tester.tap(prontos);
    await esperar(tester, find.textContaining('mje07'));
    expect(
      find.text('O OpenRep não participa do iCheckmate nem o recomenda.'),
      findsOneWidget,
    );
    await capturar(tester, '86-licenca-dos-prontos');
  });

  // R02b, R03 e A01: cartões com capa e o estudo do repertório. As árvores
  // são montadas pelo repositório, não por toques.
  const italiana = [
    'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d4',
    'e4 e5 Nf3 Nc6 Bc4 Bc5 d3',
  ];
  const caroKann = [
    'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ exf6',
    'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ gxf6',
    'e4 c6 Nc3 d5 d4',
  ];

  testWidgets('12-meus-treinos-capas', (tester) async {
    final app = await abrirApp(tester);
    await criarComArvore(
      app,
      'Italiana',
      'Giuoco Piano com c3 e d3',
      CorDoRepertorio.brancas,
      italiana,
    );
    await criarComArvore(
      app,
      'Caro-Kann',
      descricaoDaCaro,
      CorDoRepertorio.pretas,
      caroKann,
    );
    await criarComArvore(
      app,
      'Índia do Rei',
      'Contra d4, c4 e Nf3',
      CorDoRepertorio.pretas,
    );
    await esperar(tester, find.text('Brancas · 10 posições'));
    await esperar(tester, find.text('Pretas · 13 posições'));
    expect(find.text('Pretas · nenhum lance ainda'), findsOneWidget);
    await capturar(tester, '12-meus-treinos-capas');
  });

  testWidgets('13-estudo-brancas, 14-lance-novo e 15-confirmar-apagar', (
    tester,
  ) async {
    final app = await abrirApp(tester);
    final id = await criarComArvore(
      app,
      'Italiana',
      'Giuoco Piano com c3 e d3',
      CorDoRepertorio.brancas,
      italiana,
    );
    await esperar(tester, chave('cartao-$id'));
    await tester.tap(chave('cartao-$id'));
    await esperar(tester, chave('estudo-fim'));
    await tester.tap(chave('estudo-fim'));
    await esperar(tester, chave('ficha-8'));
    expect(fichas(tester).last, '5. d4');
    await tester.tap(chave('ficha-5'));
    await esperarTexto(tester, 'estudo-nome-2', 'Giuoco Piano');
    expect(textoDe(tester, 'estudo-nome-1'), 'C50 Italian Game');
    expect(find.text('4. c3'), findsOneWidget);
    expect(find.text('C53 Italian Game: Classical Variation'), findsOneWidget);
    expect(find.text('2 posições depois'), findsOneWidget);
    expect(find.text('4. d3'), findsOneWidget);
    expect(find.text('C50 Italian Game: Giuoco Pianissimo'), findsOneWidget);
    expect(find.text('sem continuação'), findsOneWidget);
    await capturar(tester, '13-estudo-brancas');

    // 14: lance novo no tabuleiro; DESFAZER tira.
    await jogar(tester, 'b2', 'b4', tabuleiro: 'estudo-tabuleiro');
    await esperar(tester, find.text('4. b4 entrou no repertório'));
    await esperarTexto(tester, 'estudo-nome-2', 'Evans Gambit');
    expect(textoDe(tester, 'estudo-nome-1'), 'C51 Italian Game');
    await capturar(tester, '14-lance-novo');
    await tester.tap(find.text('DESFAZER'));
    await esperarSumir(tester, find.text('4. b4'));
    expect(fichas(tester).last, 'Bc5');

    // 15: 🗑 de 4. c3 com confirmação; DESFAZER devolve.
    final c3 = await idDoLance(app, id, 'c3');
    await tester.tap(chave('apagar-$c3'));
    await esperar(tester, chave('confirmar-apagar'));
    expect(
      find.text('Apagar 4. c3 e as 2 posições depois dele?'),
      findsOneWidget,
    );
    await capturar(tester, '15-confirmar-apagar');
    await tester.tap(chave('confirmar-apagar'));
    await esperar(tester, find.text('4. c3 saiu do repertório'));
    await esperarSumir(tester, chave('lance-$c3'));
    await tester.tap(find.text('DESFAZER'));
    await esperar(tester, chave('lance-$c3'));
  });

  testWidgets('16-estudo-pretas-escuro, 17-transposicao-escuro e '
      '21-bifurcacao-escuro', (tester) async {
    temaEscuro(tester);
    final app = await abrirApp(tester);
    final id = await criarComArvore(
      app,
      'Caro-Kann',
      descricaoDaCaro,
      CorDoRepertorio.pretas,
      caroKann,
    );
    await esperar(tester, chave('cartao-$id'));
    await tester.tap(chave('cartao-$id'));
    await esperar(tester, chave('estudo-fim'));
    await tester.tap(chave('estudo-fim'));
    await esperar(tester, chave('ficha-9'));
    await tester.tap(chave('estudo-voltar'));
    await esperarTexto(tester, 'estudo-nome-2', 'Main Line');
    expect(textoDe(tester, 'estudo-nome-1'), 'B15 Caro-Kann Defense');
    final tabuleiro = tester.widget<Chessboard>(find.byType(Chessboard));
    expect(tabuleiro.orientation, Side.black);
    expect(tabuleiro.controller.game.kingSquareInCheck, Square.e8);
    expect(find.text('5… exf6'), findsOneWidget);
    expect(find.text('5… gxf6'), findsOneWidget);
    expect(
      find.text('B15 Caro-Kann Defense: Tartakower Variation'),
      findsOneWidget,
    );
    expect(
      find.text('B16 Caro-Kann Defense: Bronstein-Larsen Variation'),
      findsOneWidget,
    );
    expect(chave('outro-caminho'), findsNothing);
    await capturar(tester, '16-estudo-pretas-escuro');

    // 17: em 3. Nc3, o "↔"; tocar troca a linha atual.
    await tester.tap(chave('ficha-4'));
    await esperar(tester, chave('outro-caminho'));
    expect(textoDe(tester, 'estudo-nome-1'), 'B15 Caro-Kann Defense');
    expect(textoDe(tester, 'estudo-nome-2'), '');
    expect(
      textoDe(tester, 'outro-caminho'),
      'Também se chega aqui por 1. e4 c6 2. Nc3 d5 3. d4',
    );
    expect(find.text('3… dxe4'), findsOneWidget);
    expect(find.text('5 posições depois'), findsOneWidget);
    await capturar(tester, '17-transposicao-escuro');
    await tester.tap(chave('outro-caminho'));
    await tester.pumpAndSettle();
    expect(fichas(tester), ['1. e4', 'c6', '2. Nc3', 'd5', '3. d4']);
    expect(
      textoDe(tester, 'outro-caminho'),
      'Também se chega aqui por 1. e4 c6 2. d4 d5 3. Nc3',
    );

    // 21: em 5. Nxf6+, o » apagado; « vai a 1… c6 (R07).
    bool ligado(String c) =>
        tester.widget<IconButton>(chave(c)).onPressed != null;
    await tester.tap(chave('estudo-fim'));
    await tester.pumpAndSettle();
    await tester.tap(chave('estudo-voltar'));
    await tester.pumpAndSettle();
    expect(fichas(tester).last, '5. Nxf6+');
    expect(ligado('estudo-bifurcacao-proxima'), isFalse);
    await tester.tap(chave('estudo-bifurcacao-anterior'));
    await tester.pumpAndSettle();
    expect(textoDe(tester, 'estudo-nome-1'), 'B10 Caro-Kann Defense');
    expect(fichas(tester), ['1. e4', 'c6']);
    expect(find.text('2. d4'), findsOneWidget);
    expect(find.text('2. Nc3'), findsOneWidget);
    expect(ligado('estudo-bifurcacao-anterior'), isFalse);
    await capturar(tester, '21-bifurcacao-escuro');
    await tester.tap(chave('estudo-bifurcacao-proxima'));
    await tester.pumpAndSettle();
    expect(fichas(tester).last, '5. Nxf6+');
    expect(find.text('5… exf6'), findsOneWidget);
    expect(find.text('5… gxf6'), findsOneWidget);
  });

  testWidgets('18-lance-repete', (tester) async {
    final app = await abrirApp(tester);
    final id = await criarComArvore(
      app,
      'Réti com as pretas',
      '',
      CorDoRepertorio.pretas,
      ['Nf3 Nf6 Ng1'],
    );
    await esperar(tester, chave('cartao-$id'));
    await tester.tap(chave('cartao-$id'));
    await esperar(tester, chave('estudo-fim'));
    await tester.tap(chave('estudo-fim'));
    await esperar(tester, chave('ficha-2'));
    await jogar(
      tester,
      'f6',
      'g8',
      tabuleiro: 'estudo-tabuleiro',
      pretasEmbaixo: true,
    );
    await esperar(
      tester,
      find.text(
        'Esse lance repete uma posição anterior e não entra no repertório.',
      ),
    );
    await capturar(tester, '18-lance-repete');
    final arvore = await app.arvores.observarArvore(id).first;
    expect(arvore.lances, hasLength(3));
    expect(fichas(tester), ['1. Nf3', 'Nf6', '2. Ng1']);
  });

  // P03: comentário por lance.
  testWidgets('25-comentario-janela, 26-comentario-no-estudo e '
      '27-comentario-no-menu', (tester) async {
    final app = await abrirApp(tester);
    final id = await criarComArvore(
      app,
      'Italiana',
      'Giuoco Piano com c3 e d3',
      CorDoRepertorio.brancas,
      italiana,
    );
    final c3 = await idDoLance(app, id, 'c3');
    await app.arvores.gravarComentario(c3, 'Prepara d4; se Nf6, jogar d3');
    await esperar(tester, chave('cartao-$id'));
    await tester.tap(chave('cartao-$id'));
    await esperar(tester, chave('estudo-fim'));
    await tester.tap(chave('estudo-fim'));
    await esperar(tester, chave('ficha-8'));
    await tester.tap(chave('ficha-5'));
    await esperarTexto(tester, 'estudo-nome-2', 'Giuoco Piano');
    expect(textoDe(tester, 'comentario-$c3'), 'Prepara d4; se Nf6, jogar d3');
    expect(chave('comentario'), findsNothing);

    await tester.tap(chave('comentar'));
    await esperar(tester, find.text('Comentário de 3… Bc5'));
    const texto = 'Bispo mira f7. Resposta mais comum das pretas.';
    await digitar(tester, chave('campo-comentario'), texto);
    await capturar(tester, '25-comentario-janela');

    await tester.tap(chave('salvar-comentario'));
    await esperar(tester, chave('comentario'));
    expect(textoDe(tester, 'comentario'), texto);
    expect(chave('comentar'), findsNothing);
    expect(chave('campo-comentario'), findsNothing);
    await capturar(tester, '26-comentario-no-estudo');

    await tester.tap(chave('estudo-menu'));
    await tester.pumpAndSettle();
    expect(textoDe(tester, 'estudo-comentar'), 'Editar comentário de 3… Bc5');
    await capturar(tester, '27-comentario-no-menu');
  });

  testWidgets('28-comentario-comprido-escuro', (tester) async {
    temaEscuro(tester);
    final app = await abrirApp(tester);
    final id = await criarComArvore(
      app,
      'Caro-Kann',
      descricaoDaCaro,
      CorDoRepertorio.pretas,
      caroKann,
    );
    // Nc3 aparece 2 vezes na árvore: este é o de 3. Nc3.
    final nc3 = await idDoFimDaLinha(app, id, 'e4 c6 d4 d5 Nc3');
    const texto =
        'Defende e4 e desenvolve o cavalo; as pretas quase sempre trocam '
        'em e4.\n'
        'Contra 3… g6, seguir com Nf3 e h3, sem pressa.\n'
        'Se 3… Nf6, avançar e5 e depois f4.';
    await app.arvores.gravarComentario(nc3, texto);
    await esperar(tester, chave('cartao-$id'));
    await tester.tap(chave('cartao-$id'));
    await esperar(tester, chave('estudo-fim'));
    await tester.tap(chave('estudo-fim'));
    await esperar(tester, chave('ficha-9'));
    await tester.tap(chave('ficha-4'));
    await esperar(tester, chave('outro-caminho'));
    await esperarTexto(tester, 'estudo-nome-1', 'B15 Caro-Kann Defense');
    expect(textoDe(tester, 'comentario'), texto);
    // Na ordem do mockup: fichas, quadro, "↔" e lances guardados.
    final topos = [
      for (final alvo in [
        chave('ficha-4'),
        chave('comentario'),
        chave('outro-caminho'),
        find.text('LANCES GUARDADOS'),
      ])
        tester.getTopLeft(alvo).dy,
    ];
    expect(topos, [...topos]..sort());
    await capturar(tester, '28-comentario-comprido-escuro');
  });

  /// Na tela do Diagnóstico: a lista só monta o que está perto da vista.
  Future<void> rolarODiagnostico(
    WidgetTester tester,
    Finder alvo, {
    double passo = 150,
  }) async {
    await tester.scrollUntilVisible(
      alvo,
      passo,
      scrollable: find.descendant(
        of: find.byType(TelaDiagnostico),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('22-diagnostico-sem-erros e 178-trabalho-sem-motivo', (
    tester,
  ) async {
    // CT-033, aberto pelo item de Configurações, e CT-255.
    final medidor = MedidorFalso();
    await abrirApp(tester, medidor: medidor);
    await tester.tap(chave('aba-configuracoes'));
    await tester.pumpAndSettle();
    await rolarConfiguracoes(tester, 'diagnostico');
    await tester.tap(chave('diagnostico'));
    await tester.pumpAndSettle();
    for (final texto in [
      'Parado',
      'Não trabalhou hoje',
      '2% de um núcleo',
      'Normal',
      'Nenhuma vez',
    ]) {
      expect(find.text(texto), findsOneWidget);
    }
    await capturar(tester, '22-diagnostico-sem-erros');
    for (final area in AreaDoDiagnostico.values) {
      await rolarODiagnostico(tester, chave('area-${area.name}'));
      expect(
        find.descendant(
          of: chave('area-${area.name}'),
          matching: find.text('Nenhum erro registrado'),
        ),
        findsOneWidget,
      );
    }
    await rolarODiagnostico(tester, chave('diagnostico-versao'));
    await esperar(
      tester,
      find.descendant(
        of: chave('diagnostico-versao'),
        matching: find.textContaining('(build '),
      ),
    );
    await rolarODiagnostico(tester, find.text('Versão 4'));

    medidor
      ..hoje.value = UsoDoDia(DateTime.now())
          .somar(UsoDoMotor.analise, const Duration(minutes: 9), DateTime.now())
          .somar(
            UsoDoMotor.aprender,
            const Duration(minutes: 2),
            DateTime.now(),
          )
          .somar(
            UsoDoMotor.tabuleiro,
            const Duration(minutes: 1),
            DateTime.now(),
          )
      ..semMotivo.value = TrabalhoSemMotivo(
        quando: DateTime(2026, 12, 31, 14, 5),
        porcento: 92,
        aba: AbaDoApp.aprender.name,
        stockfish: StockfishNoTrabalho.parado,
      );
    await tester.pumpAndSettle();
    await rolarODiagnostico(
      tester,
      find.text('Uso do processador'),
      passo: -150,
    );
    expect(find.text('31/12/2026 às 14:05'), findsOneWidget);
    expect(
      find.text(
        'O app usou 92% de um núcleo por 2 minutos sem ninguém pedir, com a aba '
        'Aprender aberta. O Stockfish estava parado.',
      ),
      findsOneWidget,
    );
    await capturar(tester, '178-trabalho-sem-motivo');

    await rolarODiagnostico(tester, chave('limpar-diagnostico'));
    await tocar(tester, 'copiar-tudo');
    await esperar(tester, find.text('Copiado.'));
    final copiado = await Clipboard.getData(Clipboard.kTextPlain);
    expect(
      copiado?.text,
      contains('Stockfish hoje: 12 min · Análise 9, Aprender 2, Tabuleiro 1'),
    );
    expect(copiado?.text, contains('92% de um núcleo'));
    // Cobre o "Limpar".
    await esperarSumir(tester, find.text('Copiado.'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('1 erro registrado'), findsOneWidget);
    await tocar(tester, 'diagnostico');
    await rolarODiagnostico(tester, chave('limpar-diagnostico'));
    await tocar(tester, 'limpar-diagnostico');
    await rolarODiagnostico(tester, find.text('Nenhuma vez'), passo: -150);
    expect(find.text('Trabalho sem motivo'), findsOneWidget);
  });

  testWidgets('23-diagnostico-com-erro-escuro', (tester) async {
    // CT-034: o erro chega pelo caminho real (relatarErro com o capturador
    // instalado); o tratador do teste fica de lado só durante o relato.
    temaEscuro(tester);
    final registro = RegistroDeErros.emMemoria();
    await abrirApp(tester, registro: registro);
    final doTeste = FlutterError.onError;
    FlutterError.onError = (_) {};
    final desinstalar = instalarCapturadorDeErros(registro);
    try {
      relatarErro(
        SqliteException(
          extendedResultCode: 13,
          message: 'database or disk is full',
          causingStatement: 'INSERT INTO repertorios (nome) VALUES (?)',
          parametersToStatement: ['Caro-Kann'],
        ),
        StackTrace.current,
        AcaoDoApp.gravarRepertorio,
      );
    } finally {
      desinstalar();
      FlutterError.onError = doTeste;
    }
    await tester.tap(chave('aba-configuracoes'));
    await tester.pumpAndSettle();
    await rolarConfiguracoes(tester, 'diagnostico');
    expect(find.text('1 erro registrado'), findsOneWidget);
    await tester.tap(chave('diagnostico'));
    await tester.pumpAndSettle();
    expect(
      find.text('SqliteException(13): database or disk is full'),
      findsOneWidget,
    );
    expect(find.text('Ao gravar um repertório'), findsOneWidget);
    expect(find.textContaining('Caro-Kann'), findsNothing);
    await capturar(tester, '23-diagnostico-com-erro-escuro');
  });

  testWidgets('24-banco-mais-novo', (tester) async {
    // CT-037: um banco num arquivo só deste cenário (nunca o do aparelho),
    // com a versão do app mais 1, aberto pelo driftDatabase com o isolate,
    // como no app. Mostra "Atualize o iCheckmate", sem "Criar", e o arquivo não muda.
    const nome = 'cenario-banco-mais-novo';
    const versaoMaior = BancoDoApp.versaoDoEsquema + 1;
    final pasta = await getApplicationDocumentsDirectory();
    final arquivo = io.File('${pasta.path}/$nome.sqlite');
    // Registrado antes do abrirApp: roda depois de o banco fechar.
    addTearDown(() {
      if (arquivo.existsSync()) arquivo.deleteSync();
    });
    final preparo = BancoDoApp(NativeDatabase(arquivo));
    await RepositorioDeRepertorios(preparo)
        .criar(nome: 'Siciliana', descricao: '', cor: CorDoRepertorio.pretas);
    await preparo.close();
    sqlite3.open(arquivo.path)
      ..execute('PRAGMA user_version = $versaoMaior')
      ..close();

    final registro = RegistroDeErros.emMemoria();
    final doTeste = FlutterError.onError;
    FlutterError.onError = (_) {};
    final desinstalar = instalarCapturadorDeErros(registro);
    try {
      await abrirApp(
        tester,
        banco: BancoDoApp(driftDatabase(name: nome)),
        registro: registro,
      );
      await esperar(tester, find.text('Atualize o iCheckmate'));
      expect(chave('criar-repertorio'), findsNothing);
      expect(registro.erros.keys, contains(AreaDoDiagnostico.repertorios));
      await capturar(tester, '24-banco-mais-novo');
    } finally {
      desinstalar();
      FlutterError.onError = doTeste;
    }
    final db = sqlite3.open(arquivo.path);
    try {
      expect(
        db.select('PRAGMA user_version').single.values.single,
        versaoMaior,
      );
      expect(db.select('SELECT nome FROM repertorios'), hasLength(1));
    } finally {
      db.close();
    }
  });

  // P01b, P02 e P03c: capturas 29 a 35.
  cenariosDeImportar();

  // P04 e P01c: capturas 36 a 39 e arquivos_reais.
  cenariosDeExportar();

  // P05: capturas 40 a 44.
  cenariosDeColar();

  // T01b: capturas 45 a 54 e velocidade_guardada.
  cenariosDoTreino();
  cenariosDosTreinos();

  // T22: 113 a 119.
  cenariosDeRever();

  // T08 + T11 + T16 + T19: 60 a 63.
  cenariosDeEscolher();
  cenariosDoPlano();

  // E01 + E02 + E05: 70 a 73 e motor_de_verdade.
  cenariosDoMotor();

  // Montar posição (E03).
  cenariosDeMontar();

  // R05: os repertórios prontos (cenarios_dos_prontos.dart).
  cenariosDosProntos();

  // T07: 87 a 91.
  cenariosDaRevisao();
  cenariosDeConferir();

  // "Montar com ajuda" (R09b).
  cenariosDaMontagem();
  cenariosDeContinuar();

  // C02a: as partidas online, com a rede falsa.
  cenariosDasPartidas();

  // C03: o repertório nas partidas (cenarios_das_saidas.dart).
  cenariosDasSaidas();

  // C02b2: a análise completa das partidas (cenarios_da_analise.dart).
  cenariosDaAnalise();

  // O ritmo e o aviso da montagem (R09d) e o tema (TEC-07), 137 a 141.
  cenariosDoRitmo();

  // A aba Aprender (R14): 154 a 161.
  cenariosDeAprender();

  // Relembrar, a parada, a prova e as medalhas (R14b e R12b): 162 a 169.
  cenariosDaProva();

  // O app parado, com o medidor e o Stockfish de verdade (TEC-10).
  cenarioDoAppParado();

  testWidgets('banco_real_abre', (tester) async {
    // O banco do aparelho, aberto como o main.dart: grava um repertório e a
    // linha 1.e4 e5 da árvore, com um comentário em 1… e5 (CT-044), e um
    // treino com 1 resposta (CT-082), fecha, abre de novo e lê igual (CT-013).
    // O arquivo está onde a cópia antes de migrar o procura (CT-014). No fim,
    // apaga o repertório, e a árvore e o treino saem junto pela cascata.
    const comentario = 'Simétrica: 2. Nf3\nou 2. f4 🔥';
    final nome = 'banco_real_abre ${DateTime.now().millisecondsSinceEpoch}';
    final primeiro = abrirBancoDoAparelho();
    final int id;
    final int treinoId;
    try {
      id = await RepositorioDeRepertorios(primeiro)
          .criar(nome: nome, descricao: '', cor: CorDoRepertorio.brancas);
      final arvores = RepositorioDaArvore(primeiro);
      final e4 = await arvores.gravarLance(id, chaveInicial, 'e2e4');
      expect(e4.tipo, TipoDeJogada.novo);
      final e5 = await arvores.gravarLance(
        id,
        e4.jogada.chaveDeDestino!,
        'e7e5',
      );
      expect(e5.tipo, TipoDeJogada.novo);
      await arvores.gravarComentario(e5.lanceId!, comentario);
      final gravador = await gravarTreino(
        RepositorioDeTreinos(primeiro),
        id,
        await arvores.observarArvore(id).first,
        'e4',
        errados: {'e4': 'd4'},
      );
      treinoId = gravador.treinoId!;
    } finally {
      await primeiro.close();
    }

    final caminho = await caminhoDoBancoDoAparelho();
    expect(io.File(caminho).existsSync(), isTrue, reason: caminho);

    final segundo = abrirBancoDoAparelho();
    try {
      final lida = await (segundo.select(
        segundo.repertorios,
      )..where((t) => t.id.equals(id))).getSingle();
      expect(lida.nome, nome);
      expect(lida.cor, CorDoRepertorio.brancas);
      final arvore = await RepositorioDaArvore(segundo)
          .observarArvore(id)
          .first;
      expect(arvore.raiz!.chave, chaveInicial);
      expect(arvore.lances.map((l) => l.san), ['e4', 'e5']);
      expect(arvore.lances.map((l) => l.comentario), [null, comentario]);
      expect(arvore.totalDePosicoes, 2);
      final treinos = RepositorioDeTreinos(segundo);
      final treino = (await treinos.lerTreinos(id)).single;
      expect((treino.id, treino.numeros.errados), (treinoId, 1));
      final resposta = (await treinos.lerRespostas(treinoId)).single;
      expect(resposta.lanceId, arvore.lances.first.id);
      expect(resposta.jogadoNoLugar, 'd4');
    } finally {
      await (segundo.delete(
        segundo.repertorios,
      )..where((t) => t.id.equals(id))).go();
      final sobra = await (segundo.select(
        segundo.posicoes,
      )..where((t) => t.repertorioId.equals(id))).get();
      final treinos = await (segundo.select(
        segundo.treinos,
      )..where((t) => t.id.equals(treinoId))).get();
      final respostas = await (segundo.select(
        segundo.respostas,
      )..where((t) => t.treinoId.equals(treinoId))).get();
      await segundo.close();
      expect(sobra, isEmpty, reason: 'cascata com as chaves estrangeiras');
      expect(treinos, isEmpty);
      expect(respostas, isEmpty);
    }
  });
}
