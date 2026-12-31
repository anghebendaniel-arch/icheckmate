// O serviço do Stockfish na análise das partidas (C02b2), com um processo
// falso: a conversa da ferramenta, a vez das telas, a folga, o desligar e as
// falhas. O que ele faz só para as telas está em motor_de_analise_test.dart.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/conversa_com_o_motor.dart' show prazoDoMotor;
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/analise_guardada.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/leitura_de_partidas.dart';

import '../apoio/motor_falso.dart';
import '../apoio/servico_da_analise_falso.dart' show sairDoApp, voltarAoApp;

List<String> _chaves(String lances) => [
  for (final p in posicoesDaPartida(lances.split(' '))) chaveDaPosicao(p),
];

/// Acaba em mate: a última posição não vai ao motor.
final _mateDoLouco = _chaves('f3 e5 g4 Qh4#');

const _opcoesDaAnalise = [
  'setoption name Threads value 1',
  'setoption name MultiPV value 1',
];
const _opcoesDaTela = [
  'setoption name Threads value 2',
  'setoption name MultiPV value 1',
];

List<String> _busca(String chave) => [
  'position fen $chave 0 1',
  'go nodes 30000',
];

class _Bancada {
  _Bancada(this.tester) {
    final anterior = FlutterError.onError;
    FlutterError.onError = (detalhes) {
      if (detalhes is! DetalhesDoErroDoApp) return anterior!(detalhes);
      relatados.add('${detalhes.acao.name}: ${detalhes.exception}');
    };
    addTearDown(() => FlutterError.onError = anterior);
  }

  final WidgetTester tester;
  final List<ProcessoFalso> processos = [];
  final List<String> relatados = [];
  bool aberturaFalha = false;
  late final servico = ServicoDoMotor(
    abrir: ({required aoLer, required aoMorrer}) async {
      if (aberturaFalha) throw StateError('sem memória');
      final processo = ProcessoFalso(aoLer: aoLer, aoMorrer: aoMorrer);
      processos.add(processo);
      return processo;
    },
  );

  ProcessoFalso get motor => processos.last;

  /// Os comandos desde a última vez.
  Future<List<String>> comandos() async {
    await tester.pump();
    return motor.tirarComandos();
  }

  /// O motor responde à busca em curso: só a última linha completa vale, e não o
  /// "bestmove".
  Future<List<String>> responder([String fim = 'score cp 35 pv e2e4 e7e5']) {
    motor
      ..aoLer('info depth 5 multipv 1 score cp 999 pv a2a3')
      ..aoLer('info depth 9 multipv 1 $fim')
      ..aoLer('info depth 10 multipv 1 score cp 1 upperbound pv h2h3')
      ..aoLer('bestmove a2a3');
    return comandos();
  }

  Future<void> fechar() async {
    FlutterError.onError = FlutterError.presentError;
    unawaited(servico.fechar());
    await tester.pump();
    expect(processos.every((p) => p.fechado), isTrue);
  }
}

/// Uma partida pedida e o que chegou dela.
class _Vista {
  _Vista(_Bancada bancada, List<String> chaves)
    : pedido = bancada.servico.avaliarPartida(chaves) {
    unawaited(
      pedido.avaliada.then(
        (r) => fim = r == null ? 'cancelada' : textoDaVista(r.posicoes),
        onError: (Object erro) => fim = '$erro',
      ),
    );
  }

  final PedidoDePartida pedido;

  /// O texto que iria ao arquivo; nulo enquanto espera.
  String? fim;
}

StreamSubscription<ResultadoDoMotor> _daTela(
  _Bancada bancada, {
  List<String>? erros,
}) => bancada.servico
    .analisar(
      chaveInicial,
      linhas: 1,
      tempo: const Duration(seconds: 5),
      uso: UsoDoMotor.tabuleiro,
    )
    .listen((_) {}, onError: (Object e) => erros?.add('$e'));

const _semTrabalho = <String>[];
const _umSegundo = Duration(seconds: 1);

