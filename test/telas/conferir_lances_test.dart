// "Conferir lances" no app inteiro (E06), com um motor falso: os menus, o
// quadro do alto, a lista, a tela de um lance e o estudo aberto por ela. O
// andamento sem tela: test/telas/conferir_controle_test.dart.
import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show NormalMove, Side;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/conferencias.dart';
import 'package:icheckmate/app/medidor.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/arvore.dart' show chaveInicial;
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/conferir_lance.dart';
import 'package:icheckmate/telas/conferir_lances.dart';
import 'package:icheckmate/telas/estudo.dart';
import 'package:icheckmate/telas/motor_barra.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/arvore_de_teste.dart';
import '../apoio/caro_kann_do_treino.dart';
import '../apoio/conferencia_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/roboto.dart';
import '../apoio/treino_no_app.dart'
    show chave, esperar, idDe, telaDeCelular, texto, tocar;

/// O app com o "Defesas" (pretas) e o que os testes conferem.
class _App {
  _App(this.banco, this.id, this.motor, this.preferencias, this.acesa);

  final BancoDoApp banco;
  final int id;
  final MotorFalso motor;
  final Preferencias preferencias;
  final List<bool> acesa;
}

Future<_App> _abrir(
  WidgetTester tester, {
  List<String> linhas = defesasContraE4,
  MotorFalso? motor,
  bool motorLigado = false,
  ValueListenable<CalorDoCelular> calor = semCalor,
}) async {
  if (tester.view.physicalSize.width > 1080) telaDeCelular(tester);
  final (banco, id) = (await tester.runAsync(() async {
    final banco = BancoDoApp(NativeDatabase.memory());
    final id = await RepositorioDeRepertorios(banco)
        .criar(nome: 'Defesas', descricao: '', cor: CorDoRepertorio.pretas);
    for (final linha in linhas) {
      await gravarLinha(RepositorioDaArvore(banco), id, linha);
    }
    return (banco, id);
  }))!;
  final app = _App(
    banco,
    id,
    motor ?? motorDaConferencia(),
    Preferencias.emMemoria()..motorLigado = motorLigado,
    [],
  );
  await abrirAppDeTeste(
    tester,
    banco: banco,
    motor: app.motor,
    preferencias: app.preferencias,
    conferencias: Conferencias.emMemoria(
      manterTelaAcesa: ({required acesa}) async => app.acesa.add(acesa),
      calor: calor,
    ),
  );
  await esperar(tester);
  return app;
}

/// Grava com o app aberto: as leituras dele precisam dos quadros para andar.
Future<void> _gravar(WidgetTester tester, _App app, String linha) async {
  var feito = false;
  unawaited(
    gravarLinha(
      RepositorioDaArvore(app.banco),
      app.id,
      linha,
    ).then((_) => feito = true),
  );
  for (var i = 0; i < 400 && !feito; i++) {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2)),
    );
  }
  expect(feito, isTrue);
  await esperar(tester);
}

Future<void> _pelosCartoes(WidgetTester tester, _App app) async {
  await tocar(tester, 'menu-${app.id}');
  await tocar(tester, 'conferir-${app.id}');
}

Future<void> _pelosEstudos(WidgetTester tester) async {
  await tester.tap(find.text('Defesas'));
  await esperar(tester);
  await tocar(tester, 'estudo-menu');
  await tocar(tester, 'estudo-conferir');
}

Future<void> _voltar(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton).hitTestable());
  await esperar(tester);
}

Future<void> _abrirItem(WidgetTester tester, String numerado) async {
  await tester.tap(find.textContaining(numerado));
  await esperar(tester);
}

(String, String) _quadro(WidgetTester tester) =>
    (texto(tester, 'conferir-titulo'), texto(tester, 'conferir-tempo'));

/// Os lances do motor que ainda esperam, com o estudo por cima ou não.
Iterable<String> _esperando(_App app) => app.motor.abertos.map((a) => a.$1);

bool _ligado(WidgetTester tester, String nome) =>
    tester.widget<PopupMenuItem<Object?>>(chave(nome)).enabled;

