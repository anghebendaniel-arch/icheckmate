// O Stockfish nas telas (E01, E02, E05), com um motor falso: Tabuleiro livre,
// estudo e Configurações. Os comandos, os prazos e as falhas do serviço:
// test/app/motor_de_analise_test.dart.
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show NormalMove, Side;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/configuracoes.dart';
import 'package:icheckmate/telas/estudo_vista.dart';
import 'package:icheckmate/telas/motor_barra.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/arvore_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/treino_no_app.dart'
    show chave, esperar, idDe, telaDeCelular, tocar;

final _e4 = chaveDepoisDe('e4');
final _bc5 = chaveDepoisDe('e4 e5 Nf3 Nc6 Bc4 Bc5');

const _daInicial = <RespostaDoMotor>[
  (16, 'e2e4 e7e5 g1f3'),
  (13, 'd2d4 d7d5'),
  (-10, 'g2g3 e7e5'),
];

/// Em 3… Bc5, com d3 e c3 guardados: ✓, + e ✓.
const _italiana = <RespostaDoMotor>[
  (16, 'd2d3 g8f6 c2c3'),
  (16, 'e1g1 g8f6'),
  (13, 'c2c3 g8f6'),
];

Chessboard _tabuleiro(WidgetTester tester) =>
    tester.widget(find.byType(Chessboard).hitTestable().first);

/// As setas de [cor], de onde para onde.
Set<String> _setas(WidgetTester tester, Color cor) => {
  for (final seta in _tabuleiro(tester).shapes.whereType<Arrow>())
    if (seta.color == cor) NormalMove(from: seta.orig, to: seta.dest).uci,
};

PinturaDaBarra _barra(WidgetTester tester) =>
    tester.widget<CustomPaint>(chave('motor-barra')).painter! as PinturaDaBarra;

/// O texto de cada linha do motor na tela.
List<String> _linhas(WidgetTester tester) => [
  for (var i = 0; chave('motor-linha-$i').evaluate().isNotEmpty; i++)
    [
      for (final texto in tester.widgetList<Text>(
        find.descendant(
          of: chave('motor-linha-$i'),
          matching: find.byType(Text),
        ),
      ))
        texto.data ?? texto.textSpan!.toPlainText(),
    ].join(' | '),
];

String _andamento(WidgetTester tester) =>
    tester.widget<Text>(chave('motor-andamento')).data!;

List<IconData?> _marcas(WidgetTester tester) => [
  for (var i = 0; chave('motor-linha-$i').evaluate().isNotEmpty; i++)
    tester
        .widgetList<Icon>(
          find.descendant(
            of: chave('motor-linha-$i'),
            matching: find.byType(Icon),
          ),
        )
        .firstOrNull
        ?.icon,
];

Preferencias _ligado() => Preferencias.emMemoria()..motorLigado = true;

Future<BancoDoApp> _abrirLivre(
  WidgetTester tester,
  MotorDeAnalise motor, {
  Preferencias? preferencias,
}) async {
  telaDeCelular(tester);
  final banco = await abrirAppDeTeste(
    tester,
    motor: motor,
    preferencias: preferencias,
  );
  await tocar(tester, 'aba-tabuleiro-livre');
  return banco;
}

/// Abre o estudo da Italiana (brancas) em 3… Bc5.
Future<BancoDoApp> _abrirItaliana(
  WidgetTester tester,
  MotorDeAnalise motor, {
  Preferencias? preferencias,
  RegistroDeErros? registro,
}) async {
  telaDeCelular(tester);
  final banco = (await tester.runAsync(() async {
    final banco = BancoDoApp(NativeDatabase.memory());
    final id = await RepositorioDeRepertorios(banco)
        .criar(nome: 'Italiana', descricao: '', cor: CorDoRepertorio.brancas);
    final arvores = RepositorioDaArvore(banco);
    for (final linha in [
      'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d4',
      'e4 e5 Nf3 Nc6 Bc4 Bc5 d3',
    ]) {
      await gravarLinha(arvores, id, linha);
    }
    return banco;
  }))!;
  await abrirAppDeTeste(
    tester,
    banco: banco,
    motor: motor,
    preferencias: preferencias,
    registro: registro,
  );
  await esperar(tester);
  await tester.tap(find.text('Italiana'));
  await esperar(tester);
  await tocar(tester, 'estudo-fim');
  await tocar(tester, 'ficha-5');
  return banco;
}

