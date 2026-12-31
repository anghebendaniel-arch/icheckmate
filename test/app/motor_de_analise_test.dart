// O serviço do Stockfish (E01) com um processo falso: um "go" por vez, "stop"
// antes do novo, a pilha de pedidos, os prazos e as falhas. testWidgets só
// pelo relógio falso e pelo ciclo de vida do app.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/arvore.dart';

import '../apoio/motor_falso.dart';

const _e4 = 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -';
const _d4 = 'rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQKBNR b KQkq -';
const _c4 = 'rnbqkbnr/pppppppp/8/8/2P5/8/PP1PPPPP/RNBQKBNR b KQkq -';

String _info(int ordem, String lance) =>
    'info depth 8 multipv $ordem score cp 20 pv $lance';

/// Um pedido e o que chegou dele.
class _Escuta {
  _Escuta(
    ServicoDoMotor servico,
    String chave, {
    int linhas = 1,
    int segundos = 15,
  }) {
    _assinatura = servico
        .analisar(
          chave,
          linhas: linhas,
          tempo: Duration(seconds: segundos),
          uso: UsoDoMotor.tabuleiro,
        )
        .listen(
          resultados.add,
          onError: (Object erro) => erros.add('$erro'),
          onDone: () => acabou = true,
        );
  }

  late final StreamSubscription<ResultadoDoMotor> _assinatura;
  final List<ResultadoDoMotor> resultados = [];
  final List<String> erros = [];
  bool acabou = false;

  void cancelar() => unawaited(_assinatura.cancel());
}

