// "Rating dos adversários" em sete faixas (R12) e a barra de baixo com quatro
// botões (C02d): o que cabe em 320 com a letra a 2,0, com a Roboto de verdade, e
// a faixa da pessoa na pergunta e em Configurações.
import 'dart:ui' show CheckedState;

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/rating_dos_adversarios.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/barra_de_baixo.dart';
import 'package:icheckmate/telas/tabela_do_rating.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/partidas_no_app.dart';
import '../apoio/partidas_online_de_teste.dart';
import '../apoio/roboto.dart';
import '../apoio/treino_no_app.dart';

/// [home] em 320 × 640, com a Roboto.
Future<void> _mostrar(
  WidgetTester tester,
  Widget home, {
  Brightness brilho = Brightness.light,
  double fonte = 2,
}) async {
  await carregarRoboto(tester);
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(320, 640);
  tester.platformDispatcher.textScaleFactorTestValue = fonte;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: robotoDosTestes, brightness: brilho),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

/// Nenhuma palavra partida no meio: cada linha do texto acaba num espaço, num
/// traço ou no fim.
void _semPalavraPartida(WidgetTester tester, Finder onde) {
  for (final e
      in find
          .descendant(of: onde, matching: find.byType(RichText))
          .evaluate()) {
    final texto = (e.widget as RichText).text.toPlainText();
    // Um ícone: um caractere só.
    if (texto.length < 2) continue;
    final caixa = e.renderObject! as RenderParagraph;
    for (var i = 1; i < texto.length; i++) {
      double y(int n) =>
          caixa.getOffsetForCaret(TextPosition(offset: n), Rect.zero).dy;
      if (y(i) != y(i - 1)) {
        expect(
          ' –-'.contains(texto[i - 1]) || texto[i] == ' ',
          isTrue,
          reason: '"$texto" em $i',
        );
      }
    }
  }
}

List<String> _marcadas(WidgetTester tester) => [
  for (final l in tester.widgetList<LinhaDoRating>(find.byType(LinhaDoRating)))
    if (l.marcada) l.faixa.texto,
];

List<String> _daPessoa(WidgetTester tester) => [
  for (final l in tester.widgetList<LinhaDoRating>(find.byType(LinhaDoRating)))
    if (l.daPessoa) l.faixa.texto,
];

/// 1250 nas rápidas do Chess.com: 1000–1300.
final _partidas = [
  for (var i = 0; i < 3; i++)
    partida(
      site: SiteDePartidas.chessCom,
      ritmo: RitmoDaPartida.rapida,
      meuRating: 1250,
    ),
];

