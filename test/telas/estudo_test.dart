// O estudo do repertório (R02b, R03, A01) e o cartão com capa e contagem,
// no app inteiro com banco em memória e a base de aberturas real. As
// árvores são montadas pelo RepositorioDaArvore, não por toques.
import 'dart:async';
import 'dart:io' as io;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/carregar_aberturas.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/arvore_de_teste.dart';

/// Base real, lida do disco (sem compute).
final BaseDeAberturas _base = BaseDeAberturas.deTsv([
  for (final caminho in arquivosDaBase) io.File(caminho).readAsStringSync(),
]);

const _italiana = [
  'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d4',
  'e4 e5 Nf3 Nc6 Bc4 Bc5 d3',
];
const _caroKann = [
  'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ exf6',
  'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ gxf6',
  'e4 c6 Nc3 d5 d4',
];

Finder _chave(String chave) => find.byKey(Key(chave));

/// Dá tempo ao banco de gravar e avisar os Streams.
Future<void> _esperarBanco(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
  }
  await tester.pumpAndSettle();
}

/// Abre o app num celular de 411 × 914 dp com a base real.
Future<BancoDoApp> _abrir(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  return abrirAppDeTeste(tester, base: _base);
}

/// Roda [acao] no banco na mesma zona do app, dando pumps até terminar. No
/// runAsync, a escrita esperaria a trava de uma leitura observada (feita numa
/// transação) que só anda com pump.
Future<T> _noBanco<T>(WidgetTester tester, Future<T> Function() acao) async {
  late T valor;
  Object? erro;
  var feito = false;
  unawaited(
    acao().then(
      (v) {
        valor = v;
        feito = true;
      },
      onError: (Object e) {
        erro = e;
        feito = true;
      },
    ),
  );
  for (var i = 0; i < 400 && !feito; i++) {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2)),
    );
  }
  if (!feito) fail('o banco não respondeu');
  if (erro != null) throw erro!;
  return valor;
}

Future<int> _criar(
  WidgetTester tester,
  BancoDoApp banco,
  String nome,
  CorDoRepertorio cor, [
  List<String> linhas = const [],
]) async {
  final id = await _noBanco(tester, () async {
    final id = await RepositorioDeRepertorios(banco)
        .criar(nome: nome, descricao: '', cor: cor);
    for (final linha in linhas) {
      await gravarLinha(RepositorioDaArvore(banco), id, linha);
    }
    return id;
  });
  await _esperarBanco(tester);
  return id;
}

Future<ArvoreDoRepertorio> _arvore(
  WidgetTester tester,
  BancoDoApp banco,
  int id,
) =>
    _noBanco(tester, () => RepositorioDaArvore(banco).observarArvore(id).first);

Future<void> _abrirEstudo(WidgetTester tester, int id) async {
  await tester.tap(_chave('cartao-$id'));
  await _esperarBanco(tester);
}

Future<void> _tocar(WidgetTester tester, Finder alvo) async {
  await tester.tap(alvo);
  await _esperarBanco(tester);
}

/// Centro da casa no tabuleiro do estudo; com as pretas embaixo, colunas e
/// fileiras invertem.
Offset _casa(WidgetTester tester, String casa, {bool pretas = false}) {
  final r = tester.getRect(_chave('estudo-tabuleiro'));
  var coluna = casa.codeUnitAt(0) - 'a'.codeUnitAt(0);
  var deCima = 7 - (int.parse(casa[1]) - 1);
  if (pretas) {
    coluna = 7 - coluna;
    deCima = 7 - deCima;
  }
  final lado = r.width / 8;
  return Offset(r.left + (coluna + 0.5) * lado, r.top + (deCima + 0.5) * lado);
}

Future<void> _jogar(
  WidgetTester tester,
  String de,
  String para, {
  bool pretas = false,
}) async {
  await tester.tapAt(_casa(tester, de, pretas: pretas));
  await tester.pumpAndSettle();
  await tester.tapAt(_casa(tester, para, pretas: pretas));
  await _esperarBanco(tester);
}

