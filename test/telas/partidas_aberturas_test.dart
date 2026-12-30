// O resumo, as aberturas e uma abertura de "Minhas partidas" (C02a), no app
// inteiro, com as partidas de exemplo: os números na tela e o botão que treina
// ou monta.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/placar.dart';
import 'package:icheckmate/dominio/relogio_das_partidas.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/l10n/app_localizations_pt.dart';
import 'package:icheckmate/telas/estudo.dart';
import 'package:icheckmate/telas/montagem_rating.dart';
import 'package:icheckmate/telas/montagem_tela.dart';
import 'package:icheckmate/telas/partidas_abertura.dart';
import 'package:icheckmate/telas/partidas_aberturas.dart';
import 'package:icheckmate/telas/partidas_textos.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/partidas_no_app.dart';
import '../apoio/partidas_online_de_teste.dart';
import '../apoio/ritmo_da_montagem.dart';
import '../apoio/treino_no_app.dart';

const _pretas = CorDoRepertorio.pretas;
const _brancas = CorDoRepertorio.brancas;
const _caro = 'Caro-Kann Defense';

FilledButton _botao(WidgetTester tester) =>
    tester.widget<FilledButton>(chave('botao-da-abertura'));

String _textoDoBotao(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(
        of: chave('botao-da-abertura'),
        matching: find.byType(Text),
      ),
    )
    .data!;

Future<void> _voltar(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await esperar(tester);
}

Future<void> _verTodas(WidgetTester tester) async {
  await _rolarAte(tester, 'ver-todas-aberturas');
  await tester.ensureVisible(chave('ver-todas-aberturas'));
  await tester.pumpAndSettle();
  await tocar(tester, 'ver-todas-aberturas');
}

Future<void> _abrirAbertura(WidgetTester tester, String nome) async {
  await tocar(tester, 'aba-analise');
  await _verTodas(tester);
  await tester.ensureVisible(chave('abertura-$nome'));
  await tester.pumpAndSettle();
  await tocar(tester, 'abertura-$nome');
  expect(find.byType(TelaDaAbertura), findsOneWidget);
}

/// Os textos dentro de [nome], na ordem da árvore.
List<String> _textosDe(WidgetTester tester, String nome) => [
  for (final t in tester.widgetList<Text>(
    find.descendant(of: chave(nome), matching: find.byType(Text)),
  ))
    ?t.data,
];

