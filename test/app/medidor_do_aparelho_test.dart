// O medidor do aparelho (TEC-10) com um canal falso: quanto o Stockfish calculou
// no dia, o vigia, o "agora" do Diagnóstico, o calor e o arquivo. A regra do vigia:
// vigia_do_processador_test.dart. O lado Android: o cenário parado_de_verdade.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/arquivo_do_medidor.dart';
import 'package:icheckmate/app/canal_do_processador.dart';
import 'package:icheckmate/app/medidor.dart';
import 'package:icheckmate/app/medidor_do_aparelho.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/erro_do_medidor.dart';
import 'package:icheckmate/dominio/vigia_do_processador.dart';

import '../apoio/motor_falso.dart';

/// Um aparelho que usa sempre [porcento] de um núcleo.
class _CanalFalso implements CanalDoProcessador {
  _CanalFalso(this._relogio);

  final Duration Function() _relogio;
  Duration _lidoEm = Duration.zero;
  Duration _usado = Duration.zero;
  double porcento = 2;
  bool falha = false;
  int medidas = 0;
  CalorDoCelular calorDeAgora = CalorDoCelular.normal;
  void Function(CalorDoCelular)? mudou;

  @override
  Future<LeituraDoProcessador> medir() async {
    medidas++;
    if (falha) throw const ErroDoMedidor('nao_mediu');
    final agora = _relogio();
    _usado += (agora - _lidoEm) * (porcento / 100);
    _lidoEm = agora;
    return (usado: _usado, relogio: agora);
  }

  @override
  Future<CalorDoCelular> calor({
    required void Function(CalorDoCelular) aoMudar,
  }) async {
    if (falha) throw const ErroDoMedidor('sem_calor');
    mudou = aoMudar;
    return calorDeAgora;
  }

  @override
  Future<bool> encerrar() async => false;
}

class _MotorQueFecha extends MotorFalso {
  bool preso = false;

  @override
  Future<void> desligarSemUso() async {
    vezesSemUso++;
    estado.value = (
      processo: preso ? ProcessoAgora.naoFechou : ProcessoAgora.fechado,
      uso: null,
    );
  }
}

class _Bancada {
  _Bancada(this.tester, {Future<Directory> Function()? pasta}) {
    final comeco = tester.binding.clock.now();
    Duration relogio() => tester.binding.clock.now().difference(comeco);
    canal = _CanalFalso(relogio);
    medidor = MedidorDoAparelho(
      motor: motor,
      canal: canal,
      arquivo: ArquivoDoMedidor(pasta: pasta),
      dataEHora: () => dia.add(relogio()),
      relogio: relogio,
    )..aba = 'aprender';
    final anterior = FlutterError.onError;
    FlutterError.onError = (detalhes) {
      if (detalhes is! DetalhesDoErroDoApp) return anterior!(detalhes);
      relatados.add('${detalhes.acao.name}: ${detalhes.exception}');
    };
    addTearDown(() => FlutterError.onError = anterior);
  }

  final WidgetTester tester;
  DateTime dia = DateTime(2026, 12, 31, 14);
  final motor = _MotorQueFecha();
  late final _CanalFalso canal;
  late final MedidorDoAparelho medidor;
  final List<String> relatados = [];
  bool buscando = false;

  Future<void> comecar() async {
    medidor.comecar(buscandoPartidas: () => buscando);
    await tester.pump();
  }

  void calcular(UsoDoMotor? uso) =>
      motor.estado.value = (processo: ProcessoAgora.aberto, uso: uso);

  /// Passa o tempo de meio em meio minuto, como o Timer do vigia.
  Future<void> passar(Duration quanto) async {
    for (
      var t = Duration.zero;
      t < quanto;
      t += MedidorDoAparelho.entreOlhadas
    ) {
      await tester.pump(MedidorDoAparelho.entreOlhadas);
    }
  }

  String get hoje =>
      [for (final m in medidor.hoje.value.minutos) '${m.uso.name} ${m.minutos}']
          .join(', ');

