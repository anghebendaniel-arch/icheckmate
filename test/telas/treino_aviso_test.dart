// O lance fora do repertório no treino (T22): a peça vai, leva o ✗ e volta; a
// avaliação embaixo da mensagem, "Rever no fim" e o motor que ela usa; e o que
// cabe na tela. As marcas sem tela: lances_para_rever_test.dart.
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart' show chaveInicial;
import 'package:icheckmate/dominio/erro_do_motor.dart';
import 'package:icheckmate/dominio/saida_do_motor.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/montagem_etiquetas.dart';
import 'package:icheckmate/telas/motor_bloco.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/arvore_de_teste.dart';
import '../apoio/caro_kann_do_treino.dart';
import '../apoio/motor_falso.dart';
import '../apoio/roboto.dart';
import '../apoio/tela_do_treino_de_teste.dart';

const _antes = 'e4 c6 d4 d5 Nc3 dxe4 Nxe4';
final _aPergunta = chaveDepoisDe(_antes);
final _bf5 = chaveDepoisDe('$_antes Bf5');
final _e5 = chaveDepoisDe('$_antes e5');

/// 4… Bf5 também é bom; 4… e5 perde 1 peão.
Map<String, List<RespostaDoMotor>> get _respostas => {
  _aPergunta: const [(30, 'g8f6 e4f6 e7f6')],
  _bf5: const [(40, 'e4g3 f5g6')],
  _e5: const [(130, 'd4e5 d8d1')],
};

const _naoEsta = 'não está neste repertório. Tente de novo.';

/// Aberto na pergunta do 4… Nf6.
Future<TreinoDeTeste> _abrir(
  WidgetTester tester, {
  MotorFalso? motor,
  Size tamanho = const Size(411, 850),
  double fonte = 1,
  String? familia,
}) async {
  final t = TreinoDeTeste(tester, caroKannDoTreino())
    ..motor = motor ?? MotorFalso(respostas: _respostas);
  await t.abrir(tamanho: tamanho, fonte: fonte, familia: familia);
  await t.passar(200);
  await t.jogarTodos(['c7c6', 'd7d5', 'd5e4']);
  return t;
}

Future<void> _fechar(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox.shrink());

/// As peças do tabuleiro depois de [chave].
String _pecas(String chave) => chave.split(' ').first;

/// Os textos embaixo da mensagem, da esquerda para a direita.
List<String> _aviso(WidgetTester tester) => [
  for (final t in tester.widgetList<Text>(
    find.descendant(of: chave('treino-avaliacao'), matching: find.byType(Text)),
  ))
    t.data ?? t.textSpan!.toPlainText(),
];