void main() {
  late List<ProcessoFalso> processos;
  late List<String> relatados;

  /// O que a próxima abertura faz antes de ficar pronta.
  late Future<void> Function() antesDeAbrir;

  ServicoDoMotor criar(WidgetTester tester) {
    processos = [];
    relatados = [];
    antesDeAbrir = () async {};
    final anterior = FlutterError.onError;
    FlutterError.onError = (detalhes) {
      if (detalhes is! DetalhesDoErroDoApp) return anterior!(detalhes);
      relatados.add('${detalhes.acao.name}: ${detalhes.exception}');
    };
    addTearDown(() => FlutterError.onError = anterior);
    return ServicoDoMotor(
      abrir: ({required aoLer, required aoMorrer}) async {
        await antesDeAbrir();
        final processo = ProcessoFalso(aoLer: aoLer, aoMorrer: aoMorrer);
        processos.add(processo);
        return processo;
      },
    );
  }

  Future<void> terminar(WidgetTester tester, ServicoDoMotor servico) async {
    FlutterError.onError = FlutterError.presentError;
    // Sem await: no relógio falso, só o pump anda.
    unawaited(servico.fechar());
    await tester.pump();
    expect(processos.every((p) => p.fechado), isTrue);
  }

  void sair(WidgetTester tester) => tester.binding
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
    ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
  void voltar(WidgetTester tester) => tester.binding
    ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);

  testWidgets('abre uma vez, com as opções antes da busca; os resultados levam '
      'a posição, e o fim fecha o pedido', (tester) async {
    final servico = criar(tester);
    final a = _Escuta(servico, chaveInicial, linhas: 2);
    await tester.pump();
    final motor = processos.single;
    expect(motor.tirarComandos(), [
      'setoption name Threads value 2',
      'setoption name Hash value 16',
      'setoption name MultiPV value 2',
      'position fen $chaveInicial 0 1',
      'go movetime 15000',
    ]);
    motor
      ..aoLer(_info(1, 'e2e4'))
      ..aoLer(_info(2, 'd2d4'));
    await tester.pump();
    expect(a.resultados.single.chave, chaveInicial);
    expect(a.resultados.single.terminou, isFalse);
    motor.aoLer('bestmove e2e4');
    await tester.pump();
    expect(a.resultados.last.terminou, isTrue);
    expect(a.resultados.last.linhas, hasLength(2));
    expect(a.acabou, isTrue);

    // O mesmo motor, sem repetir as opções iguais.
    final b = _Escuta(servico, _e4, linhas: 2, segundos: 5);
    await tester.pump();
    expect(motor.tirarComandos(), [
      'position fen $_e4 0 1',
      'go movetime 5000',
    ]);
    b.cancelar();
    await tester.pump();
    motor.aoLer('bestmove e7e5');
    await tester.pump();
    expect(processos, hasLength(1));
    expect(relatados, isEmpty);
    await terminar(tester, servico);
  });

  testWidgets('trocar depressa: um "stop" só, e depois do "bestmove" só a '
      'última posição, com as opções novas', (tester) async {
    final servico = criar(tester);
    final a = _Escuta(servico, chaveInicial);
    await tester.pump();
    final motor = processos.single..tirarComandos();
    a.cancelar();
    _Escuta(servico, _d4).cancelar();
    _Escuta(servico, _e4).cancelar();
    final d = _Escuta(servico, _c4, linhas: 3);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(motor.tirarComandos(), ['stop']);
    // A sobra da busca antiga não chega a ninguém.
    motor
      ..aoLer(_info(1, 'e2e4'))
      ..aoLer('bestmove e2e4');
    await tester.pump();
    expect(motor.tirarComandos(), [
      'setoption name MultiPV value 3',
      'position fen $_c4 0 1',
      'go movetime 15000',
    ]);
    expect(a.resultados, isEmpty);
    expect(d.resultados, isEmpty);
    await terminar(tester, servico);
    expect(d.acabou, isTrue);
  });

  testWidgets('quem pede por último tira o anterior, que volta do começo '
      'quando o último cancela', (tester) async {
    final servico = criar(tester);
    final a = _Escuta(servico, chaveInicial);
    await tester.pump();
    final motor = processos.single..tirarComandos();
    final b = _Escuta(servico, _e4);
    await tester.pump();
    motor.aoLer('bestmove e2e4');
    await tester.pump();
    expect(motor.tirarComandos(), [
      'stop',
      'position fen $_e4 0 1',
      'go movetime 15000',
    ]);
    expect(a.acabou, isFalse);
    b.cancelar();
    await tester.pump();
    motor.aoLer('bestmove e7e5');
    await tester.pump();
    expect(motor.tirarComandos(), [
      'stop',
      'position fen $chaveInicial 0 1',
      'go movetime 15000',
    ]);
    motor
      ..aoLer(_info(1, 'd2d4'))
      ..aoLer('bestmove d2d4');
    await tester.pump();
    expect(a.resultados.last.linhas.single.lances, ['d2d4']);
    await terminar(tester, servico);
  });

  testWidgets('falhas: não abre, morre, não recebe, não responde e sem linhas; '
      'o pedido seguinte abre outro', (tester) async {
    final servico = criar(tester);
    antesDeAbrir = () async => throw TimeoutException('fen rnbq/8');
    final naoAbre = _Escuta(servico, chaveInicial);
    await tester.pump();
    expect(naoAbre.erros, ['motor_nao_abriu (TimeoutException)']);
    expect(naoAbre.acabou, isTrue);
    expect(processos, isEmpty);

    antesDeAbrir = () async {};
    final morre = _Escuta(servico, chaveInicial);
    await tester.pump();
    processos.last.aoMorrer();
    await tester.pump();
    expect(morre.erros, ['motor_morreu']);
    expect(processos.single.fechado, isTrue);

    final naoRecebe = _Escuta(servico, chaveInicial);
    await tester.pump();
    expect(processos, hasLength(2));
    processos.last.escritaFalha = true;
    final naoRecebe2 = _Escuta(servico, _e4);
    await tester.pump();
    // O "stop" não chegou: a falha é de quem espera agora; o outro recomeça.
    expect(naoRecebe2.erros, ['motor_nao_recebeu (StateError)']);
    await tester.pump();
    expect(processos, hasLength(3));
    expect(naoRecebe.erros, isEmpty);

    // O tempo da busca mais 5 s sem o "bestmove".
    await tester.pump(const Duration(milliseconds: 19900));
    expect(naoRecebe.erros, isEmpty);
    await tester.pump(const Duration(milliseconds: 200));
    expect(naoRecebe.erros, ['motor_nao_respondeu']);

    // 5 s depois do "stop".
    final parada = _Escuta(servico, chaveInicial);
    await tester.pump();
    parada.cancelar();
    final seguinte = _Escuta(servico, _e4);
    await tester.pump(const Duration(milliseconds: 5100));
    expect(parada.erros, isEmpty);
    expect(seguinte.erros, ['motor_nao_respondeu']);

    final semLinhas = _Escuta(servico, chaveInicial);
    await tester.pump();
    processos.last
      ..aoLer('info depth 9 multipv 1 score cp 9 lowerbound pv e2e4')
      ..aoLer('bestmove e2e4');
    await tester.pump();
    expect(semLinhas.erros, ['motor_sem_linhas']);
    expect(semLinhas.resultados, isEmpty);
    expect(processos, hasLength(5));

    // Quem mostra é quem relata: daqui, nada.
    expect(relatados, isEmpty);
    await terminar(tester, servico);
  });

  testWidgets('bloco que nunca se completa: no fim, as linhas em sequência', (
    tester,
  ) async {
    final servico = criar(tester);
    final a = _Escuta(servico, chaveInicial, linhas: 3);
    await tester.pump();
    processos.single
      ..aoLer(_info(1, 'e2e4'))
      ..aoLer(_info(2, 'd2d4'))
      ..aoLer('bestmove e2e4');
    await tester.pump();
    expect(a.resultados.single.linhas, hasLength(2));
    expect(a.resultados.single.terminou, isTrue);
    expect(a.erros, isEmpty);
    await terminar(tester, servico);
  });

  testWidgets('morreu parado, sem ninguém à espera: vai ao Diagnóstico, e o '
      'pedido seguinte fecha a sobra e abre outro', (tester) async {
    final servico = criar(tester);
    _Escuta(servico, chaveInicial);
    await tester.pump();
    processos.single
      ..aoLer(_info(1, 'e2e4'))
      ..aoLer('bestmove e2e4');
    await tester.pump();
    processos.single.aoMorrer();
    await tester.pump();
    expect(relatados, ['analisarPosicao: motor_morreu']);
    _Escuta(servico, _e4);
    await tester.pump();
    expect(processos, hasLength(2));
    expect(processos.first.fechado, isTrue);
    await terminar(tester, servico);
  });

  testWidgets('desligar fecha o motor no meio da busca; ligar enquanto ele '
      'fecha espera acabar', (tester) async {
    final servico = criar(tester);
    final a = _Escuta(servico, chaveInicial);
    await tester.pump();
    final fechando = processos.single.fechando = Completer<void>();
    a.cancelar();
    unawaited(servico.desligar());
    final b = _Escuta(servico, _e4);
    await tester.pump(const Duration(seconds: 1));
    expect(processos, hasLength(1), reason: 'ainda fecha');
    fechando.complete();
    await tester.pump();
    expect(processos, hasLength(2));
    expect(processos.last.comandos.last, 'go movetime 15000');
    processos.last
      ..aoLer(_info(1, 'e7e5'))
      ..aoLer('bestmove e7e5');
    await tester.pump();
    expect(b.resultados.last.terminou, isTrue);
    expect(relatados, isEmpty);
    await terminar(tester, servico);
  });

  testWidgets('desligar enquanto abre: fecha assim que abrir', (tester) async {
    final servico = criar(tester);
    final abrindo = Completer<void>();
    antesDeAbrir = () => abrindo.future;
    _Escuta(servico, chaveInicial).cancelar();
    var desligou = false;
    unawaited(servico.desligar().then((_) => desligou = true));
    await tester.pump();
    expect(desligou, isFalse);
    abrindo.complete();
    await tester.pump();
    expect(desligou, isTrue);
    expect(processos.single.fechado, isTrue);
    expect(processos.single.comandos, isNot(contains(startsWith('go'))));
    await terminar(tester, servico);
  });

  testWidgets('em segundo plano, o prazo do "stop" não corre', (tester) async {
    final servico = criar(tester);
    final a = _Escuta(servico, chaveInicial);
    await tester.pump();
    sair(tester);
    a.cancelar();
    await tester.pump(const Duration(minutes: 2));
    expect(processos.single.comandos.last, 'stop');
    voltar(tester);
    final b = _Escuta(servico, chaveInicial);
    await tester.pump(const Duration(seconds: 4));
    processos.single.aoLer('bestmove e2e4');
    await tester.pump();
    expect(processos.single.comandos.last, 'go movetime 15000');
    expect([...b.erros, ...relatados], isEmpty);

    // Na tela de novo, o prazo vale.
    b.cancelar();
    final c = _Escuta(servico, _e4);
    await tester.pump(const Duration(milliseconds: 5100));
    expect(c.erros, ['motor_nao_respondeu']);
    await terminar(tester, servico);
  });

  group('a abertura falha', () {
    testWidgets(
      'com o app em segundo plano no meio: abre de novo na volta, sem '
      'falha',
      (tester) async {
        final servico = criar(tester);
        final abrindo = Completer<void>();
        var vezes = 0;
        antesDeAbrir = () => ++vezes == 1 ? abrindo.future : Future.value();
        final a = _Escuta(servico, chaveInicial);
        await tester.pump();
        sair(tester);
        abrindo.completeError(TimeoutException('não abriu'));
        await tester.pump(const Duration(minutes: 1));
        expect(vezes, 1, reason: 'espera a volta');
        voltar(tester);
        await tester.pump();
        expect(vezes, 2);
        expect(processos.single.comandos.last, 'go movetime 15000');
        expect([...a.erros, ...relatados], isEmpty);
        await terminar(tester, servico);
      },
    );

    testWidgets('já de volta quando ela falha: também tenta de novo; se falha '
        'outra vez com o app na tela, é falha', (tester) async {
      final servico = criar(tester);
      final abrindo = Completer<void>();
      var vezes = 0;
      antesDeAbrir = () => ++vezes == 1
          ? abrindo.future
          : Future.error(TimeoutException('não abriu'));
      final a = _Escuta(servico, chaveInicial);
      await tester.pump();
      sair(tester);
      voltar(tester);
      abrindo.completeError(TimeoutException('não abriu'));
      await tester.pump();
      expect(vezes, 2);
      expect(a.erros, ['motor_nao_abriu (TimeoutException)']);
      await terminar(tester, servico);
    });

    testWidgets('e ninguém mais o quer na volta: não abre nem falha', (
      tester,
    ) async {
      final servico = criar(tester);
      final abrindo = Completer<void>();
      antesDeAbrir = () => abrindo.future;
      final a = _Escuta(servico, chaveInicial);
      await tester.pump();
      sair(tester);
      a.cancelar();
      abrindo.completeError(TimeoutException('não abriu'));
      await tester.pump();
      voltar(tester);
      await tester.pump();
      expect([...processos, ...relatados], isEmpty);
      await terminar(tester, servico);
    });
  });

  testWidgets('posição que fecharia o app nunca vai ao motor', (tester) async {
    final servico = criar(tester);
    final a = _Escuta(
      servico,
      'rnbqkbnr/pppppppp/8/8/8/N7/PPPPPPPP/RNBQKBNR w KQkq -',
    );
    await tester.pump();
    expect(a.erros, ['motor_posicao_recusada']);
    expect(processos.single.comandos, isNot(contains(startsWith('position'))));
    await terminar(tester, servico);
  });
}