  void sair() => tester.binding
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
    ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
  void voltar() => tester.binding
    ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

const _dois = Duration(minutes: 2);
const _tres = Duration(minutes: 3);

void main() {
  testWidgets('soma o tempo de cada uso, do começo ao fim da busca; à '
      'meia-noite, do zero', (tester) async {
    final b = _Bancada(tester);
    await b.comecar();
    b.calcular(UsoDoMotor.aprender);
    await tester.pump(const Duration(seconds: 70));
    b.calcular(null);
    await tester.pump(const Duration(minutes: 5));
    b.calcular(UsoDoMotor.tabuleiro);
    await tester.pump(const Duration(seconds: 15));
    // De um uso direto para o outro.
    b.calcular(UsoDoMotor.aprender);
    await tester.pump(const Duration(seconds: 45));
    expect(b.hoje, 'aprender 2, tabuleiro 1');
    b.calcular(null);
    expect(
      b.medidor.hoje.value.tempos[UsoDoMotor.aprender],
      const Duration(seconds: 115),
    );
    b.dia = DateTime(2027);
    await tester.pump(MedidorDoAparelho.entreOlhadas);
    expect(b.hoje, '');
    b.medidor.fechar();
  });

  group('o vigia', () {
    testWidgets('anota a porcentagem, a hora e a aba; o Stockfish estava '
        'parado', (tester) async {
      final b = _Bancada(tester);
      await b.comecar();
      b.canal.porcento = 92;
      await b.passar(const Duration(seconds: 90));
      expect(b.medidor.semMotivo.value, isNull);
      await b.passar(const Duration(seconds: 30));
      final vez = b.medidor.semMotivo.value!;
      expect(
        (vez.porcento, vez.aba, vez.stockfish),
        (92, 'aprender', StockfishNoTrabalho.parado),
      );
      expect(vez.quando, DateTime(2026, 12, 31, 14, 2));
      expect(b.motor.vezesSemUso, 0);

      b.medidor.limpar();
      expect(b.medidor.semMotivo.value, isNull);
      b.medidor.fechar();
    });

    testWidgets('toque, busca do Stockfish ou de partidas: não é sem motivo', (
      tester,
    ) async {
      final b = _Bancada(tester);
      await tester.pumpWidget(const SizedBox.expand());
      await b.comecar();
      b.canal.porcento = 150;
      for (var i = 0; i < 6; i++) {
        await tester.tapAt(const Offset(50, 50));
        await b.passar(const Duration(minutes: 1));
      }
      expect(b.medidor.semMotivo.value, isNull);
      b.calcular(UsoDoMotor.analise);
      await b.passar(_tres);
      b.calcular(null);
      b.buscando = true;
      await b.passar(_tres);
      b.buscando = false;
      await b.passar(_dois);
      expect(b.medidor.semMotivo.value, isNull);
      await b.passar(const Duration(seconds: 30));
      expect(b.medidor.semMotivo.value, isNotNull);
      b.medidor.fechar();
    });

    testWidgets('fora da tela, com o processo ainda aberto: fecha o '
        'Stockfish', (tester) async {
      final b = _Bancada(tester);
      await b.comecar();
      b.calcular(null);
      b.sair();
      b.canal.porcento = 100;
      await b.passar(_tres);
      final vez = b.medidor.semMotivo.value!;
      expect(b.motor.vezesSemUso, 1);
      expect(
        (vez.aba, vez.stockfish),
        (null, StockfishNoTrabalho.fechadoAgora),
      );
      b.voltar();
      b.medidor.fechar();
    });

    testWidgets('o Stockfish que não fecha: antes, ou agora', (tester) async {
      for (final antes in [true, false]) {
        final b = _Bancada(tester);
        await b.comecar();
        b.motor
          ..preso = true
          ..estado.value = (
            processo: antes ? ProcessoAgora.naoFechou : ProcessoAgora.aberto,
            uso: null,
          );
        b.canal.porcento = 100;
        await b.passar(_tres);
        expect(
          b.medidor.semMotivo.value!.stockfish,
          StockfishNoTrabalho.naoFechou,
        );
        // A fase, lida de novo a cada olhada.
        expect(b.motor.vezesRelido, greaterThan(4));
        expect(b.motor.vezesSemUso, antes ? 0 : 1);
        b.medidor.fechar();
      }
    });
  });

  testWidgets('o "agora" só mede com o Diagnóstico à vista, a cada 2 s', (
    tester,
  ) async {
    final b = _Bancada(tester);
    await b.comecar();
    final antes = b.canal.medidas;
    b.medidor.olhando = true;
    await tester.pump();
    expect(b.medidor.agora.value, medindo);
    await tester.pump(const Duration(seconds: 2));
    expect(b.medidor.agora.value.porcento, closeTo(2, 0.01));
    expect(b.canal.medidas, antes + 2);
    b.canal.porcento = 40;
    await tester.pump(const Duration(seconds: 2));
    expect(b.medidor.agora.value.porcento, closeTo(40, 0.01));
    b.medidor.olhando = false;
    await tester.pump(const Duration(seconds: 20));
    expect(b.canal.medidas, antes + 3);
    // De novo: do começo, sem o número velho.
    b.medidor.olhando = true;
    expect(b.medidor.agora.value, medindo);
    b.medidor.fechar();
  });

  testWidgets(
    'o canal falha: "não deu", calor sem informação, e um relato só',
    (tester) async {
      final b = _Bancada(tester);
      b.canal.falha = true;
      await b.comecar();
      b.medidor.olhando = true;
      await tester.pump(const Duration(seconds: 2));
      expect(b.medidor.agora.value, (porcento: null, falhou: true));
      expect(b.medidor.calor.value, CalorDoCelular.naoInforma);
      await b.passar(const Duration(minutes: 5));
      expect(b.relatados, ['medirProcessador: sem_calor']);
      b.medidor.fechar();
    },
  );

  testWidgets('o calor: ao abrir, quando muda e de novo na volta ao app', (
    tester,
  ) async {
    final b = _Bancada(tester);
    b.canal.calorDeAgora = CalorDoCelular.morno;
    await b.comecar();
    expect(b.medidor.calor.value, CalorDoCelular.morno);
    b.canal.mudou!(CalorDoCelular.quente);
    expect(b.medidor.calor.value, CalorDoCelular.quente);
    b.canal.calorDeAgora = CalorDoCelular.normal;
    b
      ..sair()
      ..voltar();
    await tester.pump();
    expect(b.medidor.calor.value, CalorDoCelular.normal);
    b.medidor.fechar();
  });

  group('o arquivo', () {
    late Directory pasta;
    late File arquivo;
    setUp(() {
      pasta = Directory.systemTemp.createTempSync('medidor');
      arquivo = File('${pasta.path}/$nomeDoArquivoDoMedidor');
    });
    tearDown(() => pasta.deleteSync(recursive: true));

    /// Deixa o disco trabalhar: o relógio do teste não anda com ele.
    Future<void> disco(WidgetTester tester) async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
    }

    int noArquivo() =>
        medidaDoJson(arquivo.readAsStringSync())
            .hoje!
            .tempos[UsoDoMotor.analise]!
            .inMilliseconds;

    testWidgets(
      'soma ao que já estava lá; no máximo uma gravação por minuto, e '
      'outra ao sair da tela',
      (tester) async {
        arquivo.writeAsStringSync(
          '{"stockfish_do_dia":{"dia":"2026-12-31",'
          '"milissegundos":{"analise":60000}},"trabalho_sem_motivo":'
          '{"quando":"2026-12-31T09:00:00.000","porcento":70,'
          '"stockfish":"parado"}}',
        );
        final b = _Bancada(tester, pasta: () async => pasta);
        await b.comecar();
        await disco(tester);
        expect(b.hoje, 'analise 1');
        expect(b.medidor.semMotivo.value!.porcento, 70);

        Future<void> umaBusca() async {
          b.calcular(UsoDoMotor.analise);
          await tester.pump(const Duration(seconds: 5));
          b.calcular(null);
          await disco(tester);
        }

        await umaBusca();
        expect(noArquivo(), 65000);
        await umaBusca();
        expect(noArquivo(), 65000, reason: 'menos de 1 minuto');
        b.sair();
        await disco(tester);
        expect(noArquivo(), 70000);
        // Fora da tela, na hora.
        await umaBusca();
        expect(noArquivo(), 75000);
        b.voltar();
        await umaBusca();
        expect(noArquivo(), 75000);
        await tester.pump(const Duration(minutes: 1));
        await tester.pump(MedidorDoAparelho.entreOlhadas);
        await disco(tester);
        expect(noArquivo(), 80000, reason: 'o vigia grava o que sobrou');

        // "Limpar" fica no arquivo, e o Stockfish de hoje também.
        b.medidor.limpar();
        await disco(tester);
        expect(arquivo.readAsStringSync(), isNot(contains('sem_motivo')));
        expect(noArquivo(), 80000);
        expect(b.relatados, isEmpty);
        b.medidor.fechar();
      },
    );

    testWidgets('ausente, estragado ou de outro dia: do zero', (tester) async {
      for (final texto in [
        null,
        'x',
        '{"stockfish_do_dia":{"dia":"2026-12-30",'
            '"milissegundos":{"analise":60000}}}',
      ]) {
        if (texto != null) arquivo.writeAsStringSync(texto);
        final b = _Bancada(tester, pasta: () async => pasta);
        await b.comecar();
        await disco(tester);
        expect(b.hoje, '');
        expect(b.medidor.semMotivo.value, isNull);
        expect(b.relatados, isEmpty);
        b.medidor.fechar();
      }
    });
  });

