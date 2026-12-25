// O cartão "Trocar esperas por planos" da importação (R08b): a chave ligada e
// desligada, a cor que o mostra ou esconde, a falha da conversão e a tela
// pequena. As regras: esperas_do_rei_test.dart; o resto da tela:
// importar_repertorio_test.dart.
import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Tristate;

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/importacao_de_repertorio.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/espera.dart';
import 'package:icheckmate/dominio/esperas_do_rei.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/importar_fluxo.dart';
import 'package:icheckmate/telas/importar_repertorio.dart';
import 'package:material_ui/material_ui.dart';

import '../../integration_test/amostras_de_pgn.dart';
import '../apoio/app_de_teste.dart';
import '../apoio/roboto.dart';
import '../apoio/treino_no_app.dart' show chave, telaDeCelular;

/// Sem bifurcação: nenhuma cor marcada. Só para as pretas há o que trocar.
const _semSugestao =
    '[Event "Italiana"]\n\n1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 4. O-O Nf6 '
    '5. Kh1 d6 6. Kg1 a6 *\n';

const _daAlbin = '2 idas e voltas do rei branco viram 1 plano.';

final _cartao = chave('trocar-planos');

ArquivoLido _comFalha(Uint8List bytes) =>
    lerPgnComPlanos(bytes, trocar: (_, _) => throw StateError('conversão'));

Future<void> _ate(WidgetTester tester, Finder alvo) async {
  for (var i = 0; i < 500 && alvo.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 10));
  }
  expect(alvo, findsWidgets);
  await tester.pumpAndSettle();
}

/// Abre o app e a tela de importar com [pgn].
Future<BancoDoApp> _abrirTela(WidgetTester tester, String pgn) async {
  final banco = await abrirAppDeTeste(
    tester,
    escolherArquivo: () async => (nome: 'x.pgn', bytes: utf8.encode(pgn)),
  );
  await tester.tap(chave('criar-repertorio'));
  await tester.pumpAndSettle();
  await tester.tap(chave('menu-importar-pgn'));
  await _ate(tester, find.byType(TelaDeImportar));
  return banco;
}

Future<void> _tocar(WidgetTester tester, Finder alvo) async {
  await tester.ensureVisible(alvo);
  await tester.pumpAndSettle();
  await tester.tap(alvo);
  await tester.pumpAndSettle();
}

bool _ligada(WidgetTester tester) => tester
    .widget<Switch>(find.descendant(of: _cartao, matching: find.byType(Switch)))
    .value;

/// Quantas esperas e quantos lances do rei branco parado o banco tem.
Future<(int, int)> _gravados(WidgetTester tester, BancoDoApp banco) async =>
    (await tester.runAsync(() async {
      final lances = await banco.select(banco.lances).get();
      return (
        lances.where((l) => l.uci == uciDaEspera).length,
        lances.where((l) => l.san == 'Kh1' || l.san == 'Kg1').length,
      );
    }))!;

/// Só a importação, sem o app, com a Roboto do Flutter se [familia] a diz.
Future<BancoDoApp> _abrirSozinha(
  WidgetTester tester, {
  ArquivoLido Function(Uint8List) ler = lerPgnComPlanos,
  String? familia,
}) async {
  final banco = BancoDoApp(NativeDatabase.memory());
  addTearDown(banco.close);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: familia),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => unawaited(
            importarArquivoPgn(
              context,
              escolher: () async =>
                  (nome: 'x.pgn', bytes: utf8.encode(amostraAlbin)),
              importacao: ImportacaoDeRepertorio(banco),
              ler: ler,
            ),
          ),
          child: const Text('abrir'),
        ),
      ),
    ),
  );
  return banco;
}

