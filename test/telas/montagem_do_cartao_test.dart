// "Montar com ajuda" num repertório que já existe, pelo cartão e pelo estudo, e
// "Começar de outra posição" (R09c), no app inteiro, com motor falso e uma base
// de lances pequena. Sem tela: montagem_continuar_test.dart.
import 'package:dartchess/dartchess.dart' show Side;
import 'package:chessground/chessground.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/uso_do_motor.dart';
import 'package:icheckmate/l10n/app_localizations_pt.dart';
import 'package:icheckmate/telas/estudo.dart';
import 'package:icheckmate/telas/meus_treinos.dart';
import 'package:icheckmate/telas/montagem_o_que_falta.dart';
import 'package:icheckmate/telas/montagem_outra_posicao.dart';
import 'package:icheckmate/telas/montagem_rating.dart';
import 'package:icheckmate/telas/montagem_tela.dart';
import 'package:icheckmate/telas/montagem_textos.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/arvore_com_planos.dart';
import '../apoio/bancada_da_montagem.dart' show c6;
import '../apoio/lances_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/ritmo_da_montagem.dart';
import '../apoio/treino_no_app.dart'
    show chave, esperar, telaDeCelular, texto, tocar;

const _pretas = CorDoRepertorio.pretas;

final _aberturas = BaseDeAberturas.deTsv(const [
  'A45\tIndian Defense\t1. d4 Nf6',
  'A45\tIndian Defense: Accelerated London System\t1. d4 Nf6 2. Bf4',
]);

class _App {
  _App(this.banco, this.id, this.motor, this.preferencias);

  final BancoDoApp banco;
  final int id;
  final MotorFalso motor;
  final Preferencias preferencias;

  Future<List<String>> sans(WidgetTester tester) async =>
      (await tester.runAsync(() async {
        final lances = await banco.select(banco.lances).get();
        return [for (final l in lances) l.san];
      }))!;
}

/// Um repertório "Meu", de pretas, com as [linhas], e outro sem lances, o
/// "Vazio", de id seguinte.
Future<_App> _abrir(
  WidgetTester tester, {
  List<String> linhas = const ['e4 c6 d4 d5'],
  bool comRating = true,
  Future<BaseDeLances> Function()? base,
}) async {
  telaDeCelular(tester);
  final preferencias = Preferencias.emMemoria();
  if (comRating) preferencias.ratingDosAdversarios = FaixaDeRating.de1400a1599;
  final (banco, id) = (await tester.runAsync(() async {
    final banco = BancoDoApp(NativeDatabase.memory());
    final id = await RepositorioDeRepertorios(banco)
        .criar(nome: 'Meu', descricao: '', cor: _pretas);
    for (final linha in linhas) {
      await gravarLinhaComPlano(RepositorioDaArvore(banco), id, linha);
    }
    await RepositorioDeRepertorios(banco)
        .criar(nome: 'Vazio', descricao: '', cor: _pretas);
    return (banco, id);
  }))!;
  final motor = MotorFalso(
    responderTudo: true,
    respostas: {
      c6('d4 d5 e5'): [(20, 'c6c5')],
    },
  );
  await abrirAppDeTeste(
    tester,
    banco: banco,
    base: _aberturas,
    motor: motor,
    preferencias: preferencias,
    baseDeLances: base ?? () async => baseDaCaroKann(),
  );
  await esperar(tester);
  return _App(banco, id, motor, preferencias);
}

/// "⋮", "Montar com ajuda".
Future<void> _peloCartao(WidgetTester tester, _App app) async {
  await tocar(tester, 'menu-${app.id}');
  await tocar(tester, 'montar-${app.id}');
}

Future<void> _abrirOEstudo(WidgetTester tester) async {
  await tester.tap(find.text('Meu'));
  await esperar(tester);
}

Future<void> _peloEstudo(WidgetTester tester) async {
  await tocar(tester, 'estudo-menu');
  await tocar(tester, 'estudo-montar');
}