Future<void> _colar(WidgetTester tester, String texto) async {
  await tocar(tester, 'colar');
  await tester.enterText(chave('colar-campo'), texto);
  await tester.pump();
  await tocar(tester, 'colar-abrir');
}

Future<void> _voltar(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await esperar(tester);
}

void main() {
  testWidgets('Tabuleiro livre: ligar mostra a barra, as linhas e a seta azul; '
      'tocar numa linha joga; desligar tira tudo', (tester) async {
    final motor = MotorFalso(
      respostas: {
        chaveInicial: _daInicial,
        _e4: const [(-30, 'e7e5 g1f3')],
      },
    );
    final preferencias = Preferencias.emMemoria();
    final banco = await _abrirLivre(tester, motor, preferencias: preferencias);
    final antes = tester.getRect(chave('tabuleiro'));
    expect(find.byTooltip('Ligar o Stockfish'), findsOneWidget);
    expect(motor.pedidos, isEmpty);

    // Uma peça escolhida antes de ligar continua escolhida.
    final lado = antes.width / 8;
    await tester.tapAt(antes.topLeft + Offset(3.5 * lado, 6.5 * lado));
    await tester.pumpAndSettle();
    await tocar(tester, 'motor');
    expect(preferencias.motorLigado, isTrue);
    expect(motor.pedidos, [(chave: chaveInicial, linhas: 3, segundos: 15)]);
    expect(motor.usos, [UsoDoMotor.tabuleiro]);
    expect(_linhas(tester), [
      '+0.2 | 1. e4  e5 2. Nf3',
      '+0.1 | 1. d4  d5',
      '−0.1 | 1. g3  e5',
    ]);
    expect(_marcas(tester), [null, null, null]);
    expect(_andamento(tester), 'profundidade 22');
    expect(_setas(tester, corDaSetaDoMotor), {'e2e4'});
    expect(find.byTooltip('Desligar o Stockfish'), findsOneWidget);

    // A barra: 12 de largura, 2 até o tabuleiro, da mesma altura.
    final barra = tester.getRect(chave('motor-barra'));
    final tabuleiro = tester.getRect(chave('tabuleiro'));
    expect(tabuleiro.size, Size.square(antes.width - 14));
    expect((barra.left, barra.width), (antes.left, 12));
    expect(tabuleiro.left, closeTo(barra.right + 2, 0.01));
    expect((barra.top, barra.height), (tabuleiro.top, tabuleiro.height));
    expect(_barra(tester).parteBranca, closeTo(0.515, 0.001));
    expect(find.bySemanticsLabel('Avaliação do Stockfish: +0.2'), findsOne);
    expect(tester.getSize(chave('motor-linha-0')).height, 30);

    // A peça escolhida (d2) ainda vale: d4 é um toque só.
    final casa = tabuleiro.width / 8;
    await tester.tapAt(tabuleiro.topLeft + Offset(3.5 * casa, 4.5 * casa));
    await tester.pumpAndSettle();
    expect(find.text('1. d4'), findsOneWidget);
    await tocar(tester, 'estudo-inicio');

    await tocar(tester, 'motor-linha-0');
    expect(find.text('1. e4'), findsOneWidget);
    expect(motor.pedidos.last.chave, _e4);
    expect(_linhas(tester), ['−0.3 | 1… e5  2. Nf3']);
    expect(_setas(tester, corDaSetaDoMotor), {'e7e5'});

    // Virado, a parte branca fica em cima.
    await tocar(tester, 'estudo-virar');
    expect(_barra(tester).pretasEmbaixo, isTrue);
    expect(_tabuleiro(tester).orientation, Side.black);

    await tocar(tester, 'motor');
    expect(preferencias.motorLigado, isFalse);
    expect(motor.vezesDesligado, 1);
    expect(chave('motor-barra'), findsNothing);
    expect(find.text('STOCKFISH'), findsNothing);
    expect(_setas(tester, corDaSetaDoMotor), isEmpty);
    expect(tester.getRect(chave('tabuleiro')), antes);
    await fecharApp(tester, banco);
  });

  testWidgets('o resultado de outra posição não aparece nem joga; ao trocar, '
      'a barra e o espaço das linhas ficam; um resultado a cada 200 ms', (
    tester,
  ) async {
    final motor = MotorFalso(segurar: true);
    final banco = await _abrirLivre(tester, motor, preferencias: _ligado());
    expect(_andamento(tester), 'calculando…');
    expect(_barra(tester).parteBranca, 0.5);
    // Um pump entrega o resultado; o outro o desenha.
    motor.mandar(_daInicial);
    await tester.pump();
    await tester.pump();
    expect(_andamento(tester), 'calculando · profundidade 9');
    motor
      ..mandar(_daInicial, profundidade: 10)
      ..mandar(_daInicial, profundidade: 11);
    await tester.pump(const Duration(milliseconds: 100));
    expect(_andamento(tester), 'calculando · profundidade 9');
    await tester.pump(const Duration(milliseconds: 110));
    expect(_andamento(tester), 'calculando · profundidade 11');

    // Dois toques na mesma linha, antes de a tela trocar: um lance só.
    final fimDoBloco = tester.getRect(find.text('STOCKFISH')).bottom;
    final barra = _barra(tester).parteBranca;
    await tester.tap(chave('motor-linha-0'));
    await tester.tap(chave('motor-linha-0'));
    await tester.pump();
    expect(find.text('1. e4'), findsOneWidget);
    expect(chave('ficha-1'), findsNothing);
    expect(_linhas(tester), isEmpty);
    expect(_barra(tester).parteBranca, barra);
    expect(_andamento(tester), 'calculando…');
    expect(motor.abertos, hasLength(1));

    motor.mandar(_daInicial, chave: chaveInicial, terminou: true);
    await tester.pumpAndSettle();
    expect(_linhas(tester), isEmpty);
    expect(_setas(tester, corDaSetaDoMotor), isEmpty);
    // As fichas entraram no lugar do ícone sozinho: o bloco não pula.
    expect(
      tester.getRect(find.text('STOCKFISH')).bottom,
      closeTo(fimDoBloco, 0.5),
    );
    await fecharApp(tester, banco);
    expect(motor.abertos, isEmpty);
  });

  testWidgets('FEN colado: peças demais não chegam ao motor; contadores '
      'enormes chegam como "0 1"; mate e empate não têm o que calcular', (
    tester,
  ) async {
    final processos = <ProcessoFalso>[];
    final servico = ServicoDoMotor(
      abrir: ({required aoLer, required aoMorrer}) async {
        processos.add(ProcessoFalso(aoLer: aoLer, aoMorrer: aoMorrer));
        return processos.last;
      },
    );
    final registro = RegistroDeErros.emMemoria();
    final banco = await _abrirLivre(tester, servico, preferencias: _ligado());
    List<String> posicoes() => [
      for (final c in processos.single.tirarComandos())
        if (c.startsWith('position')) c,
    ];
    expect(posicoes(), ['position fen $chaveInicial 0 1']);

    await _colar(
      tester,
      'rnbqkbnr/pppppppp/8/8/8/QQQQQQQQ/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
    );
    expect(find.text('O Stockfish não analisa esta posição.'), findsOneWidget);
    expect(chave('motor-tentar'), findsNothing);
    expect(_barra(tester).parteBranca, 0.5);
    processos.single.aoLer('bestmove e2e4');
    await esperar(tester);
    expect(posicoes(), isEmpty);

    // O dartchess aceita até 4 algarismos.
    await _colar(tester, '$_bc5 200 9999');
    expect(posicoes(), ['position fen $_bc5 0 1']);
    processos.single
      ..aoLer('info depth 9 multipv 1 score cp 16 pv d2d3 g8f6')
      ..aoLer('info depth 9 multipv 2 score cp 16 pv e1g1')
      ..aoLer('info depth 9 multipv 3 score cp 13 pv c2c3');
    await tester.pump();
    await tester.pump();
    expect(_linhas(tester).first, '+0.2 | 9999. d3  Nf6');

    await _colar(
      tester,
      'rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq - 1 3',
    );
    expect(find.text('Xeque-mate. Não há o que calcular.'), findsOneWidget);
    expect(_barra(tester).parteBranca, 0);
    await _colar(tester, '7k/5Q2/6K1/8/8/8/8/8 b - - 0 1');
    expect(find.text('Empate. Não há o que calcular.'), findsOneWidget);
    expect(_barra(tester).parteBranca, 0.5);

    expect(registro.erros, isEmpty);
    await fecharApp(tester, banco);
    await servico.fechar();
  });

  testWidgets('estudo: ✓, + e ✓; a seta azul no lugar da verde; tocar em + '
      'grava uma vez, e DESFAZER tira', (tester) async {
    final motor = MotorFalso(respostas: {_bc5: _italiana});
    final banco = await _abrirItaliana(tester, motor, preferencias: _ligado());
    expect(_linhas(tester), [
      '+0.2 | 4. d3  Nf6 5. c3',
      '+0.2 | 4. O-O  Nf6',
      '+0.1 | 4. c3  Nf6',
    ]);
    expect(_marcas(tester), [
      Icons.check,
      Icons.add_circle_outline,
      Icons.check,
    ]);
    expect(_setas(tester, corDaSetaDoMotor), {'d2d3'});
    expect(_setas(tester, corDasSetas), {'c2c3'});
    // Fichas, bloco do motor e lances guardados, nessa ordem.
    expect(
      tester.getTopLeft(find.text('STOCKFISH')).dy,
      lessThan(tester.getTopLeft(find.text('LANCES GUARDADOS')).dy),
    );

    await tester.tap(chave('motor-linha-1'));
    await tester.tap(chave('motor-linha-1'));
    await esperar(tester);
    expect(find.text('4. O-O entrou no repertório'), findsOneWidget);
    expect(find.text('4. O-O'), findsOneWidget);
    Future<int> roques() async => (await tester.runAsync(
      () async => (await banco.select(banco.lances).get())
          .where((l) => l.san == 'O-O')
          .length,
    ))!;
    expect(await roques(), 1);
    await tester.tap(find.text('DESFAZER'));
    await esperar(tester);
    expect(await roques(), 0);
    expect(_marcas(tester)[1], Icons.add_circle_outline);

    // O guardado só anda.
    await tocar(tester, 'motor-linha-0');
    expect(find.text('4. d3'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('estudo: o lance que repete uma posição não tem marca, e tocar '
      'mostra o aviso', (tester) async {
    // 1. Nf3 Nf6 2. Ng1: Ng8 volta à inicial.
    final ng1 = chaveDepoisDe('Nf3 Nf6 Ng1');
    final motor = MotorFalso(
      respostas: {
        ng1: const [(0, 'f6g8 g1f3'), (20, 'e7e5')],
      },
    );
    telaDeCelular(tester);
    final banco = (await tester.runAsync(() async {
      final banco = BancoDoApp(NativeDatabase.memory());
      final id = await RepositorioDeRepertorios(banco)
          .criar(nome: 'Vai e volta', descricao: '', cor: .brancas);
      await gravarLinha(RepositorioDaArvore(banco), id, 'Nf3 Nf6 Ng1 d5');
      return banco;
    }))!;
    await abrirAppDeTeste(
      tester,
      banco: banco,
      motor: motor,
      preferencias: _ligado(),
    );
    await esperar(tester);
    await tester.tap(find.text('Vai e volta'));
    await esperar(tester);
    await tocar(tester, 'estudo-fim');
    await tocar(tester, 'estudo-voltar');
    expect(_linhas(tester), ['0.0 | 2… Ng8  3. Nf3', '+0.2 | 2… e5']);
    expect(_marcas(tester), [null, Icons.add_circle_outline]);
    await tocar(tester, 'motor-linha-0');
    expect(find.byType(SnackBar), findsOneWidget);
    expect(chave('ficha-3'), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('para com outra aba, uma tela por cima ou o app em segundo '
      'plano, e volta a analisar; um diálogo não o para', (tester) async {
    final motor = MotorFalso(segurar: true);
    final banco = await _abrirItaliana(tester, motor, preferencias: _ligado());
    expect(motor.abertos.single.$1, _bc5);

    // Diálogo e menu.
    var pedidos = motor.pedidos.length;
    await tocar(tester, 'comentar');
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(motor.abertos, hasLength(1));
    await tester.tap(find.text('Cancelar'));
    await esperar(tester);
    expect(motor.pedidos, hasLength(pedidos));

    // O treino por cima.
    await tocar(tester, 'treinar');
    await tocar(tester, 'treinar-tudo');
    expect(chave('treino-tabuleiro'), findsOneWidget);
    expect(motor.abertos, isEmpty);
    await _voltar(tester);
    if (chave('treino-tabuleiro').evaluate().isNotEmpty) await _voltar(tester);
    expect(motor.abertos.single.$1, _bc5);
    expect(motor.pedidos, hasLength(++pedidos));

    // O app em segundo plano; inativo (a cortina de avisos) não para.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(motor.abertos, hasLength(1));
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(motor.abertos, isEmpty);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await esperar(tester);
    expect(motor.abertos.single.$1, _bc5);

    // As abas: só a do Tabuleiro livre analisa.
    await _voltar(tester);
    expect(motor.abertos, isEmpty);
    await tocar(tester, 'aba-tabuleiro-livre');
    expect(motor.abertos.single.$1, chaveInicial);
    await tocar(tester, 'aba-meus-treinos');
    expect(motor.abertos, isEmpty);
    await fecharApp(tester, banco);
  });

  testWidgets(
    'modo plano: como desligado, com o ícone apagado; volta ao sair',
    (tester) async {
      final motor = MotorFalso(respostas: {_bc5: _italiana});
      final banco = await _abrirItaliana(
        tester,
        motor,
        preferencias: _ligado(),
      );
      // Um plano sai de uma posição em que o adversário joga: depois de 4. d3.
      await tocar(tester, 'motor-linha-0');
      final pedidos = motor.pedidos.length;
      await tester.ensureVisible(chave('anotar-plano'));
      await tocar(tester, 'anotar-plano');
      expect(find.text('STOCKFISH'), findsNothing);
      expect(chave('motor-barra'), findsNothing);
      expect(_setas(tester, corDaSetaDoMotor), isEmpty);
      expect(tester.widget<IconButton>(chave('motor')).onPressed, isNull);
      expect(motor.pedidos, hasLength(pedidos));
      expect(motor.abertos, isEmpty);
      await _voltar(tester);
      expect(find.text('STOCKFISH'), findsOneWidget);
      expect(motor.pedidos, hasLength(pedidos + 1));
      await fecharApp(tester, banco);
    },
  );

  testWidgets('falha: a mensagem, "Tentar de novo" e o erro na área Stockfish '
      'do Diagnóstico; tentar de novo mostra as linhas', (tester) async {
    final motor = MotorFalso(respostas: {_bc5: _italiana}, falhar: true);
    final registro = RegistroDeErros.emMemoria();
    final doTeste = FlutterError.onError;
    FlutterError.onError = (_) {}; // erro-ignorado: o teste provoca a falha
    final desinstalar = instalarCapturadorDeErros(registro);
    final BancoDoApp banco;
    try {
      banco = await _abrirItaliana(
        tester,
        motor,
        preferencias: _ligado(),
        registro: registro,
      );
    } finally {
      desinstalar();
      FlutterError.onError = doTeste;
    }
    expect(find.text('O Stockfish não respondeu.'), findsOneWidget);
    expect(_linhas(tester), isEmpty);
    final erro = registro.erros[AreaDoDiagnostico.stockfish]!;
    expect(erro.acao, AcaoDoApp.analisarPosicao);
    expect(erro.mensagem, 'motor_nao_abriu');
    expect(registro.quantidade, 1);

    final topo = tester.getTopLeft(find.text('LANCES GUARDADOS')).dy;
    motor.falhar = false;
    await tocar(tester, 'motor-tentar');
    expect(find.text('O Stockfish não respondeu.'), findsNothing);
    expect(_linhas(tester), hasLength(3));
    expect(tester.getTopLeft(find.text('LANCES GUARDADOS')).dy, topo);
    await fecharApp(tester, banco);
  });

  testWidgets('Configurações: tempo e linhas, acima de Ajuda; valem ao voltar '
      'para a tela com o motor ligado', (tester) async {
    final motor = MotorFalso(respostas: {chaveInicial: _daInicial});
    final preferencias = _ligado();
    final banco = await _abrirLivre(tester, motor, preferencias: preferencias);
    // As seções de cima ocupam a tela padrão dos testes.
    tester.view.physicalSize = const Size(2400, 3600);
    addTearDown(tester.view.reset);
    await tocar(tester, 'aba-configuracoes');
    expect(
      tester.getTopLeft(chave('motor-tempo')).dy,
      lessThan(tester.getTopLeft(find.text('Ajuda')).dy),
    );
    await tester.tap(find.text('5 s'));
    await tester.tap(
      find.descendant(of: chave('motor-linhas'), matching: find.text('2')),
    );
    await esperar(tester);
    expect(preferencias.tempoDoMotor.segundos, 5);
    expect(preferencias.linhasDoMotor, 2);
    await tocar(tester, 'aba-tabuleiro-livre');
    expect(motor.pedidos.last, (chave: chaveInicial, linhas: 2, segundos: 5));
    expect(_linhas(tester), hasLength(2));
    await fecharApp(tester, banco);
  });

  testWidgets('360 × 640 com a fonte a 1,3, e a tela deitada: nada estoura', (
    tester,
  ) async {
    final motor = MotorFalso(
      respostas: {
        chaveInicial: _daInicial,
        _bc5: const [
          (-1234, 'd2d3 g8f6 c2c3 e8g8 e1g1 d7d6 f1e1 a7a6 a2a4'),
          ..._italiana,
        ],
      },
    );
    final banco = await _abrirItaliana(tester, motor, preferencias: _ligado());
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await esperar(tester);
    expect(tester.takeException(), isNull);
    expect(chave('motor-linha-0'), findsOneWidget);
    await _voltar(tester);
    await tocar(tester, 'aba-configuracoes');
    await tester.ensureVisible(chave('motor-linhas'));
    await esperar(tester);
    expect(tester.takeException(), isNull);
    // As opções numa linha só: nenhuma quebra.
    for (final texto in ['15 s', '30 s', '3', '5']) {
      final opcao = find.descendant(
        of: find.byType(TelaConfiguracoes),
        matching: find.text(texto),
      );
      expect(tester.getSize(opcao).height, lessThan(30), reason: texto);
    }

    // Deitada: a barra acompanha o tabuleiro, e os dois ficam centrados.
    tester.view.physicalSize = const Size(900, 420);
    await tocar(tester, 'aba-tabuleiro-livre');
    expect(tester.takeException(), isNull);
    final barra = tester.getRect(chave('motor-barra'));
    final tabuleiro = tester.getRect(chave('tabuleiro'));
    expect(barra.height, tabuleiro.height);
    expect((barra.left + tabuleiro.right) / 2, closeTo(450, 0.5));
    await fecharApp(tester, banco);
  });

  testWidgets('dois estudos, um por cima do outro: só o da frente analisa', (
    tester,
  ) async {
    final motor = MotorFalso(segurar: true);
    final banco = await _abrirItaliana(tester, motor, preferencias: _ligado());
    expect(await idDe(tester, banco, 'd3'), isPositive);
    final navegador = tester.state<NavigatorState>(find.byType(Navigator));
    final deBaixo = tester.widget(
      find.byWidgetPredicate((w) => '${w.runtimeType}' == 'TelaDoEstudo'),
    );
    await tester.runAsync(() async {});
    final rota = navegador.push(
      MaterialPageRoute<void>(
        builder: (_) => KeyedSubtree(key: UniqueKey(), child: deBaixo),
      ),
    );
    await esperar(tester);
    // O de cima abre na inicial; o de baixo parou em 3… Bc5.
    expect(motor.abertos.single.$1, chaveInicial);
    navegador.pop();
    await rota;
    await esperar(tester);
    expect(motor.abertos.single.$1, _bc5);
    await fecharApp(tester, banco);
  });
}
