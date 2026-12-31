// O que cabe em cada tela de "Montar com ajuda" (R09b, R09c), com a Roboto de
// verdade: cada tela sozinha, sem o app.
import 'package:chessground/chessground.dart' show Arrow, Chessboard;
import 'package:dartchess/dartchess.dart' show Move;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/gravacao_da_montagem.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/comeco_da_montagem.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/montagem_espera.dart';
import 'package:icheckmate/telas/montagem_etiquetas.dart';
import 'package:icheckmate/telas/montagem_linha.dart';
import 'package:icheckmate/telas/montagem_o_que_falta.dart';
import 'package:icheckmate/telas/montagem_outra_posicao.dart';
import 'package:icheckmate/telas/montagem_rating.dart';
import 'package:icheckmate/telas/montagem_tela.dart';
import 'package:icheckmate/telas/motor_barra.dart' show corDaSetaDoMotor;
import 'package:material_ui/material_ui.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/bancada_da_montagem.dart' show c6;
import '../apoio/lances_de_teste.dart';
import '../apoio/montagem_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/ritmo_da_montagem.dart';
import '../apoio/roboto.dart';
import '../apoio/treino_no_app.dart' show chave, esperar, jogar, tocar;

const _brancas = CorDoRepertorio.brancas;
const _pretas = CorDoRepertorio.pretas;
const _faixa = FaixaDeRating.de1400a1599;
const _baixa = Size(320, 640);

final _aberturas = BaseDeAberturas.deTsv(const [
  'B10\tCaro-Kann Defense\t1. e4 c6',
  'B12\tCaro-Kann Defense: Advance Variation\t1. e4 c6 2. d4 d5 3. e5',
  'A45\tIndian Defense: Accelerated London System\t1. d4 Nf6 2. Bf4',
]);

/// 2… d5, 2… g6 e 2… e6 (o mais jogado é teoria), e mais dois no "Mais N".
BaseDeLances _cincoRespostas() => baseDeLancesPequena(
  const {
    'e4 c6': {'d4': 1000},
    'e4 c6 d4': {'d5': 400, 'g6': 200, 'e6': 200, 'd6': 100, 'a6': 100},
  },
  teoria: const ['e4 c6 d4 d5'],
);

Future<void> _abrir(
  WidgetTester tester,
  Widget tela, {
  Size tamanho = _baixa,
  double fonte = 1.3,
  double emCima = 0,
  double embaixo = 0,
}) async {
  await carregarRoboto(tester);
  final barras = FakeViewPadding(top: emCima, bottom: embaixo);
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = tamanho
    ..padding = barras
    ..viewPadding = barras;
  tester.platformDispatcher.textScaleFactorTestValue = fonte;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: robotoDosTestes),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: tela,
    ),
  );
  await esperar(tester);
}

TelaDaMontagem _montagem(
  WidgetTester tester, {
  BaseDeLances? base,
  MotorFalso? motor,
}) {
  final banco = BancoDoApp(NativeDatabase.memory());
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(banco.close);
  });
  return TelaDaMontagem(
    comeco: ComecoDaMontagem.daLista(aberturaDeNome('Caro-Kann Defense')),
    base: base ?? _cincoRespostas(),
    faixa: _faixa,
    gravacao: GravacaoDaMontagem(banco),
    motor:
        motor ??
        MotorFalso(
          responderTudo: true,
          respostas: {
            c6('d4'): [(0, 'd7d5')],
            c6('d4 a6'): [(100, 'd1d3')],
          },
        ),
    preferencias: Preferencias.emMemoria()..ratingDosAdversarios = _faixa,
    carregarAberturas: () async => _aberturas,
    aoAbrirEstudo: (_, {required treinar}) {},
  );
}

Rect _onde(WidgetTester tester, String nome) => tester.getRect(chave(nome));