Future<void> _voltarDoAndroid(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await esperar(tester);
}

bool _ligado(WidgetTester tester, String nome) =>
    tester.widget<PopupMenuItem<Object?>>(chave(nome)).enabled;

/// As chaves dos itens do menu aberto, de cima para baixo.
List<String> _itens(WidgetTester tester) => [
  for (final item in tester.widgetList(
    find.byWidgetPredicate((w) => w is PopupMenuItem),
  ))
    if (item.key case ValueKey<String>(:final value)) value,
];

/// Os lances das perguntas e quanto é cada uma, de cima para baixo.
List<String> _faltas(WidgetTester tester) => [
  for (final t in tester.widgetList<Text>(
    find.descendant(
      of: find.byWidgetPredicate(
        (w) => switch (w.key) {
          ValueKey<String>(:final value) =>
            value.startsWith('falta-') && value.contains('/'),
          _ => false,
        },
      ),
      matching: find.byType(Text),
    ),
  ))
    t.data!,
];

/// A posição no tabuleiro do estudo, sem os contadores.
String _posicaoDoEstudo(WidgetTester tester) => tester
    .widget<Chessboard>(chave('estudo-tabuleiro'))
    .controller
    .fen
    .split(' ')
    .first;

/// Repete [acao] até [pronto], no máximo 30 vezes; devolve quantas.
Future<int> _ate(bool Function() pronto, Future<void> Function() acao) async {
  var vezes = 0;
  while (!pronto()) {
    expect(++vezes, lessThan(30));
    await acao();
  }
  return vezes;
}

bool _noFim() => chave('montagem-fim').evaluate().isNotEmpty;

/// Guarda sempre a 1ª sugestão, até o fim da etapa.
Future<int> _responderTudo(WidgetTester tester) => _ate(_noFim, () async {
  await tester.tap(find.byIcon(Icons.add).first);
  await esperar(tester);
});

String _pecas(String sans) => c6(sans).split(' ').first;