void main() {
  for (final brilho in Brightness.values) {
    testWidgets('320 com a letra a 2,0, ${brilho.name}: a tabela não corta '
        'nada, e a etiqueta desce', (tester) async {
      await _mostrar(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TabelaDoRating(
              marcada: FaixaDeRating.de1400a1599,
              daPessoa: FaixaDeRating.de1400a1599,
              aoEscolher: (_) {},
            ),
          ),
        ),
        brilho: brilho,
      );
      _semPalavraPartida(tester, find.byType(TabelaDoRating));
      final etiqueta = tester.getRect(chave('rating-a-sua'));
      expect(
        etiqueta.top,
        greaterThanOrEqualTo(tester.getRect(find.text('1400–1600')).bottom),
      );
      expect(etiqueta.right, lessThanOrEqualTo(320));
    });

    testWidgets('320, ${brilho.name}: os cinco botões da barra, com a letra a '
        '1,0, 1,3 e 2,0', (tester) async {
      final alturas = <double>[];
      for (final fonte in [1.0, 1.3, 2.0]) {
        await _mostrar(
          tester,
          Scaffold(
            bottomNavigationBar: BarraDeBaixo(
              aba: AbaDoApp.analise,
              aoEscolher: (_) {},
            ),
          ),
          brilho: brilho,
          fonte: fonte,
        );
        final barra = tester.getRect(find.byType(NavigationBar));
        alturas.add(barra.height);
        _semPalavraPartida(tester, find.byType(NavigationBar));
        for (final (i, rotulo) in const [
          'Treinar',
          'Aprender',
          'Analisar',
          'Tabuleiro',
          'Ajustar',
        ].indexed) {
          final r = tester.getRect(find.text(rotulo));
          expect(r.left, greaterThanOrEqualTo(64.0 * i), reason: rotulo);
          expect(r.right, lessThanOrEqualTo(64.0 * (i + 1)), reason: rotulo);
          expect(r.bottom, lessThanOrEqualTo(barra.bottom), reason: rotulo);
          expect(r.center.dx, closeTo(64.0 * i + 32, 0.5), reason: rotulo);
        }
      }
      // Um rótulo de uma palavra não quebra: a barra não cresce.
      expect(alturas, everyElement(80));
    });
  }

  testWidgets('o leitor de tela lê a linha inteira', (tester) async {
    final alca = tester.ensureSemantics();
    await _mostrar(
      tester,
      Scaffold(
        body: TabelaDoRating(
          marcada: FaixaDeRating.de1200a1399,
          daPessoa: FaixaDeRating.de1400a1599,
          aoEscolher: (_) {},
        ),
      ),
      fonte: 1,
    );
    for (final (faixa, lida) in [
      ('ate-1200', 'até 700 no Chess.com, até 1200 no Lichess'),
      ('1200-1400', '700 a 1000 no Chess.com, 1200 a 1400 no Lichess'),
      ('1400-1600', '1000 a 1300 no Chess.com, 1400 a 1600 no Lichess, a sua'),
      ('2200-ou-mais', '2200 ou mais no Chess.com, 2200 ou mais no Lichess'),
    ]) {
      final no = tester.getSemantics(chave('rating-$faixa'));
      expect(no.label, lida);
      expect(
        no.flagsCollection.isChecked,
        faixa == '1200-1400' ? CheckedState.isTrue : CheckedState.isFalse,
      );
    }
    alca.dispose();
  });

  testWidgets('a pergunta, com partidas: a faixa da pessoa já vem '
      'marcada', (tester) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe(_partidas),
      rating: null,
    );
    await tocar(tester, 'menu-${app.ids['Meu']}');
    await tocar(tester, 'montar-${app.ids['Meu']}');
    expect(_marcadas(tester), ['1400-1600']);
    expect(_daPessoa(tester), ['1400-1600']);
    await tocar(tester, 'rating-1600-1800');
    expect(_marcadas(tester), ['1600-1800']);
    expect(_daPessoa(tester), ['1400-1600']);
    await tocar(tester, 'rating-comecar');
    expect(app.preferencias.ratingDosAdversarios, FaixaDeRating.de1600a1799);
    await fecharApp(tester, app.banco);
  });

  testWidgets('a pergunta, sem partidas: a de fábrica, sem etiqueta', (
    tester,
  ) async {
    final app = await AppComPartidas.abrir(tester, rating: null);
    await tocar(tester, 'menu-${app.ids['Meu']}');
    await tocar(tester, 'montar-${app.ids['Meu']}');
    expect(_marcadas(tester), ['1400-1600']);
    expect(chave('rating-a-sua'), findsNothing);
    await fecharApp(tester, app.banco);
  });

  testWidgets('a janela de Configurações: a escolhida e a da pessoa em linhas '
      'diferentes; em 320 com a letra a 2,0, rola', (tester) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe(_partidas),
      rating: FaixaDeRating.de2000a2199,
    );
    await tocar(tester, 'aba-configuracoes');
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      chave('rating-dos-adversarios'),
      100,
      scrollable: find.byType(Scrollable).hitTestable().last,
    );
    await tester.pumpAndSettle();
    await tocar(tester, 'rating-dos-adversarios');
    expect(_marcadas(tester), ['2000-2200']);
    expect(_daPessoa(tester), ['1400-1600']);
    await tester.ensureVisible(chave('rating-2200-ou-mais'));
    await tester.pumpAndSettle();
    await tocar(tester, 'rating-2200-ou-mais');
    expect(app.preferencias.ratingDosAdversarios, FaixaDeRating.de2200);
    expect(find.text('2200+ no Chess.com\n2200+ no Lichess'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });
}
