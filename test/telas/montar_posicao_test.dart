// "Montar posição" (E03), aberta pelo lápis do Tabuleiro livre.
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/tabuleiro_livre.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/roboto.dart';
import '../apoio/treino_no_app.dart' show chave;

const _doFinal = '8/5k2/r7/4KP2/8/8/8/7R w - -';

late MotorFalso _motor;

/// A tela sozinha, sem o app e sem banco.
Future<void> _abrirLivre(
  WidgetTester tester, {
  Size tela = const Size(411, 850),
  double fonte = 1,
  bool motorLigado = false,
}) async {
  await carregarRoboto(tester);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = tela;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = fonte;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  _motor = MotorFalso();
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: robotoDosTestes),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: TelaTabuleiroLivre(
        carregarAberturas: () async => baseDeTeste,
        motor: _motor,
        preferencias: Preferencias.emMemoria()..motorLigado = motorLigado,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tocar(WidgetTester tester, String c) async {
  await tester.tap(chave(c));
  await tester.pumpAndSettle();
}

Offset _casa(
  WidgetTester tester,
  String casa, {
  String tabuleiro = 'montar-tabuleiro',
  bool pretasEmbaixo = false,
}) {
  final r = tester.getRect(chave(tabuleiro));
  var coluna = casa.codeUnitAt(0) - 97;
  var deCima = 8 - int.parse(casa[1]);
  if (pretasEmbaixo) (coluna, deCima) = (7 - coluna, 7 - deCima);
  return r.topLeft +
      Offset((coluna + 0.5) * r.width / 8, (deCima + 0.5) * r.width / 8);
}

/// Escolhe a peça da faixa e toca nas casas.
Future<void> _por(WidgetTester tester, String peca, List<String> casas) async {
  await _tocar(tester, 'montar-$peca');
  for (final casa in casas) {
    await tester.tapAt(_casa(tester, casa));
    await tester.pumpAndSettle();
  }
}

Future<void> _arrastar(WidgetTester tester, String de, Offset para) async {
  final dedo = await tester.startGesture(_casa(tester, de));
  await dedo.moveBy(const Offset(0, -30));
  await tester.pump();
  await dedo.moveTo(para);
  await tester.pump();
  await dedo.up();
  await tester.pumpAndSettle();
}

/// As peças da tela de montar, como no FEN.
String _pecas(WidgetTester tester) =>
    writeFen(tester.widget<ChessboardEditor>(chave('montar-tabuleiro')).pieces);

Chessboard _tabuleiro(WidgetTester tester) =>
    tester.widget<Chessboard>(chave('tabuleiro'));

String _nome(WidgetTester tester) => tester
    .widget<Text>(
      find
          .descendant(of: chave('estudo-nome-1'), matching: find.byType(Text))
          .last,
    )
    .data!;

bool _abrirLigado(WidgetTester tester) =>
    tester.widget<FilledButton>(chave('montar-abrir')).onPressed != null;

Future<void> _voltarDoAndroid(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Future<void> _jogarNoLivre(WidgetTester tester, String de, String para) async {
  for (final casa in [de, para]) {
    await tester.tapAt(_casa(tester, casa, tabuleiro: 'tabuleiro'));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('abre com a posição do tabuleiro; pôr, tirar e o motivo, sem o '
      'tabuleiro mudar de tamanho; "Abrir" troca a linha, o lado e o nome, e '
      'o motor analisa', (tester) async {
    await _abrirLivre(tester, motorLigado: true);
    await _jogarNoLivre(tester, 'e2', 'e4');
    // Dois toques abrem uma tela só.
    await tester.tap(chave('montar'));
    await tester.tap(chave('montar'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(_motor.abertos, isEmpty);
    expect(_pecas(tester), 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR');
    expect(_abrirLigado(tester), isTrue);
    expect(chave('montar-motivo'), findsNothing);
    // Com a mão, um toque não muda nada.
    await tester.tapAt(_casa(tester, 'e4'));
    await tester.pumpAndSettle();
    expect(_pecas(tester), contains('4P3'));

    final lado = tester.getSize(chave('montar-tabuleiro'));
    await _tocar(tester, 'montar-limpar');
    expect(find.text('Faltam os dois reis.'), findsOneWidget);
    expect(_abrirLigado(tester), isFalse);
    expect(tester.getSize(chave('montar-tabuleiro')), lado);
    await _por(tester, 'branca-rei', ['a1', 'e5']);
    expect(find.text('Falta o rei das pretas.'), findsOneWidget);
    await _por(tester, 'preta-rei', ['f7']);
    expect(chave('montar-motivo'), findsNothing);
    expect(_abrirLigado(tester), isTrue);
    expect(tester.getSize(chave('montar-tabuleiro')), lado);
    await _por(tester, 'preta-torre', ['a6']);
    await _por(tester, 'branca-torre', ['h1', 'h2']);
    await _por(tester, 'branca-peao', ['f5', 'f5']);
    await _tocar(tester, 'montar-apagar');
    await tester.tapAt(_casa(tester, 'h2'));
    await tester.pumpAndSettle();
    expect(_pecas(tester), _doFinal.split(' ').first);

    await _tocar(tester, 'montar-virar');
    // A cor de baixo fica embaixo; a mão e a lixeira, onde estavam.
    double y(String c) => tester.getCenter(chave(c)).dy;
    expect(y('montar-preta-rei'), y('montar-apagar'));
    expect(y('montar-branca-rei'), y('montar-mao'));
    await _tocar(tester, 'montar-abrir');
    expect(chave('montar-tabuleiro'), findsNothing);
    expect(_nome(tester), 'Posição montada');
    expect(chave('ficha-0'), findsNothing);
    expect(_tabuleiro(tester).orientation, Side.black);
    expect(_motor.abertos.single.$1, _doFinal);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('arrastar o dedo põe em cada casa, e um rei só fica na última; '
      'com a mão, a peça anda, e solta fora sai', (tester) async {
    await _abrirLivre(tester);
    await _tocar(tester, 'montar');
    await _tocar(tester, 'montar-branca-torre');
    Future<void> riscar(String de, String para) async {
      final dedo = await tester.startGesture(_casa(tester, de));
      final passo = (_casa(tester, para) - _casa(tester, de)) / 12;
      for (var i = 0; i < 12; i++) {
        await dedo.moveBy(passo);
        await tester.pump();
      }
      await dedo.up();
      await tester.pumpAndSettle();
    }

    await riscar('b5', 'e5');
    expect(_pecas(tester), 'rnbqkbnr/pppppppp/8/1RRRR3/8/8/PPPPPPPP/RNBQKBNR');
    await _tocar(tester, 'montar-apagar');
    await riscar('b5', 'e5');
    await _tocar(tester, 'montar-branca-rei');
    await riscar('c4', 'f4');
    expect(_pecas(tester), 'rnbqkbnr/pppppppp/8/8/5K2/8/PPPPPPPP/RNBQ1BNR');

    await _tocar(tester, 'montar-mao');
    await _arrastar(tester, 'f4', _casa(tester, 'e1'));
    await _arrastar(tester, 'd1', _casa(tester, 'd7'));
    // Na mesma casa, nada muda.
    await _arrastar(tester, 'a2', _casa(tester, 'a2'));
    expect(_pecas(tester), 'rnbqkbnr/pppQpppp/8/8/8/8/PPPPPPPP/RNB1KBNR');
    await _arrastar(tester, 'a2', tester.getCenter(chave('montar-virar')));
    expect(_pecas(tester), 'rnbqkbnr/pppQpppp/8/8/8/8/1PPPPPPP/RNB1KBNR');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('arraste que o Android interrompe (gesto de voltar): a peça fica '
      'na casa dela, e nada mudou; logo depois, solta fora sai', (
    tester,
  ) async {
    await _abrirLivre(tester);
    await _tocar(tester, 'montar');
    final antes = _pecas(tester);
    final dedo = await tester.startGesture(_casa(tester, 'a2'));
    await dedo.moveBy(const Offset(-20, 0));
    await tester.pump();
    await dedo.moveBy(const Offset(40, -60));
    await tester.pump();
    expect(find.byType(PieceDragFeedback), findsOneWidget);
    await dedo.cancel();
    await tester.pumpAndSettle();
    expect(find.byType(PieceDragFeedback), findsNothing);
    expect(_pecas(tester), antes);
    await _arrastar(tester, 'b2', tester.getCenter(chave('montar-virar')));
    expect(_pecas(tester), 'rnbqkbnr/pppppppp/8/8/8/8/P1PPPPPP/RNBQKBNR');

    // Com dois dedos, o cancelamento de um não vale para o que solta fora.
    final arrasta = await tester.startGesture(_casa(tester, 'c2'), pointer: 21);
    await arrasta.moveBy(const Offset(0, -40));
    await tester.pump();
    final parado = await tester.startGesture(_casa(tester, 'd5'), pointer: 22);
    await parado.cancel();
    await arrasta.moveTo(tester.getCenter(chave('montar-virar')));
    await arrasta.up();
    await tester.pumpAndSettle();
    expect(_pecas(tester), 'rnbqkbnr/pppppppp/8/8/8/8/P2PPPPP/RNBQKBNR');
    await _voltarDoAndroid(tester);
    await _tocar(tester, 'descartar-posicao');

    // Só com o arraste interrompido, sai sem pergunta.
    await _tocar(tester, 'montar');
    final outro = await tester.startGesture(_casa(tester, 'a2'));
    await outro.moveBy(const Offset(40, -60));
    await tester.pump();
    await outro.cancel();
    await _voltarDoAndroid(tester);
    expect(find.text('Descartar a posição?'), findsNothing);
    expect(chave('montar-tabuleiro'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('voltar: sem mudança, sai direto; com mudança, pergunta; '
      '"Abrir" sem mudança mantém as fichas e só vira o tabuleiro', (
    tester,
  ) async {
    await _abrirLivre(tester);
    await _jogarNoLivre(tester, 'e2', 'e4');
    await _tocar(tester, 'montar');
    await _tocar(tester, 'montar-virar');
    await _voltarDoAndroid(tester);
    expect(chave('montar-tabuleiro'), findsNothing);
    expect(_tabuleiro(tester).orientation, Side.white);

    await _tocar(tester, 'montar');
    await _tocar(tester, 'montar-roque-K');
    await _voltarDoAndroid(tester);
    expect(find.text('Descartar a posição?'), findsOneWidget);
    expect(find.text('O que você montou não será guardado.'), findsOneWidget);
    await tester.tap(find.text('Continuar editando'));
    await tester.pumpAndSettle();
    expect(chave('montar-tabuleiro'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await _tocar(tester, 'descartar-posicao');
    expect(chave('montar-tabuleiro'), findsNothing);
    expect(chave('ficha-0'), findsOneWidget);

    // Mudar e desfazer é não ter mudado.
    await _tocar(tester, 'montar');
    await _tocar(tester, 'montar-roque-K');
    await _tocar(tester, 'montar-roque-K');
    await _tocar(tester, 'montar-virar');
    await _tocar(tester, 'montar-abrir');
    expect(chave('ficha-0'), findsOneWidget);
    expect(_tabuleiro(tester).orientation, Side.black);
    expect(_nome(tester), isNot('Posição montada'));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('"Posição inicial" volta à linha inicial; pretas a jogar; peças '
      'demais abrem com o aviso; o do "Colar" some ao abrir', (tester) async {
    await _abrirLivre(tester);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (chamada) async => chamada.method == 'Clipboard.getData'
          ? {'text': '1. e4 (1. d4) e5'}
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _tocar(tester, 'colar');
    await tester.tap(find.text('Abrir').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SnackBar), findsOneWidget);
    await _tocar(tester, 'montar');
    expect(find.byType(SnackBar), findsNothing);
    await _tocar(tester, 'montar-inicial');
    await tester.tap(chave('cor-pretas'));
    await tester.pumpAndSettle();
    await _tocar(tester, 'montar-abrir');
    expect(_nome(tester), 'Posição montada');
    await _jogarNoLivre(tester, 'e7', 'e5');
    expect(find.text('1… e5'), findsOneWidget);

    await _tocar(tester, 'montar');
    await _tocar(tester, 'montar-inicial');
    await _por(tester, 'branca-dama', ['e4']);
    expect(
      find.descendant(
        of: chave('montar-aviso'),
        matching: find.text('O Stockfish não analisa esta posição.'),
      ),
      findsOneWidget,
    );
    expect(_abrirLigado(tester), isTrue);
    await _tocar(tester, 'montar-inicial');
    await _tocar(tester, 'montar-abrir');
    expect(_nome(tester), 'Posição inicial');
    expect(_noTabuleiro(tester), chaveInicial.split(' ').first);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('o leitor de tela diz cada peça, as ferramentas, os roques e o '
      'que está escolhido', (tester) async {
    final semantica = tester.ensureSemantics();
    await _abrirLivre(tester);
    await _tocar(tester, 'montar');
    await _por(tester, 'preta-dama', []);
    await _tocar(tester, 'montar-roque-q');
    void diz(String c, String rotulo, {required bool escolhido}) => expect(
      tester.getSemantics(chave(c)),
      isSemantics(
        label: rotulo,
        isButton: true,
        isEnabled: true,
        isSelected: escolhido,
        hasTapAction: true,
      ),
      reason: c,
    );
    diz('montar-branca-rei', 'Rei branco', escolhido: false);
    diz('montar-preta-dama', 'Dama preta', escolhido: true);
    diz('montar-branca-peao', 'Peão branco', escolhido: false);
    diz('montar-mao', 'Mover peças', escolhido: false);
    diz('montar-apagar', 'Tirar peças', escolhido: false);
    diz('montar-roque-K', 'Roque curto das brancas', escolhido: true);
    diz('montar-roque-q', 'Roque longo das pretas', escolhido: false);
    semantica.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  group('o que cabe na tela', () {
    double rola(WidgetTester tester) =>
        Scrollable.of(tester.element(chave('montar-ajuda')))
            .position
            .maxScrollExtent;

    for (final tela in const [Size(411, 850), Size(360, 780)]) {
      testWidgets('${tela.width} × ${tela.height}: tudo sem rolar, com o '
          'tabuleiro na largura toda', (tester) async {
        await _abrirLivre(tester, tela: tela);
        await _tocar(tester, 'montar');
        expect(tester.takeException(), isNull);
        expect(tester.getSize(chave('montar-tabuleiro')).width, tela.width);
        expect(rola(tester), 0);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }

    testWidgets('360 × 640 com a fonte a 1,3 e deitado: nada estoura, e dá '
        'para rolar até a ajuda; girar não perde a posição', (tester) async {
      await _abrirLivre(tester, tela: const Size(360, 640), fonte: 1.3);
      // O lápis e o "Colar", inteiros.
      for (final c in ['montar', 'colar']) {
        final r = tester.getRect(chave(c));
        expect(r.left >= 0 && r.right <= 360, isTrue, reason: '$c: $r');
      }
      expect(
        tester.getRect(chave('montar')).right,
        lessThanOrEqualTo(tester.getRect(chave('colar')).left),
      );
      await _tocar(tester, 'montar');
      await _por(tester, 'branca-dama', ['e4']);
      final pecas = _pecas(tester);
      for (final tela in const [Size(360, 640), Size(640, 360)]) {
        tester.view.physicalSize = tela;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(chave('montar-ajuda'));
        await tester.pumpAndSettle();
        expect(chave('montar-ajuda').hitTestable(), findsOneWidget);
        expect(_pecas(tester), pecas);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}

String _noTabuleiro(WidgetTester tester) =>
    _tabuleiro(tester).controller.fen.split(' ').first;
