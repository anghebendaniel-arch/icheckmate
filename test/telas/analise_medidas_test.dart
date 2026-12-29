// O cartão das medidas (C02b5) sozinho, com contas escolhidas a dedo: os dois
// grupos, símbolo, cor e lugar da bolinha, o nível presente e ausente, o rating
// fora da escala, sem a tabela, o leitor de tela e a altura que não pula; e as
// frases e explicações sem nível. No app inteiro: analise_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/leitura_da_analise.dart';
import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/dominio/tabela_de_niveis.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/l10n/app_localizations_pt.dart';
import 'package:icheckmate/telas/analise_medidas.dart';
import 'package:icheckmate/telas/analise_textos.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/partidas_online_de_teste.dart';
import '../apoio/roboto.dart';
import '../apoio/tabela_de_niveis_de_teste.dart';
import '../apoio/treino_no_app.dart' show chave, texto;

const _abertura = MedidaDaPartida.abertura;
const _graves = MedidaDaPartida.errosGraves;

/// 1000 casos, [emCem] em 100, com a margem de 0,63 × [desvio].
ContagemDaMedida _mil(int emCem, {int desvio = 1}) {
  var soma = ContagemDaMedida.vazia;
  for (var i = 0; i < 5; i++) {
    soma =
        soma +
        ContagemDaMedida.daPartida(emCem + desvio, 100) +
        ContagemDaMedida.daPartida(emCem - desvio, 100);
  }
  return soma;
}

/// 30 em 100 até o rating de 900, e 1 a menos a cada 100 pontos.
final _tabela = TabelaDeNiveis.ler(tabelaDeTeste((_, _, f) => 0.3 - 0.02 * f));

LeituraDaAnalise _ler(
  Map<MedidaDaPartida, ContagemDaMedida> casos, {
  int rating = 1500,
  bool estimado = false,
  bool semTabela = false,
}) => LeituraDaAnalise(
  SomaDaAnalise()..somar(partida(), {...nenhumaMedida, ...casos}),
  (valor: rating, estimado: estimado),
  semTabela ? null : _tabela,
);

/// As três cores, poucas, nenhum caso, e com e sem nível: quem tem 1500 erra 24.
final _deTudo = _ler({
  _abertura: _mil(20),
  MedidaDaPartida.meioJogo: _mil(24),
  MedidaDaPartida.finalDaPartida: _mil(26),
  // Margem de 3,2: a faixa passa dos 600 pontos.
  _graves: _mil(20, desvio: 5),
  MedidaDaPartida.punir: _mil(26),
  MedidaDaPartida.converter: _mil(20),
  MedidaDaPartida.salvar: const ContagemDaMedida.daPartida(20, 30),
});

Future<void> _montar(
  WidgetTester tester,
  LeituraDaAnalise leitura, {
  Brightness brilho = Brightness.light,
  Size tamanho = const Size(412, 1400),
  double fonte = 1,
}) async {
  await carregarRoboto(tester);
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = tamanho;
  tester.platformDispatcher.textScaleFactorTestValue = fonte;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        fontFamily: robotoDosTestes,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          brightness: brilho,
        ),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(12),
          children: [CartaoDasMedidas(leitura: leitura, aoAbrir: (_) {})],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

List<String> _textos(WidgetTester tester) => [
  for (final t in tester.widgetList<Text>(
    find.descendant(
      of: chave('cartao-das-medidas'),
      matching: find.byType(Text),
    ),
  ))
    t.data!,
];

IconData? _icone(WidgetTester tester, MedidaDaPartida medida) =>
    tester.widget<Icon>(chave('simbolo-${medida.name}')).icon;

Color? _corDaBolinha(WidgetTester tester, MedidaDaPartida medida) =>
    (tester.widget<DecoratedBox>(chave('bolinha-${medida.name}')).decoration
            as BoxDecoration)
        .color;

/// Em que parte da régua está o centro da bolinha.
String? _parte(WidgetTester tester, MedidaDaPartida medida) {
  final centro = tester.getCenter(chave('bolinha-${medida.name}')).dx;
  for (final parte in ['pior', 'igual', 'melhor']) {
    final onde = tester.getRect(chave('parte-$parte-${medida.name}'));
    if (centro >= onde.left && centro <= onde.right) return parte;
  }
  return null;
}