/// Os textos dentro de [chave], em ordem, juntos por espaço.
String _texto(WidgetTester tester, String chave) => [
  for (final e
      in find
          .descendant(of: _chave(chave), matching: find.byType(Text))
          .evaluate())
    (e.widget as Text).data ?? '',
].join(' ');

List<String> _fichas(WidgetTester tester) => [
  for (var i = 0; _chave('ficha-$i').evaluate().isNotEmpty; i++)
    _texto(tester, 'ficha-$i'),
];

int _idDe(ArvoreDoRepertorio arvore, String san) =>
    arvore.lances.singleWhere((l) => l.san == san).id;

String _chaveDe(String sans) {
  Position p = Chess.initial;
  for (final san in sans.split(' ')) {
    p = p.play(p.parseSan(san)!);
  }
  return chaveDaPosicao(p);
}

StaticChessboard _miniDe(WidgetTester tester, int id) =>
    tester.widget<StaticChessboard>(
      find.descendant(
        of: _chave('cartao-$id'),
        matching: find.byType(StaticChessboard),
      ),
    );

void main() {
  testWidgets('tocar no cartão abre o estudo na inicial; ← volta com a '
      'pesquisa e o filtro como estavam', (tester) async {
    final banco = await _abrir(tester);
    final id = await _criar(tester, banco, 'Italiana', CorDoRepertorio.brancas);
    await _criar(tester, banco, 'Caro-Kann', CorDoRepertorio.pretas);
    await tester.tap(_chave('filtro-brancas'));
    await tester.enterText(_chave('pesquisa'), 'ita');
    await tester.pumpAndSettle();

    await _abrirEstudo(tester, id);
    expect(_chave('estudo-tabuleiro'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(_texto(tester, 'estudo-nome-1'), 'Posição inicial');
    expect(_fichas(tester), isEmpty);
    expect(
      find.text('Nenhum lance guardado daqui. Jogue no tabuleiro para gravar.'),
      findsOneWidget,
    );
    expect(tester.widget<Chessboard>(find.byType(Chessboard)).shapes, isEmpty);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(_chave('filtro-brancas')).selected, true);
    expect(find.text('ita'), findsOneWidget);
    await fecharApp(tester, banco);
  });

  testWidgets('Italiana: ⏭, ficha de 3… Bc5, nome em 2 linhas, setas e '
      'lances guardados', (tester) async {
    final banco = await _abrir(tester);
    final id = await _criar(
      tester,
      banco,
      'Italiana',
      CorDoRepertorio.brancas,
      _italiana,
    );
    await _abrirEstudo(tester, id);
    await _tocar(tester, _chave('estudo-fim'));
    expect(_fichas(tester).last, '5. d4');
    expect(_fichas(tester), hasLength(9));

    await _tocar(tester, _chave('ficha-5'));
    expect(_texto(tester, 'estudo-nome-1'), 'C50 Italian Game');
    expect(_texto(tester, 'estudo-nome-2'), 'Giuoco Piano');
    final setas = tester.widget<Chessboard>(find.byType(Chessboard)).shapes;
    expect(setas.cast<Arrow>().map((s) => '${s.orig.name}${s.dest.name}'), {
      'c2c3',
      'd2d3',
    });
    expect(find.text('4. c3'), findsOneWidget);
    expect(find.text('C53 Italian Game: Classical Variation'), findsOneWidget);
    expect(find.text('2 posições depois'), findsOneWidget);
    expect(find.text('4. d3'), findsOneWidget);
    expect(find.text('C50 Italian Game: Giuoco Pianissimo'), findsOneWidget);
    expect(find.text('sem continuação'), findsOneWidget);

    // ◀ e ⏮; tocar num item só anda.
    await _tocar(tester, _chave('estudo-voltar'));
    expect(_fichas(tester).last, '3. Bc4');
    await _tocar(tester, _chave('estudo-inicio'));
    expect(_fichas(tester), isEmpty);
    final arvore = await _arvore(tester, banco, id);
    await _tocar(tester, _chave('lance-${_idDe(arvore, 'e4')}'));
    expect(_fichas(tester), ['1. e4']);
    await fecharApp(tester, banco);
  });

  testWidgets('lance novo grava na hora; DESFAZER tira e volta à origem', (
    tester,
  ) async {
    final banco = await _abrir(tester);
    final id = await _criar(
      tester,
      banco,
      'Italiana',
      CorDoRepertorio.brancas,
      _italiana,
    );
    await _abrirEstudo(tester, id);
    await _tocar(tester, _chave('estudo-fim'));
    await _tocar(tester, _chave('ficha-5'));

    await _jogar(tester, 'b2', 'b4');
    expect(find.text('4. b4 entrou no repertório'), findsOneWidget);
    expect(_fichas(tester).last, '4. b4');
    expect(_texto(tester, 'estudo-nome-1'), 'C51 Italian Game');
    expect(_texto(tester, 'estudo-nome-2'), 'Evans Gambit');
    expect((await _arvore(tester, banco, id)).lances, hasLength(11));

    await _tocar(tester, find.text('DESFAZER'));
    expect(_fichas(tester).last, 'Bc5');
    expect(find.text('4. b4'), findsNothing);
    expect((await _arvore(tester, banco, id)).lances, hasLength(10));
    await fecharApp(tester, banco);
  });

  testWidgets('lance que repete uma posição anterior: aviso e nada grava', (
    tester,
  ) async {
    final banco = await _abrir(tester);
    final id = await _criar(tester, banco, 'Réti', CorDoRepertorio.pretas, [
      'Nf3 Nf6 Ng1',
    ]);
    await _abrirEstudo(tester, id);
    expect(
      tester.widget<Chessboard>(find.byType(Chessboard)).orientation,
      Side.black,
    );
    await _tocar(tester, _chave('estudo-fim'));
    await _jogar(tester, 'f6', 'g8', pretas: true);
    expect(
      find.text(
        'Esse lance repete uma posição anterior e não entra no repertório.',
      ),
      findsOneWidget,
    );
    expect(_fichas(tester), ['1. Nf3', 'Nf6', '2. Ng1']);
    expect((await _arvore(tester, banco, id)).lances, hasLength(3));
    await fecharApp(tester, banco);
  });

  testWidgets('🗑 pede confirmação com o texto certo, apaga e DESFAZER '
      'devolve', (tester) async {
    final banco = await _abrir(tester);
    final id = await _criar(
      tester,
      banco,
      'Italiana',
      CorDoRepertorio.brancas,
      _italiana,
    );
    final arvore = await _arvore(tester, banco, id);
    await _abrirEstudo(tester, id);
    await _tocar(tester, _chave('estudo-fim'));
    await _tocar(tester, _chave('ficha-5'));

    await _tocar(tester, _chave('apagar-${_idDe(arvore, 'd3')}'));
    expect(find.text('Apagar 4. d3?'), findsOneWidget);
    await _tocar(tester, find.text('Cancelar'));

    await _tocar(tester, _chave('apagar-${_idDe(arvore, 'c3')}'));
    expect(
      find.text('Apagar 4. c3 e as 2 posições depois dele?'),
      findsOneWidget,
    );
    await _tocar(tester, _chave('confirmar-apagar'));
    expect(find.text('4. c3'), findsNothing);
    expect(find.text('4. c3 saiu do repertório'), findsOneWidget);
    expect((await _arvore(tester, banco, id)).lances, hasLength(7));

    await _tocar(tester, find.text('DESFAZER'));
    expect(find.text('4. c3'), findsOneWidget);
    expect((await _arvore(tester, banco, id)).lances, hasLength(10));
    await fecharApp(tester, banco);
  });

  testWidgets('DESFAZER depois de outra mudança: "Não deu para desfazer…"', (
    tester,
  ) async {
    final banco = await _abrir(tester);
    final id = await _criar(
      tester,
      banco,
      'Italiana',
      CorDoRepertorio.brancas,
      _italiana,
    );
    final arvore = await _arvore(tester, banco, id);
    await _abrirEstudo(tester, id);
    await _tocar(tester, _chave('estudo-fim'));
    await _tocar(tester, _chave('ficha-5'));
    await _tocar(tester, _chave('apagar-${_idDe(arvore, 'c3')}'));
    await _tocar(tester, _chave('confirmar-apagar'));

    // Outro lance gravado depois do apagar.
    await _noBanco(
      tester,
      () => gravarLinha(
        RepositorioDaArvore(banco),
        id,
        'e4 e5 Nf3 Nc6 Bc4 Bc5 b4',
      ),
    );
    await _esperarBanco(tester);
    expect(find.text('4. b4'), findsOneWidget);

    await _tocar(tester, find.text('DESFAZER'));
    expect(
      find.text('Não deu para desfazer: o repertório mudou depois.'),
      findsOneWidget,
    );
    expect(find.text('4. c3'), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('Caro-Kann: pretas embaixo, xeque, "Main Line", o "↔" troca '
      'o caminho (R03), « e » (R07)', (tester) async {
    final banco = await _abrir(tester);
    final id = await _criar(
      tester,
      banco,
      'Caro-Kann',
      CorDoRepertorio.pretas,
      _caroKann,
    );
    await _abrirEstudo(tester, id);
    await _tocar(tester, _chave('estudo-fim'));
    expect(_fichas(tester).last, 'exf6');
    await _tocar(tester, _chave('estudo-voltar'));
    expect(_texto(tester, 'estudo-nome-1'), 'B15 Caro-Kann Defense');
    expect(_texto(tester, 'estudo-nome-2'), 'Main Line');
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
    expect(_chave('outro-caminho'), findsNothing);
    final tabuleiro = tester.widget<Chessboard>(find.byType(Chessboard));
    expect(tabuleiro.orientation, Side.black);
    expect(tabuleiro.controller.game.kingSquareInCheck, Square.e8);

    await _tocar(tester, _chave('ficha-4'));
    expect(_texto(tester, 'estudo-nome-1'), 'B15 Caro-Kann Defense');
    expect(_texto(tester, 'estudo-nome-2'), '');
    expect(
      _texto(tester, 'outro-caminho'),
      'Também se chega aqui por 1. e4 c6 2. Nc3 d5 3. d4',
    );
    expect(find.text('3… dxe4'), findsOneWidget);
    expect(find.text('5 posições depois'), findsOneWidget);

    await _tocar(tester, _chave('outro-caminho'));
    expect(_fichas(tester), ['1. e4', 'c6', '2. Nc3', 'd5', '3. d4']);
    expect(
      _texto(tester, 'outro-caminho'),
      'Também se chega aqui por 1. e4 c6 2. d4 d5 3. Nc3',
    );
    expect(
      find.descendant(
        of: _chave('outro-caminho'),
        matching: find.byIcon(Icons.swap_horiz),
      ),
      findsOneWidget,
    );

    // R07: em 5. Nxf6+, » apagado; « vai a 1… c6 e » volta pelo 1º ramo.
    bool ligado(String chave) =>
        tester.widget<IconButton>(_chave(chave)).onPressed != null;
    expect(find.byType(IconButton), findsAtLeastNWidgets(7));
    expect(
      tester.getSize(_chave('estudo-bifurcacao-anterior')),
      const Size(46, 36),
    );
    await _tocar(tester, _chave('estudo-fim'));
    await _tocar(tester, _chave('estudo-voltar'));
    expect(_fichas(tester).last, '5. Nxf6+');
    expect(ligado('estudo-bifurcacao-proxima'), isFalse);
    await _tocar(tester, _chave('estudo-bifurcacao-anterior'));
    expect(_fichas(tester), ['1. e4', 'c6']);
    expect(_texto(tester, 'estudo-nome-1'), 'B10 Caro-Kann Defense');
    expect(find.text('2. d4'), findsOneWidget);
    expect(find.text('2. Nc3'), findsOneWidget);
    expect(ligado('estudo-bifurcacao-anterior'), isFalse);
    await _tocar(tester, _chave('estudo-bifurcacao-proxima'));
    expect(_fichas(tester).sublist(2, 4), ['2. d4', 'd5']);
    expect(_fichas(tester).last, '5. Nxf6+');
    expect(find.text('5… exf6'), findsOneWidget);
    expect(find.text('5… gxf6'), findsOneWidget);
    expect(ligado('estudo-bifurcacao-proxima'), isFalse);
    await fecharApp(tester, banco);
  });

  testWidgets('cartões com capa e contagem; ⋮ → capa e editar no estudo', (
    tester,
  ) async {
    final banco = await _abrir(tester);
    final italiana = await _criar(
      tester,
      banco,
      'Italiana',
      CorDoRepertorio.brancas,
      _italiana,
    );
    final caro = await _criar(
      tester,
      banco,
      'Caro-Kann',
      CorDoRepertorio.pretas,
      _caroKann,
    );
    final indiaDoRei = await _criar(
      tester,
      banco,
      'Índia do Rei',
      CorDoRepertorio.pretas,
    );
    expect(find.text('Brancas · 10 posições'), findsOneWidget);
    expect(find.text('Pretas · 13 posições'), findsOneWidget);
    expect(find.text('Pretas · nenhum lance ainda'), findsOneWidget);
    expect(_miniDe(tester, italiana).fen, _chaveDe('e4 e5 Nf3 Nc6 Bc4 Bc5'));
    expect(_miniDe(tester, italiana).lastMove, Move.parse('f8c5'));
    expect(_miniDe(tester, caro).fen, _chaveDe('e4 c6'));
    expect(_miniDe(tester, caro).orientation, Side.black);
    expect(_miniDe(tester, indiaDoRei).fen, chaveInicial);
    expect(_miniDe(tester, indiaDoRei).lastMove, isNull);

    // Sem lances: "Usar esta posição como capa" apagado.
    await _abrirEstudo(tester, indiaDoRei);
    await _tocar(tester, _chave('estudo-menu'));
    expect(
      tester.widget<PopupMenuItem<Object?>>(_chave('estudo-capa')).enabled,
      isFalse,
    );
    await tester.tapAt(const Offset(5, 500));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await _abrirEstudo(tester, italiana);
    await _tocar(tester, _chave('estudo-fim'));
    await _tocar(tester, _chave('ficha-0'));
    await _tocar(tester, _chave('estudo-menu'));
    await _tocar(tester, _chave('estudo-capa'));
    expect(find.text('Esta posição virou a capa do cartão.'), findsOneWidget);

    // Editar: o nome na barra muda ao salvar.
    await _tocar(tester, _chave('estudo-menu'));
    await _tocar(tester, find.text('Editar nome e descrição'));
    await tester.enterText(_chave('campo-nome'), 'Giuoco Piano');
    await _tocar(tester, _chave('confirmar-dialogo'));
    expect(find.text('Giuoco Piano'), findsWidgets);

    await tester.tap(find.byType(BackButton));
    await _esperarBanco(tester);
    expect(find.text('Esta posição virou a capa do cartão.'), findsNothing);
    expect(_miniDe(tester, italiana).fen, _chaveDe('e4'));
    expect(_miniDe(tester, italiana).lastMove, Move.parse('e2e4'));
    await fecharApp(tester, banco);
  });
}