void main() {
  testWidgets('do cartão: diz quantos lances e quanto tempo, sem começar; '
      'conferidos, os 3 grupos', (tester) async {
    final app = await _abrir(tester);
    await _pelosCartoes(tester, app);
    expect(_quadro(tester), ('26 lances seus', 'Menos de 1 minuto'));
    expect(app.motor.pedidos, isEmpty);
    expect(app.acesa, isEmpty);

    await tocar(tester, 'conferir-comecar');
    final (titulo, quando) = _quadro(tester);
    expect(titulo, '5 lances perdem vantagem');
    expect(quando, matches(r'^26 conferidos hoje, \d\d:\d\d$'));
    expect(app.acesa, [true, false]);
    for (final grupo in ['ERROS GRAVES (1)', 'ERROS (1)', 'IMPRECISÕES (3)']) {
      expect(find.text(grupo), findsOneWidget);
    }
    expect(find.textContaining('MANTIDOS'), findsNothing);
    expect(find.text('+0.3 → +2.5 · melhor: 5… h6'), findsOneWidget);
    expect(find.text('+0.4 → +1.7 · melhor: 5… c5'), findsOneWidget);
    await _voltar(tester);
    expect(find.byType(TelaDeConferirLances), findsNothing);
    expect(app.motor.vezesDesligado, 1);
    await fecharApp(tester, app.banco);
  });

  testWidgets('o quadro do alto: calculando, parado, continuar, novos e o '
      'motor que falha', (tester) async {
    final calor = ValueNotifier(CalorDoCelular.normal);
    final app = await _abrir(
      tester,
      motor: motorDaConferencia(segurarDesde: antesDoVigesimoPrimeiro),
      calor: calor,
    );
    await _pelosCartoes(tester, app);
    await tocar(tester, 'conferir-comecar');
    expect(_quadro(tester), ('20 de 26 lances', 'Falta menos de 1 minuto'));
    expect(
      tester.widget<LinearProgressIndicator>(chave('conferir-barra')).value,
      20 / 26,
    );
    expect(find.text('ERROS GRAVES (1)'), findsOneWidget);
    expect(find.text('ERROS (1)'), findsOneWidget);
    expect(find.textContaining('IMPRECISÕES'), findsNothing);
    // O celular esquenta (TEC-10).
    calor.value = CalorDoCelular.quente;
    await esperar(tester);
    expect(_quadro(tester), (
      '20 de 26 lances',
      'Pausada: o celular está quente. Volta sozinha quando ele esfriar.',
    ));
    expect(
      tester.widget<Text>(chave('conferir-tempo')).style!.color,
      const Color(0xFF8A4B12),
    );
    expect(
      tester.widget<LinearProgressIndicator>(chave('conferir-barra')).color,
      const Color(0xFFB9862F),
    );
    expect(app.motor.abertos, isEmpty);
    expect(app.acesa, [true, false]);
    calor.value = CalorDoCelular.normal;
    await esperar(tester);
    expect(_quadro(tester), ('20 de 26 lances', 'Falta menos de 1 minuto'));
    await tocar(tester, 'conferir-parar');
    expect(texto(tester, 'conferir-titulo'), 'Parado em 20 de 26');
    expect(app.acesa, [true, false, true, false]);
    await _voltar(tester);
    app.motor.soltar();
    await _pelosCartoes(tester, app);
    expect(texto(tester, 'conferir-titulo'), 'Parado em 20 de 26');
    await tocar(tester, 'conferir-continuar');
    expect(texto(tester, 'conferir-titulo'), '5 lances perdem vantagem');
    await _voltar(tester);

    await _gravar(tester, app, 'e4 d5');
    await _pelosCartoes(tester, app);
    expect(texto(tester, 'conferir-titulo'), '1 lance novo');
    final tratador = FlutterError.onError;
    final erros = <FlutterErrorDetails>[];
    FlutterError.onError = erros.add;
    app.motor.falhar = true;
    await tocar(tester, 'conferir-novos');
    FlutterError.onError = tratador;
    expect(
      (erros.single as DetalhesDoErroDoApp).acao,
      AcaoDoApp.analisarPosicao,
    );
    expect(texto(tester, 'conferir-titulo'), 'O Stockfish não respondeu.');
    expect(find.text('ERROS GRAVES (1)'), findsOneWidget);
    app.motor.falhar = false;
    await tocar(tester, 'conferir-tentar');
    expect(_quadro(tester).$2, startsWith('27 conferidos hoje'));
    await fecharApp(tester, app.banco);
  });

  testWidgets('nada a mostrar: "Nenhum lance perde vantagem", e o quadro do '
      'alto só com lances novos', (tester) async {
    final app = await _abrir(
      tester,
      linhas: ['e4 c6 d4 d5'],
      motor: MotorFalso(responderTudo: true),
    );
    await _pelosCartoes(tester, app);
    await tocar(tester, 'conferir-comecar');
    expect(find.text('Nenhum lance perde vantagem'), findsOneWidget);
    expect(find.textContaining('2 lances conferidos hoje, '), findsOneWidget);
    expect(chave('conferir-titulo'), findsNothing);
    await _voltar(tester);
    await _gravar(tester, app, 'e4 c6 d4 d5 e5 Bf5 Nf3 e6');
    await _pelosCartoes(tester, app);
    expect(texto(tester, 'conferir-titulo'), '2 lances novos');
    expect(find.text('Nenhum lance perde vantagem'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('um lance: as 2 setas, a perda, o melhor, e o ‹ e o › pela '
      'lista', (tester) async {
    final app = await _abrir(tester);
    await _pelosCartoes(tester, app);
    await tocar(tester, 'conferir-comecar');
    await _abrirItem(tester, '5… Nfd7');
    expect(find.text('1 de 5'), findsOneWidget);
    expect(find.text('Erro grave · +0.3 → +2.5'), findsOneWidget);
    expect(find.text('+2.5'), findsOneWidget);
    expect(find.text('+0.3'), findsOneWidget);
    expect(
      find.textContaining('5… h6  6. exf6 Bxf6 7. h4 O-O', findRichText: true),
      findsOneWidget,
    );
    final tabuleiro = tester.widget<Chessboard>(chave('conferir-tabuleiro'));
    expect(tabuleiro.orientation, Side.black);
    expect(
      {
        for (final s in tabuleiro.shapes.whereType<Arrow>())
          (s.color, NormalMove(from: s.orig, to: s.dest).uci),
      },
      {(corDaSetaDoQuePerde, 'f6d7'), (corDaSetaDoMotor, 'h7h6')},
    );
    IconButton botao(String nome) => tester.widget(chave('conferir-$nome'));
    expect(botao('anterior').onPressed, isNull);
    // Dois toques antes do próximo quadro andam um lance só.
    await tester.tap(chave('conferir-proximo'));
    await tester.tap(chave('conferir-proximo'));
    await tester.pumpAndSettle();
    expect(find.text('2 de 5'), findsOneWidget);
    expect(find.text('Erro · +0.4 → +1.7'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tocar(tester, 'conferir-proximo');
    }
    expect(find.text('5 de 5'), findsOneWidget);
    expect(botao('proximo').onPressed, isNull);
    await fecharApp(tester, app.banco);
  });

  testWidgets('Manter mostra o próximo, no último o anterior, e sem nenhum '
      'volta; Desfazer devolve ao grupo', (tester) async {
    final app = await _abrir(
      tester,
      motor: motorDaConferencia(segurarDesde: antesDoVigesimoPrimeiro),
    );
    await _pelosCartoes(tester, app);
    await tocar(tester, 'conferir-comecar');
    await _abrirItem(tester, '5… Nd7');
    expect(find.text('2 de 2'), findsOneWidget);
    // Dois toques mantêm um lance só.
    await tester.tap(chave('conferir-manter'));
    await tester.tap(chave('conferir-manter'));
    await esperar(tester);
    expect(find.text('1 de 1'), findsOneWidget);
    // A lista cresce, e a tela continua no mesmo lance.
    app.motor.soltar();
    await esperar(tester);
    expect(find.text('1 de 4'), findsOneWidget);
    expect(find.text('Erro grave · +0.3 → +2.5'), findsOneWidget);
    await tocar(tester, 'conferir-manter');
    expect(find.text('1 de 3'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tocar(tester, 'conferir-manter');
    }
    expect(find.byType(TelaDoLanceQuePerde), findsNothing);
    expect(find.text('MANTIDOS POR VOCÊ (5)'), findsOneWidget);
    expect(texto(tester, 'conferir-titulo'), 'Nenhum lance perde vantagem');
    final nfd7 = await idDe(tester, app.banco, 'Nfd7');
    // Só o "Desfazer" aceita toque.
    await tocar(tester, 'conferir-item-$nfd7');
    expect(find.byType(TelaDoLanceQuePerde), findsNothing);
    await tocar(tester, 'conferir-desfazer-$nfd7');
    expect(find.text('MANTIDOS POR VOCÊ (4)'), findsOneWidget);
    expect(find.text('ERROS GRAVES (1)'), findsOneWidget);
    expect(texto(tester, 'conferir-titulo'), '1 lance perde vantagem');
    await fecharApp(tester, app.banco);
  });

  testWidgets('Abrir no estudo com a conferência rodando: ela para, o estudo '
      'abre com o motor ligado, e ela continua sozinha na volta; a escolha do '
      'motor não muda', (tester) async {
    final app = await _abrir(
      tester,
      motor: motorDaConferencia(segurarDesde: antesDoVigesimoPrimeiro),
    );
    await _pelosCartoes(tester, app);
    await tocar(tester, 'conferir-comecar');
    await _abrirItem(tester, '5… Nfd7');
    expect(_esperando(app), [antesDoVigesimoPrimeiro]);
    await tester.tap(chave('conferir-abrir-estudo'));
    await tester.tap(chave('conferir-abrir-estudo'), warnIfMissed: false);
    await esperar(tester);
    expect(find.byType(TelaDoEstudo), findsOneWidget);
    expect(app.acesa, [true, false]);
    final antesDoLance = chaveDepoisDe('e4 e6 d4 d5 Nc3 Nf6 Bg5 Be7 e5');
    expect(_esperando(app), [antesDoLance], reason: 'só o estudo pede');
    expect(chave('motor-barra'), findsOneWidget);
    expect(app.preferencias.motorLigado, isFalse);

    // Na volta do segundo plano, só o estudo continua, e ligado.
    for (final estado in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }
    await esperar(tester);
    expect(_esperando(app), [antesDoLance]);
    expect(app.acesa, [true, false]);

    // Sem os itens que abririam outra tela por cima.
    expect(chave('estudo-montar'), findsNothing);
    await tocar(tester, 'estudo-menu');
    expect(chave('estudo-capa'), findsOneWidget);
    expect(chave('estudo-conferir'), findsNothing);
    expect(chave('estudo-treinos'), findsNothing);
    await tester.tapAt(const Offset(10, 800));
    await esperar(tester);

    await _voltar(tester);
    expect(find.byType(TelaDoLanceQuePerde), findsOneWidget);
    expect(_esperando(app), [antesDoVigesimoPrimeiro]);
    expect(app.acesa, [true, false, true]);
    expect(app.motor.vezesDesligado, 0, reason: 'o estudo não o desliga');
    expect(app.preferencias.motorLigado, isFalse);
    app.motor.soltar();
    await esperar(tester);
    await _voltar(tester);
    expect(texto(tester, 'conferir-titulo'), '5 lances perdem vantagem');
    await fecharApp(tester, app.banco);
  });

  testWidgets('no estudo aberto pela conferência, o toque no ícone vale como '
      'nos outros', (tester) async {
    final app = await _abrir(tester);
    await _pelosCartoes(tester, app);
    await tocar(tester, 'conferir-comecar');
    await _abrirItem(tester, '5… Nfd7');
    await tocar(tester, 'conferir-abrir-estudo');
    await tocar(tester, 'motor');
    expect(chave('motor-barra'), findsNothing);
    expect(app.motor.vezesDesligado, 1);
    expect(app.preferencias.motorLigado, isFalse);
    await tocar(tester, 'motor');
    expect(chave('motor-barra'), findsOneWidget);
    expect(app.preferencias.motorLigado, isTrue);
    await _voltar(tester);
    await _voltar(tester);
    await _voltar(tester);
    // Agora o motor é das outras telas.
    expect(app.motor.vezesDesligado, 1);
    await fecharApp(tester, app.banco);
  });

  testWidgets('lance apagado no estudo fecha a tela dele e some da lista; '
      'lance novo entra na conta', (tester) async {
    final app = await _abrir(tester);
    await _pelosCartoes(tester, app);
    await tocar(tester, 'conferir-comecar');
    await _abrirItem(tester, '5… Nfd7');
    await tocar(tester, 'conferir-abrir-estudo');
    await tocar(tester, 'motor-linha-0');
    expect(find.text('5… h6 entrou no repertório'), findsOneWidget);
    await _voltar(tester);
    expect(find.text('1 de 5'), findsOneWidget);
    await tocar(tester, 'conferir-abrir-estudo');
    final arvores = RepositorioDaArvore(app.banco);
    final nfd7 = await idDe(tester, app.banco, 'Nfd7');
    await tester.runAsync(() => arvores.apagarRamo(nfd7));
    await esperar(tester);
    await _voltar(tester);
    expect(find.byType(TelaDoLanceQuePerde), findsNothing);
    expect(find.byType(TelaDeConferirLances), findsOneWidget);
    expect(texto(tester, 'conferir-titulo'), '1 lance novo');
    expect(find.textContaining('5… Nfd7'), findsNothing);
    await fecharApp(tester, app.banco);
  });

  testWidgets('do estudo, com o motor ligado nele: a saída para a conferência '
      'e não desliga o motor, que já é do estudo', (tester) async {
    final app = await _abrir(
      tester,
      motor: motorDaConferencia(segurarDesde: antesDoVigesimoPrimeiro),
      motorLigado: true,
    );
    await _pelosEstudos(tester);
    expect(_esperando(app), isEmpty, reason: 'o estudo coberto parou');
    await tocar(tester, 'conferir-comecar');
    expect(_esperando(app), [antesDoVigesimoPrimeiro]);
    await tester.tap(find.byType(BackButton).hitTestable());
    // Já no começo da volta.
    expect(_esperando(app), isEmpty);
    expect(app.acesa, [true, false]);
    await esperar(tester);
    // O motor responde só à conferência: o pedido do estudo fica à espera.
    expect(_esperando(app), [chaveInicial]);
    expect(app.motor.vezesDesligado, 0);
    // Reabrir mostra tudo.
    await tocar(tester, 'estudo-menu');
    await tocar(tester, 'estudo-conferir');
    expect(texto(tester, 'conferir-titulo'), 'Parado em 20 de 26');
    await fecharApp(tester, app.banco);
  });

  testWidgets('sair no meio e reabrir na hora, antes de a animação acabar', (
    tester,
  ) async {
    final app = await _abrir(
      tester,
      motor: motorDaConferencia(segurarDesde: antesDoVigesimoPrimeiro),
    );
    await _pelosEstudos(tester);
    await tocar(tester, 'conferir-comecar');
    await tester.tap(find.byType(BackButton).hitTestable());
    await tester.pump();
    expect(app.motor.vezesDesligado, 1);
    await tester.tap(chave('estudo-menu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(TelaDeConferirLances), findsOneWidget);
    await tester.tap(chave('estudo-conferir'));
    await esperar(tester);
    expect(texto(tester, 'conferir-titulo'), 'Parado em 20 de 26');
    app.motor.soltar();
    await tocar(tester, 'conferir-continuar');
    expect(texto(tester, 'conferir-titulo'), '5 lances perdem vantagem');
    expect(app.motor.vezesDesligado, 1);
    await fecharApp(tester, app.banco);
  });

  testWidgets('o gesto de voltar do Android: cancelado no meio, a conferência '
      'segue; até o fim, para', (tester) async {
    final app = await _abrir(
      tester,
      motor: motorDaConferencia(segurarDesde: antesDoVigesimoPrimeiro),
    );
    await _pelosCartoes(tester, app);
    await tocar(tester, 'conferir-comecar');
    Future<void> gesto(String metodo, [Object? dados]) =>
        tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          SystemChannels.backGesture.name,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(metodo, dados),
          ),
          (_) {},
        );
    Map<String, Object> em(double andado) => {
      'touchOffset': [5.0 + 100 * andado, 300.0],
      'progress': andado,
      'swipeEdge': 0,
    };
    for (final fim in ['cancelBackGesture', 'commitBackGesture']) {
      await gesto('startBackGesture', em(0));
      await tester.pump();
      await gesto('updateBackGestureProgress', em(0.4));
      await tester.pump();
      expect(_esperando(app), [antesDoVigesimoPrimeiro]);
      await gesto(fim);
      await esperar(tester);
      if (fim == 'cancelBackGesture') {
        expect(_esperando(app), [antesDoVigesimoPrimeiro]);
        expect(app.acesa, [true]);
        expect(app.motor.vezesDesligado, 0);
      }
    }
    expect(find.byType(TelaDeConferirLances), findsNothing);
    expect(_esperando(app), isEmpty);
    expect(app.motor.vezesDesligado, 1);
    await fecharApp(tester, app.banco);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('os menus: apagados sem posições; e "Nenhum lance seu" só com '
      'lances do adversário', (tester) async {
    final app = await _abrir(tester, linhas: ['e4']);
    final vazio = (await tester.runAsync(
      () =>
          RepositorioDeRepertorios(app.banco)
              .criar(nome: 'Vazio', descricao: '', cor: CorDoRepertorio.pretas),
    ))!;
    await esperar(tester);
    await tocar(tester, 'menu-$vazio');
    expect(_ligado(tester, 'conferir-$vazio'), isFalse);
    await tester.tapAt(const Offset(10, 800));
    await esperar(tester);
    await tester.tap(find.text('Vazio'));
    await esperar(tester);
    await tocar(tester, 'estudo-menu');
    expect(_ligado(tester, 'estudo-conferir'), isFalse);
    await tester.tapAt(const Offset(10, 800));
    await esperar(tester);
    await _voltar(tester);

    await _pelosCartoes(tester, app);
    expect(find.text('Nenhum lance seu para conferir.'), findsOneWidget);
    expect(chave('conferir-comecar'), findsNothing);
    await fecharApp(tester, app.banco);
  });

  testWidgets('a árvore não abre: o texto de falha, e o erro no '
      'Diagnóstico', (tester) async {
    final app = await _abrir(tester);
    await tocar(tester, 'menu-${app.id}');
    await tester.runAsync(
      () => app.banco.customStatement('ALTER TABLE lances RENAME TO outra'),
    );
    final tratador = FlutterError.onError;
    final erros = <FlutterErrorDetails>[];
    FlutterError.onError = erros.add;
    await tocar(tester, 'conferir-${app.id}');
    FlutterError.onError = tratador;
    expect(find.text('Não foi possível abrir o repertório.'), findsOneWidget);
    expect([
      for (final e in erros) (e as DetalhesDoErroDoApp).acao,
    ], contains(AcaoDoApp.abrirRepertorio));
    await fecharApp(tester, app.banco);
  });

  testWidgets('360 × 640 com a fonte a 1,3: as 3 telas e a folha não '
      'estouram', (tester) async {
    await carregarRoboto(tester);
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = await _abrir(
      tester,
      motor: motorDaConferencia(segurarDesde: antesDoVigesimoPrimeiro),
    );
    await _pelosCartoes(tester, app);
    expect(chave('conferir-comecar').hitTestable(), findsOneWidget);
    await tocar(tester, 'conferir-ajuda');
    expect(find.text('Como funciona a conferência'), findsOneWidget);
    await tester.ensureVisible(chave('conferir-entendi'));
    await tocar(tester, 'conferir-entendi');
    await tocar(tester, 'conferir-comecar');
    await tocar(tester, 'conferir-parar');
    app.motor.soltar();
    await tocar(tester, 'conferir-continuar');
    await _abrirItem(tester, '5… Nfd7');
    for (final botao in ['manter', 'abrir-estudo']) {
      expect(chave('conferir-$botao').hitTestable(), findsOneWidget);
    }
    await tester.ensureVisible(find.textContaining('No estudo, o +'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await fecharApp(tester, app.banco);
  });
}
