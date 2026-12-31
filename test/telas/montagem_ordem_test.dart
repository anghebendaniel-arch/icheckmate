// A ordem das sugestões na montagem (R14c), sem tela: decidida uma vez, com o que
// falta saber ou em 3 s, e a conta da duração, em passos e com limite. A regra:
// test/dominio/ordem_das_sugestoes_test.dart.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/telas/montagem_controle.dart';
import 'package:icheckmate/telas/montagem_ordem.dart';

import '../apoio/bancada_da_montagem.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/ritmo_da_montagem.dart';

/// Depois de 1. e4 c6 2. d4: 2… d5 e 2… g6 são teoria, e o 2… g6 dura mais.
BaseDeLances _base() => baseDeLancesPequena(
  const {
    'e4 c6': {'d4': 1000},
    'e4 c6 d4': {'d5': 500, 'g6': 200, 'e6': 200, 'd6': 90},
    'e4 c6 d4 g6': {'Nc3': 100},
    'e4 c6 d4 g6 Nc3': {'Bg7': 90},
    'e4 c6 d4 d5': {'e5': 400},
  },
  teoria: const ['e4 c6 d4 d5', 'e4 c6 d4 g6 Nc3 Bg7'],
  mestres: const {'e4 c6 d4': 100, 'e4 c6 d4 g6 Nc3': 50},
);

/// Um passo da conta por quadro.
const _emPassos = RitmoDaMontagem(
  andar: Duration.zero,
  guardado: Duration.zero,
  mudanca: Duration.zero,
  fatia: Duration.zero,
);

