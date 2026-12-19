import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/carregar_aberturas.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/tabuleiro_livre.dart';
import 'package:material_ui/material_ui.dart';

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
  home: TelaTabuleiroLivre(carregarAberturas: carregar),
);

String _nomeNaTela(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('nome-da-abertura'))).data!;

void main() {
  testWidgets('abre com título, tabuleiro e "Posição inicial"', (tester) async {
    await tester.pumpWidget(_tela(() async => _base));
    await tester.pumpAndSettle();

    expect(find.text('Tabuleiro livre'), findsOneWidget);
    expect(find.byKey(const Key('tabuleiro')), findsOneWidget);
    expect(_nomeNaTela(tester), 'Posição inicial');
    expect(find.text('Recomeçar'), findsOneWidget);
  });

  testWidgets('1. e4 mostra B00; "Recomeçar" volta a "Posição inicial"', (
    tester,
  ) async {
    await tester.pumpWidget(_tela(() async => _base));
    await tester.pumpAndSettle();

    await _jogar(tester, 'e2', 'e4');
    expect(_nomeNaTela(tester), "B00 King's Pawn Game");

    await tester.tap(find.byKey(const Key('recomecar')));
    await tester.pumpAndSettle();
    expect(_nomeNaTela(tester), 'Posição inicial');

    // Voltou mesmo à posição inicial: e2-e4 é legal de novo.
    await _jogar(tester, 'e2', 'e4');
    expect(_nomeNaTela(tester), "B00 King's Pawn Game");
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
