// O plano no estudo (R08a), no app inteiro com banco em memória: anotar,
// desfazer e concluir, sair do modo, apagar com DESFAZER, o passo que dá xeque,
// a falha ao gravar e a tela pequena. As regras: plano_test.dart; a gravação:
// gravar_passo_test.dart.
import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/telas/estudo_vista.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/arvore_com_planos.dart';
import '../apoio/roboto.dart';
import '../apoio/treino_no_app.dart';

/// Os 300 ms em que o painel não recebe toque, ao entrar no modo e ao sair.
const _folga = Duration(milliseconds: 300);

Future<void> _anotar(WidgetTester tester) async {
  await tester.ensureVisible(chave('anotar-plano'));
  await tocar(tester, 'anotar-plano');
  await tester.pump(_folga);
}

Future<void> _passo(WidgetTester tester, String uci) async {
  await jogar(tester, uci, tabuleiro: 'estudo-tabuleiro');
  await esperar(tester);
}

Future<void> _concluir(WidgetTester tester) async {
  await tocar(tester, 'plano-concluir');
  await tester.pump(_folga);
}

Chessboard _tabuleiro(WidgetTester tester) =>
    tester.widget<Chessboard>(chave('estudo-tabuleiro'));

/// As setas verdes, as roxas e os selos ("a7 1").
String _marcas(WidgetTester tester) {
  final t = _tabuleiro(tester);
  final setas = t.shapes.whereType<Arrow>();
  String deCor(Color cor) => [
    for (final s in setas)
      if (s.color == cor) '${s.orig.name}${s.dest.name}',
  ].join(' ');
  final selos = [
    for (final MapEntry(:key, :value) in t.annotations.entries)
      '${key.name} ${value.symbol}',
  ].join(' ');
  return '${deCor(corDasSetas)} | ${deCor(corDasSetasDoPlano)} | $selos';
}

List<String> _ultimasFichas(WidgetTester tester) => [
  for (var i = 13; chave('ficha-$i').evaluate().isNotEmpty; i++)
    tester
        .widget<Text>(
          find.descendant(of: chave('ficha-$i'), matching: find.byType(Text)),
        )
        .data!,
];

bool _ligado(WidgetTester tester, String nome) =>
    tester.widget<ButtonStyleButton>(chave(nome)).onPressed != null;

Future<List<String>> _lances(WidgetTester tester, BancoDoApp banco) async =>
    (await tester.runAsync(
      () async => [
        for (final l in await banco.select(banco.lances).get())
          '${l.id} ${l.san} ${l.ordem}',
      ],
    ))!;

/// Uma transação aberta: nada mais grava nem lê até completar o devolvido.
Future<Completer<void>> _segurarOBanco(
  WidgetTester tester,
  BancoDoApp banco,
) async {
  final soltar = Completer<void>();
  unawaited(
    banco.transaction(() async {
      await banco.customSelect('SELECT 1').get();
      await soltar.future;
    }),
  );
  await esperar(tester);
  return soltar;
}

