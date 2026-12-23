// A janela do comentário (P03) sozinha: o que a fecha, o que trava enquanto
// grava e o tamanho dela. O fluxo no estudo fica em estudo_test.dart.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/estudo_comentario.dart';
import 'package:material_ui/material_ui.dart';

const _titulo = 'Comentário de 3… Bc5';
final _campo = find.byKey(const Key('campo-comentario'));
final _salvar = find.byKey(const Key('salvar-comentario'));
final _cancelar = find.widgetWithText(TextButton, 'Cancelar');

Future<void> _abrir(
  WidgetTester tester,
  Future<void> Function(String) gravar, {
  String? comentario,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt', 'BR'),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => mostrarJanelaDoComentario(
              context,
              lance: (id: 1, numerado: '3… Bc5', comentario: comentario),
              gravar: gravar,
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

void main() {
  late FlutterExceptionHandler? tratadorOriginal;
  setUp(() => tratadorOriginal = FlutterError.onError);
  tearDown(() => FlutterError.onError = tratadorOriginal);

  testWidgets('tocar fora não fecha; o voltar do Android com o texto mudado '
      'pergunta antes de descartar (P03c)', (tester) async {
    var gravou = false;
    await _abrir(tester, (_) async => gravou = true, comentario: 'Mira f7');
    await tester.enterText(_campo, 'Outro');
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text(_titulo), findsOneWidget);
    expect(find.text('Outro'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Descartar o comentário?'), findsOneWidget);
    expect(find.text('O que você escreveu não será salvo.'), findsOneWidget);
    await tester.tap(find.text('Continuar editando'));
    await tester.pumpAndSettle();
    expect(find.text('Descartar o comentário?'), findsNothing);
    expect(find.text(_titulo), findsOneWidget);
    expect(find.text('Outro'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue, reason: 'teclado aberto');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    // Dois toques no mesmo quadro: só as duas janelas fecham.
    await tester.tap(find.text('Descartar'));
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(find.text('Descartar o comentário?'), findsNothing);
    expect(find.text(_titulo), findsNothing);
    expect(find.text('abrir'), findsOneWidget);
    expect(gravou, isFalse);
  });

  testWidgets('voltar com o texto igual ao de quando abriu fecha sem '
      'perguntar; Cancelar nunca pergunta (P03c)', (tester) async {
    await _abrir(tester, (_) async {}, comentario: 'Mira f7');
    await tester.enterText(_campo, 'Outro');
    await tester.enterText(_campo, 'Mira f7');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Descartar o comentário?'), findsNothing);
    expect(find.text(_titulo), findsNothing);

    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.enterText(_campo, 'Outro');
    await tester.pump();
    await tester.tap(_cancelar);
    await tester.pumpAndSettle();
    expect(find.text('Descartar o comentário?'), findsNothing);
    expect(find.text(_titulo), findsNothing);
  });

  testWidgets('dois toques em "Salvar" no mesmo quadro: grava uma vez e fecha '
      'só a janela (P03c)', (tester) async {
    var gravacoes = 0;
    final terminar = Completer<void>();
    await _abrir(tester, (_) {
      gravacoes++;
      return terminar.future;
    });
    await tester.enterText(_campo, 'Mira f7');
    await tester.pump();
    await tester.tap(_salvar);
    await tester.tap(_salvar);
    terminar.complete();
    await tester.pumpAndSettle();
    expect(gravacoes, 1);
    expect(find.text(_titulo), findsNothing);
    expect(find.text('abrir'), findsOneWidget);
  });

  testWidgets('enquanto grava, nada fecha, os botões ficam desligados e o '
      'campo só leitura; ao falhar, fica tudo ligado com o texto', (
    tester,
  ) async {
    FlutterError.onError = (_) {}; // erro-ignorado: o teste provoca a falha
    final terminar = Completer<void>();
    await _abrir(tester, (_) => terminar.future);
    await tester.enterText(_campo, 'Mira f7');
    await tester.tap(_salvar);
    await tester.pump();
    expect(tester.widget<TextButton>(_cancelar).onPressed, isNull);
    expect(tester.widget<FilledButton>(_salvar).onPressed, isNull);
    expect(tester.widget<TextField>(_campo).readOnly, isTrue);
    await tester.binding.handlePopRoute();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text(_titulo), findsOneWidget);

    terminar.completeError(StateError('falhou'));
    await tester.pumpAndSettle();
    expect(find.text('Mira f7'), findsOneWidget);
    expect(tester.widget<TextButton>(_cancelar).onPressed, isNotNull);
    expect(tester.widget<FilledButton>(_salvar).onPressed, isNotNull);
    expect(tester.widget<TextField>(_campo).readOnly, isFalse);
    expect(
      find.text('Não foi possível salvar. Tente de novo.'),
      findsOneWidget,
    );
  });

  testWidgets('4 linhas no mínimo, 8 no máximo; o rótulo não é cortado pela '
      'rolagem', (tester) async {
    await _abrir(tester, (_) async {});
    final vazio = tester.getSize(_campo);
    await tester.enterText(_campo, 'a\n' * 3);
    await tester.pumpAndSettle();
    expect(tester.getSize(_campo).height, vazio.height);
    await tester.enterText(_campo, 'a\n' * 7);
    await tester.pumpAndSettle();
    final cheio = tester.getSize(_campo).height;
    expect(cheio, greaterThan(vazio.height));
    await tester.enterText(_campo, 'linha comprida ' * 200);
    await tester.pumpAndSettle();
    expect(tester.getSize(_campo).height, cheio);
    final rolagem = find.ancestor(
      of: _campo,
      matching: find.byType(SingleChildScrollView),
    );
    expect(
      tester.getRect(find.text('Comentário')).top,
      greaterThanOrEqualTo(tester.getRect(rolagem.first).top),
    );
  });
}
