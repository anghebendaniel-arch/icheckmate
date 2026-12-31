// Cenários do Stockfish nas telas (E01, E02, E05): capturas 70 a 75 (as duas
// últimas no treino, E01b), com um motor falso de números fixos, e
// motor_de_verdade, com o nativo. Chamados pelo
// main() de cenarios_test.dart. Do Android, usam o toque e a captura; nada é
// digitado. Nenhum depende da profundidade a que o motor chega.
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/processo_do_stockfish.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/escolhas_do_motor.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/motor_barra.dart';
import 'package:material_ui/material_ui.dart';

import '../test/apoio/arvore_de_teste.dart';
import '../test/apoio/motor_falso.dart';
import 'apoio_dos_cenarios.dart';

final _figado = chaveDepoisDe('e4 e5 Nf3 Nc6 Bc4 Nf6 Ng5 d5 exd5 Nxd5');
const _doFigado = <RespostaDoMotor>[
  (107, 'g5f7 e8f7 d1f3 f7e6 b1c3 c6b4 e1g1'),
  (98, 'd2d4 c6d4 c2c3 b7b5 c4d3 h7h6 g5f7'),
  (-15, 'd2d3 f7f6 b1c3 f8b4 g5e4 c8e6 e1g1'),
  (-33, 'e1g1 f7f6'),
  (-70, 'd1f3 d8g5'),
];

final _bc5 = chaveDepoisDe('e4 e5 Nf3 Nc6 Bc4 Bc5');
const _daItaliana = <RespostaDoMotor>[
  (16, 'd2d3 g8f6 c2c3 e8g8 e1g1'),
  (16, 'e1g1 g8f6 d2d3 d7d6 c2c3'),
  (13, 'c2c3 g8f6 d2d3 a7a6 e1g1'),
];

final _d4 = chaveDepoisDe('e4 c6 d4');
const _doD4 = <RespostaDoMotor>[
  (40, 'd7d5 e4e5 c8f5 h2h4 h7h5 c2c4 e7e6'),
  (70, 'g7g6 c2c4 d7d6 b1c3 g8f6 g1f3 f8g7'),
  (80, 'd7d6 b1c3 g7g6 a2a4 f8g7 f2f4 a7a5'),
];

final _exf6 = chaveDepoisDe('e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ exf6');
const _doExf6 = <RespostaDoMotor>[
  (20, 'c2c3 f8d6 f1d3 e8g8 d1c2 f8e8 g1e2'),
  (18, 'f1c4 d8e7 d1e2 c8e6'),
  (15, 'g1f3 f8d6 f1e2 e8g8 e1g1'),
];

/// O texto da linha [i] do motor: a avaliação e os lances.
String linhaDoMotorNaTela(WidgetTester tester, int i) => [
  for (final texto in tester.widgetList<Text>(
    find.descendant(of: chave('motor-linha-$i'), matching: find.byType(Text)),
  ))
    texto.data ?? texto.textSpan!.toPlainText(),
].join(' ');

IconData? _marca(WidgetTester tester, int i) => tester
    .widgetList<Icon>(
      find.descendant(of: chave('motor-linha-$i'), matching: find.byType(Icon)),
    )
    .firstOrNull
    ?.icon;

/// As setas do motor que estão no tabuleiro.
int _setasDoMotor(WidgetTester tester, String tabuleiro) => tester
    .widget<Chessboard>(chave(tabuleiro))
    .shapes
    .whereType<Arrow>()
    .where((s) => s.color == corDaSetaDoMotor)
    .length;

/// O estudo da Italiana (o do cenário 13), em 3… Bc5.
Future<(AppDoCenario, int)> _abrirItaliana(
  WidgetTester tester,
  MotorDeAnalise motor, {
  RegistroDeErros? registro,
}) async {
  final app = await abrirApp(tester, motor: motor, registro: registro);
  final id = await criarComArvore(
    app,
    'Italiana',
    'Giuoco Piano com c3 e d3',
    CorDoRepertorio.brancas,
    ['e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d4', 'e4 e5 Nf3 Nc6 Bc4 Bc5 d3'],
  );
  await esperar(tester, chave('cartao-$id'));
  await tester.tap(chave('cartao-$id'));
  await esperar(tester, chave('estudo-fim'));
  await tocar(tester, 'estudo-fim');
  await esperar(tester, chave('ficha-8'));
  await tocar(tester, 'ficha-5');
  await esperarTexto(tester, 'estudo-nome-2', 'Giuoco Piano');
  return (app, id);
}

