// O Stockfish que fecha sozinho (TEC-10), com um processo falso: 1 minuto depois
// do último pedido, ou na hora em que o app sai da tela sem o serviço da análise;
// e o que não sai: o Diagnóstico, o estado e o fim do app.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/encerrar_com_o_motor_preso.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/arvore.dart';

import '../apoio/motor_falso.dart';

class _Bancada {
  _Bancada(this.tester) {
    final anterior = FlutterError.onError;
    FlutterError.onError = (detalhes) {
      if (detalhes is! DetalhesDoErroDoApp) return anterior!(detalhes);
      relatados.add('${detalhes.exception}');
    };
    addTearDown(() => FlutterError.onError = anterior);
    servico.estado.addListener(() {
      final (:processo, :uso) = servico.estado.value;
      estados.add('${processo.name}${uso == null ? '' : ' ${uso.name}'}');
    });
  }

  final WidgetTester tester;
  final List<ProcessoFalso> processos = [];
  final List<String> relatados = [];
  final List<String> estados = [];
  bool doisAbertos = false;
  late final servico = ServicoDoMotor(
    abrir: ({required aoLer, required aoMorrer}) async {
      if (processos.any((p) => !p.fechado)) doisAbertos = true;
      final processo = ProcessoFalso(aoLer: aoLer, aoMorrer: aoMorrer);
      processos.add(processo);
      return processo;
    },
  );

  bool get aberto => processos.isNotEmpty && !processos.last.fechado;
  String get estado => estados.lastOrNull ?? 'fechado';

  StreamSubscription<ResultadoDoMotor> pedir([
    UsoDoMotor uso = UsoDoMotor.tabuleiro,
  ]) => servico
      .analisar(
        chaveInicial,
        linhas: 1,
        tempo: const Duration(seconds: 1),
        uso: uso,
      )
      .listen((_) {});

  Future<void> responder() async {
    processos.last
      ..aoLer('info depth 9 multipv 1 score cp 1 pv e2e4')
      ..aoLer('bestmove e2e4');
    await tester.pump();
  }

  /// Uma busca do começo ao fim.
  Future<void> buscar() async {
    pedir();
    await tester.pump();
    await responder();
  }

  /// Na suíte, `lifecycleState` pode começar sem valor: não serve para saber.
  bool _fora = false;

  void sair() {
    _fora = true;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
  }

  void voltar() {
    _fora = false;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  }

  Future<void> fechar() async {
    if (_fora) voltar();
    FlutterError.onError = FlutterError.presentError;
    unawaited(servico.fechar());
    await tester.pump();
    expect(processos.every((p) => p.fechado), isTrue);
    expect(doisAbertos, isFalse, reason: 'um processo por vez');
  }
}

const _quase = Duration(seconds: 59);
const _umSegundo = Duration(seconds: 1);