void main() {
  testWidgets('os dois grupos, com os números curtos, e as três cores na parte '
      'certa da régua', (tester) async {
    await _montar(tester, _deTudo);
    expect(_textos(tester), [
      'VOCÊ E GENTE DO SEU RATING',
      'Comparado com quem tem 1500 no Lichess, o seu rating.',
      'pior', 'normal', 'melhor', //
      'Fases do jogo',
      'Abertura', '20 erros em 100 lances', 'Nível de 1800 a 2000', //
      'Meio-jogo', '24 erros em 100 lances',
      'Final', '26 erros em 100 lances',
      'Momentos que decidem',
      'Erros graves', '20 em 100 lances',
      'Punir erros', '26 de 100',
      'Converter vantagem', '20 de 100',
      'Salvar posição perdida', '67 de 100', 'poucas partidas',
      'Relógio', '–', 'poucas partidas',
    ]);
    for (final (medida, icone, cor, parte) in [
      (_abertura, Icons.trending_up, 0xFF2E7D32, 'melhor'),
      (MedidaDaPartida.meioJogo, Icons.check, 0xFF6F6A78, 'igual'),
      (MedidaDaPartida.finalDaPartida, Icons.trending_down, 0xFFB26A00, 'pior'),
      // Sem nível, mas longe do normal.
      (_graves, Icons.trending_up, 0xFF2E7D32, 'melhor'),
      (MedidaDaPartida.punir, Icons.trending_up, 0xFF2E7D32, 'melhor'),
      (MedidaDaPartida.converter, Icons.trending_down, 0xFFB26A00, 'pior'),
    ]) {
      expect(_icone(tester, medida), icone, reason: medida.name);
      expect(_corDaBolinha(tester, medida), Color(cor), reason: medida.name);
      expect(_parte(tester, medida), parte, reason: medida.name);
    }
    for (final medida in [MedidaDaPartida.salvar, MedidaDaPartida.relogio]) {
      expect(_icone(tester, medida), Icons.hourglass_empty);
      expect(chave('regua-${medida.name}'), findsNothing);
    }
  });

  testWidgets('a bolinha inteira cabe na régua, no meio e nas duas pontas, e a '
      'legenda tem a largura dela', (tester) async {
    await _montar(
      tester,
      _ler({
        MedidaDaPartida.punir: _mil(60),
        MedidaDaPartida.converter: _mil(5),
        MedidaDaPartida.meioJogo: _mil(24),
      }),
    );
    final regua = tester.getRect(chave('regua-punir'));
    Rect bolinha(String nome) => tester.getRect(chave('bolinha-$nome'));
    expect(bolinha('punir').right, closeTo(regua.right, 0.01));
    expect(bolinha('converter').left, closeTo(regua.left, 0.01));
    expect(bolinha('meioJogo').center.dx, closeTo(regua.center.dx, 0.01));
    expect(bolinha('punir').size, const Size(18, 18));
    expect(tester.getSize(chave('parte-igual-punir')).height, 8);
    // Entre as partes, 2.
    expect(
      tester.getRect(chave('parte-igual-punir')).left -
          tester.getRect(chave('parte-pior-punir')).right,
      closeTo(2, 0.01),
    );
    expect(
      tester.getRect(find.byIcon(Icons.trending_down).first).left,
      closeTo(regua.left, 0.01),
    );
    expect(
      tester.getRect(find.byIcon(Icons.trending_up).first).right,
      closeTo(regua.right, 0.01),
    );
    // Lado a lado com o nome.
    expect(
      tester.getCenter(find.text('Punir erros')).dy,
      closeTo(tester.getCenter(chave('numero-punir')).dy, 1),
    );
    expect(tester.getRect(chave('numero-punir')).right, regua.right);
  });

  for (final fonte in [1.0, 2.0]) {
    testWidgets('com a letra a $fonte, a linha não pula quando a régua e o '
        'nível aparecem', (tester) async {
      const tamanho = Size(320, 4000);
      Map<MedidaDaPartida, double> alturas() => {
        for (final m in MedidaDaPartida.values)
          m: tester.getSize(chave('medida-${m.name}')).height,
      };
      // Os mesmos números, com poucos casos e com muitos.
      await _montar(
        tester,
        _ler({
          for (final m in MedidaDaPartida.values)
            m: const ContagemDaMedida.daPartida(8, 40),
        }),
        tamanho: tamanho,
        fonte: fonte,
      );
      expect(find.text('poucas partidas'), findsNWidgets(8));
      final antes = alturas();
      await _montar(
        tester,
        _ler({for (final m in MedidaDaPartida.values) m: _mil(20)}),
        tamanho: tamanho,
        fonte: fonte,
      );
      expect(find.text('poucas partidas'), findsNothing);
      expect(chave('nivel-abertura'), findsOneWidget);
      expect(chave('nivel-errosGraves'), findsOneWidget);
      expect(alturas(), antes);
      expect(antes.values.every((a) => a >= 58), isTrue);
    });
  }

  testWidgets('fora da escala: o nível só aparece se concorda com a cor', (
    tester,
  ) async {
    for (final (emCem, rating, nivel, parte) in [
      (35, 850, null, 'pior'),
      (25, 850, 'Nível de 1300 a 1500', 'melhor'),
      (30, 850, null, 'igual'),
      (10, 2450, null, 'melhor'),
      (20, 2450, 'Nível de 1800 a 2000', 'pior'),
    ]) {
      await _montar(tester, _ler({_abertura: _mil(emCem)}, rating: rating));
      expect(_parte(tester, _abertura), parte, reason: '$emCem, $rating');
      nivel == null
          ? expect(chave('nivel-abertura'), findsNothing)
          : expect(texto(tester, 'nivel-abertura'), nivel);
    }
  });

  testWidgets('sem a tabela: SEUS NÚMEROS, sem comparação nem espaço para o '
      'nível', (tester) async {
    await _montar(tester, _ler({_abertura: _mil(20)}, semTabela: true));
    expect(_textos(tester).take(4), [
      'SEUS NÚMEROS',
      'Fases do jogo',
      'Abertura',
      '20 erros em 100 lances',
    ]);
    expect(find.text('poucas partidas'), findsNothing);
    expect(find.text('–'), findsNWidgets(7));
    expect(find.byIcon(Icons.hourglass_empty), findsNothing);
    expect(chave('regua-abertura'), findsNothing);
    expect(chave('comparado-com'), findsNothing);
    expect(tester.getSize(chave('medida-abertura')).height, 58);
  });

  testWidgets('o leitor de tela, e o rating estimado', (tester) async {
    final leitor = tester.ensureSemantics();
    await _montar(
      tester,
      _ler({
        _abertura: _mil(20),
        _graves: _mil(20, desvio: 5),
        MedidaDaPartida.salvar: const ContagemDaMedida.daPartida(20, 30),
      }, estimado: true),
    );
    expect(
      texto(tester, 'comparado-com'),
      'Comparado com quem tem 1500 no Lichess, o seu rating estimado.',
    );
    for (final linha in [
      'pior, normal, melhor',
      'Abertura, 20 erros em 100 lances, melhor que o normal, nível de 1800 a '
          '2000',
      'Erros graves, 20 erros graves em 100 lances, melhor que o normal',
      'Salvar posição perdida, 67 de 100 partidas salvas, poucas partidas',
      'Relógio, –, poucas partidas',
    ]) {
      expect(find.bySemanticsLabel(linha), findsOneWidget, reason: linha);
    }
    leitor.dispose();
  });

  for (final brilho in Brightness.values) {
    testWidgets('320 com a letra a 2,0, ${brilho.name}: o número desce, a '
        'legenda quebra e a régua fica na largura toda', (tester) async {
      await _montar(
        tester,
        _deTudo,
        brilho: brilho,
        tamanho: const Size(320, 4000),
        fonte: 2,
      );
      expect(
        tester.getRect(chave('numero-converter')).top,
        greaterThanOrEqualTo(
          tester.getRect(find.text('Converter vantagem')).bottom,
        ),
      );
      expect(
        tester.getRect(find.text('melhor')).top,
        greaterThan(tester.getRect(find.text('pior')).top),
      );
      final linha = tester.getRect(chave('medida-converter'));
      final regua = tester.getRect(chave('regua-converter'));
      expect(regua.left, linha.left + 38);
      expect(regua.right, linha.right - 24);
      expect(
        _corDaBolinha(tester, _abertura),
        Color(brilho == Brightness.light ? 0xFF2E7D32 : 0xFF81C784),
      );
    });
  }

  test('sem nível: a frase e a explicação falam do normal', () {
    final textos = AppLocalizationsPt();
    for (final (rating, emCem, como, explicacao) in [
      (850, 35, 'pior', '30'),
      (2450, 10, 'melhor', '16'),
    ]) {
      final leitura = _ler({
        _abertura: _mil(emCem),
        _graves: _mil(emCem),
      }, rating: rating);
      expect(
        [for (final f in frasesDaAnalise(textos, leitura)) f.texto],
        [
          'A sua abertura está **$como que o normal**.',
          'Em erros graves, você está **$como que o normal**.',
        ],
      );
      expect(
        [
          for (final m in [_abertura, _graves])
            explicacaoDaMedida(textos, leitura.medidas[m]!, leitura.rating),
        ],
        [
          'Gente do seu rating comete $explicacao erros em 100 lances.',
          'Gente do seu rating comete $explicacao erros graves em 100 lances.',
        ],
      );
    }
    // Com nível, as de sempre; no normal, com ou sem nível, "como eles".
    final comNivel = _ler({_abertura: _mil(25)}, rating: 850);
    expect(
      frasesDaAnalise(textos, comNivel).single.texto,
      'Você joga a abertura como **alguém de 1300 a 1500**.',
    );
    for (final rating in [850, 900]) {
      final leitura = _ler({_abertura: _mil(30)}, rating: rating);
      expect(
        explicacaoDaMedida(textos, leitura.medidas[_abertura]!, leitura.rating),
        'Gente do seu rating comete 30 erros em 100 lances. Você está jogando '
        'a abertura como eles.',
      );
    }
  });
}
