// Cenários da P01b+P02+P03c: importar um PGN (capturas 29 a 33; 68, o plano
// da R08b) e as correções do comentário (34 e 35). Chamados pelo main() de
// cenarios_test.dart, o único arquivo que o job "emulador" roda. O seletor do
// Android fica fora: cada cenário entrega a amostra pela costura do app.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/importar_repertorio.dart';
import 'package:material_ui/material_ui.dart';

import 'amostras_de_pgn.dart';
import 'apoio_dos_cenarios.dart';

/// Abre o app com um seletor que entrega [pgn] e toca em "＋ Criar" →
/// "Importar arquivo PGN".
Future<AppDoCenario> _importar(
  WidgetTester tester,
  String nome,
  String pgn,
) async {
  final app = await abrirApp(
    tester,
    escolherArquivo: () async => (nome: nome, bytes: utf8.encode(pgn)),
  );
  await tester.tap(chave('criar-repertorio'));
  await tester.pumpAndSettle();
  await tester.tap(chave('menu-importar-pgn'));
  return app;
}

bool _importarLigado(WidgetTester tester) =>
    tester.widget<FilledButton>(chave('importar')).enabled;

void cenariosDeImportar() {
  testWidgets('29-menu-criar', (tester) async {
    // CT-046.
    await abrirApp(tester);
    await tester.tap(chave('criar-repertorio'));
    await tester.pumpAndSettle();
    // CT-125: 3 itens, com os prontos no meio (R05).
    final itens = [
      for (final item in ['novo-repertorio', 'prontos', 'importar-pgn'])
        tester.getRect(chave('menu-$item')).top,
    ];
    expect(itens, [...itens]..sort());
    expect(find.text('Novo repertório'), findsOneWidget);
    expect(find.text('Repertórios prontos'), findsOneWidget);
    expect(find.text('10 aberturas, com planos'), findsOneWidget);
    expect(find.text('Importar arquivo PGN'), findsOneWidget);
    await capturar(tester, '29-menu-criar');
  });

  testWidgets('30-importar-pretas e 31-estudo-importado', (tester) async {
    // CT-047, CT-099 e CT-100.
    await _importar(tester, 'amostra-albin-pretas.pgn', amostraAlbin);
    await esperar(tester, find.byType(TelaDeImportar));
    expect(find.text('49 posições'), findsOneWidget);
    expect(find.text('Nenhum comentário'), findsOneWidget);
    expect(find.text('1 transposição juntada'), findsOneWidget);
    expect(find.textContaining('Sugestão: pretas.'), findsOneWidget);
    expect(_importarLigado(tester), isTrue);
    expect(find.text('Trocar esperas por planos'), findsOneWidget);
    expect(
      find.text('2 idas e voltas do rei branco viram 1 plano.'),
      findsOneWidget,
    );
    final chaveDosPlanos = find.descendant(
      of: chave('trocar-planos'),
      matching: find.byType(Switch),
    );
    expect(tester.widget<Switch>(chaveDosPlanos).value, isTrue);
    await capturar(tester, '30-importar-pretas');

    await tester.tap(chave('importar'));
    await esperar(tester, chave('estudo-tabuleiro'));
    await esperar(tester, find.text('LANCES GUARDADOS'));
    expect(find.text('Amostra Contragambito Albin Pretas'), findsOneWidget);
    await capturar(tester, '31-estudo-importado');

    await tocar(tester, 'estudo-fim');
    await tocar(tester, 'estudo-voltar');
    await tocar(tester, 'estudo-voltar');
    await esperar(tester, find.text('h5 → h4'));
    expect(find.text('2 passos'), findsOneWidget);
    await capturar(tester, '68-plano-importado');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await esperar(tester, find.text('Pretas · 49 posições'));
  });

  testWidgets('32-importar-empate-escuro', (tester) async {
    // CT-048.
    temaEscuro(tester);
    await _importar(
      tester,
      'amostra-empate-com-avisos.pgn',
      amostraEmpateComAvisos,
    );
    await esperar(tester, find.byType(TelaDeImportar));
    await tester.tap(chave('avisos'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Jogo 1, 3… Nb8: '), findsOneWidget);
    expect(find.textContaining('Jogo 2: '), findsOneWidget);
    expect(find.textContaining('Escolha a cor: '), findsOneWidget);
    expect(_importarLigado(tester), isFalse);
    await capturar(tester, '32-importar-empate-escuro');

    await tester.ensureVisible(chave('cor-brancas'));
    await tester.tap(chave('cor-brancas'));
    await tester.pumpAndSettle();
    expect(_importarLigado(tester), isTrue);
  });

  testWidgets('33-importar-erro', (tester) async {
    // CT-049.
    final app = await _importar(tester, 'com-erro.pgn', amostraComErro);
    await esperar(tester, find.text('Não foi possível importar'));
    expect(find.textContaining('Jogo 1, lance 3. Cf3: '), findsOneWidget);
    await capturar(tester, '33-importar-erro');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum repertório ainda'), findsOneWidget);
    expect(await app.repertorios.observarAtivos().first, isEmpty);
  });

  testWidgets('34-falha-ao-salvar-teclado', (tester) async {
    // CT-052: um gatilho no banco em memória do cenário recusa a gravação; ele
    // sai no fim, mesmo se o cenário falhar.
    final app = await abrirApp(tester);
    final id = await app.repertorios.criar(
      nome: 'Caro-Kann',
      descricao: 'Tartakower e Clássica',
      cor: CorDoRepertorio.pretas,
    );
    await esperar(tester, chave('menu-$id'));
    await tester.tap(chave('menu-$id'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar nome e descrição'));
    await tester.pumpAndSettle();
    await digitar(tester, chave('campo-nome'), 'Caro-Kann Clássica');

    final doTeste = FlutterError.onError;
    FlutterError.onError = (_) {}; // erro-ignorado: o cenário provoca a falha
    await app.banco.customStatement(
      'CREATE TRIGGER recusa BEFORE UPDATE ON repertorios '
      "BEGIN SELECT RAISE(ABORT, 'recusado pelo cenario'); END",
    );
    try {
      await tester.tap(chave('confirmar-dialogo'));
      await esperar(tester, chave('erro-ao-salvar'));
    } finally {
      await app.banco.customStatement('DROP TRIGGER recusa');
      FlutterError.onError = doTeste;
    }
    expect(find.text('Editar repertório'), findsOneWidget);
    await capturar(tester, '34-falha-ao-salvar-teclado');

    // Sem o gatilho, tentar de novo salva e fecha o diálogo.
    await tester.tap(chave('confirmar-dialogo'));
    await esperarSumir(tester, find.text('Editar repertório'));
    await esperar(tester, find.text('Caro-Kann Clássica'));
  });

  testWidgets('35-descartar-comentario', (tester) async {
    // CT-053.
    final app = await abrirApp(tester);
    final id = await criarComArvore(
      app,
      'Italiana',
      'Giuoco Piano com c3 e d3',
      CorDoRepertorio.brancas,
      ['e4 e5 Nf3 Nc6 Bc4 Bc5'],
    );
    await esperar(tester, chave('cartao-$id'));
    await tester.tap(chave('cartao-$id'));
    await esperar(tester, chave('estudo-fim'));
    await tester.tap(chave('estudo-fim'));
    await esperar(tester, chave('comentar'));

    // Sem mudar o texto, o voltar fecha sem perguntar.
    await tester.tap(chave('comentar'));
    await esperar(tester, chave('campo-comentario'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Descartar o comentário?'), findsNothing);
    expect(chave('campo-comentario'), findsNothing);

    await tester.tap(chave('comentar'));
    await esperar(tester, chave('campo-comentario'));
    await digitar(tester, chave('campo-comentario'), 'Bispo mira f7.');
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await esperar(tester, find.text('Descartar o comentário?'));
    await capturar(tester, '35-descartar-comentario');

    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(chave('campo-comentario'), findsNothing);
    expect(chave('comentario'), findsNothing);
    expect(chave('estudo-tabuleiro'), findsOneWidget);
  });
}