void main() {
  setUp(montarSemEspera);

  group('pelo cartão', () {
    testWidgets('o que falta, a pergunta e o fim da etapa: tudo o que havia '
        'continua, e os lances são "novos"', (tester) async {
      final app = await _abrir(tester);
      final antes = await app.sans(tester);
      await tocar(tester, 'menu-${app.id}');
      expect(
        _itens(tester),
        containsAllInOrder([
          'treinos-${app.id}', 'montar-${app.id}', 'conferir-${app.id}', //
        ]),
      );
      await tocar(tester, 'montar-${app.id}');
      expect(find.byType(TelaDoQueFalta), findsOneWidget);
      expect(find.text('Meu'), findsOneWidget);
      expect(find.text('Pretas, a partir de 1. e4 c6'), findsOneWidget);
      expect(find.text('2 lances seus guardados'), findsOneWidget);
      expect(
        find.text('Entre adversários de 1400 a 1600 no Lichess.'),
        findsOneWidget,
      );
      expect(_faltas(tester), [
        '2. Nf3', '30 em 100', '2… d5 3. e5', '20 em 100', //
        '2. Nc3', '15 em 100', '2… d5 3. Nc3', '10 em 100',
        '2… d5 3. exd5', '10 em 100',
      ]);
      expect(texto(tester, 'falta-outras'), contains('na etapa 2.'));
      await tocar(tester, 'falta-comecar');

      expect(find.byType(TelaDaMontagem), findsOneWidget);
      expect(find.byType(TelaDoQueFalta), findsNothing);
      expect(
        texto(tester, 'montagem-pergunta'),
        'As brancas jogaram 2. Nf3 (30%). Sua vez.',
      );
      final respondidas = await _responderTudo(tester);
      expect(find.text('$respondidas lances novos'), findsOneWidget);
      expect(find.textContaining('lances seus'), findsNothing);
      await tocar(tester, 'montagem-ver-estudo');
      expect(find.byType(TelaDoEstudo), findsOneWidget);
      expect((await app.sans(tester)).take(antes.length), antes);
      await _voltarDoAndroid(tester);
      expect(find.byType(TelaMeusTreinos), findsOneWidget);
      expect(find.byType(TelaDaMontagem), findsNothing);
      await fecharApp(tester, app.banco);
    });

    testWidgets('sem rating: a tela dele vem antes; voltar de cada tela cai em '
        'Meus treinos', (tester) async {
      final app = await _abrir(tester, comRating: false);
      await _peloCartao(tester, app);
      expect(find.byType(TelaDoRating), findsOneWidget);
      expect(find.text('Pretas, com 1. e4 c6'), findsOneWidget);
      await _voltarDoAndroid(tester);
      expect(find.byType(TelaDoRating), findsNothing);
      expect(app.preferencias.ratingDosAdversarios, isNull);

      await _peloCartao(tester, app);
      await tocar(tester, 'rating-comecar');
      expect(find.byType(TelaDoQueFalta), findsOneWidget);
      expect(find.byType(TelaDoRating, skipOffstage: false), findsNothing);
      await _voltarDoAndroid(tester);
      expect(find.byType(TelaDoQueFalta), findsNothing);
      expect(find.byType(TelaMeusTreinos), findsOneWidget);

      await _peloCartao(tester, app);
      await tocar(tester, 'falta-comecar');
      await _voltarDoAndroid(tester);
      expect(find.byType(TelaDaMontagem), findsNothing);
      expect(find.byType(TelaDoQueFalta), findsNothing);
      expect(find.byType(TelaMeusTreinos), findsOneWidget);
      expect(await app.sans(tester), ['e4', 'c6', 'd4', 'd5']);
      await fecharApp(tester, app.banco);
    });

    testWidgets('dois toques abrem uma tela só; sem lances, '
        'apagado', (tester) async {
      final app = await _abrir(tester);
      await tocar(tester, 'menu-${app.id + 1}');
      expect(_ligado(tester, 'montar-${app.id + 1}'), isFalse);
      expect(_ligado(tester, 'conferir-${app.id + 1}'), isFalse);
      await tester.tapAt(const Offset(5, 5));
      await esperar(tester);
      await tocar(tester, 'menu-${app.id}');
      await tester.tap(chave('montar-${app.id}'));
      await tester.tap(chave('montar-${app.id}'), warnIfMissed: false);
      await esperar(tester);
      expect(find.byType(TelaDoQueFalta, skipOffstage: false), findsOneWidget);
      await tocar(tester, 'falta-comecar');
      await tocar(tester, 'montagem-sair');
      expect(find.byType(TelaMeusTreinos), findsOneWidget);
      await fecharApp(tester, app.banco);
    });

    testWidgets('a árvore não abre: nenhuma tela, o aviso e o '
        'Diagnóstico', (tester) async {
      final registro = RegistroDeErros.emMemoria();
      final tratador = FlutterError.onError;
      FlutterError.onError = (_) {};
      final app = await _abrir(tester, comRating: false);
      final desinstalar = instalarCapturadorDeErros(registro);
      await tester.runAsync(
        () => app.banco.customStatement('ALTER TABLE lances RENAME TO outra'),
      );
      await _peloCartao(tester, app);
      desinstalar();
      FlutterError.onError = tratador;
      expect(find.text('Não foi possível abrir o repertório.'), findsOneWidget);
      expect(find.byType(TelaDoRating), findsNothing);
      expect(find.byType(TelaDoQueFalta), findsNothing);
      expect(
        registro.erros[AreaDoDiagnostico.repertorios]?.acao,
        AcaoDoApp.abrirRepertorio,
      );
      await fecharApp(tester, app.banco);
    });

    testWidgets('a base de lances não abre: a mensagem no meio da '
        'tela', (tester) async {
      final tratador = FlutterError.onError;
      FlutterError.onError = (_) {};
      final app = await _abrir(
        tester,
        base: () async => throw const FormatException('cortada'),
      );
      await _peloCartao(tester, app);
      FlutterError.onError = tratador;
      expect(find.byType(TelaDoQueFalta), findsOneWidget);
      expect(
        find.text('Não foi possível abrir a base de lances.'),
        findsOneWidget,
      );
      expect(chave('falta-comecar'), findsNothing);
      await _voltarDoAndroid(tester);
      expect(find.byType(TelaMeusTreinos), findsOneWidget);
      await fecharApp(tester, app.banco);
    });

    testWidgets('o DESFAZER da lixeira sai ao abrir', (tester) async {
      final app = await _abrir(tester);
      await tocar(tester, 'menu-${app.id + 1}');
      await tester.tap(find.text('Mover para a lixeira'));
      await esperar(tester);
      expect(find.text('DESFAZER'), findsOneWidget);
      await _peloCartao(tester, app);
      expect(find.byType(TelaDoQueFalta), findsOneWidget);
      expect(find.text('DESFAZER'), findsNothing);
      await fecharApp(tester, app.banco);
    });
  });

  group('pelo estudo', () {
    /// O estudo aberto em 1. e4 c6 2. d4 d5.
    Future<_App> noEstudo(WidgetTester tester) async {
      final app = await _abrir(tester, linhas: const ['e4 c6 d4 d5 a3 a6']);
      await _abrirOEstudo(tester);
      await tocar(tester, 'estudo-inicio');
      await _ate(
        () => _posicaoDoEstudo(tester) == _pecas('d4 d5'),
        () => tocar(tester, 'estudo-avancar'),
      );
      return app;
    }

    testWidgets('parte da posição da tela; X, "Parar aqui", "Ver no estudo" e '
        'o voltar do Android voltam a ela', (tester) async {
      final app = await noEstudo(tester);
      await tocar(tester, 'estudo-menu');
      expect(
        _itens(tester),
        containsAllInOrder([
          'estudo-treinos', 'estudo-montar', 'estudo-conferir', //
        ]),
      );
      await _voltarDoAndroid(tester);
      for (final sair in <Future<void> Function()>[
        () => tocar(tester, 'montagem-sair'),
        () => tocar(tester, 'montagem-parar'),
        () => _voltarDoAndroid(tester),
      ]) {
        await _peloEstudo(tester);
        expect(
          find.text('Pretas, a partir de 1. e4 c6 2. d4 d5'),
          findsOneWidget,
        );
        await tocar(tester, 'falta-comecar');
        expect(texto(tester, 'montagem-pergunta'), contains('3. e5 (40%)'));
        await sair();
        expect(find.byType(TelaDaMontagem), findsNothing);
        expect(find.byType(BottomSheet), findsNothing);
        expect(_posicaoDoEstudo(tester), _pecas('d4 d5'));
      }

      // Com lances novos, o estudo de baixo já os tem.
      await _peloEstudo(tester);
      await tocar(tester, 'falta-comecar');
      await _responderTudo(tester);
      await tocar(tester, 'montagem-ver-estudo');
      expect(_posicaoDoEstudo(tester), _pecas('d4 d5'));
      expect(find.byType(BottomSheet), findsNothing);
      expect(await app.sans(tester), containsAll(['e5', 'exd5']));
      // E só ele: o ← cai em Meus treinos.
      await _voltarDoAndroid(tester);
      expect(find.byType(TelaDoEstudo), findsNothing);
      expect(find.byType(TelaMeusTreinos), findsOneWidget);
      // "Montar daqui" não muda de onde o cartão parte.
      expect(app.preferencias.comecoDaMontagem(app.id), isNull);
      await fecharApp(tester, app.banco);
    });

    testWidgets('"Treinar agora" volta ao estudo e abre a folha', (
      tester,
    ) async {
      final app = await noEstudo(tester);
      await _peloEstudo(tester);
      await tocar(tester, 'falta-comecar');
      await _ate(_noFim, () => tocar(tester, 'montagem-pular'));
      await _voltarDoAndroid(tester);
      expect(find.byType(BottomSheet), findsNothing);

      await _peloEstudo(tester);
      await tocar(tester, 'falta-comecar');
      await _responderTudo(tester);
      await tocar(tester, 'montagem-treinar');
      expect(find.byType(TelaDaMontagem), findsNothing);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(TelaDoEstudo), findsOneWidget);
      await _voltarDoAndroid(tester);
      expect(find.byType(BottomSheet), findsNothing);
      expect(_posicaoDoEstudo(tester), _pecas('d4 d5'));
      // O menu continua valendo.
      await _peloEstudo(tester);
      expect(find.byType(TelaDoQueFalta), findsOneWidget);
      await fecharApp(tester, app.banco);
    });

    testWidgets('voltar da tela do que falta e da do rating cai no estudo; '
        'dois toques abrem uma', (tester) async {
      final app = await _abrir(tester, comRating: false);
      await _abrirOEstudo(tester);
      await tocar(tester, 'estudo-menu');
      await tester.tap(chave('estudo-montar'));
      await tester.tap(chave('estudo-montar'), warnIfMissed: false);
      await esperar(tester);
      expect(find.byType(TelaDoRating, skipOffstage: false), findsOneWidget);
      await _voltarDoAndroid(tester);
      expect(find.byType(TelaDoEstudo), findsOneWidget);
      await _peloEstudo(tester);
      await tocar(tester, 'rating-comecar');
      expect(find.byType(TelaDoQueFalta), findsOneWidget);
      await _voltarDoAndroid(tester);
      expect(find.byType(TelaDoEstudo), findsOneWidget);
      expect(find.byType(TelaMeusTreinos), findsNothing);
      await fecharApp(tester, app.banco);
    });

    testWidgets('com o motor ligado, ele volta à posição do estudo', (
      tester,
    ) async {
      final app = await noEstudo(tester);
      app.preferencias.motorLigado = true;
      await _peloEstudo(tester);
      await tocar(tester, 'falta-comecar');
      await tester.tap(find.byIcon(Icons.add).first);
      await esperar(tester);
      await tocar(tester, 'montagem-sair');
      expect(app.motor.vezesDesligado, 0);
      expect(_posicaoDoEstudo(tester), _pecas('d4 d5'));
      await tocar(tester, 'estudo-avancar');
      await tocar(tester, 'estudo-voltar');
      expect(app.motor.pedidos.last.chave, c6('d4 d5'));
      expect(app.motor.usos.toSet(), {UsoDoMotor.estudo, UsoDoMotor.montar});
      await fecharApp(tester, app.banco);
    });

    testWidgets('sem lances, da posição inicial; num plano, apagado', (
      tester,
    ) async {
      var app = await _abrir(
        tester,
        linhas: const [],
        base: () async => baseDeLancesPequena(const {
          '': {'e4': 600, 'd4': 400},
        }),
        comRating: false,
      );
      await _abrirOEstudo(tester);
      await _peloEstudo(tester);
      expect(find.text('Pretas, da posição inicial'), findsOneWidget);
      await tocar(tester, 'rating-comecar');
      expect(find.text('Pretas, da posição inicial'), findsOneWidget);
      expect(find.text('Nenhum lance guardado'), findsOneWidget);
      expect(_faltas(tester), ['1. e4', '60 em 100', '1. d4', '40 em 100']);
      await tocar(tester, 'falta-comecar');
      await tester.tap(find.byIcon(Icons.add).first);
      await esperar(tester);
      await tocar(tester, 'montagem-sair');
      expect(await app.sans(tester), hasLength(2));
      await fecharApp(tester, app.banco);

      app = await _abrir(tester, linhas: const ['e4 c6 d4 d5 — Nf6']);
      await _abrirOEstudo(tester);
      await _ate(
        () => _posicaoDoEstudo(tester).contains('2p2n2'),
        () => tocar(tester, 'estudo-avancar'),
      );
      await tocar(tester, 'estudo-menu');
      expect(_ligado(tester, 'estudo-montar'), isFalse);
      await fecharApp(tester, app.banco);
    });
  });

  group('começar de outra posição', () {
    final base = baseDeLancesPequena(const {
      'd4 Nf6': {'Bf4': 27350},
      'd4 Nf6 Bf4': {'g6': 15000, 'e6': 12350},
      'd4 Nf6 Bf4 g6': {'e3': 9000, 'Nc3': 6000},
      'd4 Nf6 Bf4 e6': {'e3': 12350},
    });

    Future<_App> naTela(WidgetTester tester, {bool comRating = true}) async {
      final app = await _abrir(
        tester,
        linhas: const [],
        base: () async => base,
        comRating: comRating,
      );
      await tocar(tester, 'criar-repertorio');
      await tocar(tester, 'menu-montar-com-ajuda');
      await tocar(tester, 'montagem-outra-posicao');
      expect(find.byType(TelaDeOutraPosicao), findsOneWidget);
      return app;
    }

    Future<void> jogarNele(WidgetTester tester, String uci) async {
      final r = tester.getRect(chave('outra-tabuleiro'));
      final pretas =
          tester.widget<Chessboard>(chave('outra-tabuleiro')).orientation ==
          Side.black;
      for (final casa in [uci.substring(0, 2), uci.substring(2, 4)]) {
        final (x, y) = (casa.codeUnitAt(0) - 97, int.parse(casa[1]) - 1);
        await tester.tapAt(
          r.topLeft +
              Offset(
                ((pretas ? 7 - x : x) + 0.5) * r.width / 8,
                ((pretas ? y : 7 - y) + 0.5) * r.width / 8,
              ),
        );
        await tester.pump();
      }
      await esperar(tester);
    }

    String nome(WidgetTester tester) =>
        tester.widget<TextField>(chave('outra-nome')).controller!.text;
    bool podeComecar(WidgetTester tester) =>
        tester.widget<FilledButton>(chave('outra-comecar')).enabled;

    testWidgets('até a 1ª pergunta; e, com um lance guardado, o cartão parte '
        'da mesma posição', (tester) async {
      final app = await naTela(tester, comRating: false);
      expect(
        texto(tester, 'outra-partidas'),
        'Jogue os lances até onde quer começar.',
      );
      expect(podeComecar(tester), isFalse);
      for (final uci in ['d2d4', 'g8f6', 'c1f4']) {
        await jogarNele(tester, uci);
      }
      expect(nome(tester), 'Accelerated London System');
      expect(
        texto(tester, 'outra-partidas'),
        '27 mil partidas na faixa 1400–1600 do Lichess · etapa 1, uns 2 lances',
      );
      await tocar(tester, 'outra-comecar');
      expect(find.text('Brancas, com 1. d4 Nf6 2. Bf4'), findsOneWidget);
      await tocar(tester, 'rating-comecar');
      expect(find.byType(TelaDaMontagem), findsOneWidget);
      expect(
        find.byType(TelaDeOutraPosicao, skipOffstage: false),
        findsNothing,
      );
      expect(
        texto(tester, 'montagem-pergunta'),
        'As pretas jogaram 2… g6 (55%). Sua vez.',
      );
      expect(app.preferencias.comecoDaMontagem(app.id + 2), isNull);
      await tocar(tester, 'guardar-e2e3');
      final ucis = app.preferencias.comecoDaMontagem(app.id + 2);
      expect(ucis, ['d2d4', 'g8f6', 'c1f4']);
      await tocar(tester, 'montagem-sair');

      // O repertório tem uma linha só; o cartão volta à posição da 1ª vez.
      expect(find.text('Accelerated London System'), findsOneWidget);
      await tocar(tester, 'menu-${app.id + 2}');
      await tocar(tester, 'montar-${app.id + 2}');
      expect(
        find.text('Brancas, a partir de 1. d4 Nf6 2. Bf4'),
        findsOneWidget,
      );
      expect(_faltas(tester), contains('2… e6'));
      await fecharApp(tester, app.banco);
    });

    testWidgets('◀ não conta os lances de depois; o lado vira e refaz a conta; '
        'virar só vira; na vez da pessoa, a pergunta é a posição', (
      tester,
    ) async {
      final app = await naTela(tester);
      await jogarNele(tester, 'd2d4');
      await jogarNele(tester, 'g8f6');
      await jogarNele(tester, 'c1f4');
      Side lado() =>
          tester.widget<Chessboard>(chave('outra-tabuleiro')).orientation;
      await tocar(tester, 'estudo-virar');
      expect(lado(), Side.black);
      expect(texto(tester, 'outra-partidas'), contains('uns 2 lances'));
      await tocar(tester, 'montagem-pretas');
      expect(lado(), Side.black);
      expect(texto(tester, 'outra-partidas'), contains('etapa 1, uns 3'));
      await tocar(tester, 'montagem-brancas');
      expect(lado(), Side.white);
      await tocar(tester, 'estudo-voltar');
      expect(nome(tester), 'Indian Defense');
      await tocar(tester, 'outra-comecar');
      // Brancas, depois de 1. d4 Nf6: a vez é da pessoa.
      expect(
        texto(tester, 'montagem-pergunta'),
        'As pretas jogaram 1… Nf6. Sua vez.',
      );
      expect(chave('sugestao-c1f4'), findsOneWidget);
      await fecharApp(tester, app.banco);
    });

    testWidgets('poucas partidas e lance que repete a posição; o nome mexido é '
        'da pessoa, e vazio apaga o botão', (tester) async {
      final app = await naTela(tester);
      await jogarNele(tester, 'g1f3');
      expect(
        texto(tester, 'outra-partidas'),
        'Poucas partidas daqui na sua faixa. Volte um lance.',
      );
      expect(podeComecar(tester), isFalse);
      expect(nome(tester), '1. Nf3');
      await jogarNele(tester, 'g8f6');
      await jogarNele(tester, 'f3g1');
      await jogarNele(tester, 'f6g8');
      expect(
        find.text(
          'Esse lance repete uma posição anterior e não entra no repertório.',
        ),
        findsOneWidget,
      );
      expect(nome(tester), '1. Nf3 Nf6 2. Ng1');
      await tocar(tester, 'estudo-inicio');
      expect(nome(tester), '');
      await jogarNele(tester, 'd2d4');
      await jogarNele(tester, 'g8f6');
      expect(podeComecar(tester), isTrue);
      await tester.enterText(chave('outra-nome'), '  ');
      await esperar(tester);
      expect(podeComecar(tester), isFalse);
      await tester.enterText(chave('outra-nome'), 'Londres');
      await esperar(tester);
      await jogarNele(tester, 'c1f4');
      expect(nome(tester), 'Londres');
      expect(podeComecar(tester), isTrue);
      await _voltarDoAndroid(tester);
      expect(find.text('Escolha a abertura'), findsOneWidget);
      await fecharApp(tester, app.banco);
    });
  });

  test('quantas partidas: exato, em mil e em milhões', () {
    final textos = AppLocalizationsPt();
    for (final (partidas, esperado) in const [
      (20, '20'),
      (850, '850'),
      (999, '999'),
      (1000, '1 mil'),
      (27350, '27 mil'),
      (999499, '999 mil'),
      (999999, '1 milhão'),
      (1234567, '1,2 milhão'),
      (1949999, '1,9 milhão'),
      (2000000, '2 milhões'),
      (3700000, '3,7 milhões'),
    ]) {
      expect(quantasPartidas(textos, partidas), esperado);
    }
  });
}