void _dentroDaTela(WidgetTester tester, String nome, {double embaixo = 0}) {
  final tela = tester.view.physicalSize;
  final r = _onde(tester, nome);
  expect(r.left, greaterThanOrEqualTo(0), reason: nome);
  expect(r.right, lessThanOrEqualTo(tela.width), reason: nome);
  expect(r.top, greaterThanOrEqualTo(0), reason: nome);
  expect(r.bottom, lessThanOrEqualTo(tela.height - embaixo), reason: nome);
}

/// As linhas inteiras, na ordem, entre a pergunta e o rodapé.
void _inteiras(WidgetTester tester, List<String> linhas) {
  var antes = _onde(tester, 'montagem-pergunta').bottom;
  for (final nome in linhas) {
    final linha = _onde(tester, nome);
    expect(linha.top, greaterThanOrEqualTo(antes), reason: nome);
    antes = linha.bottom;
  }
  expect(antes, lessThanOrEqualTo(_onde(tester, 'montagem-pular').top));
}

List<IconeDaSugestao> _icones(WidgetTester tester, String uci) => [
  for (final e in tester.widgetList<EtiquetaDaSugestao>(
    find.descendant(
      of: chave('sugestao-$uci'),
      matching: find.byType(EtiquetaDaSugestao),
    ),
  ))
    e.tipo,
];

const _quatro = [
  'sugestao-d7d5', 'sugestao-e7e6', 'sugestao-g7g6', 'sugestao-d7d6', //
];