  group('o canal do Android', () {
    const canal = MethodChannel('app.icheckmate/processador');
    TestDefaultBinaryMessenger mensageiro() =>
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    test('lê o processador e o calor, avisa quando muda, e cada código vira '
        'ErroDoMedidor', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      Object? calor = 1;
      String? falha;
      mensageiro().setMockMethodCallHandler(canal, (pedido) async {
        if (falha case final codigo?) throw PlatformException(code: codigo);
        return switch (pedido.method) {
          'medir' => {'usado': 1234, 'relogio': 5000},
          'calor' => calor,
          'encerrar' => false,
          _ => throw MissingPluginException(),
        };
      });
      addTearDown(() => mensageiro().setMockMethodCallHandler(canal, null));
      final android = CanalDoProcessadorDoAndroid();
      expect(await android.medir(), (
        usado: const Duration(milliseconds: 1234),
        relogio: const Duration(seconds: 5),
      ));
      final mudancas = <CalorDoCelular>[];
      expect(await android.calor(aoMudar: mudancas.add), CalorDoCelular.morno);
      await mensageiro().handlePlatformMessage(
        canal.name,
        canal.codec.encodeMethodCall(const MethodCall('calor', 3)),
        (_) {},
      );
      expect(mudancas, [CalorDoCelular.quente]);
      calor = null;
      expect(
        await android.calor(aoMudar: mudancas.add),
        CalorDoCelular.naoInforma,
      );
      expect(await android.encerrar(), isFalse);
      falha = 'nao_mediu';
      await expectLater(
        android.medir(),
        throwsA(isA<ErroDoMedidor>().having((e) => '$e', 'texto', 'nao_mediu')),
      );
    });

    test('o Kotlin usa os mesmos nomes, solta a escuta e só encerra fora da '
        'tela, sem seletor e sem serviço', () {
      String kotlin(String nome) =>
          File('android/app/src/main/kotlin/app/icheckmate/$nome.kt')
              .readAsStringSync();
      final doCanal = kotlin('CanalDoProcessador');
      for (final trecho in [
        canal.name,
        '"medir"',
        '"usado" to Process.getElapsedCpuTime()',
        '"relogio" to SystemClock.elapsedRealtime()',
        'if (!podeEncerrar()) return false',
        'removeThermalStatusListener',
      ]) {
        expect(doCanal, contains(trecho));
      }
      final tela = kotlin('MainActivity');
      expect(
        tela,
        contains(
          '!naTela && canalDeArquivos?.ocupado != true && '
          '!ServicoDaAnalise.ligado',
        ),
      );
      expect(tela, contains('canalDoProcessador?.soltar()'));
      expect(
        kotlin('CanalDeArquivos'),
        contains('val ocupado get() = pendente != null'),
      );
    });
  });
}
