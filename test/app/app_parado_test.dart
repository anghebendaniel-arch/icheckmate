// O app parado não trabalha (TEC-10): sem toque, nenhum quadro pedido, nenhuma
// consulta ao banco, nenhuma busca do Stockfish e nenhum Timer, em cada aba e
// depois de entrar e sair de Aprender, do treino e do Conferir. Nasceu do celular
// que esquentou no dia 31/12. O relógio é o do teste: 10 minutos em cada ponto.
//
// Os repertórios são menores que os da medição da sprint (3 de uns 3.000 lances e
// as cinco aberturas até o Ouro, com o mesmo resultado) para caber em 20 s.
import 'dart:async';
import 'dart:math';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor;
import 'package:drift/native.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/icheckmate_app.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/importacao_de_repertorio.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/aberturas.dart' show chaveDaPosicao;
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/uso_do_motor.dart';
import 'package:icheckmate/telas/aprender_abertura.dart';
import 'package:icheckmate/telas/estudo.dart';
import 'package:icheckmate/telas/montagem_tela.dart';
import 'package:icheckmate/telas/treino.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/aprender_de_teste.dart';
import '../apoio/aprender_no_app.dart'
    show comecarOTeste, relembrar, responderNoTreino, verETocar, voltar;
import '../apoio/arvore_de_teste.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/treino_no_app.dart'
    show caroKannDoApp, chave, esperar, telaDeCelular, tocar;

/// Conta as consultas.
class _Consultas extends QueryInterceptor {
  int quantas = 0;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String sql,
    List<Object?> valores,
  ) {
    quantas++;
    return super.runSelect(executor, sql, valores);
  }
}

/// Um Timer que se repete: sai de [vivos] ao ser cancelado.
class _Repetido implements Timer {
  _Repetido(this._timer, this.vivos) {
    vivos.add(this);
  }

  final Timer _timer;
  final Set<Timer> vivos;

  @override
  void cancel() {
    _timer.cancel();
    vivos.remove(this);
  }

  @override
  bool get isActive => _timer.isActive;

  @override
  int get tick => _timer.tick;
}

/// Partidas sorteadas, até uns [quantos] lances diferentes.
String _pgnGrande(int semente, int quantos) {
  final sorteio = Random(semente);
  final texto = StringBuffer();
  final vistos = <String>{};
  while (vistos.length < quantos) {
    texto.write('[Event "x"]\n\n');
    Position posicao = Chess.initial;
    for (var i = 0; i < 30 && !posicao.isGameOver; i++) {
      final lances = [
        for (final MapEntry(key: de, value: casas)
            in posicao.legalMoves.entries)
          for (final para in casas.squares)
            if (posicao.board.roleAt(de) != Role.pawn ||
                (para.rank != Rank.first && para.rank != Rank.eighth))
              NormalMove(from: de, to: para),
      ];
      // No começo, poucos caminhos: as linhas se juntam numa árvore.
      final ate = i < 10 ? min(2, lances.length) : lances.length;
      final (depois, san) = posicao.makeSan(lances[sorteio.nextInt(ate)]);
      texto.write(i.isEven ? '${i ~/ 2 + 1}. $san ' : '$san ');
      posicao = depois;
      vistos.add(posicao.fen);
    }
    texto.write('*\n\n');
  }
  return texto.toString();
}

void main() {
  testWidgets('sem toque, 10 minutos sem quadro, sem consulta ao banco, sem '
      'Stockfish e sem Timer', (tester) async {
    final repetidos = <Timer>{};
    var timers = 0;
    await runZoned(
      () => _roteiro(tester, timers: () => timers, repetidos: repetidos),
      zoneSpecification: ZoneSpecification(
        createTimer: (_, pai, zona, espera, funcao) {
          if (espera > Duration.zero) timers++;
          return pai.createTimer(zona, espera, funcao);
        },
        createPeriodicTimer: (_, pai, zona, espera, funcao) =>
            _Repetido(pai.createPeriodicTimer(zona, espera, funcao), repetidos),
      ),
    );
  });
}