void main() {
  setUp(montarSemEspera);

  group('a montagem', () {
    // Com as barras do Android: a conta sem elas deixava a linha da máquina
    // embaixo do rodapé.
    for (final (tela, emCima, embaixo, menor) in const [
      (Size(411, 914), 24.0, 24.0, 411.0),
      (Size(360, 780), 32.0, 48.0, 330.0),
    ]) {
      testWidgets('${tela.width.toInt()} × ${tela.height.toInt()}, com as '
          'barras: as quatro linhas inteiras sem rolar, a da máquina entre '
          'elas', (tester) async {
        await _abrir(
          tester,
          _montagem(tester),
          tamanho: tela,
          fonte: 1,
          emCima: emCima,
          embaixo: embaixo,
        );
        expect(
          _onde(tester, 'montagem-tabuleiro').width,
          greaterThanOrEqualTo(menor),
        );
        _inteiras(tester, _quatro);
        for (final linha in _quatro) {
          expect(_onde(tester, linha).height, 44, reason: linha);
        }
        // As três etiquetas, numa linha só.
        expect(_icones(tester, 'd7d5'), IconeDaSugestao.values);
        final alturas = {
          for (final e
              in find
                  .descendant(
                    of: chave('sugestao-d7d5'),
                    matching: find.byType(EtiquetaDaSugestao),
                  )
                  .evaluate())
            tester.getTopLeft(find.byWidget(e.widget)).dy,
        };
        expect(alturas, hasLength(1));
        expect(chave('montagem-mais'), findsNothing, reason: 'o 2… a6 saiu');
      });
    }

    testWidgets('a linha reservada tem a altura das outras, e a máquina entra '
        'sem mudar o tamanho de nada', (tester) async {
      final motor = MotorFalso(
        segurar: true,
        responderTudo: true,
        respostas: {
          c6('d4'): [(0, 'e7e5')],
        },
      );
      await _abrir(
        tester,
        _montagem(tester, motor: motor),
        tamanho: const Size(411, 914),
        fonte: 1,
      );
      final reserva = _onde(tester, 'montagem-reserva');
      expect(reserva.height, 44);
      final tabuleiro = _onde(tester, 'montagem-tabuleiro');
      expect(find.text('Mais 2'), findsOneWidget);
      // Antes da ordem, nenhuma seta forte e nenhum "+" aceso (R14c).
      Set<Color> cores() => {
        for (final s
            in tester.widget<Chessboard>(chave('montagem-tabuleiro')).shapes)
          (s as Arrow).color,
      };
      expect(cores(), hasLength(1));
      expect(cores(), isNot(contains(corDaSetaDoMotor)));
      expect(
        tester.widget<IconButton>(chave('guardar-d7d5')).onPressed,
        isNull,
      );
      motor.soltar();
      await esperar(tester);
      expect(chave('montagem-reserva'), findsNothing);
      // Todos em 0.0: a da máquina é a 1ª das que não são de teoria (R14c).
      expect(_onde(tester, 'sugestao-e7e5').size, reserva.size);
      final forte = tester
          .widget<Chessboard>(chave('montagem-tabuleiro'))
          .shapes
          .whereType<Arrow>()
          .singleWhere((s) => s.color == corDaSetaDoMotor);
      expect('${forte.orig.name}${forte.dest.name}', 'd7d5');
      expect(_onde(tester, 'sugestao-e7e5').top, lessThan(reserva.top));
      expect(_icones(tester, 'e7e5'), [IconeDaSugestao.maquina]);
      expect(_onde(tester, 'montagem-tabuleiro'), tabuleiro);
      await tocar(tester, 'montagem-mais');
      expect(chave('montagem-mais'), findsNothing);
      expect(chave('sugestao-a7a6'), findsOneWidget);
    });

    testWidgets('com a letra em 1,3, as linhas crescem, continuam inteiras, e '
        'o tabuleiro cede', (tester) async {
      await _abrir(
        tester,
        _montagem(tester),
        tamanho: const Size(360, 780),
        emCima: 32,
        embaixo: 48,
      );
      expect(_onde(tester, 'sugestao-e7e6').height, greaterThan(44));
      expect(_onde(tester, 'montagem-tabuleiro').width, lessThan(330));
      _inteiras(tester, _quatro);
    });

    testWidgets('320 × 640 com a letra em 1,3: nada estoura, e o rodapé fica '
        'na tela', (tester) async {
      await _abrir(tester, _montagem(tester, base: baseDaCaroKann()));
      for (final botao in ['voltar', 'pular', 'parar']) {
        _dentroDaTela(tester, 'montagem-$botao');
      }
      expect(
        _onde(tester, 'montagem-tabuleiro').width,
        inInclusiveRange(160, 319),
      );
      await jogar(tester, 'a7a6', tabuleiro: 'montagem-tabuleiro');
      await esperar(tester);
      _dentroDaTela(tester, 'escolher-outro');
      _dentroDaTela(tester, 'guardar-mesmo-assim');
      await tocar(tester, 'guardar-mesmo-assim');
      await tocar(tester, 'montagem-voltar');
      await jogar(tester, 'd7d5', tabuleiro: 'montagem-tabuleiro');
      await esperar(tester);
      _dentroDaTela(tester, 'cancelar-a-troca');
      await tocar(tester, 'guardar-os-dois');
      await tocar(tester, 'montagem-ajuda');
      expect(
        find.text(
          'A 1ª da lista: a teoria que dura mais; depois, a maior vantagem.',
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(chave('montagem-entendi'));
      await tocar(tester, 'montagem-entendi');
      while (chave('montagem-fim').evaluate().isEmpty) {
        await tocar(tester, 'montagem-pular');
      }
    });

    testWidgets('320 × 640 com a letra em 1,3: a pergunta do lance que não '
        'estava à vista e a espera cabem, com o tabuleiro no mesmo '
        'tamanho', (tester) async {
      montarNoRitmo(const RitmoDaMontagem());
      await _abrir(tester, _montagem(tester, base: baseDaCaroKann()));
      final tabuleiro = _onde(tester, 'montagem-tabuleiro');
      await jogar(tester, 'e7e6', tabuleiro: 'montagem-tabuleiro');
      await esperar(tester);
      expect(_onde(tester, 'montagem-tabuleiro'), tabuleiro);
      _dentroDaTela(tester, 'escolher-outro');
      _dentroDaTela(tester, 'guardar-mesmo-assim');
      await tester.scrollUntilVisible(
        find.text('Quer guardar no repertório?'),
        40,
        scrollable: find.descendant(
          of: chave('montagem-nao-a-vista'),
          matching: find.byType(Scrollable),
        ),
      );
      await tocar(tester, 'guardar-mesmo-assim');
      expect(
        find.textContaining('guardado.', findRichText: true),
        findsOneWidget,
      );
      // A linha do lance entra em cima, para se ver a marca.
      expect(
        _onde(tester, 'sugestao-e7e6').top,
        lessThan(_onde(tester, 'sugestao-d7d5').top),
      );
      expect(_onde(tester, 'montagem-tabuleiro'), tabuleiro);
      await tester.pump(const Duration(milliseconds: 1400));
      expect(_onde(tester, 'montagem-tabuleiro'), tabuleiro);
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump(const Duration(milliseconds: 500));
      expect(_onde(tester, 'montagem-tabuleiro'), tabuleiro);
      expect(chave('montagem-pergunta'), findsOneWidget);
    });

    testWidgets('360 × 780, com as barras: a faixa do lance ruim e as 3 linhas '
        'cabem sem rolar', (tester) async {
      await _abrir(
        tester,
        _montagem(tester),
        tamanho: const Size(360, 780),
        fonte: 1,
        emCima: 32,
        embaixo: 48,
      );
      final tabuleiro = _onde(tester, 'montagem-tabuleiro');
      await jogar(tester, 'a7a6', tabuleiro: 'montagem-tabuleiro');
      await esperar(tester);
      expect(_onde(tester, 'montagem-tabuleiro'), tabuleiro);
      expect(
        _onde(tester, 'montagem-faixa').top,
        greaterThanOrEqualTo(tabuleiro.bottom),
      );
      expect(find.byType(LinhaDaSugestao), findsNWidgets(3));
      var antes = _onde(tester, 'montagem-faixa').bottom;
      for (final nome in _quatro.take(3)) {
        final linha = _onde(tester, nome);
        expect(linha.top, greaterThanOrEqualTo(antes), reason: nome);
        antes = linha.bottom;
      }
      expect(antes, lessThanOrEqualTo(_onde(tester, 'escolher-outro').top));
      // O selo ao lado do texto, e não embaixo.
      expect(_onde(tester, 'montagem-faixa').height, lessThan(52));
    });

    testWidgets('a barra não estoura com a letra do sistema em 2', (
      tester,
    ) async {
      await _abrir(tester, _montagem(tester), fonte: 2);
      expect(
        _onde(tester, 'montagem-etapa').bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(AppBar)).bottom),
      );
    });

    testWidgets('deitado, as sugestões ficam ao lado do tabuleiro', (
      tester,
    ) async {
      await _abrir(
        tester,
        _montagem(tester),
        tamanho: const Size(740, 411),
        fonte: 1,
      );
      expect(
        _onde(tester, 'sugestao-d7d5').left,
        greaterThanOrEqualTo(_onde(tester, 'montagem-tabuleiro').right),
      );
      _dentroDaTela(tester, 'sugestao-d7d5');
    });
  });

  group('começar de outra posição', () {
    TelaDeOutraPosicao tela({ValueChanged<ComecoDaMontagem>? aoComecar}) =>
        TelaDeOutraPosicao(
          base: baseDeLancesPequena(const {
            'd4 Nf6': {'Bf4': 27350},
            'd4 Nf6 Bf4': {'g6': 15000, 'e6': 12350},
          }),
          faixa: null,
          lado: _brancas,
          carregarAberturas: () async => _aberturas,
          aoComecar: aoComecar ?? (_) {},
        );

    Future<void> bf4(WidgetTester tester) async {
      for (final uci in ['d2d4', 'g8f6', 'c1f4']) {
        await _jogarDeBrancas(tester, uci);
      }
    }

    testWidgets('320 × 640 com a letra em 1,3, também com o teclado: o campo e '
        '"Começar" à vista, e o resto rola', (tester) async {
      ComecoDaMontagem? comeco;
      await _abrir(tester, tela(aoComecar: (c) => comeco = c));
      _dentroDaTela(tester, 'outra-tabuleiro');
      _dentroDaTela(tester, 'outra-comecar');
      await bf4(tester);
      await tester.scrollUntilVisible(
        chave('outra-partidas'),
        40,
        scrollable: find
            .ancestor(
              of: find.byKey(const Key('outra-partidas'), skipOffstage: false),
              matching: find.byType(Scrollable, skipOffstage: false),
            )
            .first,
      );
      for (final teclado in [260.0, 300.0]) {
        tester.view.viewInsets = FakeViewPadding(bottom: teclado);
        await tester.pumpAndSettle();
        _dentroDaTela(tester, 'outra-nome', embaixo: teclado);
        _dentroDaTela(tester, 'outra-comecar', embaixo: teclado);
      }
      await tester.enterText(chave('outra-nome'), 'Londres do Zé');
      await tester.pumpAndSettle();
      await tocar(tester, 'outra-comecar');
      expect(comeco!.nome, 'Londres do Zé');
      expect(comeco!.numerada, '1. d4 Nf6 2. Bf4');
    });

    testWidgets('num celular comum, o tabuleiro vai de lado a lado, e a '
        'contagem aparece sem rolar', (tester) async {
      await _abrir(
        tester,
        tela(),
        tamanho: const Size(411, 914),
        fonte: 1,
        emCima: 24,
        embaixo: 24,
      );
      expect(_onde(tester, 'outra-tabuleiro').width, 411);
      await bf4(tester);
      expect(
        _onde(tester, 'outra-partidas').bottom,
        lessThanOrEqualTo(_onde(tester, 'outra-nome').top),
      );
    });
  });

  group('o que falta', () {
    TelaDoQueFalta tela(String de) => TelaDoQueFalta(
      comeco: ComecoDaMontagem(
        nome: 'A minha Caro-Kann de sempre, com todas as variantes dela',
        cor: _pretas,
        lances: linhaDaMontagem(de),
        existente: (id: 1, arvore: arvoreComPlanos([de])),
      ),
      faixa: _faixa,
      carregarBase: () async => baseDaCaroKann(),
      aoComecar: (_) {},
    );

    testWidgets('320 × 640 com a letra em 1,3', (tester) async {
      await _abrir(tester, tela('e4 c6'));
      _dentroDaTela(tester, 'falta-comecar');
      await tester.scrollUntilVisible(chave('falta-outras'), 100);
      _dentroDaTela(tester, 'falta-outras');
    });

    testWidgets('poucas partidas, também em 320 × 640', (tester) async {
      await _abrir(tester, tela('a3 a6'));
      expect(
        find.text(
          'Poucas partidas daqui na sua faixa: o app não tem o que sugerir.',
        ),
        findsOneWidget,
      );
      _dentroDaTela(tester, 'falta-voltar');
    });
  });

  testWidgets('o rating, em 320 × 640 com a letra em 1,3, também sem '
      'lances', (tester) async {
    for (final (de, texto) in [
      ('e4 c6', 'Pretas, com 1. e4 c6'),
      ('', 'Pretas, da posição inicial'),
    ]) {
      await _abrir(
        tester,
        TelaDoRating(
          key: UniqueKey(),
          comeco: ComecoDaMontagem(
            nome: 'Meu',
            cor: _pretas,
            lances: linhaDaMontagem(de),
          ),
          daPessoa: null,
          aoComecar: (_) {},
        ),
      );
      expect(find.text(texto), findsOneWidget);
      _dentroDaTela(tester, 'rating-comecar');
    }
  });
}

/// Joga [uci] com as brancas embaixo.
Future<void> _jogarDeBrancas(WidgetTester tester, String uci) async {
  final r = _onde(tester, 'outra-tabuleiro');
  final lance = Move.parse(uci)!;
  for (final casa in lance.squares) {
    await tester.tapAt(
      r.topLeft +
          Offset(
            (casa.file.value + 0.5) * r.width / 8,
            (7 - casa.rank.value + 0.5) * r.width / 8,
          ),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}