/// Espera [pronto] por até 60 s, com quadros mas sem pumpAndSettle: com o motor
/// de verdade, os números não param.
Future<void> ate(
  WidgetTester tester,
  String oQue,
  bool Function() pronto,
) async {
  final limite = DateTime.now().add(const Duration(seconds: 60));
  while (!pronto()) {
    if (DateTime.now().isAfter(limite)) fail('60 s sem $oQue');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
}

void cenariosDoMotor() {
  testWidgets('70-livre-motor e 73-livre-cinco-linhas', (tester) async {
    // CT-105 e CT-108.
    await abrirApp(tester, motor: MotorFalso(respostas: {_figado: _doFigado}));
    await abrirTabuleiroLivre(tester);
    for (final (de, para) in [
      ('e2', 'e4'),
      ('e7', 'e5'),
      ('g1', 'f3'),
      ('b8', 'c6'),
      ('f1', 'c4'),
      ('g8', 'f6'),
      ('f3', 'g5'),
      ('d7', 'd5'),
      ('e4', 'd5'),
      ('f6', 'd5'),
    ]) {
      await jogar(tester, de, para);
    }
    expect(fichas(tester).last, 'Nxd5');
    await tocar(tester, 'motor');
    await esperar(tester, chave('motor-linha-2'));
    expect(
      linhaDoMotorNaTela(tester, 0),
      '+1.1 6. Nxf7  Kxf7 7. Qf3+ Ke6 8. Nc3 Nb4 9. O-O',
    );
    expect(
      linhaDoMotorNaTela(tester, 1),
      '+1.0 6. d4  Nxd4 7. c3 b5 8. Bd3 h6 9. Nxf7',
    );
    expect(
      linhaDoMotorNaTela(tester, 2),
      '−0.1 6. d3  f6 7. Nc3 Bb4 8. Ne4 Be6 9. O-O',
    );
    expect(chave('motor-linha-3'), findsNothing);
    expect(textoDe(tester, 'motor-andamento'), 'profundidade 22');
    expect(_setasDoMotor(tester, 'tabuleiro'), 1);
    final barra = tester.getRect(chave('motor-barra'));
    final tabuleiro = tester.getRect(chave('tabuleiro'));
    expect(barra.height, tabuleiro.height);
    expect(tabuleiro.left - barra.right, closeTo(2, 0.1));
    await capturar(tester, '70-livre-motor');

    await tocar(tester, 'aba-configuracoes');
    await tester.ensureVisible(chave('motor-linhas'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: chave('motor-linhas'), matching: find.text('5')),
    );
    await tester.pumpAndSettle();
    await abrirTabuleiroLivre(tester);
    await esperar(tester, chave('motor-linha-4'));
    expect(linhaDoMotorNaTela(tester, 3), startsWith('−0.3 6. O-O'));
    expect(linhaDoMotorNaTela(tester, 4), startsWith('−0.7 6. Qf3'));
    await capturar(tester, '73-livre-cinco-linhas');
  });

  testWidgets('71-estudo-motor', (tester) async {
    // CT-106; depois da captura, CT-107.
    final (app, id) = await _abrirItaliana(
      tester,
      MotorFalso(respostas: {_bc5: _daItaliana}),
    );
    await tocar(tester, 'motor');
    await esperar(tester, chave('motor-linha-2'));
    expect(linhaDoMotorNaTela(tester, 0), startsWith('+0.2 4. d3'));
    expect(linhaDoMotorNaTela(tester, 1), startsWith('+0.2 4. O-O'));
    expect(linhaDoMotorNaTela(tester, 2), startsWith('+0.1 4. c3'));
    expect(_marca(tester, 0), Icons.check);
    expect(_marca(tester, 1), Icons.add_circle_outline);
    expect(_marca(tester, 2), Icons.check);
    expect(_setasDoMotor(tester, 'estudo-tabuleiro'), 1);
    await capturar(tester, '71-estudo-motor');

    await tocar(tester, 'motor-linha-1');
    await esperar(tester, find.text('4. O-O entrou no repertório'));
    expect(fichas(tester).last, '4. O-O');
    await tester.tap(find.text('DESFAZER'));
    await esperarSumir(tester, find.text('4. O-O'));
    await esperar(tester, chave('motor-linha-1'));
    expect(fichas(tester).last, 'Bc5');
    expect(_marca(tester, 1), Icons.add_circle_outline);
    final arvore = await app.arvores.observarArvore(id).first;
    expect(arvore.lances.where((l) => l.san == 'O-O'), isEmpty);
  });

  testWidgets('72-motor-falhou-escuro', (tester) async {
    // CT-109. O erro relatado reprovaria o cenário: o tratador do teste fica de
    // lado só enquanto o motor falha (como no 23).
    temaEscuro(tester);
    final registro = RegistroDeErros.emMemoria();
    final motor = MotorFalso(respostas: {_bc5: _daItaliana}, falhar: true);
    await _abrirItaliana(tester, motor, registro: registro);
    final doTeste = FlutterError.onError;
    FlutterError.onError = (_) {};
    final desinstalar = instalarCapturadorDeErros(registro);
    try {
      await tocar(tester, 'motor');
      await esperar(tester, find.text('O Stockfish não respondeu.'));
    } finally {
      desinstalar();
      FlutterError.onError = doTeste;
    }
    expect(
      registro.erros[AreaDoDiagnostico.stockfish]?.acao,
      AcaoDoApp.analisarPosicao,
    );
    expect(chave('motor-linha-0'), findsNothing);
    await capturar(tester, '72-motor-falhou-escuro');

    motor.falhar = false;
    await tocar(tester, 'motor-tentar');
    await esperar(tester, chave('motor-linha-2'));
    expect(find.text('O Stockfish não respondeu.'), findsNothing);
  });

  testWidgets('74-treino-motor-escuro e 75-treino-motor-comentario-escuro', (
    tester,
  ) async {
    // CT-113 e CT-114. O treino anda por esperas próprias: depois de cada
    // lance, espere o texto que só o próximo estado tem.
    temaEscuro(tester);
    final app = await abrirApp(
      tester,
      motor: MotorFalso(respostas: {_d4: _doD4, _exf6: _doExf6}),
    );
    await criarCaroKann(app);
    await esperar(tester, find.text('Caro-Kann'));
    await tester.tap(find.text('Caro-Kann'));
    await esperar(tester, find.text('1. e4'));
    await treinar(tester, 'treinar-tudo');
    await aparecer(tester, 'As brancas jogaram 1. e4.');
    await jogarNoTreino(tester, 'c7c6', 'As brancas jogaram 2. d4.');
    void placar(String certos, String aRever) => expect(
      (textoDe(tester, 'treino-certos'), textoDe(tester, 'treino-a-rever')),
      (certos, aRever),
    );
    placar('1', '0');
    expect(chave('motor-barra'), findsNothing);

    await tocar(tester, 'motor');
    await esperar(tester, chave('motor-linha-2'));
    expect(linhaDoMotorNaTela(tester, 0), startsWith('+0.4 2… d5'));
    expect(linhaDoMotorNaTela(tester, 1), startsWith('+0.7 2… g6'));
    expect(linhaDoMotorNaTela(tester, 2), startsWith('+0.8 2… d6'));
    expect(
      find.text(
        'Com o motor aberto, este lance conta como “com dica”. Qual é o seu '
        'lance?',
      ),
      findsOneWidget,
    );
    placar('1', '1');
    expect(
      tester.widget<Chessboard>(chave('treino-tabuleiro')).shapes,
      isEmpty,
    );
    await capturar(tester, '74-treino-motor-escuro');

    await jogarNoTreino(tester, 'd7d5', 'As brancas jogaram 3. Nc3.');
    expect(chave('motor-barra'), findsNothing);
    expect(chave('motor-linha-0'), findsNothing);
    await jogarNoTreino(tester, 'd5e4', 'As brancas jogaram 4. Nxe4.');
    await jogarNoTreino(tester, 'g8f6', 'As brancas jogaram 5. Nxf6+.');
    await jogarNoTreino(tester, 'e7f6', 'Seguir');
    await tocar(tester, 'motor');
    await esperar(tester, chave('motor-linha-2'));
    expect(linhaDoMotorNaTela(tester, 0), startsWith('+0.2 6. c3'));
    expect(find.text(comentarioDoExf6), findsOneWidget);
    placar('4', '1');
    await capturar(tester, '75-treino-motor-comentario-escuro');

    await tocar(tester, 'treino-seguir');
    await aparecer(tester, 'As brancas jogaram 6. c3.');
    expect(chave('motor-barra'), findsNothing);
    await tocar(tester, 'treino-fechar');
    await esperar(tester, chave('fim-dica'));
    expect(textoDe(tester, 'fim-dica'), '1');
  });

  testWidgets('motor_de_verdade', (tester) async {
    // CT-110: a biblioteca nativa do sabor light carrega no Android, e o motor
    // calcula pelas telas. O capturador anota o erro e o repassa: um erro
    // reprova o cenário.
    final registro = RegistroDeErros.emMemoria();
    final desinstalar = instalarCapturadorDeErros(registro);
    var abertos = 0;
    var fechados = 0;
    final servico = ServicoDoMotor(
      abrir: ({required aoLer, required aoMorrer}) async {
        final processo = await abrirStockfish(aoLer: aoLer, aoMorrer: aoMorrer);
        abertos++;
        return ProcessoVigiado(processo, () => fechados++);
      },
    );
    bool calculou() =>
        chave('motor-linha-0').evaluate().isNotEmpty &&
        textoDe(tester, 'motor-andamento').startsWith('profundidade ');
    try {
      await abrirApp(
        tester,
        motor: servico,
        registro: registro,
        preferencias: Preferencias.emMemoria()
          ..tempoDoMotor = TempoDeAnalise.cinco,
      );
      await abrirTabuleiroLivre(tester);
      await tester.tap(chave('motor'));
      await ate(
        tester,
        'a 1ª linha',
        () => chave('motor-linha-0').evaluate().isNotEmpty,
      );
      await ate(tester, 'o fim do cálculo', calculou);
      expect(chave('motor-linha-2'), findsOneWidget);

      for (final casa in ['e2', 'e4']) {
        await tester.tapAt(centroDaCasa(tester, casa));
        await tester.pump();
      }
      await ate(tester, 'o lance', () => fichas(tester).length == 1);
      // As linhas novas podem já ter chegado: só elas começam por "1… ".
      await ate(
        tester,
        'o fim do cálculo depois de 1. e4',
        () => calculou() && linhaDoMotorNaTela(tester, 0).contains(' 1… '),
      );

      await tester.tap(chave('motor'));
      await ate(tester, 'o motor fechado', () => fechados == 1);
      expect(chave('motor-barra'), findsNothing);
      expect(abertos, 1);
      expect(registro.erros, isEmpty);
    } finally {
      desinstalar();
      await servico.fechar();
    }
  });
}

/// O processo de verdade, avisando quando termina de fechar.
class ProcessoVigiado implements ProcessoDoMotor {
  ProcessoVigiado(this._processo, this._aoFechar);

  final ProcessoDoMotor _processo;
  final VoidCallback _aoFechar;

  @override
  void escrever(String comando) => _processo.escrever(comando);

  @override
  Future<void> fechar() async {
    await _processo.fechar();
    _aoFechar();
  }

  @override
  bool get saiu => _processo.saiu;
}
