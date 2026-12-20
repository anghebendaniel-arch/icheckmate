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
    FlutterError.onError = (_) {}; // erro-ignorado: o teste provoca a falha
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

    terminar.completeError(StateError('falhou'));
    await tester.pumpAndSettle();
    expect(find.text('Novo repertório'), findsOneWidget);
    expect(find.text('Caro-Kann'), findsOneWidget);
    expect(
      find.text('Não foi possível salvar. Tente de novo.'),
      findsOneWidget,
    );
    expect(tester.widget<TextButton>(cancelar).onPressed, isNotNull);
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