void main() {
  late FlutterExceptionHandler? tratador;
  setUp(() => tratador = FlutterError.onError);
  tearDown(() => FlutterError.onError = tratador);

  testWidgets('a chave vem ligada e grava os planos; desligada, os lances do '
      'rei; o cartão do arquivo não muda', (tester) async {
    telaDeCelular(tester);
    for (final ligada in [true, false]) {
      final banco = await _abrirTela(tester, amostraAlbin);
      expect(find.text('Trocar esperas por planos'), findsOneWidget);
      expect(find.text(_daAlbin), findsOneWidget);
      expect(_ligada(tester), isTrue);
      final resumo = tester.getRect(find.text('49 posições'));
      if (!ligada) {
        // O cartão inteiro é tocável.
        await _tocar(tester, find.text(_daAlbin));
        expect(_ligada(tester), isFalse);
        expect(find.text(_daAlbin), findsOneWidget);
      }
      expect(tester.getRect(find.text('49 posições')), resumo);
      expect(find.text('1 transposição juntada'), findsOneWidget);
      await _tocar(tester, chave('importar'));
      await _ate(tester, chave('estudo-tabuleiro'));
      if (ligada) {
        await _ate(tester, find.text('LANCES GUARDADOS'));
        await _tocar(tester, chave('estudo-fim'));
        await _tocar(tester, chave('estudo-voltar'));
        await _tocar(tester, chave('estudo-voltar'));
        expect(find.text('h5 → h4'), findsOneWidget);
        expect(find.text('2 passos'), findsOneWidget);
      }
      final (esperas, doRei) = await _gravados(tester, banco);
      expect((esperas, doRei > 0), ligada ? (2, false) : (0, true));
      await fecharApp(tester, banco);
    }
  });

  testWidgets('sem cor, sem cartão; a cor o mostra ou esconde, e a chave fica '
      'como estava; um elemento só para a acessibilidade', (tester) async {
    telaDeCelular(tester);
    final semantica = tester.ensureSemantics();
    final banco = await _abrirTela(tester, _semSugestao);
    expect(_cartao, findsNothing);
    await _tocar(tester, chave('cor-pretas'));
    expect(find.text(_daAlbin), findsOneWidget);
    SemanticsData no() => tester.getSemantics(_cartao).getSemanticsData();
    expect(no().label, 'Trocar esperas por planos\n$_daAlbin');
    expect(no().flagsCollection.isToggled, Tristate.isTrue);
    expect(no().hasAction(SemanticsAction.tap), isTrue);

    await _tocar(tester, _cartao);
    expect(no().flagsCollection.isToggled, Tristate.isFalse);
    await _tocar(tester, chave('cor-brancas'));
    expect(_cartao, findsNothing);
    await _tocar(tester, chave('cor-pretas'));
    expect(_ligada(tester), isFalse);
    semantica.dispose();
    await fecharApp(tester, banco);
  });

  testWidgets('a conversão falha: o arquivo continua importável, sem o cartão, '
      'e o erro vai ao Diagnóstico', (tester) async {
    telaDeCelular(tester);
    final banco = await _abrirSozinha(tester, ler: _comFalha);
    final relatados = <FlutterErrorDetails>[];
    final doTeste = FlutterError.onError;
    FlutterError.onError = relatados.add;
    await tester.tap(find.text('abrir'));
    await _ate(tester, find.byType(TelaDeImportar));
    FlutterError.onError = doTeste;
    expect(
      (relatados.single as DetalhesDoErroDoApp).acao,
      AcaoDoApp.importarRepertorio,
    );
    expect(find.text('49 posições'), findsOneWidget);
    expect(_cartao, findsNothing);
    await _tocar(tester, chave('importar'));
    await _ate(tester, find.text('abrir'));
    expect((await _gravados(tester, banco)).$1, 0);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('360 × 640 dp com a fonte a 1,3: o cartão cabe, com 16 antes e '
      'depois, e a chave no meio da altura', (tester) async {
    await carregarRoboto(tester);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _abrirSozinha(tester, familia: robotoDosTestes);
    await tester.tap(find.text('abrir'));
    await _ate(tester, find.byType(TelaDeImportar));
    await tester.ensureVisible(_cartao);
    await tester.pumpAndSettle();
    final cartao = tester.getRect(_cartao);
    expect((cartao.left, cartao.right), (16, 344));
    final chaveDele = tester.getRect(
      find.descendant(of: _cartao, matching: find.byType(Switch)),
    );
    expect(chaveDele.center.dy, closeTo(cartao.center.dy, 1));
    expect(chaveDele.right, lessThanOrEqualTo(cartao.right));
    final nome = tester.getRect(chave('campo-nome'));
    expect(nome.top - cartao.bottom, closeTo(16, 8));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