void main() {
  testWidgets('fecha 1 minuto depois do último pedido; o seguinte abre outro', (
    tester,
  ) async {
    final b = _Bancada(tester);
    await b.buscar();
    await tester.pump(_quase);
    expect(b.aberto, isTrue);
    // Outro pedido: o minuto recomeça no fim dele.
    await b.buscar();
    await tester.pump(_quase);
    expect(b.aberto, isTrue);
    expect(b.estados, [
      'aberto',
      'aberto tabuleiro',
      'aberto',
      'aberto tabuleiro',
      'aberto',
    ]);
    await tester.pump(_umSegundo);
    await tester.pump();
    expect(b.aberto, isFalse);
    expect(b.estado, 'fechado');

    b.pedir(UsoDoMotor.estudo);
    await tester.pump();
    expect(b.processos, hasLength(2));
    expect(b.estado, 'aberto estudo');
    await b.responder();
    expect(b.relatados, isEmpty);
    await b.fechar();
  });

  testWidgets('com uma busca em curso ou um "stop" sem resposta, não fecha', (
    tester,
  ) async {
    final b = _Bancada(tester);
    final busca = b.pedir();
    await tester.pump();
    // Dentro do prazo dela (1 s, mais 5 s).
    await tester.pump(const Duration(seconds: 5));
    unawaited(busca.cancel());
    await tester.pump(const Duration(seconds: 4));
    expect(b.processos.single.comandos.last, 'stop');
    expect(b.estado, 'aberto tabuleiro', reason: 'o "stop" também conta');
    await b.responder();
    expect(b.estado, 'aberto');
    await tester.pump(_quase);
    expect(b.aberto, isTrue);
    await tester.pump(_umSegundo);
    expect(b.aberto, isFalse);
    await b.fechar();
  });

  testWidgets('entre uma partida e outra da análise, não fecha', (
    tester,
  ) async {
    final b = _Bancada(tester);
    for (var i = 0; i < 3; i++) {
      final partida = b.servico.avaliarPartida([chaveInicial]);
      await tester.pump();
      expect(b.estado, 'aberto analise');
      b.processos.last.aoLer('readyok');
      await tester.pump();
      // Uma partida longa.
      await tester.pump(const Duration(seconds: 19));
      await b.responder();
      expect(await partida.avaliada, isNotNull);
      await tester.pump(const Duration(seconds: 50));
    }
    expect(b.processos, hasLength(1));
    await b.fechar();
  });

  group('o app sai da tela', () {
    testWidgets('parado, sem o serviço: fecha na hora', (tester) async {
      final b = _Bancada(tester);
      await b.buscar();
      b.sair();
      await tester.pump();
      expect(b.aberto, isFalse);
      b.voltar();
      await tester.pump(const Duration(minutes: 2));
      expect(b.processos, hasLength(1), reason: 'ninguém pediu');
      await b.buscar();
      expect(b.processos, hasLength(2));
      await b.fechar();
    });

    testWidgets('com a busca de uma tela, que só a cancela depois: fecha '
        'quando o "stop" acaba', (tester) async {
      final b = _Bancada(tester);
      final busca = b.pedir();
      await tester.pump();
      b.sair();
      unawaited(busca.cancel());
      await tester.pump();
      expect(b.processos.single.comandos.last, 'stop');
      expect(b.aberto, isTrue);
      await b.responder();
      await tester.pump();
      expect(b.aberto, isFalse);
      await b.fechar();
    });

    testWidgets('com o serviço: continua aberto pelo mesmo minuto; o serviço '
        'desliga: fecha', (tester) async {
      final b = _Bancada(tester);
      b.servico.segundoPlano = true;
      await b.buscar();
      b.sair();
      await tester.pump(_quase);
      expect(b.aberto, isTrue);
      b.servico.segundoPlano = false;
      await tester.pump();
      expect(b.aberto, isFalse);
      await b.fechar();
    });

    testWidgets('sem o serviço, a partida que espera a volta segura o processo '
        'aberto e parado', (tester) async {
      final b = _Bancada(tester);
      final partida = b.servico.avaliarPartida([chaveInicial]);
      await tester.pump();
      b.sair();
      await tester.pump();
      b.processos.single.aoLer('readyok');
      await tester.pump(const Duration(minutes: 10));
      expect(b.aberto, isTrue);
      expect(b.estado, 'aberto');
      partida.cancelar();
      await tester.pump();
      await tester.pump();
      expect(b.aberto, isFalse);
      await b.fechar();
    });
  });

  testWidgets('pedido novo enquanto fecha: espera fechar e abre outro', (
    tester,
  ) async {
    final b = _Bancada(tester);
    await b.buscar();
    final fim = b.processos.single.fechando = Completer();
    await tester.pump(prazoSemPedido);
    b.pedir();
    await tester.pump(const Duration(seconds: 3));
    expect(b.processos, hasLength(1));
    fim.complete();
    await tester.pump();
    await tester.pump();
    expect(b.processos, hasLength(2));
    await b.responder();
    await b.fechar();
  });

  group('não fechou', () {
    /// O app, com um motor que já não saiu.
    Future<_Bancada> preso(WidgetTester tester) async {
      final b = _Bancada(tester);
      await b.buscar();
      b.processos.single.preso = true;
      await tester.pump(prazoSemPedido);
      await tester.pump();
      return b;
    }

    ({EncerrarComOMotorPreso fim, List<String> feito}) encerrar(
      _Bancada b, {
      bool Function()? servico,
      Listenable? aoMudar,
      bool Function()? aceita,
      Future<void>? gravando,
    }) {
      final feito = <String>[];
      final fim = EncerrarComOMotorPreso(
        motor: b.servico,
        servicoLigado: servico ?? () => false,
        aoMudarOServico: aoMudar ?? ValueNotifier(0),
        gravacoes: () async {
          feito.add('gravou');
          await gravando;
        },
        encerrar: () async {
          final sim = aceita?.call() ?? true;
          feito.add(sim ? 'encerrou' : 'recusou');
          return sim;
        },
      );
      addTearDown(fim.fechar);
      return (fim: fim, feito: feito);
    }

    testWidgets('vai ao Diagnóstico uma vez, o estado diz, e o app só acaba ao '
        'sair da tela, depois das gravações', (tester) async {
      final b = await preso(tester);
      final (fim: _, :feito) = encerrar(b);
      expect(b.relatados, ['motor_nao_fechou']);
      expect(b.estado, 'naoFechou');
      await tester.pump(const Duration(minutes: 5));
      expect(b.relatados, hasLength(1));
      expect(feito, isEmpty);
      b.sair();
      await tester.pump();
      expect(feito, ['gravou', 'encerrou']);
      b.processos.single.preso = false;
      await b.fechar();
    });

    testWidgets(
      'saiu sozinho depois: a próxima leitura diz, e nada se encerra',
      (tester) async {
        final b = await preso(tester);
        final (fim: _, :feito) = encerrar(b);
        b.servico.relerSeSaiu();
        expect(b.estado, 'naoFechou');
        b.processos.single.preso = false;
        b.servico.relerSeSaiu();
        expect(b.estado, 'fechado');
        b.sair();
        await tester.pump();
        expect(feito, isEmpty);
        expect(b.relatados, hasLength(1), reason: 'o erro fica até "Limpar"');
        await b.fechar();
      },
    );

    testWidgets('a fase é lida de novo no último instante, depois das '
        'gravações; a pessoa que voltou também segura', (tester) async {
      final b = await preso(tester);
      final gravando = Completer<void>();
      final (fim: _, :feito) = encerrar(b, gravando: gravando.future);
      b.sair();
      await tester.pump();
      b.voltar();
      gravando.complete();
      await tester.pump();
      expect(feito, ['gravou']);
      // De novo fora, e agora ele saiu enquanto gravava.
      b.processos.single.preso = false;
      b.sair();
      await tester.pump();
      expect(feito, ['gravou', 'gravou']);
      expect(b.estado, 'fechado');
      await b.fechar();
    });

    testWidgets('com o "Abrir" ou o "Salvar" por cima, o Android recusa: de '
        'novo só na próxima saída', (tester) async {
      final b = await preso(tester);
      var aceita = false;
      final mudou = ValueNotifier(0);
      final (fim: _, :feito) = encerrar(
        b,
        aoMudar: mudou,
        aceita: () => aceita,
      );
      b.sair();
      await tester.pump();
      mudou.value++;
      await tester.pump();
      expect(feito, ['gravou', 'recusou']);
      b.voltar();
      aceita = true;
      await tester.pump();
      expect(feito, hasLength(2));
      b.sair();
      await tester.pump();
      expect(feito.last, 'encerrou');
      b.processos.single.preso = false;
      await b.fechar();
    });

    testWidgets('com o serviço ligado, não encerra; ele desliga com o app fora '
        'da tela: na hora', (tester) async {
      final b = await preso(tester);
      final servico = ValueNotifier(true);
      final (fim: _, :feito) = encerrar(
        b,
        servico: () => servico.value,
        aoMudar: servico,
      );
      b.sair();
      await tester.pump(const Duration(minutes: 3));
      expect(feito, isEmpty);
      servico.value = false;
      await tester.pump();
      expect(feito, ['gravou', 'encerrou']);
      b.processos.single.preso = false;
      await b.fechar();
    });

    testWidgets('já fora da tela quando não fecha: encerra na hora', (
      tester,
    ) async {
      final b = _Bancada(tester);
      final (fim: _, :feito) = encerrar(b);
      await b.buscar();
      b.processos.single.preso = true;
      b.sair();
      await tester.pump();
      await tester.pump();
      expect(b.relatados, ['motor_nao_fechou']);
      expect(feito, ['gravou', 'encerrou']);
      b.processos.single.preso = false;
      await b.fechar();
    });
  });
}
