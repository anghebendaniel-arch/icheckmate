import 'dart:async';
import 'dart:io';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/carregar_aberturas.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/tabuleiro_livre.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/motor_falso.dart';

/// Base lida do disco, sem compute: o teste de tela não espera isolate.
final BaseDeAberturas _base = BaseDeAberturas.deTsv([
  for (final caminho in arquivosDaBase) File(caminho).readAsStringSync(),
]);

/// Centro da casa (ex.: "e2") no tabuleiro, com as brancas embaixo.
Offset _centroDaCasa(WidgetTester tester, String casa) {
  final r = tester.getRect(find.byKey(const Key('tabuleiro')));
  final coluna = casa.codeUnitAt(0) - 'a'.codeUnitAt(0);
  final fileira = int.parse(casa[1]) - 1;
  final lado = r.width / 8;
  return Offset(
    r.left + (coluna + 0.5) * lado,
    r.top + (7 - fileira + 0.5) * lado,
  );
}

/// Toca a casa de origem e depois a de destino.
Future<void> _jogar(WidgetTester tester, String de, String para) async {
  await tester.tapAt(_centroDaCasa(tester, de));
  await tester.pumpAndSettle();
  await tester.tapAt(_centroDaCasa(tester, para));
  await tester.pumpAndSettle();
}

/// A tela sozinha, sem o app e sem banco.
Widget _tela(Future<BaseDeAberturas> Function() carregar) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('pt'),
  home: TelaTabuleiroLivre(
    carregarAberturas: carregar,
    motor: MotorFalso(),
    preferencias: Preferencias.emMemoria(),
  ),
);

Finder _chave(String chave) => find.byKey(Key(chave));

/// Os textos sob a [chave], juntos por espaço.
String _texto(WidgetTester tester, String chave) => [
  for (final e
      in find
          .descendant(of: _chave(chave), matching: find.byType(Text))
          .evaluate())
    (e.widget as Text).data ?? '',
].join(' ');

/// O nome nas 2 linhas, como o rótulo da base: "C41 Philidor Defense".
String _nomeNaTela(WidgetTester tester) {
  final primeira = _texto(tester, 'estudo-nome-1');
  final segunda = _texto(tester, 'estudo-nome-2');
  return segunda.isEmpty ? primeira : '$primeira: $segunda';
}

List<String> _fichas(WidgetTester tester) => [
  for (var i = 0; _chave('ficha-$i').evaluate().isNotEmpty; i++)
    _texto(tester, 'ficha-$i'),
];

/// O índice da ficha destacada (peso 600); -1 sem nenhuma.
int _destacada(WidgetTester tester) {
  final fichas = _fichas(tester);
  for (var i = 0; i < fichas.length; i++) {
    final texto = tester.widget<Text>(
      find.descendant(of: _chave('ficha-$i'), matching: find.byType(Text)),
    );
    if (texto.style?.fontWeight == FontWeight.w600) return i;
  }
  return -1;
}

bool _ligado(WidgetTester tester, String chave) =>
    tester.widget<IconButton>(_chave(chave)).onPressed != null;