/// A lista só monta o que está perto da tela.
Future<void> _rolarAte(WidgetTester tester, String nome) async {
  await tester.scrollUntilVisible(
    chave(nome),
    100,
    scrollable: find
        .descendant(
          of: chave('resumo-das-partidas'),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(montarSemEspera);

  testWidgets('os números do resumo, da lista e de uma abertura', (
    tester,
  ) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe(partidasDeExemplo()),
    );
    await tocar(tester, 'aba-analise');
    expect(_textosDe(tester, 'cartao-do-resultado'), [
      'RESULTADO', '57%', 'dos pontos', //
      '41 vitórias', '4 empates', '31 derrotas',
      'Brancas', '54%', '24 partidas', 'Pretas', '58%', '52 partidas',
    ]);
    await _rolarAte(tester, 'ver-todas-aberturas');
    expect(_textosDe(tester, 'cartao-das-aberturas'), [
      'SUAS ABERTURAS',
      'Italian Game',
      startsWith('14 partidas · 61% · poucas partidas'),
      _caro,
      '36 partidas · 75% · acima da média',
      'Ver todas',
    ]);
    await _rolarAte(tester, 'cartao-do-relogio');
    expect(
      _textosDe(tester, 'cartao-do-relogio'),
      containsAllInOrder([
        'RELÓGIO',
        contains('no tempo'),
        'Tempo por lance',
        'você',
        matches(r'^\d+,\d s$'),
        'eles',
        matches(r'^\d+,\d s$'),
        'Tempo por lance, nos 10 primeiros',
      ]),
    );
    await tester.scrollUntilVisible(
      chave('cartao-das-derrotas'),
      200,
      scrollable: find
          .descendant(
            of: chave('resumo-das-partidas'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    final derrotas = [
      for (final t in _textosDe(tester, 'cartao-das-derrotas'))
        ?int.tryParse(t),
    ];
    expect(derrotas.reduce((a, b) => a + b), 31);
    expect(derrotas, [...derrotas]..sort((a, b) => b - a));

    await _verTodas(tester);
    // Abre na cor com mais partidas.
    expect(
      texto(tester, 'sua-media'),
      'Sua média de pretas: 58% dos pontos, em 52 partidas',
    );
    expect(_textosDe(tester, 'abertura-$_caro'), [
      _caro,
      '75%',
      matches(r'^36 partidas · contra 11\d\d, em média$'),
      'acima da sua média',
    ]);
    await tester.tap(chave('ver-brancas'));
    await tester.pumpAndSettle();
    expect(
      texto(tester, 'sua-media'),
      'Sua média de brancas: 54% dos pontos, em 24 partidas',
    );
    expect(find.text('E mais 2 partidas em outras aberturas.'), findsOneWidget);
    await tester.tap(chave('ver-pretas'));
    await tester.pumpAndSettle();

    await tocar(tester, 'abertura-$_caro');
    expect(find.text('Pretas · 36 partidas'), findsOneWidget);
    expect(texto(tester, 'pontos-da-abertura'), '75% dos pontos');
    expect(
      texto(tester, 'veredito-da-abertura'),
      'acima da sua média de pretas (58%)',
    );
    expect(
      texto(tester, 'adversarios-da-abertura'),
      matches(r'^contra adversários de 11\d\d, em média$'),
    );
    expect(texto(tester, 'lances-de-teoria'), matches(r'^\d+,\d$'));
    expect(
      _textosDe(tester, 'cartao-da-teoria'),
      containsAllInOrder(['out', 'nov', 'dez']),
    );
    expect(_textosDe(tester, 'cartao-das-variantes').take(4), [
      'VARIANTES',
      'Advance Variation',
      startsWith('18 partidas · '),
      '86%',
    ]);
    await fecharApp(tester, app.banco);
  });

  testWidgets('"Treinar" com um repertório da cor e a posição; voltar cai na '
      'abertura', (tester) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe(partidasDeExemplo()),
      repertorios: const [
        caroKannDePretas,
        (
          nome: 'Completo',
          cor: _pretas,
          linhas: ['e4 c6 d4 d5 e5 Bf5', 'e4 c6 Nc3 d5'],
        ),
        (nome: 'Outra cor', cor: _brancas, linhas: ['e4 c6 d4 d5 e5 Bf5 Nf3']),
      ],
    );
    await _abrirAbertura(tester, _caro);
    expect(_textoDoBotao(tester), 'Treinar');
    // Dois toques abrem uma tela só.
    await tester.tap(chave('botao-da-abertura'));
    await tester.tap(chave('botao-da-abertura'), warnIfMissed: false);
    await esperar(tester);
    final estudo = tester.widget<TelaDoEstudo>(find.byType(TelaDoEstudo));
    expect(estudo.repertorioId, app.ids['Completo'], reason: 'mais posições');
    expect(find.byType(BottomSheet), findsOneWidget);
    await _voltar(tester);
    await _voltar(tester);
    expect(find.byType(TelaDoEstudo), findsNothing);
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(_textoDoBotao(tester), 'Treinar');
    await fecharApp(tester, app.banco);
  });

  testWidgets('"Montar com ajuda", guardar um lance e voltar: o botão vira '
      '"Treinar"', (tester) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe(partidasDeExemplo()),
      repertorios: const [
        (nome: 'Outra cor', cor: _brancas, linhas: ['e4 c6 d4 d5']),
      ],
    );
    await _abrirAbertura(tester, _caro);
    expect(_textoDoBotao(tester), 'Montar com ajuda');
    await tocar(tester, 'botao-da-abertura');
    expect(find.byType(TelaDaMontagem), findsOneWidget);
    // Sem guardar nada, volta à mesma tela, com o mesmo botão.
    await _voltar(tester);
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(_textoDoBotao(tester), 'Montar com ajuda');

    await tocar(tester, 'botao-da-abertura');
    expect(
      texto(tester, 'montagem-pergunta'),
      startsWith('As brancas jogaram 2. d4'),
    );
    await tester.tap(find.byIcon(Icons.add).first);
    await esperar(tester);
    for (
      var i = 0;
      i < 3 && find.byType(TelaDaAbertura).evaluate().isEmpty;
      i++
    ) {
      await _voltar(tester);
    }
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(_textoDoBotao(tester), 'Treinar');
    final criado = (await tester.runAsync(
      () => app.banco.select(app.banco.repertorios).get(),
    ))!.last;
    expect((criado.nome, criado.cor), (_caro, _pretas));
    await fecharApp(tester, app.banco);
  });

  testWidgets('na 1ª vez, o rating vem antes da montagem', (tester) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe(partidasDeExemplo()),
      repertorios: const [(nome: 'Vazio', cor: _pretas, linhas: [])],
      rating: null,
    );
    await _abrirAbertura(tester, _caro);
    await tocar(tester, 'botao-da-abertura');
    expect(find.byType(TelaDoRating), findsOneWidget);
    await tocar(tester, 'rating-comecar');
    expect(find.byType(TelaDaMontagem), findsOneWidget);
    await _voltar(tester);
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('abertura fora da base de lances: "Montar com ajuda" '
      'apagado', (tester) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe(partidasDeExemplo()),
    );
    await _abrirAbertura(tester, "King's Indian Defense");
    expect(_textoDoBotao(tester), 'Montar com ajuda');
    expect(_botao(tester).enabled, isFalse);
    await fecharApp(tester, app.banco);
  });

  testWidgets('a base de lances falha: sem TEORIA, "Montar" apagado, o resto '
      'aparece', (tester) async {
    final original = FlutterError.onError;
    FlutterError.onError = (_) {};
    addTearDown(() => FlutterError.onError = original);
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe(partidasDeExemplo()),
      baseDeLances: () async => throw const FormatException('cortada'),
    );
    await _abrirAbertura(tester, "King's Indian Defense");
    expect(chave('cartao-da-teoria'), findsNothing);
    expect(chave('cartao-das-variantes').evaluate().length, lessThan(2));
    expect(_botao(tester).enabled, isFalse);
    expect(AcaoDoApp.abrirBaseDeLances.area, AreaDoDiagnostico.aberturas);
    await fecharApp(tester, app.banco);
    FlutterError.onError = original;
  });

  testWidgets('poucas partidas: cor vazia, sem derrotas, sem relógio e sem '
      'abertura própria', (tester) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe([partida(), partida(lances: 'd4 d5 c4 e6')]),
    );
    await tocar(tester, 'aba-analise');
    expect(_textosDe(tester, 'pontos-brancas'), [
      'Brancas', '100%', '2 partidas', //
    ]);
    expect(_textosDe(tester, 'pontos-pretas'), ['Pretas', '–', '0 partidas']);
    expect(find.text('0 derrotas'), findsOneWidget);
    expect(chave('cartao-das-derrotas'), findsNothing);
    await _rolarAte(tester, 'cartao-do-relogio');
    expect(_textosDe(tester, 'cartao-do-relogio'), [
      'RELÓGIO',
      'Nenhuma derrota sua foi no tempo',
    ]);
    expect(find.text('Ainda não há abertura com 3 partidas.'), findsOneWidget);
    await _verTodas(tester);
    expect(find.text('Ainda não há abertura com 3 partidas.'), findsOneWidget);
    final cores = tester.widget<SegmentedButton<CorDoRepertorio>>(
      find.byWidgetPredicate((w) => w is SegmentedButton<CorDoRepertorio>),
    );
    expect(cores.segments.map((s) => s.enabled), [true, false]);
    expect(find.byType(TelaDasAberturas), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('dos dois sites, os ratings não se misturam', (tester) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: {
        ...guardadasDe([
          for (var i = 0; i < 2; i++)
            partida(lances: 'e4 c6 d4 d5', cor: _pretas, ratingDele: 1185),
        ]),
        ...guardadasDe([
          for (var i = 0; i < 2; i++)
            partida(
              site: SiteDePartidas.lichess,
              lances: 'e4 c6 d4 d5',
              cor: _pretas,
              ratingDele: 1460,
            ),
        ], site: SiteDePartidas.lichess),
      },
    );
    await tocar(tester, 'aba-analise');
    await _verTodas(tester);
    expect(_textosDe(tester, 'abertura-$_caro'), [
      _caro, '100%', '4 partidas', 'poucas partidas', //
    ]);
    await tocar(tester, 'abertura-$_caro');
    expect(
      texto(tester, 'adversarios-da-abertura'),
      'contra 1185 no Chess.com e 1460 no Lichess, em média',
    );
    await fecharApp(tester, app.banco);
  });

  test('as frases do relógio', () {
    final textos = AppLocalizationsPt();
    String frase(int noTempo, int derrotas) => fraseDoRelogio(
      textos,
      RelogioDasPartidas.de([
        for (var i = 0; i < derrotas; i++)
          partida(
            resultado: ResultadoDaPartida.derrota,
            fim: i < noTempo ? FimDaPartida.tempo : FimDaPartida.mate,
          ),
      ]),
    );
    expect(frase(0, 5), 'Nenhuma derrota sua foi no tempo');
    expect(frase(1, 1), 'Sua única derrota foi no tempo');
    expect(frase(35, 140), '1 em cada 4 derrotas suas foi no tempo');
    expect(frase(3, 4), '3 das suas 4 derrotas foram no tempo');
    expect(frase(1, 40), '1 das suas 40 derrotas foi no tempo');
  });

  test('o veredito nas três formas', () {
    final textos = AppLocalizationsPt();
    expect(
      vereditoComAMedia(textos, Veredito.naMedia, _pretas, 0.47),
      'na sua média de pretas (47%)',
    );
    expect(
      vereditoComAMedia(textos, Veredito.abaixo, _brancas, 0.5),
      'abaixo da sua média de brancas (50%)',
    );
    expect(vereditoDaPessoa(textos, Veredito.acima), 'acima da sua média');
    expect(vereditoCurto(textos, Veredito.naMedia), 'na média');
    expect(umaCasa(4.94), '4,9');
  });
}