Future<void> _roteiro(
  WidgetTester tester, {
  required int Function() timers,
  required Set<Timer> repetidos,
}) async {
  telaDeCelular(tester);
  final consultas = _Consultas();
  final preferencias = Preferencias.emMemoria();
  final motor = MotorFalso(responderTudo: true);
  final base = baseDeLancesDeVerdade();
  final nomes = baseDeAberturasDeVerdade();
  late int emAprender;
  final banco = (await tester.runAsync(() async {
    final banco = BancoDoApp(NativeDatabase.memory().interceptWith(consultas));
    for (var i = 0; i < 3; i++) {
      await ImportacaoDeRepertorio(banco).importar(
        lerPgn(_pgnGrande(i, 200)),
        nome: 'Grande $i',
        descricao: '',
        cor: CorDoRepertorio.brancas,
      );
    }
    final pequeno = await RepositorioDeRepertorios(banco)
        .criar(nome: 'Pequeno', descricao: '', cor: CorDoRepertorio.pretas);
    for (final linha in caroKannDoApp) {
      await gravarLinha(RepositorioDaArvore(banco), pequeno, linha);
    }
    for (final nome in [
      'Sicilian Defense',
      'Italian Game',
      'London System',
      "Queen's Gambit",
      'Caro-Kann Defense',
    ]) {
      emAprender = await prepararEmAprender(
        banco,
        preferencias,
        nome,
        base: base,
        aberturas: nomes,
        feitas: (_) => 2,
      );
    }
    return banco;
  }))!;
  await abrirAppDeTeste(
    tester,
    banco: banco,
    base: nomes,
    baseDeLances: () async => base,
    motor: motor,
    preferencias: preferencias,
    abaInicial: ICheckmateApp.abaDeFabrica,
  );

  /// Tudo o que o app fez até agora: consultas, buscas e Timers.
  (int, int, int) feito() => (
    consultas.quantas,
    motor.pedidos.length + motor.partidasPedidas.length,
    timers(),
  );

  Future<void> medir(String onde) async {
    // Assentar: as contas, os avisos no pé da tela e as animações terminam.
    await esperar(tester);
    await tester.pump(const Duration(seconds: 15));
    await esperar(tester);
    expect(repetidos, isEmpty, reason: '$onde: um Timer que se repete');
    final antes = feito();
    // Sem o quadro forçado do pump: um pedido pelo app fica à vista.
    await tester.binding.delayed(const Duration(minutes: 10));
    expect(
      SchedulerBinding.instance.hasScheduledFrame,
      isFalse,
      reason: '$onde: um quadro pedido',
    );
    // O que o banco ainda tivesse por responder.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    expect(
      feito(),
      antes,
      reason: '$onde: consultas, buscas do Stockfish ou Timers',
    );
  }

  Future<void> medirAsAbas(String quando) async {
    for (final aba in [
      'aprender',
      'meus-treinos',
      'analise',
      'tabuleiro-livre',
      'configuracoes',
    ]) {
      await tocar(tester, 'aba-$aba');
      await medir('$quando, aba $aba');
    }
  }

  // Quem mede enxerga: um Timer que se repete e pede quadros aparece.
  final deTeste = Timer.periodic(
    const Duration(minutes: 1),
    (_) => SchedulerBinding.instance.scheduleFrame(),
  );
  expect(repetidos, hasLength(1));
  await tester.binding.delayed(const Duration(minutes: 2));
  expect(SchedulerBinding.instance.hasScheduledFrame, isTrue);
  deTeste.cancel();

  await medirAsAbas('ao abrir');

  // Uma sessão de Aprender, deixada pelo X, pelo gesto e pelo fim.
  await tocar(tester, 'aba-aprender');
  await tocar(tester, 'aprender-$emAprender');
  await tocar(tester, 'aprender-treinar');
  expect(find.byType(TelaDaMontagem), findsOneWidget);
  await tocar(tester, 'montagem-sair');
  expect(find.byType(TelaDaAbertura), findsOneWidget);
  await medir('depois do X da montagem');
  await tocar(tester, 'aprender-treinar');
  await voltar(tester);
  expect(find.byType(TelaDaAbertura), findsOneWidget);
  await medir('depois do gesto na montagem');

  await tocar(tester, 'aprender-treinar');
  Future<String> doRepertorio(String tabuleiro) async {
    final fen = tester.widget<Chessboard>(chave(tabuleiro)).controller.game.fen;
    final arvore = (await tester.runAsync(
      () => RepositorioDaArvore(banco).lerArvore(emAprender),
    ))!;
    final posicao = chaveDaPosicao(Chess.fromSetup(Setup.parseFen(fen)));
    return arvore.guardadosEm(posicao).first.uci;
  }

  var medida = false;
  for (
    var i = 0;
    i < 40 && find.byType(TelaDaMontagem).evaluate().isNotEmpty;
    i++
  ) {
    if (chave('relembrar-frase').evaluate().isNotEmpty) {
      await relembrar(tester, [await doRepertorio('montagem-tabuleiro')]);
      await tester.pump(const Duration(seconds: 1));
      await esperar(tester);
      continue;
    }
    final linhas = find.byWidgetPredicate(
      (w) => switch (w.key) {
        ValueKey<String>(:final value) => value.startsWith('guardar-'),
        _ => false,
      },
    );
    if (linhas.evaluate().isNotEmpty) {
      if (!medida) await medir('numa pergunta da montagem');
      medida = true;
      await verETocar(tester, linhas.first);
    }
    await tester.pump(const Duration(seconds: 3));
    await esperar(tester);
  }
  expect(medida, isTrue);
  expect(find.byType(TelaDoTreino), findsOneWidget);
  await comecarOTeste(tester);
  for (var i = 0; i < 40 && chave('fim-concluir').evaluate().isEmpty; i++) {
    await tester.pump(const Duration(seconds: 2));
    if (chave('fim-concluir').evaluate().isNotEmpty) break;
    await responderNoTreino(tester, await doRepertorio('treino-tabuleiro'));
  }
  await medir('no fim da variante');
  await verETocar(tester, chave('fim-concluir'));
  expect(find.byType(TelaDaAbertura), findsOneWidget);
  await medir('depois do fim da variante');
  // A aba Livro (R17), com a conta feita.
  await tocar(tester, 'aba-livro');
  final livro = tester
      .widget<TelaDaAbertura>(find.byType(TelaDaAbertura))
      .fluxo
      .contas
      .livro;
  for (var i = 0; i < 2000 && livro.livro(emAprender) == null; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(livro.livro(emAprender), isNotNull);
  await medir('no Livro, antes do Bronze');
  await tocar(tester, 'livro-abrir');
  await medir('no Livro aberto');
  await voltar(tester);

  // O estudo, um treino e o Conferir.
  await tocar(tester, 'aba-meus-treinos');
  await tester.scrollUntilVisible(
    find.text('Pequeno'),
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(find.text('Pequeno'));
  await esperar(tester);
  expect(find.byType(TelaDoEstudo), findsOneWidget);
  await medir('no estudo');
  await tocar(tester, 'treinar');
  await tocar(tester, 'treinar-tudo');
  expect(find.byType(TelaDoTreino), findsOneWidget);
  await tester.pump(const Duration(seconds: 3));
  await medir('no treino, esperando o lance');
  await tocar(tester, 'treino-fechar');
  await medir('depois do treino');
  await tocar(tester, 'estudo-menu');
  await tocar(tester, 'estudo-conferir');
  await tocar(tester, 'conferir-comecar');
  await medir('no Conferir terminado');
  await voltar(tester);
  await voltar(tester);
  await medirAsAbas('no fim');
  // Quem pediu ao Stockfish: a sessão da variante e a conferência.
  expect(motor.usos.toSet(), {UsoDoMotor.aprender, UsoDoMotor.conferir});
  await fecharApp(tester, banco);
}