Future<void> _tocar(WidgetTester tester, String chave) async {
  await tester.tap(_chave(chave));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('abre com título, tabuleiro, "Posição inicial", 5 botões, o '
      'ícone do motor e nenhuma ficha', (tester) async {
    await tester.pumpWidget(_tela(() async => _base));
    await tester.pumpAndSettle();

    expect(find.text('Tabuleiro livre'), findsOneWidget);
    expect(_chave('tabuleiro'), findsOneWidget);
    expect(_nomeNaTela(tester), 'Posição inicial');
    expect(find.text('Recomeçar'), findsNothing);
    expect(_fichas(tester), isEmpty);
    // Os 5 de baixo do tabuleiro, o do motor (E01) e o lápis (E03).
    expect(find.byType(IconButton), findsNWidgets(7));
    expect(_chave('motor'), findsOneWidget);
    expect(_chave('estudo-bifurcacao-anterior'), findsNothing);
    expect(_ligado(tester, 'estudo-virar'), isTrue);
    for (final b in ['inicio', 'voltar', 'avancar', 'fim']) {
      expect(_ligado(tester, 'estudo-$b'), isFalse, reason: b);
    }
    expect(tester.getSize(_chave('estudo-virar')), const Size(50, 36));
  });

  testWidgets('jogar, voltar, jogar outro lance e virar', (tester) async {
    await tester.pumpWidget(_tela(() async => _base));
    await tester.pumpAndSettle();

    // 1. e4 e5 2. Nf3 Nc6 3. Bc4
    await _jogar(tester, 'e2', 'e4');
    expect(_nomeNaTela(tester), "B00 King's Pawn Game");
    await _jogar(tester, 'e7', 'e5');
    await _jogar(tester, 'g1', 'f3');
    await _jogar(tester, 'b8', 'c6');
    await _jogar(tester, 'f1', 'c4');
    expect(_nomeNaTela(tester), 'C50 Italian Game');
    expect(_fichas(tester), ['1. e4', 'e5', '2. Nf3', 'Nc6', '3. Bc4']);
    expect(_destacada(tester), 4);
    expect(_ligado(tester, 'estudo-avancar'), isFalse);

    // ◀ ◀: a linha fica, a posição volta.
    await _tocar(tester, 'estudo-voltar');
    await _tocar(tester, 'estudo-voltar');
    expect(_nomeNaTela(tester), "C40 King's Knight Opening");
    expect(_fichas(tester), hasLength(5));
    expect(_destacada(tester), 2);
    expect(_ligado(tester, 'estudo-avancar'), isTrue);
    expect(_ligado(tester, 'estudo-fim'), isTrue);

    // ▶ e ⏭ avançam; ⏮ volta ao início; a ficha leva à posição.
    await _tocar(tester, 'estudo-avancar');
    expect(_destacada(tester), 3);
    await _tocar(tester, 'estudo-fim');
    expect(_nomeNaTela(tester), 'C50 Italian Game');
    await _tocar(tester, 'estudo-inicio');
    expect(_nomeNaTela(tester), 'Posição inicial');
    expect(_destacada(tester), -1);
    await tester.tap(_chave('ficha-2'));
    await tester.pumpAndSettle();
    expect(_nomeNaTela(tester), "C40 King's Knight Opening");

    // O mesmo lance só avança; outro corta a linha.
    await _jogar(tester, 'b8', 'c6');
    expect(_fichas(tester), hasLength(5));
    expect(_destacada(tester), 3);
    await _tocar(tester, 'estudo-voltar');
    await _jogar(tester, 'd7', 'd6');
    expect(_nomeNaTela(tester), 'C41 Philidor Defense');
    expect(_fichas(tester), ['1. e4', 'e5', '2. Nf3', 'd6']);
    expect(_destacada(tester), 3);

    // ⇅ põe as pretas embaixo; de novo, volta.
    Side lado() => tester.widget<Chessboard>(_chave('tabuleiro')).orientation;
    await _tocar(tester, 'estudo-virar');
    expect(lado(), Side.black);
    await _tocar(tester, 'estudo-virar');
    expect(lado(), Side.white);
  });

  testWidgets('⏮ e um lance novo começam outra linha', (tester) async {
    await tester.pumpWidget(_tela(() async => _base));
    await tester.pumpAndSettle();

    await _jogar(tester, 'e2', 'e4');
    await _tocar(tester, 'estudo-inicio');
    expect(_nomeNaTela(tester), 'Posição inicial');
    await _jogar(tester, 'd2', 'd4');
    expect(_fichas(tester), ['1. d4']);
  });

  testWidgets('lance ilegal não muda a linha', (tester) async {
    await tester.pumpWidget(_tela(() async => _base));
    await tester.pumpAndSettle();

    await _jogar(tester, 'e2', 'e5');
    expect(_nomeNaTela(tester), 'Posição inicial');
  });

  testWidgets('enquanto a base carrega, aceita lances; depois mostra o nome', (
    tester,
  ) async {
    final carregamento = Completer<BaseDeAberturas>();
    await tester.pumpWidget(_tela(() => carregamento.future));
    await tester.pumpAndSettle();

    await _jogar(tester, 'h2', 'h4');
    expect(_nomeNaTela(tester), 'Posição inicial');

    carregamento.complete(_base);
    await tester.pumpAndSettle();
    expect(_nomeNaTela(tester), 'A00 Kádas Opening');
  });

  testWidgets('o app carrega a base real dos assets declarados no pubspec', (
    tester,
  ) async {
    // A mesma função que o main.dart passa ao app, com o compute de verdade.
    final base = await tester.runAsync(carregarAberturasDosAssets);
    expect(base!.tamanho, 3865);
    expect(base.repetidas, isEmpty);
  });
}