void main() {
  late FlutterExceptionHandler? tratador;
  setUp(() => tratador = FlutterError.onError);
  tearDown(() => FlutterError.onError = tratador);

  testWidgets('anotar 2 passos, desfazer 1, completar 4 e concluir: volta à '
      'posição de origem, com o plano na lista', (tester) async {
    final semantica = tester.ensureSemantics();
    final (banco, _) = await abrirEstudo(
      tester,
      linhas: ['$linhaAntesDoPlano h3'],
    );
    expect(chave('anotar-plano'), findsNothing, reason: 'posição inicial');
    await tocar(tester, 'estudo-fim');
    expect(chave('anotar-plano'), findsNothing, reason: 'vez da pessoa');
    await tocar(tester, 'estudo-voltar');
    expect(find.text('Anotar plano'), findsOneWidget);
    // O DESFAZER de um lance apagado não vale por cima do modo.
    final id = await idDe(tester, banco, 'h3');
    await tocar(tester, 'apagar-$id');
    await tocar(tester, 'confirmar-apagar');
    expect(find.text('DESFAZER'), findsOneWidget);
    final antes = await _lances(tester, banco);

    // O 2º de dois toques rápidos não cai em "Concluir".
    final onde = tester.getCenter(chave('anotar-plano'));
    await tester.tapAt(onde);
    await tester.pump();
    expect(chave('plano-faixa'), findsOneWidget);
    await tester.tap(chave('plano-concluir'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(chave('plano-faixa'), findsOneWidget);
    await tester.pump(_folga);
    expect(find.text('DESFAZER'), findsNothing);
    expect(find.text('LANCES GUARDADOS'), findsNothing);
    expect(
      texto(tester, 'plano-contagem'),
      'As brancas esperam. Nenhum passo ainda.',
    );
    expect(_ligado(tester, 'plano-desfazer'), isFalse);
    expect(_ligado(tester, 'treinar'), isFalse);
    expect(_marcas(tester), ' |  | ');

    await _passo(tester, 'c5a7');
    expect(texto(tester, 'plano-contagem'), 'As brancas esperam. 1 passo.');
    expect(find.textContaining('entrou no repertório'), findsNothing);
    await _passo(tester, 'h7h6');
    expect(texto(tester, 'plano-contagem'), 'As brancas esperam. 2 passos.');
    expect(_ultimasFichas(tester), ['a6', '8.', 'Ba7', '9.', 'h6']);
    expect(find.bySemanticsLabel(RegExp('As brancas esperam')), findsWidgets);
    expect(_marcas(tester), ' | c5a7 h7h6 | a7 1 h6 2');
    // As fichas, a navegação e o balão não valem; ⇅ vale.
    await tester.tap(chave('ficha-13'), warnIfMissed: false);
    await tester.tap(chave('estudo-voltar'), warnIfMissed: false);
    await esperar(tester);
    expect(_ultimasFichas(tester), hasLength(5));

    await tocar(tester, 'plano-desfazer');
    expect(_ultimasFichas(tester), ['a6', '8.', 'Ba7']);
    expect(await _lances(tester, banco), hasLength(antes.length + 2));
    for (final uci in ['h7h6', 'f8e8', 'c8e6']) {
      await _passo(tester, uci);
    }
    expect(texto(tester, 'plano-contagem'), 'As brancas esperam. 4 passos.');

    // Dois toques em "Concluir": o 2º não toca na lista.
    final concluir = tester.getCenter(chave('plano-concluir'));
    await tester.tapAt(concluir);
    await tester.pump();
    await tester.tapAt(concluir);
    await tester.pumpAndSettle();
    await tester.pump(_folga);
    expect(chave('plano-faixa'), findsNothing);
    expect(_ultimasFichas(tester), ['a6']);
    expect(texto(tester, 'plano-passos'), 'Ba7 → h6 → Re8 → Be6');
    expect(find.text('4 passos'), findsOneWidget);
    expect(chave('anotar-plano'), findsNothing, reason: 'já sai um plano');
    expect(_marcas(tester), ' | c5a7 h7h6 f8e8 c8e6 | a7 1 h6 2 e8 3 e6 4');

    // Um lance das brancas grava como hoje, e vem depois do plano.
    await _passo(tester, 'h2h3');
    expect(find.text('8. h3 entrou no repertório'), findsOneWidget);
    await tocar(tester, 'estudo-voltar');
    expect(_marcas(tester), startsWith('h2h3 | c5a7 '));
    final h3 = await idDe(tester, banco, 'h3');
    expect(
      tester.getTopLeft(chave('plano')).dy,
      lessThan(tester.getTopLeft(chave('lance-$h3')).dy),
    );

    // Entrar no plano, andar nele e voltar, sem parar na espera.
    await tocar(tester, 'plano');
    expect(_ultimasFichas(tester), ['a6', '8.', 'Ba7']);
    expect(texto(tester, 'plano-passos'), 'h6 → Re8 → Be6');
    expect(_marcas(tester), ' | h7h6 f8e8 c8e6 | h6 1 e8 2 e6 3');
    await tocar(tester, 'estudo-avancar');
    expect(_ultimasFichas(tester), ['a6', '8.', 'Ba7', '9.', 'h6']);
    await tocar(tester, 'estudo-voltar');
    await tocar(tester, 'estudo-voltar');
    expect(_ultimasFichas(tester), ['a6']);
    semantica.dispose();
    await fecharApp(tester, banco);
  });

  testWidgets('o voltar do Android e o ← saem do modo, e não do estudo; sem '
      'passo, nada foi gravado', (tester) async {
    final (banco, _) = await abrirEstudo(tester, linhas: [linhaAntesDoPlano]);
    await tocar(tester, 'estudo-fim');
    final antes = await _lances(tester, banco);
    await _anotar(tester);
    // Dois "voltar" rápidos: o 2º não fecha o estudo.
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.binding.handlePopRoute();
    await esperar(tester);
    expect(chave('plano-faixa'), findsNothing);
    expect(find.text('Anotar plano'), findsOneWidget);
    expect(await _lances(tester, banco), antes);

    await tester.pump(_folga);
    await _anotar(tester);
    // Sair com o passo gravando espera ele acabar.
    final soltar = await _segurarOBanco(tester, banco);
    await _passo(tester, 'c5a7');
    await tester.tap(find.byType(BackButton));
    await esperar(tester);
    expect(chave('plano-faixa'), findsOneWidget);
    soltar.complete();
    await esperar(tester);
    expect(chave('plano-faixa'), findsNothing);
    expect(_ultimasFichas(tester), ['a6']);
    expect(find.text('1 passo'), findsOneWidget);
    expect(await _lances(tester, banco), hasLength(antes.length + 2));

    await tester.pump(_folga);
    await tester.binding.handlePopRoute();
    await esperar(tester);
    expect(chave('estudo-tabuleiro'), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('apagar o plano e DESFAZER: volta igual, com os mesmos ids; '
      'apagar o único passo não fala da espera', (tester) async {
    final (banco, _) = await abrirEstudo(tester, linhas: [linhaAntesDoPlano]);
    await tocar(tester, 'estudo-fim');
    await _anotar(tester);
    await _passo(tester, 'c5a7');
    await _passo(tester, 'h7h6');
    await _concluir(tester);
    final antes = await _lances(tester, banco);

    await tocar(tester, 'apagar-plano');
    expect(
      find.text('Apagar este plano e tudo o que vem depois dele?'),
      findsOneWidget,
    );
    await tocar(tester, 'confirmar-apagar');
    expect(find.text('O plano saiu do repertório'), findsOneWidget);
    expect(chave('plano'), findsNothing);
    expect(await _lances(tester, banco), hasLength(antes.length - 4));
    await tester.tap(find.text('DESFAZER'));
    await esperar(tester);
    expect(await _lances(tester, banco), antes);
    expect(texto(tester, 'plano-passos'), 'Ba7 → h6');

    // Um 2º lance depois da espera: o plano para nela.
    await tocar(tester, 'plano');
    await tocar(tester, 'plano');
    expect(_ultimasFichas(tester), ['a6', '8.', 'Ba7', '9.', 'h6']);
    await fecharApp(tester, banco);
  });

  testWidgets(
    '2 lances depois da espera: o plano e o ▶ param nela, e apagar os '
    'dois leva a espera, de volta para antes dela',
    (tester) async {
      final (banco, _) = await abrirEstudo(tester, linhas: [linhaAntesDoPlano]);
      await tocar(tester, 'estudo-fim');
      final antes = await _lances(tester, banco);
      await _anotar(tester);
      await _passo(tester, 'c5a7');
      await tocar(tester, 'plano-desfazer');
      expect(await _lances(tester, banco), antes, reason: 'também a espera');
      await _passo(tester, 'c5a7');
      await _concluir(tester);
      await _anotarOutro(tester);
      await tocar(tester, 'estudo-inicio');
      await tocar(tester, 'estudo-fim');
      expect(_ultimasFichas(tester), ['a6', '8.', 'Ba7']);
      await tocar(tester, 'estudo-voltar');
      expect(_ultimasFichas(tester), ['a6', '8.'], reason: 'saem 2');
      expect(chave('comentar'), findsNothing, reason: 'a espera não tem');
      await tocar(tester, 'estudo-voltar');
      await tocar(tester, 'plano');
      expect(_ultimasFichas(tester), ['a6', '8.']);
      for (final san in ['Be6', 'Ba7']) {
        final id = await idDe(tester, banco, san);
        await tocar(tester, 'apagar-$id');
        expect(find.text('Apagar 8… $san?'), findsOneWidget);
        await tocar(tester, 'confirmar-apagar');
      }
      expect(_ultimasFichas(tester), ['a6']);
      expect(await _lances(tester, banco), antes);
      await fecharApp(tester, banco);
    },
  );

  testWidgets('passo que dá xeque: o plano termina nele, e só "Desfazer" e '
      '"Concluir" valem; passo que repete não grava', (tester) async {
    final (banco, _) = await abrirEstudo(tester, linhas: ['e4 e5']);
    await tocar(tester, 'estudo-fim');
    await _anotar(tester);
    await _passo(tester, 'd8h4');
    await _passo(tester, 'h4d8');
    expect(
      find.text(
        'Esse lance repete uma posição anterior e não entra no repertório.',
      ),
      findsOneWidget,
    );
    expect(texto(tester, 'plano-contagem'), 'As brancas esperam. 1 passo.');
    await _passo(tester, 'h4e4');
    expect(
      texto(tester, 'plano-contagem'),
      'O plano termina aqui: as brancas não podem esperar.',
    );
    expect(_tabuleiro(tester).controller.game.playerSide, PlayerSide.none);
    final gravados = await _lances(tester, banco);
    await _passo(tester, 'e4e2');
    expect(await _lances(tester, banco), gravados);
    await tocar(tester, 'plano-desfazer');
    expect(texto(tester, 'plano-contagem'), 'As brancas esperam. 1 passo.');
    expect(_tabuleiro(tester).controller.game.playerSide, PlayerSide.black);
    await _concluir(tester);
    expect(texto(tester, 'plano-passos'), 'Qh4');
    await fecharApp(tester, banco);
  });

  testWidgets('falha ao gravar e ao desfazer: avisa, vai ao Diagnóstico, nada '
      'fica pela metade e o modo continua', (tester) async {
    final acoes = <AcaoDoApp>[];
    final (banco, _) = await abrirEstudo(tester, linhas: [linhaAntesDoPlano]);
    await tocar(tester, 'estudo-fim');
    await _anotar(tester);
    final antes = await _lances(tester, banco);
    // Na zona do app e com pumps, como em `abrirEstudo`: no runAsync, a escrita
    // esperaria uma leitura observada.
    Future<void> sql(String comando) async {
      unawaited(banco.customStatement(comando));
      await esperar(tester);
    }

    final doTeste = FlutterError.onError;
    FlutterError.onError = (d) =>
        d is DetalhesDoErroDoApp ? acoes.add(d.acao) : doTeste?.call(d);
    const aviso = 'Não foi possível salvar. Tente de novo.';
    await sql(
      "CREATE TRIGGER falha BEFORE INSERT ON lances WHEN NEW.uci = 'c5a7' "
      "BEGIN SELECT RAISE(ABORT, 'disco'); END",
    );
    final soltar = await _segurarOBanco(tester, banco);
    await _passo(tester, 'c5a7');
    // Pediram para sair, mas o passo não gravou: o modo continua.
    await tester.tap(chave('plano-concluir'));
    soltar.complete();
    await esperar(tester);
    expect(acoes, [AcaoDoApp.gravarLance]);
    expect(find.text(aviso), findsOneWidget);
    expect(chave('plano-faixa'), findsOneWidget);
    expect(_ultimasFichas(tester), ['a6']);
    expect(await _lances(tester, banco), antes);

    await sql('DROP TRIGGER falha');
    await _passo(tester, 'c5a7');
    expect(_ultimasFichas(tester), ['a6', '8.', 'Ba7']);
    await sql(
      'CREATE TRIGGER falha BEFORE DELETE ON lances '
      "BEGIN SELECT RAISE(ABORT, 'disco'); END",
    );
    await tocar(tester, 'plano-desfazer');
    expect(acoes, [AcaoDoApp.gravarLance, AcaoDoApp.desfazerLance]);
    expect(_ultimasFichas(tester), ['a6', '8.', 'Ba7']);
    await sql('DROP TRIGGER falha');
    await tocar(tester, 'plano-desfazer');
    expect(_ultimasFichas(tester), ['a6']);
    expect(await _lances(tester, banco), antes);
    await fecharApp(tester, banco);
  });

  testWidgets('a leitura da árvore falha com um passo gravando (R08c): dá para '
      'sair do modo, também quando o pedido veio antes; o passo fica gravado', (
    tester,
  ) async {
    Future<void> concluir() => tester.tap(chave('plano-concluir'));
    Future<void> seta() => tester.tap(find.byType(BackButton));
    Future<void> android() async => tester.binding.handlePopRoute();
    final casos = <(String, Future<void> Function(), bool)>[
      ('Concluir, depois', concluir, false),
      ('←, depois', seta, false),
      ('voltar do Android, depois', android, false),
      ('Concluir, antes', concluir, true),
      ('voltar do Android, antes', android, true),
    ];
    // Conferidos só depois de devolver o tratador do teste.
    final achados = <(String, List<Object?>)>[];
    final doTeste = FlutterError.onError;
    for (final (nome, sair, antes) in casos) {
      final acoes = <AcaoDoApp>[];
      final (banco, _) = await abrirEstudo(tester, linhas: [linhaAntesDoPlano]);
      await tocar(tester, 'estudo-fim');
      await _anotar(tester);
      FlutterError.onError = (d) =>
          d is DetalhesDoErroDoApp ? acoes.add(d.acao) : doTeste?.call(d);
      final soltar = await _segurarOBanco(tester, banco);
      await _passo(tester, 'c5a7');
      if (antes) await sair();
      // Entra na fila depois do passo e antes da leitura que ele provoca.
      unawaited(banco.customStatement('ALTER TABLE lances RENAME TO sumiu'));
      soltar.complete();
      await esperar(tester);
      final saiuSozinho = chave('plano-faixa').evaluate().isEmpty;
      final concluirA = chave('plano-concluir').evaluate().length;
      if (!antes) {
        await sair();
        await esperar(tester);
      }
      FlutterError.onError = doTeste;
      final gravou = await tester.runAsync(
        () => banco.customSelect("SELECT * FROM sumiu WHERE san = 'Ba7'").get(),
      );
      achados.add((
        nome,
        [
          acoes.contains(AcaoDoApp.abrirRepertorio),
          acoes.contains(AcaoDoApp.gravarLance),
          saiuSozinho,
          concluirA,
          chave('plano-faixa').evaluate().length,
          chave('estudo-tabuleiro').evaluate().length,
          gravou!.length,
        ],
      ));
      await tester.pump(_folga);
      await fecharApp(tester, banco);
    }
    for (final ((nome, achado), (_, _, antes)) in [
      for (final (i, a) in achados.indexed) (a, casos[i]),
    ]) {
      expect(achado, [
        true,
        false,
        antes,
        antes ? 0 : 1,
        0,
        1,
        1,
      ], reason: nome);
    }
  });

  testWidgets('360 × 640 dp com a fonte a 1,3: a faixa e os botões do modo '
      'cabem ou rolam', (tester) async {
    await carregarRoboto(tester);
    final (banco, _) = await abrirEstudo(tester, linhas: [linhaAntesDoPlano]);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await esperar(tester);
    await tocar(tester, 'estudo-fim');
    await _anotar(tester);
    await _passo(tester, 'c5a7');
    await _passo(tester, 'h7h6');
    await tester.ensureVisible(chave('plano-concluir'));
    await tester.pumpAndSettle();
    final botao = tester.getRect(chave('plano-concluir'));
    expect(
      (Offset.zero & const Size(360, 640)).contains(botao.bottomRight),
      isTrue,
    );
    await _concluir(tester);
    await tester.ensureVisible(chave('plano'));
    expect(texto(tester, 'plano-passos'), 'Ba7 → h6');
    await fecharApp(tester, banco);
  });
}

/// Guarda 8… Be6 na posição logo depois da espera, onde já sai o 8… Ba7.
Future<void> _anotarOutro(WidgetTester tester) async {
  await tocar(tester, 'ficha-13');
  // A espera de onde sai um lance só não é parada de ninguém: chega-se a ela
  // pela ficha.
  await tocar(tester, 'plano');
  await tocar(tester, 'ficha-14');
  await _passo(tester, 'c8e6');
  expect(find.text('8… Be6 entrou no repertório'), findsOneWidget);
}