Future<void> _segundoPlano(WidgetTester tester, {required bool vai}) async {
  for (final estado
      in vai
          ? [AppLifecycleState.inactive, AppLifecycleState.hidden]
          : [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
    tester.binding.handleAppLifecycleStateChanged(estado);
  }
  await tester.pump();
}

void main() {
  group('a peça vai, leva o ✗ e volta', () {
    for (final (velocidade, espera) in [
      (VelocidadeDoTreino.umaVez, 1500),
      (VelocidadeDoTreino.duasVezes, 1000),
      (VelocidadeDoTreino.tresVezes, 700),
    ]) {
      testWidgets('${velocidade.texto}: tocada, a espera conta depois do '
          'movimento; arrastada, na hora', (tester) async {
        final t = await _abrir(tester);
        t.preferencias.velocidade = velocidade;
        final placar = t.placar;
        final fichas = find.byWidgetPredicate(
          (w) => w.key.toString().contains('ficha-'),
        );
        final antes = fichas.evaluate().length;

        void fora() {
          expect(t.pecas, _pecas(_bf5));
          expect(t.quemMove, PlayerSide.none);
          expect(t.tabuleiro.annotations.keys, [Square.f5]);
          expect(t.tabuleiro.annotations.values.single.symbol, '✗');
          expect(t.mensagem, '4… Bf5 $_naoEsta');
        }

        void naPergunta() {
          expect(t.pecas, _pecas(_aPergunta));
          expect(t.quemMove, PlayerSide.black);
          expect(t.tabuleiro.annotations, isEmpty);
          expect(t.mensagem, '4… Bf5 $_naoEsta', reason: 'a mensagem fica');
        }

        await t.jogar('c8f5');
        fora();
        expect(
          t.tabuleiro.settings.animationDuration,
          velocidade.animacao,
          reason: 'desliza',
        );
        expect(fichas.evaluate().length, antes);
        final ida = velocidade.animacao.inMilliseconds;
        await t.passar(ida + espera - 10);
        fora();
        // Enquanto está fora, não aceita lance.
        await t.tocarNasCasas('g8f6');
        fora();
        await t.passar(10);
        naPergunta();
        await tester.pumpAndSettle();
        final depois = placar.replaceFirst('| 3 | 0 |', '| 3 | 1 |');
        expect(t.placar, depois);

        // Arrastada: já está na casa.
        final dedo = await tester.startGesture(t.casa('c8'));
        await tester.pump();
        await dedo.moveTo(t.casa('e6'));
        await tester.pump();
        await dedo.moveTo(t.casa('f5'));
        await tester.pump();
        await dedo.up();
        await tester.pump();
        fora();
        await t.passar(espera - 10);
        fora();
        await t.passar(10);
        naPergunta();
        expect(t.placar, depois, reason: 'uma pergunta, um erro');
        await tester.pumpAndSettle();
        await t.jogar('g8f6');
        expect(t.tabuleiro.annotations.values.single.symbol, '✓');
        await _fechar(tester);
      });
    }

    testWidgets('captura: a posição inteira volta', (tester) async {
      final t = TreinoDeTeste(tester, caroKannDoTreino());
      await t.abrir();
      await t.passar(200);
      await t.jogarTodos(['c7c6']);
      final volta = t.pecas;
      await t.jogarTodos(['d7d5']);
      await t.jogar('d5e4');
      await t.passar(600);
      // 4… Qxd4 leva o peão.
      final antes = t.pecas;
      expect(antes, isNot(volta));
      await t.jogar('d8d4');
      expect(t.pecas, _pecas(chaveDepoisDe('$_antes Qxd4')));
      expect('p'.allMatches(t.pecas).length, 7);
      await t.esperarAPeca();
      expect(t.pecas, antes);
      await _fechar(tester);
    });

    testWidgets('"Dica", o motor, ↺ e ✕ a trazem na hora e fazem o deles; '
        '"Rever no fim" e a velocidade não mexem nela', (tester) async {
      final t = await _abrir(tester);
      await t.jogar('c8f5');
      await t.passar(100);
      await t.tocar('treino-velocidade');
      await t.tocar('treino-marcar');
      expect(t.pecas, _pecas(_bf5));
      expect(find.text('Marcado'), findsOneWidget);

      await t.tocar('treino-dica');
      expect(t.pecas, _pecas(_aPergunta));
      expect(t.mensagem, 'Dica: mexa a peça marcada.');
      expect(t.quemMove, PlayerSide.black);
      expect(chave('treino-avaliacao'), findsNothing);

      await t.jogar('c8f5');
      await t.tocar('motor');
      expect(t.pecas, _pecas(_aPergunta));
      expect(chave('motor-barra'), findsOneWidget);
      await t.tocar('motor');

      await t.jogar('c8f5');
      await t.tocar('treino-rever-linha');
      expect(t.pecas, _pecas(chaveInicial));
      expect(t.mensagem, '4… Bf5 $_naoEsta');
      expect(chave('treino-avaliacao'), findsOneWidget);
      expect(t.ligado('treino-marcar'), isFalse);
      await t.passar(100);
      await t.tocar('treino-rever-linha');
      expect(t.pecas, _pecas(_aPergunta));
      expect(t.tabuleiro.annotations, isEmpty);
      expect(t.ligado('treino-marcar'), isTrue);

      await t.jogar('c8f5');
      await t.tocar('treino-fechar');
      expect(t.texto('fim-titulo'), 'Treino em pausa');
      await t.passar(500);
      await t.tocar('fim-continuar');
      expect(t.pecas, _pecas(_aPergunta));
      await t.passar(600);
      expect(t.mensagem, startsWith('As brancas jogaram 4. Nxe4.'));
      expect(t.quemMove, PlayerSide.black);
      await _fechar(tester);
    });
  });

  group('a avaliação', () {
    testWidgets('"…", também é bom e "Rever no fim"; outro lance errado não '
        'apaga a marca; nada muda no placar', (tester) async {
      final t = await _abrir(tester, motor: MotorFalso(segurar: true));
      await t.jogar('c8f5');
      expect(_aviso(tester), ['…']);
      final altura = tester.getSize(chave('treino-avaliacao')).height;
      expect(t.motor.pedidos.single, (
        chave: _aPergunta,
        linhas: 1,
        segundos: 0,
      ));
      expect(t.motor.tempos.single, const Duration(milliseconds: 200));
      t.motor.mandar(const [(30, 'g8f6')], terminou: true);
      await t.passar(0);
      expect(t.motor.pedidos.last.chave, _bf5);
      expect(_aviso(tester), ['…']);
      t.motor.mandar(const [(40, 'e4g3')], terminou: true);
      await t.passar(0);
      expect(_aviso(tester), ['+0.4', 'Também é bom', 'Rever no fim']);
      expect(tester.getSize(chave('treino-avaliacao')).height, altura);
      expect(chave('motor-barra'), findsNothing);
      expect(find.byIcon(Icons.bookmark_border), findsOneWidget);

      await t.tocar('treino-marcar');
      expect(_aviso(tester).last, 'Marcado');
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      await t.tocar('treino-marcar');
      expect(_aviso(tester).last, 'Rever no fim');
      await t.tocar('treino-marcar');

      // Um lance ruim depois: sem botão, com a busca de 1 s.
      await t.jogar('e7e5');
      t.motor.mandar(const [(130, 'd4e5')], terminou: true);
      await t.passar(0);
      expect(t.motor.tempos.last, const Duration(seconds: 1));
      t.motor.mandar(const [(30, 'g8f6')], terminou: true);
      await t.passar(0);
      t.motor.mandar(const [(130, 'd4e5')], terminou: true);
      await t.passar(0);
      expect(_aviso(tester), ['+1.3', 'Imprecisão · +0.3 → +1.3']);
      expect(chave('treino-marcar'), findsNothing);

      // De volta ao bom, já calculado: continua marcado.
      final pedidos = t.motor.pedidos.length;
      await t.jogar('c8f5');
      expect(_aviso(tester), ['+0.4', 'Também é bom', 'Marcado']);
      expect(t.motor.pedidos, hasLength(pedidos));
      expect(t.placar, 'Linha 1 de 2 | 3 | 1 | faltam 5 lances');
      await t.jogar('g8f6');
      expect(chave('treino-avaliacao'), findsNothing);
      await t.tocar('treino-fechar');
      expect([t.texto('fim-certo'), t.texto('fim-errado')], ['3', '1']);
      expect(find.text('1 marcado por você'), findsOneWidget);
      await _fechar(tester);
    });

    testWidgets('a marca de uma pergunta ainda aberta não conta no fim, e '
        'volta com "Continuar"', (tester) async {
      final t = await _abrir(tester);
      await t.jogar('c8f5');
      await t.passar(0);
      await t.tocar('treino-marcar');
      await t.tocar('treino-fechar');
      expect(find.textContaining('marcado por você'), findsNothing);
      await t.passar(500);
      await t.tocar('fim-continuar');
      await t.passar(600);
      await t.jogar('c8f5');
      expect(_aviso(tester).last, 'Marcado');
      await _fechar(tester);
    });

    testWidgets('acertar no meio do cálculo o interrompe; "Dica" também; em '
        'segundo plano, para e continua na volta', (tester) async {
      final t = await _abrir(tester, motor: MotorFalso(segurar: true));
      await t.jogar('c8f5');
      expect(t.motor.abertos, hasLength(1));
      await _segundoPlano(tester, vai: true);
      expect(t.motor.abertos, isEmpty);
      await _segundoPlano(tester, vai: false);
      expect(t.motor.abertos.single.$1, _aPergunta);

      // Outra tela desligou o motor: pede de novo.
      t.motor.interromper();
      await t.passar(0);
      expect(t.motor.abertos.single.$1, _aPergunta);
      expect(_aviso(tester), ['…']);

      await t.tocar('treino-dica');
      expect(t.motor.abertos, isEmpty);
      await t.jogar('c8f5');
      expect(t.motor.abertos, hasLength(1));
      await t.jogar('g8f6');
      expect(t.motor.abertos, isEmpty);
      await t.passar(600);
      expect(t.placar, 'Linha 1 de 2 | 3 | 1 | faltam 4 lances');
      await _fechar(tester);
    });

    testWidgets('o Stockfish falhou: a linha some, um erro só; o próximo '
        'lance errado tenta de novo', (tester) async {
      final t = await _abrir(tester);
      t.motor.falhar = true;
      final relatados = <FlutterErrorDetails>[];
      final doTeste = FlutterError.onError;
      FlutterError.onError = relatados.add;
      await t.jogar('c8f5');
      await t.passar(0);
      FlutterError.onError = doTeste;
      expect(relatados.single.exception, isA<ErroDoMotor>());
      expect('${relatados.single.context}', contains('analisarPosicao'));
      expect(chave('treino-avaliacao'), findsNothing);
      expect(chave('treino-marcar'), findsNothing);
      expect(t.mensagem, '4… Bf5 $_naoEsta');
      expect(t.pecaFora, isTrue, reason: 'a peça segue o tempo dela');

      t.motor.falhar = false;
      await t.jogar('c8f5');
      await t.passar(0);
      expect(_aviso(tester).first, '+0.4');
      await _fechar(tester);
    });

    testWidgets('num passo de plano, a peça vai e volta, sem avaliação', (
      tester,
    ) async {
      final plano = arvoreComPlanos(const [linhaComPlano]);
      final t = TreinoDeTeste(tester, plano);
      await t.abrir(comeco: linhaDe(plano, linhaAntesDoPlano));
      await t.passar(600);
      final antes = t.pecas;
      await t.jogar('c8g4');
      expect(t.pecaFora, isTrue);
      expect(t.pecas, isNot(antes));
      expect(chave('treino-avaliacao'), findsNothing);
      await t.esperarAPeca();
      expect(t.pecas, antes);
      expect(t.motor.pedidos, isEmpty);
      await _fechar(tester);
    });
  });

  group('com o bloco do motor', () {
    testWidgets('aberto antes do erro, a avaliação passa na frente e o bloco '
        'volta depois; aberto no meio dela, ela volta à frente', (
      tester,
    ) async {
      final t = await _abrir(tester, motor: MotorFalso(segurar: true));
      await t.tocar('motor');
      await t.passar(0);
      expect(t.motor.abertos.single.$1, _aPergunta);
      expect(t.motor.pedidos.single.linhas, 3);
      final placar = t.placar;

      await t.jogar('c8f5');
      // O bloco continua na pergunta; o último pedido, o da avaliação, é o que
      // o motor atende.
      expect(t.motor.abertos, hasLength(2));
      expect(t.motor.pedidos, hasLength(2), reason: 'o bloco não pede outra');
      expect(t.motor.pedidos.last.linhas, 1);
      t.motor.mandar(const [(30, 'c8f5')], terminou: true);
      await t.passar(0);
      expect(_aviso(tester).first, '+0.3', reason: 'é o melhor do motor');
      expect(t.motor.abertos, hasLength(1));
      expect(t.placar, placar, reason: 'a avaliação não conta com dica');

      await t.tocar('motor');
      expect(t.motor.abertos, isEmpty);
      await t.jogar('e7e5');
      expect(t.motor.abertos, hasLength(1));
      final pedidos = t.motor.pedidos.length;
      await t.tocar('motor');
      await t.passar(0);
      expect(t.motor.abertos, hasLength(2));
      expect(
        [for (final p in t.motor.pedidos.skip(pedidos)) p.linhas],
        [3, 1],
        reason: 'o do bloco e, por cima, o da avaliação, uma vez',
      );
      expect(_aviso(tester), ['…']);
      await _fechar(tester);
      expect(t.motor.abertos, isEmpty);
    });

    for (final (nome, ligado, errou, vezes) in [
      ('sem usar o motor, nada', false, false, 0),
      ('usou o motor: desliga', false, true, 1),
      ('ligado no estudo: continua ligado', true, true, 0),
    ]) {
      testWidgets('ao sair: $nome', (tester) async {
        final t = await _abrir(tester);
        t.preferencias.motorLigado = ligado;
        if (errou) await t.jogar('c8f5');
        await t.passar(0);
        await _fechar(tester);
        expect(t.motor.vezesDesligado, vezes);
      });
    }
  });

  group('o que cabe na tela', () {
    testWidgets('as caixas da avaliação têm a largura delas dentro de um '
        'Wrap', (tester) async {
      await carregarRoboto(tester);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: robotoDosTestes),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('pt'),
          home: const Scaffold(
            body: Wrap(
              children: [
                EtiquetaDaAvaliacao(Avaliacao.centipeoes(40)),
                CaixaDaAvaliacao(null),
              ],
            ),
          ),
        ),
      );
      for (final tipo in [EtiquetaDaAvaliacao, CaixaDaAvaliacao]) {
        expect(tester.getSize(find.byType(tipo)).width, 42, reason: '$tipo');
      }
    });

    for (final (tamanho, barras) in [
      (const Size(360, 780), (32.0, 48.0)),
      (const Size(411, 850), (0.0, 0.0)),
    ]) {
      testWidgets('$tamanho: o tabuleiro tem um tamanho só, o de antes, e a '
          'linha cabe numa só', (tester) async {
        await carregarRoboto(tester);
        tester.view.padding = FakeViewPadding(
          top: barras.$1,
          bottom: barras.$2,
        );
        final t = await _abrir(
          tester,
          tamanho: tamanho,
          familia: robotoDosTestes,
        );
        double lado() => tester.getSize(chave('treino-tabuleiro')).width;
        expect(lado(), tamanho.width);
        await t.jogar('c8f5');
        await t.passar(0);
        expect(tester.takeException(), isNull);
        expect(lado(), tamanho.width);
        final aviso = tester.getRect(chave('treino-avaliacao'));
        final botao = tester.getRect(chave('treino-marcar'));
        expect(aviso.height, 36);
        expect((botao.height, botao.right), (36, aviso.right));
        // Embaixo da mensagem e acima da barra do Android.
        final mensagem = tester.getRect(chave('treino-mensagem'));
        expect(aviso.top, greaterThanOrEqualTo(mensagem.bottom));
        expect(aviso.bottom, lessThanOrEqualTo(tamanho.height - barras.$2));
        await _fechar(tester);
      });
    }

    testWidgets('320 × 640 com a letra 1,3 e deitado: a etiqueta e o botão '
        'quebram, e nada corta', (tester) async {
      await carregarRoboto(tester);
      final t = await _abrir(
        tester,
        tamanho: const Size(320, 640),
        fonte: 1.3,
        familia: robotoDosTestes,
      );
      final lado = tester.getSize(chave('treino-tabuleiro')).width;
      await t.jogar('c8f5');
      await t.passar(0);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(chave('treino-tabuleiro')).width, lado);
      expect(
        tester.getRect(chave('treino-marcar')).top,
        greaterThanOrEqualTo(tester.getRect(find.text('Também é bom')).bottom),
      );
      for (final c in ['treino-mensagem', 'treino-marcar', 'treino-dica']) {
        expect(chave(c).hitTestable(), findsOneWidget, reason: c);
      }
      tester.view.physicalSize = const Size(640, 320);
      await t.passar(0);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(chave('treino-marcar'));
      await t.passar(0);
      expect(chave('treino-marcar').hitTestable(), findsOneWidget);
      await _fechar(tester);
    });
  });
}