void main() {
  testWidgets(
    'a conversa da ferramenta, posição por posição; fim de jogo sem o '
    'motor; vale a última linha completa',
    (tester) async {
      final b = _Bancada(tester);
      final vista = _Vista(b, _mateDoLouco);
      expect(await b.comandos(), [
        'setoption name Threads value 1',
        'setoption name Hash value 16',
        'setoption name MultiPV value 1',
        'ucinewgame',
        'isready',
      ]);
      b.motor.aoLer('readyok');
      expect(await b.comandos(), _busca(_mateDoLouco[0]));
      expect(
        await b.responder('score cp 35 pv e2e4 e7e5 g1f3 b8c6 f1b5 a7a6'),
        _busca(_mateDoLouco[1]),
      );
      // Das pretas a jogar: o sinal vira para o das brancas.
      expect(await b.responder('score cp 60 pv e7e5'), _busca(_mateDoLouco[2]));
      expect(
        await b.responder('score cp -10 pv d2d4'),
        _busca(_mateDoLouco[3]),
      );
      expect(await b.responder('score mate 1 pv d8h4'), _semTrabalho);
      // Só os 5 primeiros da linha.
      expect(
        vista.fim,
        '35 e2e4 e7e5 g1f3 b8c6 f1b5|-60 e7e5|-10 d2d4|#-1 d8h4|#-1',
      );
      expect(b.relatados, isEmpty);
      await b.fechar();
    },
  );

  /// Com a partida na 2ª posição.
  Future<_Vista> comecar(_Bancada b) async {
    final vista = _Vista(b, _mateDoLouco);
    await b.comandos();
    b.motor.aoLer('readyok');
    await b.comandos();
    expect(await b.responder(), _busca(_mateDoLouco[1]));
    return vista;
  }

  /// Do "readyok" ao fim.
  Future<void> terminar(_Bancada b, _Vista vista) async {
    b.motor.aoLer('readyok');
    expect(await b.comandos(), _busca(_mateDoLouco[0]));
    for (var i = 0; i < 4; i++) {
      await b.responder();
    }
    expect(vista.fim, startsWith('35 e2e4 e7e5|-35 e2e4 e7e5|'));
  }

  testWidgets('pedido de tela no meio: "stop", as opções dele, e a partida '
      'recomeça do início 1 s inteiro depois', (tester) async {
    final b = _Bancada(tester);
    final vista = await comecar(b);
    final tela = _daTela(b);
    expect(await b.comandos(), ['stop']);
    // O que chega depois do "stop" não vale para ninguém.
    expect(await b.responder(), [
      ..._opcoesDaTela,
      'position fen $chaveInicial 0 1',
      'go movetime 5000',
    ]);
    expect(await b.responder(), _semTrabalho);
    unawaited(tela.cancel());
    await tester.pump(const Duration(milliseconds: 999));
    expect(b.motor.tirarComandos(), _semTrabalho);
    await tester.pump(const Duration(milliseconds: 1));
    expect(await b.comandos(), [..._opcoesDaAnalise, 'ucinewgame', 'isready']);
    await terminar(b, vista);
    expect(b.processos, hasLength(1));
    await b.fechar();
  });

  testWidgets('série de pedidos curtos: a análise não entra no meio, e a folga '
      'recomeça a cada um', (tester) async {
    final b = _Bancada(tester);
    final vista = await comecar(b);
    for (var i = 0; i < 4; i++) {
      final tela = _daTela(b);
      final antes = await b.comandos();
      if (i == 0) {
        expect(antes, ['stop']);
        await b.responder();
      } else {
        expect(antes, [
          'position fen $chaveInicial 0 1',
          'go movetime 5000',
        ], reason: 'as opções seguem as da tela');
      }
      expect(await b.responder(), _semTrabalho);
      unawaited(tela.cancel());
      await tester.pump(const Duration(milliseconds: 700));
      expect(b.motor.tirarComandos(), _semTrabalho);
    }
    await tester.pump(const Duration(milliseconds: 300));
    expect(await b.comandos(), contains('ucinewgame'));
    await terminar(b, vista);
    await b.fechar();
  });

  testWidgets('chegando com uma tela em curso, a partida espera a vez', (
    tester,
  ) async {
    final b = _Bancada(tester);
    final tela = _daTela(b);
    await b.comandos();
    final vista = _Vista(b, _mateDoLouco);
    expect(await b.comandos(), _semTrabalho);
    await b.responder();
    unawaited(tela.cancel());
    await tester.pump(_umSegundo);
    expect(await b.comandos(), [..._opcoesDaAnalise, 'ucinewgame', 'isready']);
    await terminar(b, vista);
    await b.fechar();
  });

  group('desligar', () {
    testWidgets(
      'com a análise em curso, acaba só com a tela: termina na hora, e '
      'o processo segue aberto',
      (tester) async {
        final b = _Bancada(tester);
        final vista = await comecar(b);
        var acabou = false;
        final tela = b.servico
            .analisar(
              chaveInicial,
              linhas: 1,
              tempo: _umSegundo,
              uso: UsoDoMotor.tabuleiro,
            )
            .listen((_) {}, onDone: () => acabou = true);
        await b.comandos();
        await b.responder();
        var desligou = false;
        unawaited(b.servico.desligar().then((_) => desligou = true));
        expect(await b.comandos(), ['stop']);
        expect((acabou, desligou), (true, true));
        // Também na folga, com a análise à espera da vez.
        await b.responder();
        desligou = false;
        unawaited(b.servico.desligar().then((_) => desligou = true));
        await tester.pump();
        expect(desligou, isTrue);
        expect(b.motor.fechado, isFalse);
        await tester.pump(_umSegundo);
        expect(await b.comandos(), contains('ucinewgame'));
        await terminar(b, vista);
        expect(b.processos, hasLength(1));
        unawaited(tela.cancel());
        await b.fechar();
      },
    );

    testWidgets('no meio de uma partida, sem tela nenhuma, não a interrompe', (
      tester,
    ) async {
      final b = _Bancada(tester);
      await comecar(b);
      unawaited(b.servico.desligar());
      expect(await b.comandos(), _semTrabalho);
      expect(await b.responder(), _busca(_mateDoLouco[2]));
      await b.fechar();
    });

    testWidgets('sem análise em curso, fecha como sempre', (tester) async {
      final b = _Bancada(tester);
      final vista = await comecar(b);
      vista.pedido.cancelar();
      expect(await b.comandos(), ['stop']);
      expect(vista.fim, 'cancelada');
      unawaited(b.servico.desligar());
      await tester.pump();
      expect(b.motor.fechado, isTrue);
      await b.fechar();
    });

    testWidgets('sem uso: fecha o que só a análise usava; com uma tela no meio '
        'de um pedido, não; e o pedido de logo depois abre outro', (
      tester,
    ) async {
      final b = _Bancada(tester);
      final vista = await comecar(b);
      vista.pedido.cancelar();
      final tela = _daTela(b);
      unawaited(b.servico.desligarSemUso());
      await b.comandos();
      expect(b.motor.fechado, isFalse);
      expect(await b.responder(), contains('go movetime 5000'));
      expect(await b.responder(), _semTrabalho);

      unawaited(b.servico.desligarSemUso());
      final outra = _daTela(b);
      await tester.pump();
      expect(b.processos.first.fechado, isTrue);
      expect(b.processos, hasLength(2));
      expect(await b.comandos(), contains('go movetime 5000'));
      await b.responder();
      unawaited(tela.cancel());
      unawaited(outra.cancel());
      await b.fechar();
    });
  });

  group('falhas', () {
    testWidgets('na vez da análise, o erro é dela, e a próxima abre outro', (
      tester,
    ) async {
      final b = _Bancada(tester);
      final vista = await comecar(b);
      b.motor.aoMorrer();
      await tester.pump();
      expect(vista.fim, 'motor_morreu');
      final outra = _Vista(b, _mateDoLouco);
      await b.comandos();
      expect(b.processos, hasLength(2));
      await terminar(b, outra);

      // Sem resposta no prazo.
      final muda = await comecar(b);
      await tester.pump(prazoDaPosicao);
      await tester.pump();
      expect(muda.fim, 'motor_nao_respondeu');
      expect(b.relatados, isEmpty, reason: 'quem pediu é que relata');

      b.aberturaFalha = true;
      final fechada = _Vista(b, _mateDoLouco);
      await tester.pump();
      expect(fechada.fim, 'motor_nao_abriu (StateError)');
      await b.fechar();
    });

    testWidgets('na vez de uma tela, o erro é dela, e a partida volta com o '
        'processo novo', (tester) async {
      final b = _Bancada(tester);
      final vista = await comecar(b);
      final erros = <String>[];
      final tela = _daTela(b, erros: erros);
      await b.comandos();
      await b.responder();
      b.motor.aoMorrer();
      await tester.pump();
      expect(erros, ['motor_morreu']);
      expect(vista.fim, isNull);
      await tester.pump(_umSegundo);
      expect(b.processos, hasLength(2));
      expect(await b.comandos(), contains('ucinewgame'));
      await terminar(b, vista);
      unawaited(tela.cancel());
      await b.fechar();
    });

    testWidgets(
      'sem "bestmove" depois do "stop" e com ninguém à espera: Diagnóstico',
      (tester) async {
        final b = _Bancada(tester);
        final vista = await comecar(b);
        vista.pedido.cancelar();
        await tester.pump();
        await tester.pump(prazoDoMotor);
        await tester.pump();
        expect(b.relatados, ['analisarPosicao: motor_nao_respondeu']);
        await b.fechar();
      },
    );

    testWidgets('posição que fecharia o app: a partida acaba sem chegar ao '
        'motor', (tester) async {
      final b = _Bancada(tester);
      final vista = _Vista(b, [
        chaveInicial,
        // 9 peões brancos.
        'rnbqkbnr/pppppppp/8/8/4P3/8/PPPPPPPP/RNBQKBNR w KQkq -',
      ]);
      await tester.pump();
      expect(vista.fim, 'motor_posicao_recusada');
      expect(b.processos, isEmpty);
      await b.fechar();
    });
  });

  testWidgets('uma por vez: a nova cancela a anterior', (tester) async {
    final b = _Bancada(tester);
    final primeira = await comecar(b);
    final segunda = _Vista(b, _mateDoLouco);
    expect(await b.comandos(), ['stop']);
    expect(primeira.fim, 'cancelada');
    expect(await b.responder(), ['ucinewgame', 'isready']);
    await terminar(b, segunda);
    await b.fechar();
  });

  testWidgets(
    'em segundo plano para, sem prazo; na volta, recomeça a partida',
    (tester) async {
      final b = _Bancada(tester);
      final vista = await comecar(b);
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
      expect(await b.comandos(), ['stop']);
      await tester.pump(const Duration(minutes: 5));
      expect(await b.responder(), _semTrabalho);
      expect(vista.fim, isNull);
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(await b.comandos(), ['ucinewgame', 'isready']);
      await terminar(b, vista);
      await b.fechar();
    },
  );

  group('com o serviço do Android ligado (C02b3)', () {
    testWidgets('a partida atravessa a ida e a volta, sem recomeçar', (
      tester,
    ) async {
      final b = _Bancada(tester);
      final vista = await comecar(b);
      b.servico.segundoPlano = true;
      sairDoApp();
      expect(await b.comandos(), _semTrabalho);
      expect(await b.responder(), _busca(_mateDoLouco[2]));
      voltarAoApp();
      expect(await b.comandos(), _semTrabalho);
      expect(await b.responder(), _busca(_mateDoLouco[3]));
      await b.responder();
      expect(vista.fim, startsWith('35 e2e4 e7e5|-35 e2e4 e7e5|'));
      await b.fechar();
    });

    testWidgets('com o app escondido, começa partidas, abre o motor e conta os '
        'prazos', (tester) async {
      final b = _Bancada(tester);
      b.servico.segundoPlano = true;
      sairDoApp();
      final vista = await comecar(b);
      await tester.pump(prazoDaPosicao);
      await tester.pump();
      expect(vista.fim, 'motor_nao_respondeu');
      b.aberturaFalha = true;
      final outra = _Vista(b, _mateDoLouco);
      await tester.pump();
      expect(outra.fim, 'motor_nao_abriu (StateError)');
      voltarAoApp();
      await b.fechar();
    });

    testWidgets('desligado com o app escondido, para; na volta, recomeça a '
        'partida', (tester) async {
      final b = _Bancada(tester);
      final vista = await comecar(b);
      b.servico.segundoPlano = true;
      sairDoApp();
      expect(await b.comandos(), _semTrabalho);
      b.servico.segundoPlano = false;
      expect(await b.comandos(), ['stop']);
      await tester.pump(const Duration(minutes: 5));
      expect(await b.responder(), _semTrabalho);
      expect(vista.fim, isNull);
      voltarAoApp();
      expect(await b.comandos(), ['ucinewgame', 'isready']);
      await terminar(b, vista);
      await b.fechar();
    });
  });
}