void main() {
  late BancadaDaMontagem b;
  late MotorFalso motor;

  setUp(montarSemEspera);

  void abrir(WidgetTester tester, {MotorFalso? com}) {
    motor = com ?? MotorFalso(segurar: true);
    b = BancadaDaMontagem(motor: motor, base: _base());
    addTearDown(b.banco.close);
    b.controle.comecar();
  }

  /// O motor é perguntado da posição, uma vez, e depois de cada lance que não é
  /// o melhor dela; com mais de 0,2 de perda, seria de novo, com 1 s.
  Future<void> mandar(WidgetTester tester, int cp, String lances) async {
    motor.mandar([(cp, lances)], terminou: true);
    await _andar(tester);
  }

  Future<void> oMelhor(WidgetTester tester) => mandar(tester, 0, 'd7d6 b1c3');

  bool acesos(List<String> sans) =>
      sans.every((san) => b.controle.podeGuardar(b.lance(san)));
  bool apagados(List<String> sans) =>
      sans.every((san) => !b.controle.podeGuardar(b.lance(san)));

  testWidgets(
    'os "+" acendem juntos, e a lista se arruma uma vez: a teoria que '
    'dura mais, a outra teoria e, das outras, a maior vantagem',
    (tester) async {
      abrir(tester);
      await tester.pump();
      // Antes: a da base, com o mais jogado no lugar dele.
      expect(b.linhas, ['g6', 'd5', 'e6']);
      await oMelhor(tester);
      await mandar(tester, 18, 'b1c3'); // 2… g6
      await mandar(tester, 10, 'e4e5'); // 2… d5
      expect(b.controle.avaliacaoDe(b.lance('g6'))!.texto, '+0.2');
      expect(b.controle.ordemDecidida, isFalse);
      expect(apagados(['g6', 'd5', 'e6']), isTrue);
      // O último que falta. O melhor é o 2… d6, que já vem com avaliação.
      await mandar(tester, 14, 'b1c3');
      expect(b.controle.ordemDecidida, isTrue);
      expect(b.linhas, ['g6', 'd5', 'd6 M', 'e6']);
      expect(acesos(['g6', 'd5', 'd6', 'e6']), isTrue);
      b.controle.dispose();
    },
  );

  testWidgets('3 s sem o que falta: decide com o que há; o que chega depois '
      'preenche a caixa, acende o "+" e não muda ninguém de lugar', (
    tester,
  ) async {
    abrir(tester);
    await tester.pump();
    await oMelhor(tester);
    await mandar(tester, 18, 'b1c3'); // só o 2… g6
    await tester.pump(const Duration(milliseconds: 2900));
    expect(b.controle.ordemDecidida, isFalse);
    await tester.pump(const Duration(milliseconds: 100));
    expect(b.controle.ordemDecidida, isTrue);
    expect(b.linhas, ['g6', 'd5', 'e6']);
    expect(b.controle.sugestoes.reserva, 3);
    expect(acesos(['g6']), isTrue);
    expect(apagados(['d5', 'e6']), isTrue);
    await mandar(tester, 10, 'e4e5');
    expect(acesos(['d5']), isTrue);
    // A do Stockfish, que só agora se sabe, entra no fim, mesmo sendo a de maior
    // vantagem fora da teoria.
    await mandar(tester, 14, 'b1c3');
    expect(b.linhas, ['g6', 'd5', 'e6', 'd6 M']);
    expect(b.controle.sugestoes.reserva, isNull);
    b.controle.dispose();
  });

  testWidgets('em segundo plano os 3 s param', (tester) async {
    abrir(tester);
    await tester.pump(const Duration(seconds: 2));
    for (final estado in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }
    await tester.pump(const Duration(seconds: 20));
    expect(b.controle.ordemDecidida, isFalse);
    for (final estado in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }
    await tester.pump(const Duration(milliseconds: 900));
    expect(b.controle.ordemDecidida, isFalse);
    await tester.pump(const Duration(milliseconds: 100));
    expect(b.controle.ordemDecidida, isTrue);
    b.controle.dispose();
  });

  testWidgets(
    'no relembrar os 3 s não contam, e a ordem sai se já se sabe tudo',
    (tester) async {
      abrir(tester);
      b.controle.relembrando = true;
      await tester.pump(const Duration(seconds: 10));
      expect(b.controle.ordemDecidida, isFalse);
      motor.soltar();
      await _andar(tester);
      b.controle.relembrando = false;
      await tester.pump(const Duration(seconds: 3));
      expect(b.controle.ordemDecidida, isTrue);
      b.controle.dispose();
    },
  );

  testWidgets('respondida antes de a ordem sair, fica como estava também na '
      'volta', (tester) async {
    abrir(tester);
    await tester.pump();
    await oMelhor(tester);
    await mandar(tester, 18, 'b1c3');
    expect(b.linhas, ['g6', 'd5', 'e6']);
    // O lance no tabuleiro vale antes da ordem.
    await tester.runAsync(() async {
      b.jogar('d5');
      await andar();
      motor.mandar([(10, 'e4e5')], terminou: true);
      await andar();
    });
    expect(b.onde, 'd4 d5 e5');
    b.controle.voltar();
    await tester.pump();
    expect(b.onde, 'd4');
    expect(b.controle.ordemDecidida, isTrue);
    expect(b.linhas, ['g6', 'd5', 'e6']);
    // Outra vez a posição, que o motor tinha largado.
    await oMelhor(tester);
    await mandar(tester, 14, 'b1c3');
    expect(b.linhas, ['g6', 'd5', 'e6', 'd6 M']);
    b.controle.dispose();
  });

  testWidgets('sem o Stockfish: a ordem da base, tudo aceso', (tester) async {
    final antes = FlutterError.onError;
    FlutterError.onError = (_) {};
    final desinstalar = instalarCapturadorDeErros(RegistroDeErros.emMemoria());
    abrir(tester, com: MotorFalso(falhar: true));
    await tester.pump();
    desinstalar();
    FlutterError.onError = antes;
    expect(b.controle.semStockfish, isTrue);
    expect(b.controle.ordemDecidida, isTrue);
    expect(b.linhas, ['g6', 'd5', 'e6', 'd6']);
    expect(acesos(['g6', 'd5', 'e6']), isTrue);
    b.controle.dispose();
  });

  group('a conta da duração em passos', () {
    setUp(() => montarNoRitmo(_emPassos));

    testWidgets('acaba antes dos 2 s: a pergunta abre no fim dela, já com a '
        'duração', (tester) async {
      abrir(tester);
      expect(b.controle.calculando, isTrue);
      await tester.pump();
      expect(b.controle.calculando, isTrue);
      await tester.pumpAndSettle();
      expect(b.controle.calculando, isFalse);
      expect(b.controle.duracaoPronta, isTrue);
      expect(b.linhas, ['g6', 'd5', 'e6']);
      b.controle.dispose();
    });

    testWidgets(
      'passa dos 2 s: a pergunta abre sem ela, e a ordem decidida não '
      'muda quando ela chega',
      (tester) async {
        abrir(tester);
        await tester.pump();
        await tester.pump(ContagemDaDuracao.limite);
        expect(b.controle.calculando, isFalse);
        expect(b.controle.duracaoPronta, isFalse);
        // A ordem de hoje: a teoria mais jogada em cima.
        expect(b.linhas, ['d5', 'g6', 'e6']);
        // Sem deixar andar os quadros da conta.
        for (final cp in [0, 18, 8, 14]) {
          motor.mandar([(cp, cp == 0 ? 'd7d6 b1c3' : 'b1c3')], terminou: true);
          await tester.idle();
          await tester.idle();
        }
        // Entre as de teoria, a maior vantagem.
        final decidida = ['g6', 'd5', 'd6 M', 'e6'];
        expect(b.controle.ordemDecidida, isTrue);
        expect(b.linhas, decidida);
        await tester.pumpAndSettle();
        expect(b.controle.duracaoPronta, isTrue);
        expect(b.linhas, decidida);
        b.controle.dispose();
      },
    );

    testWidgets('chega no relembrar: a pergunta, que ainda não vale, ganha as '
        'linhas dela', (tester) async {
      abrir(tester);
      await tester.pump();
      await tester.pump(ContagemDaDuracao.limite);
      expect(b.linhas, ['d5', 'g6', 'e6']);
      b.controle.relembrando = true;
      await tester.pumpAndSettle();
      expect(b.linhas, ['g6', 'd5', 'e6']);
      b.controle.dispose();
    });

    testWidgets('sair no meio cancela a conta', (tester) async {
      abrir(tester);
      await tester.pump();
      b.controle.sair();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      expect(b.controle.calculando, isTrue);
      expect(b.controle.duracaoPronta, isFalse);
      b.controle.dispose();
    });
  });
}

Future<void> _andar(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump();
  }
}
