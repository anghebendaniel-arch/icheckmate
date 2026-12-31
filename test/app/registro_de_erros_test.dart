// O registro do Diagnóstico (TEC-03): grava, relê do disco, o último vence,
// limpa, tolera arquivo corrompido e falha de gravação sem laço. O
// capturador do main.dart põe cada erro relatado na área da ação e mantém o
// tratador anterior.
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:sqlite3/common.dart' show SqliteException;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory pasta;
  late File arquivo;
  final agora = DateTime(2026, 12, 22, 14, 5);

  setUp(() {
    pasta = Directory.systemTemp.createTempSync('registro_de_erros');
    arquivo = File('${pasta.path}/$nomeDoArquivoDoRegistro');
  });
  tearDown(() => pasta.deleteSync(recursive: true));

  Future<RegistroDeErros> abrir() =>
      RegistroDeErros.abrir(arquivo, agora: () => agora);

  test('arquivo ausente: sem erros', () async {
    expect((await abrir()).erros, isEmpty);
  });

  test('grava e relê do disco ao abrir de novo', () async {
    final registro = await abrir();
    registro.registrar(AcaoDoApp.gravarRepertorio, StateError('disco cheio'));
    await registro.gravado;

    final relido = await abrir();
    expect(relido.quantidade, 1);
    expect(
      relido.erros[AreaDoDiagnostico.repertorios],
      ErroRegistrado(
        quando: agora,
        acao: AcaoDoApp.gravarRepertorio,
        mensagem: 'StateError: disco cheio',
      ),
    );
    expect(File('${arquivo.path}.tmp').existsSync(), isFalse);
  });

  test('dois erros na mesma área: fica o último', () async {
    final registro = await abrir();
    registro
      ..registrar(AcaoDoApp.gravarRepertorio, StateError('1º'))
      ..registrar(AcaoDoApp.gravarLance, StateError('2º'))
      ..registrar(AcaoDoApp.carregarAberturas, StateError('base'));
    await registro.gravado;

    final relido = await abrir();
    expect(relido.quantidade, 2);
    expect(
      relido.erros[AreaDoDiagnostico.repertorios]!.acao,
      AcaoDoApp.gravarLance,
    );
    expect(
      relido.erros[AreaDoDiagnostico.aberturas]!.mensagem,
      'StateError: base',
    );
  });

  test('vários erros seguidos, durante a gravação: o disco fica com o estado '
      'mais novo', () async {
    final registro = await abrir();
    for (var i = 0; i < 20; i++) {
      registro.registrar(
        AcaoDoApp.values[i % AcaoDoApp.values.length],
        StateError('erro $i'),
      );
    }
    await registro.gravado;
    expect((await abrir()).erros, registro.erros);
  });

  group('o mesmo erro de novo (TEC-10)', () {
    late RegistroDeErros registro;
    late int avisos;
    late DateTime hora;

    setUp(() {
      hora = DateTime(2026, 12, 31, 10);
      avisos = 0;
      registro = RegistroDeErros.emMemoria(agora: () => hora)
        ..addListener(() => avisos++);
    });

    /// Registra e deixa passar o quadro do aviso, se foi pedido.
    Future<void> registrar(
      WidgetTester tester,
      String erro, [
      AcaoDoApp acao = AcaoDoApp.lerVersao,
    ]) async {
      registro.registrar(acao, StateError(erro));
      if (SchedulerBinding.instance.hasScheduledFrame) await tester.pump();
    }

    testWidgets('em menos de 1 minuto não grava nem avisa; depois, sim', (
      tester,
    ) async {
      final primeira = hora;
      DateTime quando() => registro.erros[AreaDoDiagnostico.outros]!.quando;
      await registrar(tester, 'x');
      for (var i = 0; i < 59; i++) {
        hora = hora.add(const Duration(seconds: 1));
        await registrar(tester, 'x');
      }
      expect((avisos, quando()), (1, primeira));
      hora = hora.add(const Duration(seconds: 1));
      await registrar(tester, 'x');
      expect((avisos, quando()), (2, hora));
    });

    testWidgets('outra mensagem, outra ação, depois do "Limpar" ou com o '
        'relógio para trás: valem na hora', (tester) async {
      await registrar(tester, 'x');
      await registrar(tester, 'y');
      await registrar(tester, 'x', AcaoDoApp.copiarBanco);
      expect(avisos, 3);
      // Dois que se alternam também não fazem laço.
      await registrar(tester, 'x');
      await registrar(tester, 'y');
      expect(avisos, 3);
      registro.limpar();
      await tester.pump();
      await registrar(tester, 'x');
      expect((avisos, registro.quantidade), (5, 1));
      hora = hora.subtract(const Duration(hours: 2));
      await registrar(tester, 'x');
      expect(avisos, 6);
    });
  });

  testWidgets('um erro lançado por quem o aviso refaz não vira um laço de '
      'quadros (TEC-10)', (tester) async {
    final registro = RegistroDeErros.emMemoria();
    final anterior = FlutterError.onError;
    FlutterError.onError = (_) {};
    final desinstalar = instalarCapturadorDeErros(registro);
    var avisos = 0;
    registro.addListener(() => avisos++);
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: registro,
        builder: (_, _) => throw StateError('ao montar'),
      ),
    );
    var quadros = 0;
    while (quadros < 100 && SchedulerBinding.instance.hasScheduledFrame) {
      await tester.pump(const Duration(milliseconds: 16));
      quadros++;
    }
    desinstalar();
    FlutterError.onError = anterior;
    // Sem o freio, um quadro e um aviso por vez, sem fim.
    expect(quadros, lessThan(5));
    expect(avisos, 1);
    expect(registro.quantidade, 1);
  });

  test('limpar apaga os registros, também no meio de uma gravação', () async {
    final registro = await abrir();
    registro
      ..registrar(AcaoDoApp.copiarBanco, StateError('x'))
      ..limpar();
    await registro.gravado;
    expect(registro.erros, isEmpty);
    expect((await abrir()).erros, isEmpty);
  });

  test('arquivo corrompido: abre sem erros', () async {
    arquivo.writeAsStringSync('{isto não é json');
    expect((await abrir()).erros, isEmpty);
    arquivo.writeAsStringSync('[1, 2]');
    expect((await abrir()).erros, isEmpty);
  });

  test('área ou ação desconhecida (versão mais nova): só aquele item é '
      'ignorado', () async {
    arquivo.writeAsStringSync('''{
      "repertorios_ultimo_erro": {"quando": "2026-12-22T14:05:00.000",
        "acao": "gravarRepertorio", "mensagem": "m"},
      "aberturas_ultimo_erro": {"quando": "2026-12-22T14:05:00.000",
        "acao": "acaoDoFuturo", "mensagem": "m"},
      "nuvem_ultimo_erro": {"quando": "2026-12-22T14:05:00.000",
        "acao": "gravarRepertorio", "mensagem": "m"},
      "outros_ultimo_erro": {"quando": 5, "acao": "lerVersao"}
    }''');
    final registro = await abrir();
    expect(registro.erros.keys, [AreaDoDiagnostico.repertorios]);
  });

  test('falha ao gravar: fica em memória, não lança e não vira outro '
      'registro (sem laço)', () async {
    // A pasta do arquivo não existe: toda gravação falha.
    final semPasta = File('${pasta.path}/nao/existe/$nomeDoArquivoDoRegistro');
    final registro = await RegistroDeErros.abrir(semPasta, agora: () => agora);
    final anterior = FlutterError.onError;
    final recebidos = <FlutterErrorDetails>[];
    FlutterError.onError = recebidos.add;
    final desinstalar = instalarCapturadorDeErros(registro);
    addTearDown(() {
      desinstalar();
      FlutterError.onError = anterior;
    });

    relatarErro(
      StateError('disco cheio'),
      StackTrace.current,
      AcaoDoApp.gravarRepertorio,
    );
    await registro.gravado;
    await Future<void>.delayed(Duration.zero);

    expect(recebidos, hasLength(1));
    expect(registro.quantidade, 1);
    expect(semPasta.existsSync(), isFalse);
  });

  test('o arquivo não guarda a pilha nem o texto do erro além da mensagem '
      'técnica', () async {
    final registro = await abrir();
    registro.registrar(
      AcaoDoApp.gravarRepertorio,
      ArgumentError.value('Nome Secreto', 'nome', 'vazio'),
    );
    await registro.gravado;
    final texto = arquivo.readAsStringSync();
    expect(texto, isNot(contains('Nome Secreto')));
    expect(texto, contains('repertorios_ultimo_erro'));
  });

  group('capturador', () {
    late FlutterExceptionHandler? anterior;
    late ErrorCallback? anteriorDaPlataforma;
    late List<FlutterErrorDetails> recebidos;
    late RegistroDeErros registro;
    late VoidCallback desinstalar;

    setUp(() {
      anterior = FlutterError.onError;
      anteriorDaPlataforma = PlatformDispatcher.instance.onError;
      recebidos = [];
      FlutterError.onError = recebidos.add;
      registro = RegistroDeErros.emMemoria(agora: () => agora);
      desinstalar = instalarCapturadorDeErros(registro);
    });
    tearDown(() {
      desinstalar();
      FlutterError.onError = anterior;
      PlatformDispatcher.instance.onError = anteriorDaPlataforma;
    });

    test('relatarErro: a área da ação, uma vez só, e o tratador anterior '
        'continua', () {
      relatarErro(StateError('x'), StackTrace.current, AcaoDoApp.lerVersao);
      expect(registro.erros.keys, [AreaDoDiagnostico.outros]);
      expect(registro.erros.values.single.acao, AcaoDoApp.lerVersao);
      // Ao log vai só a mensagem técnica, com a pilha (P03c).
      expect(recebidos.single.exception, 'StateError: x');
      expect(recebidos.single.stack, isNotNull);
      expect('${recebidos.single}', contains('AcaoDoApp.lerVersao'));
    });

    test('erro não previsto vai a Outros, "Durante o uso do app"', () {
      FlutterError.reportError(FlutterErrorDetails(exception: StateError('y')));
      expect(
        registro.erros[AreaDoDiagnostico.outros]!.acao,
        AcaoDoApp.usoDoApp,
      );
      expect(recebidos, hasLength(1));
    });

    test('PlatformDispatcher.onError registra e devolve o do anterior', () {
      desinstalar();
      PlatformDispatcher.instance.onError = (_, _) => true;
      desinstalar = instalarCapturadorDeErros(registro);
      final tratado = PlatformDispatcher.instance.onError!(
        StateError('z'),
        StackTrace.current,
      );
      expect(tratado, isTrue);
      expect(
        registro.erros[AreaDoDiagnostico.outros]!.acao,
        AcaoDoApp.usoDoApp,
      );
    });

    group('o log não recebe dados do repertório (P03c)', () {
      final doBanco = SqliteException(
        extendedResultCode: 13,
        message: 'database or disk is full',
        causingStatement: 'UPDATE lances SET comentario = ?',
        parametersToStatement: ['Texto secreto'],
      );
      const mensagem = 'SqliteException(13): database or disk is full';

      void conferirOLog() {
        final detalhes = recebidos.single;
        expect('${detalhes.exception}', mensagem);
        expect(detalhes.toString(), isNot(contains('secreto')));
        expect(
          detalhes.toDiagnosticsNode().toStringDeep(),
          isNot(contains('secreto')),
        );
        expect(detalhes.stack, isNotNull);
        expect(registro.erros.values.single.mensagem, mensagem);
      }

      test('erro do banco com ação', () {
        expect('$doBanco', contains('Texto secreto'));
        relatarErro(doBanco, StackTrace.current, AcaoDoApp.gravarComentario);
        conferirOLog();
        expect(registro.erros.values.single.acao, AcaoDoApp.gravarComentario);
        expect((recebidos.single as DetalhesDoErroDoApp).library, 'iCheckmate');
      });

      test('erro do banco sem ação', () {
        FlutterError.reportError(
          FlutterErrorDetails(exception: doBanco, stack: StackTrace.current),
        );
        conferirOLog();
      });

      test('erro de outro tipo sem ação segue inteiro', () {
        final erro = StateError('layout');
        final detalhes = FlutterErrorDetails(exception: erro);
        FlutterError.reportError(detalhes);
        expect(recebidos.single, same(detalhes));
      });

      test('PlatformDispatcher sem tratador anterior: o do banco vai ao log '
          'só com a mensagem; outro tipo continua com o motor', () {
        desinstalar();
        PlatformDispatcher.instance.onError = null;
        desinstalar = instalarCapturadorDeErros(registro);
        final log = <String?>[];
        final original = debugPrint;
        debugPrint = (texto, {wrapWidth}) => log.add(texto);
        try {
          final pilha = StackTrace.current;
          final tratar = PlatformDispatcher.instance.onError!;
          expect(tratar(StateError('z'), pilha), isFalse);
          expect(log, isEmpty);
          expect(tratar(doBanco, pilha), isTrue);
          expect(log.single, 'iCheckmate: $mensagem\n$pilha');
        } finally {
          debugPrint = original;
        }
      });
    });

    test('desinstalar põe os tratadores anteriores de volta', () {
      desinstalar();
      expect(FlutterError.onError, recebidos.add);
      FlutterError.reportError(FlutterErrorDetails(exception: StateError('w')));
      expect(registro.erros, isEmpty);
      expect(recebidos, hasLength(1));
      desinstalar = () {};
    });
  });

  testWidgets('avisa as telas depois do quadro, nunca na hora', (tester) async {
    final registro = RegistroDeErros.emMemoria();
    var avisos = 0;
    registro.addListener(() => avisos++);
    registro
      ..registrar(AcaoDoApp.gravarLance, StateError('a'))
      ..registrar(AcaoDoApp.apagarLance, StateError('b'));
    expect(avisos, 0);
    await tester.pump();
    expect(avisos, 1);
  });
}
