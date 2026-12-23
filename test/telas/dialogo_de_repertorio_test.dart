import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'package:icheckmate/telas/dialogo_de_repertorio.dart';

Widget _app(GravarRepertorio gravar) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('pt', 'BR'),
  home: Builder(
    builder: (context) => Scaffold(
      body: TextButton(
        onPressed: () => mostrarDialogoDeRepertorio(context, gravar: gravar),
        child: const Text('abrir'),
      ),
    ),
  ),
);

void main() {
  late FlutterExceptionHandler? tratadorOriginal;
  setUp(() => tratadorOriginal = FlutterError.onError);
  tearDown(() => FlutterError.onError = tratadorOriginal);

  testWidgets('durante a gravação, Cancelar fica desligado e tocar fora não '
      'fecha; ao falhar, o diálogo fica com o texto', (tester) async {
    final terminar = Completer<void>();
    await tester.pumpWidget(_app((nome, descricao, cor) => terminar.future));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('campo-nome')), 'Caro-Kann');
    await tester.pump();
    await tester.tap(find.byKey(const Key('confirmar-dialogo')));
    await tester.pump();

    final cancelar = find.widgetWithText(TextButton, 'Cancelar');
    expect(tester.widget<TextButton>(cancelar).onPressed, isNull);
    await tester.tapAt(const Offset(5, 5)); // fora do diálogo
    await tester.pumpAndSettle();
    expect(find.text('Novo repertório'), findsOneWidget);

    final doTeste = FlutterError.onError;
    FlutterError.onError = (_) {}; // erro-ignorado: o teste provoca a falha
    terminar.completeError(StateError('falhou'));
    await tester.pumpAndSettle();
    FlutterError.onError = doTeste;
    expect(find.text('Novo repertório'), findsOneWidget);
    expect(find.text('Caro-Kann'), findsOneWidget);
    expect(tester.widget<TextButton>(cancelar).onPressed, isNotNull);

    // O aviso fica dentro do diálogo, acima dos botões (P03c).
    final aviso = find.text('Não foi possível salvar. Tente de novo.');
    expect(find.byType(SnackBar), findsNothing);
    expect(
      find.descendant(of: find.byType(AlertDialog), matching: aviso),
      findsOneWidget,
    );
    expect(
      tester.getRect(find.byKey(const Key('erro-ao-salvar'))).bottom,
      lessThanOrEqualTo(tester.getRect(cancelar).top),
    );
  });

  testWidgets('com o teclado aberto, o aviso de falha continua à vista; some '
      'ao salvar de novo (CT-052)', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    var gravar = Completer<void>();
    await tester.pumpWidget(_app((nome, descricao, cor) => gravar.future));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('campo-nome')), 'Caro-Kann');
    tester.view.viewInsets = const FakeViewPadding(bottom: 1100);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmar-dialogo')));
    final doTeste = FlutterError.onError;
    FlutterError.onError = (_) {}; // erro-ignorado: o teste provoca a falha
    gravar.completeError(StateError('falhou'));
    await tester.pumpAndSettle();
    FlutterError.onError = doTeste;
    final linha = find.byKey(const Key('erro-ao-salvar'));
    expect(linha.hitTestable(), findsOneWidget);
    expect(
      tester.getRect(linha).bottom,
      lessThan((2400 - 1100) / 2.625),
      reason: 'acima do teclado',
    );

    gravar = Completer<void>();
    await tester.tap(find.byKey(const Key('confirmar-dialogo')));
    await tester.pump();
    expect(linha, findsNothing);
    gravar.complete();
    await tester.pumpAndSettle();
    expect(find.text('Novo repertório'), findsNothing);
  });

  testWidgets('dois toques em "Criar" no mesmo quadro: grava uma vez e fecha '
      'só o diálogo (P03c)', (tester) async {
    var gravacoes = 0;
    final terminar = Completer<void>();
    await tester.pumpWidget(
      _app((nome, descricao, cor) {
        gravacoes++;
        return terminar.future;
      }),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('campo-nome')), 'Caro-Kann');
    await tester.pump();
    await tester.tap(find.byKey(const Key('confirmar-dialogo')));
    await tester.tap(find.byKey(const Key('confirmar-dialogo')));
    terminar.complete();
    await tester.pumpAndSettle();
    expect(gravacoes, 1);
    expect(find.text('Novo repertório'), findsNothing);
    expect(find.text('abrir'), findsOneWidget);
  });

  testWidgets('descrição de 200 emojis mantém "Criar" ligado', (tester) async {
    await tester.pumpWidget(_app((nome, descricao, cor) async {}));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('campo-nome')), 'x');
    await tester.pump();
    final botao = find.byKey(const Key('confirmar-dialogo'));
    expect(tester.widget<FilledButton>(botao).enabled, isTrue);
    await tester.enterText(
      find.byKey(const Key('campo-descricao')),
      '🐴' * limiteDaDescricao,
    );
    await tester.pump();
    expect(tester.widget<FilledButton>(botao).enabled, isTrue);
  });
}
