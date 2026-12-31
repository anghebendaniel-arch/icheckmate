// A análise com o app fora da tela (C02b3), com o serviço do Android falso: as
// linhas de "Quando para" (docs/mockups/C02b3.md) que passam pelo Dart, os textos
// das notificações, os avisos que somem e o toque; e o canal de verdade, até a
// porta do Android. O motor escondido fica em motor_da_analise_test.dart; as
// telas, em analise_test.dart e analise_toque_test.dart.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/analise_completa.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/app/servico_da_analise.dart';
import 'package:icheckmate/dominio/calor_do_celular.dart';
import 'package:icheckmate/dominio/erro_do_segundo_plano.dart';
import 'package:icheckmate/dominio/partida_online.dart';

import '../apoio/analise_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/partidas_no_app.dart';
import '../apoio/partidas_online_de_teste.dart';
import '../apoio/servico_da_analise_falso.dart';
import '../apoio/tabela_de_niveis_de_teste.dart';

const _avisoDeParou = (
  aviso: (
    titulo: 'A análise parou em 40 de 120',
    texto: 'Nada se perdeu. Abra o app para continuar.',
  ),
  comSom: false,
);

class _App {
  _App({int? segurarDepoisDe = 40, bool semTabela = false})
    : motor = MotorFalso(
        centipeoes: centipeoesInventados,
        partidasAteSegurar: segurarDepoisDe,
      ) {
    final guardadas = guardadasDosDois(partidasDaAnalise());
    preferencias.guardarContas({
      for (final site in guardadas.keys) site: contaDeExemplo,
    });
    partidas = MinhasPartidas.emMemoria(
      preferencias: preferencias,
      abrirConexao: rede.abrir,
      agora: hojeDosTestes,
      guardadas: guardadas,
    );
    analise = AnaliseCompleta.emMemoria(
      partidas: partidas,
      motor: motor,
      carregarTabela: () async =>
          semTabela ? throw StateError('sem o asset') : tabelaDaAnalise,
      manterTelaAcesa: ({required acesa}) async => telaAcesa.add(acesa),
      servico: servico,
      calor: calor,
    );
  }

  final preferencias = Preferencias.emMemoria();
  final rede = RedeFalsa();
  final servico = ServicoDaAnaliseFalso();
  final MotorFalso motor;
  final List<bool> telaAcesa = [];
  final calor = ValueNotifier(CalorDoCelular.normal);
  late final MinhasPartidas partidas;
  late final AnaliseCompleta analise;

  Future<void> abrir() async {
    await partidas.carregar((
      aberturas: () => throw StateError('sem a base'),
      lances: () => throw StateError('sem a base'),
    ));
    await analise.pedir();
  }

  Future<void> comecar() async {
    analise.comecar();
    await assentar();
  }

  (SituacaoDaAnalise, int) get onde => (analise.situacao, analise.vistas);
}

Future<void> assentar() =>
    Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<String> relatados;
  setUp(() {
    relatados = [];
    final anterior = FlutterError.onError;
    FlutterError.onError = (detalhes) {
      if (detalhes is! DetalhesDoErroDoApp) return anterior!(detalhes);
      relatados.add('${detalhes.acao.name}: ${detalhes.exception}');
    };
    addTearDown(() => FlutterError.onError = anterior);
    TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
    addTearDown(voltarAoApp);
  });

  Future<_App> comecar({
    int? segurarDepoisDe = 40,
    bool semTabela = false,
    void Function(ServicoDaAnaliseFalso)? antes,
  }) async {
    final app = _App(segurarDepoisDe: segurarDepoisDe, semTabela: semTabela);
    addTearDown(app.analise.dispose);
    await app.abrir();
    antes?.call(app.servico);
    await app.comecar();
    return app;
  }

  test('começar: liga, pergunta uma vez por começo, e a notificação acompanha '
      'cada partida, também com o app fora da tela', () async {
    final app = await comecar();
    final servico = app.servico;
    expect(servico.ligado, isTrue);
    expect(app.analise.podeSairDoApp, isTrue);
    expect(app.motor.segundoPlano, isTrue);
    expect(servico.perguntas, 1);
    expect(servico.andamento, (
      titulo: 'Analisando as suas partidas',
      texto: '40 de 120 · faltam uns 3 minutos',
      vistas: 40,
      total: 120,
      parar: 'Parar',
      parou: _avisoDeParou.aviso,
    ));
    sairDoApp();
    app.motor.soltarPartidas(70);
    await assentar();
    expect(app.onde, (SituacaoDaAnalise.rodando, 110));
    expect(servico.andamento!.texto, '110 de 120 · falta menos de 1 minuto');
    expect(servico.pedidos, ['ligar']);
    // Uma por partida, no máximo.
    expect(
      servico.andamentos.map((a) => a.vistas).toSet(),
      hasLength(servico.andamentos.length),
    );
  });

  test('a pausa por calor na notificação, com o mesmo andamento e o serviço '
      'ligado; esfriou, volta a de antes (TEC-10)', () async {
    final app = await comecar();
    final servico = app.servico;
    final antes = servico.andamento!;
    sairDoApp();
    app.calor.value = CalorDoCelular.quente;
    await assentar();
    expect(servico.andamento, (
      titulo: 'Análise pausada',
      texto: 'O celular está quente. Volta sozinha quando ele esfriar.',
      vistas: 40,
      total: 120,
      parar: 'Parar',
      parou: _avisoDeParou.aviso,
    ));
    expect(servico.ligado, isTrue);
    expect(servico.pedidos, ['ligar']);
    expect(app.motor.segundoPlano, isTrue);
    app.calor.value = CalorDoCelular.morno;
    await assentar();
    expect(servico.andamento, antes);
    app.calor.value = CalorDoCelular.quente;
    await assentar();
    servico.pararPeloAndroid();
    await assentar();
    expect(app.onde, (SituacaoDaAnalise.parada, 40));
    expect(servico.pedidos, ['ligar', 'desligar']);
  });

  group('quando para:', () {
    test('terminou com o app fora da tela: "Análise pronta", com som e as '
        'frases', () async {
      final app = await comecar();
      sairDoApp();
      app.motor.soltarPartidas();
      await assentar();
      expect(app.onde, (SituacaoDaAnalise.pronta, 120));
      expect(app.servico.ligado, isFalse);
      expect(app.motor.segundoPlano, isFalse);
      expect(app.servico.andamento, isNull);
      expect(app.servico.aviso, (
        aviso: (
          titulo: 'Análise pronta',
          texto:
              'Você joga a abertura como alguém de 1700 a 2100.\n'
              'O seu final está melhor que o normal.\n'
              'Você converte vantagem pior que o normal.',
        ),
        comSom: true,
      ));
    });

    test('sem a tabela por rating, a "pronta" não tem frases', () async {
      final app = await comecar(semTabela: true);
      relatados.clear();
      sairDoApp();
      app.motor.soltarPartidas();
      await assentar();
      expect(
        app.servico.aviso!.aviso.texto,
        'Abra o app para ver os seus números.',
      );
    });

    test('terminou com o app na tela, também com a cortina ou a pergunta por '
        'cima: nenhum aviso', () async {
      final app = await comecar();
      TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(
        AppLifecycleState.inactive,
      );
      app.motor.soltarPartidas();
      await assentar();
      expect(app.analise.situacao, SituacaoDaAnalise.pronta);
      expect(app.servico.ligado, isFalse);
      expect(app.servico.aviso, isNull);
    });

    test('"Parar" na tela, e na notificação com o app fora dela: nenhum '
        'aviso', () async {
      final app = await comecar();
      app.analise.parar();
      await assentar();
      expect((app.servico.ligado, app.servico.aviso), (false, null));

      await app.comecar();
      expect(app.servico.perguntas, 2);
      sairDoApp();
      app.servico.pararPeloAndroid();
      await assentar();
      expect(app.onde, (SituacaoDaAnalise.parada, 40));
      expect((app.servico.ligado, app.servico.aviso), (false, null));
      expect(app.motor.partidaAberta!.acabou, isTrue);
    });

    test('o Stockfish falhou: "parou" só com o app fora da tela', () async {
      final app = await comecar();
      sairDoApp();
      app.motor.falhar = true;
      app.motor.soltarPartidas();
      await assentar();
      // A que esperava ainda responde; a seguinte falha.
      expect(app.onde, (SituacaoDaAnalise.falhou, 41));
      expect(app.servico.aviso!.aviso.titulo, 'A análise parou em 41 de 120');
      expect(app.servico.aviso!.comSom, isFalse);
      expect(app.servico.ligado, isFalse);

      // "Tentar de novo": o aviso some, e na tela não volta.
      voltarAoApp();
      await app.comecar();
      expect(app.analise.situacao, SituacaoDaAnalise.falhou);
      expect(app.servico.aviso, isNull);
      expect(relatados, everyElement(startsWith('analisarPosicao')));
    });

    test(
      'o limite de tempo do Android: a "parou" que ele mostrou fica',
      () async {
        final app = await comecar();
        sairDoApp();
        app.servico.pararPeloAndroid(comAviso: true);
        await assentar();
        expect(app.onde, (SituacaoDaAnalise.parada, 40));
        expect(app.servico.aviso, _avisoDeParou);
        expect(app.servico.andamento, isNull);
      },
    );

    test('apagar as contas: somem todas, rodando ou não', () async {
      final app = await comecar();
      await Future.wait([app.analise.apagar(), app.partidas.apagar()]);
      await assentar();
      expect((app.servico.ligado, app.servico.aviso), (false, null));

      // O aviso de outra vez que o app abriu, sem abrir a análise nesta.
      final outro = _App();
      addTearDown(outro.analise.dispose);
      outro.servico.aviso = _avisoDeParou;
      await outro.analise.apagar();
      expect(outro.servico.aviso, isNull);
    });

    test(
      'trocar de conta no meio, com poucas partidas: para, sem aviso',
      () async {
        final app = await comecar();
        sairDoApp();
        app.rede.porNoChessCom(
          variasPartidas(3, data: hojeDosTestes()),
          conta: 'outra',
        );
        await app.partidas.buscar({SiteDePartidas.chessCom: 'outra'});
        await assentar();
        expect(app.analise.situacao, SituacaoDaAnalise.poucas);
        expect((app.servico.ligado, app.servico.aviso), (false, null));
      },
    );
  });

  test('começar e logo parar, antes de o Android responder: nada fica '
      'ligado; e recomeçar em seguida liga', () async {
    final app = await comecar(antes: (servico) => servico.segurar = true);
    expect(app.analise.podeSairDoApp, isFalse);
    app.analise.parar();
    await assentar();
    expect(app.servico.pedidos, ['ligar', 'desligar']);
    expect((app.servico.ligado, app.servico.andamento), (false, null));
    expect(app.motor.segundoPlano, isFalse);

    // Parar e continuar no mesmo instante: vale o último.
    await app.comecar();
    app.analise
      ..parar()
      ..comecar();
    app.servico.soltar();
    await assentar();
    expect(app.servico.ligado, isTrue);
    expect(app.analise.podeSairDoApp, isTrue);
    expect(relatados, isEmpty);
  });

  test('acaba antes de o Android responder: o mesmo caminho', () async {
    final app = await comecar(
      segurarDepoisDe: null,
      antes: (servico) => servico.segurar = true,
    );
    expect(app.analise.situacao, SituacaoDaAnalise.pronta);
    expect(app.servico.pedidos, ['ligar', 'desligar']);
    expect((app.servico.ligado, app.servico.andamento), (false, null));
  });

  test('não ligou: a análise segue como antes, com a tela acesa, e o erro vai '
      'uma vez ao Diagnóstico', () async {
    final app = await comecar(antes: (servico) => servico.falha = true);
    app.analise.telaNaFrente(app, naFrente: true);
    app.motor.soltarPartidas(5);
    await assentar();
    expect(app.onde, (SituacaoDaAnalise.rodando, 45));
    expect(app.analise.podeSairDoApp, isFalse);
    expect(app.motor.segundoPlano, isFalse);
    expect(app.telaAcesa, [true]);
    expect(relatados, ['analisarEmSegundoPlano: nao_ligou']);
  });

  test('ligado, a análise não segura a tela do aparelho acesa, nem enquanto o '
      'Android não responde', () async {
    final app = await comecar(antes: (servico) => servico.segurar = true);
    app.analise.telaNaFrente(app, naFrente: true);
    await assentar();
    app.servico.soltar();
    await assentar();
    expect(app.telaAcesa, isEmpty);
  });

  group('os avisos somem', () {
    Future<_App> comAviso() async {
      final app = await comecar();
      sairDoApp();
      app.servico.pararPeloAndroid(comAviso: true);
      await assentar();
      return app;
    }

    test('com a análise na frente e o app na tela, as duas coisas', () async {
      final app = await comAviso();
      voltarAoApp();
      await assentar();
      expect(app.servico.aviso, isNotNull, reason: 'noutra tela do app');
      app.analise.telaNaFrente(app, naFrente: true);
      await assentar();
      expect(app.servico.aviso, isNull);

      // Quem volta pelo ícone já pode estar nela.
      sairDoApp();
      app.servico.aviso = _avisoDeParou;
      await assentar();
      expect(app.servico.aviso, isNotNull);
      voltarAoApp();
      await assentar();
      expect(app.servico.aviso, isNull);
    });

    test('quando a análise recomeça', () async {
      final app = await comAviso();
      await app.comecar();
      expect(app.servico.aviso, isNull);
    });
  });

  test('o toque: o que abriu o app e o que chega com ele aberto, uma vez '
      'cada', () async {
    final servico = ServicoDaAnaliseFalso()..tocar(avisando: false);
    var avisos = 0;
    final analise = AnaliseCompleta.emMemoria(
      partidas: MinhasPartidas.emMemoria(
        preferencias: Preferencias.emMemoria(),
      ),
      motor: MotorFalso(),
      carregarTabela: () async => tabelaDaAnalise,
      servico: servico,
    )..addListener(() => avisos++);
    addTearDown(analise.dispose);
    await assentar();
    expect((analise.toquePorAtender, avisos), (true, 1));
    analise.atenderToque();
    expect(analise.toquePorAtender, isFalse);
    servico.tocar();
    await assentar();
    expect((analise.toquePorAtender, avisos), (true, 2));
  });

  group('o canal do Android', () {
    const canal = MethodChannel('app.icheckmate/analise');
    const codigos = ['sem_valor', 'nao_ligou', 'nao_deu'];
    const servico = ServicoDaAnaliseNoAndroid((
      andamento: 'Andamento da análise',
      pronta: 'Análise pronta',
    ));
    const andamento = (
      titulo: 'a',
      texto: 'b',
      vistas: 1,
      total: 2,
      parar: 'c',
      parou: (titulo: 'd', texto: 'e'),
    );
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    late List<MethodCall> chamadas;

    void responder(Object? Function(MethodCall) resposta) =>
        mensageiro.setMockMethodCallHandler(canal, (chamada) async {
          chamadas.add(chamada);
          return resposta(chamada);
        });

    setUp(() => chamadas = []);
    tearDown(() {
      mensageiro.setMockMethodCallHandler(canal, null);
      canal.setMethodCallHandler(null);
    });

    Future<void> tudo() async {
      expect(await servico.ligar(andamento), isTrue);
      await servico.atualizar(andamento);
      await servico.mostrarPronta(andamento.parou);
      await servico.mostrarParou(andamento.parou);
      await servico.tirarAvisos();
      await servico.pedirPermissao();
      expect(await servico.usarToque(), isTrue);
      await servico.desligar();
    }

    test('os métodos, com os textos e os nomes dos canais', () async {
      responder(
        (c) => const {'ligar', 'usarToque'}.contains(c.method) ? true : null,
      );
      await tudo();
      const canais = {
        'canalDoAndamento': 'Andamento da análise',
        'canalDaPronta': 'Análise pronta',
      };
      const doAndamento = {
        ...canais,
        'titulo': 'a',
        'texto': 'b',
        'vistas': 1,
        'total': 2,
        'parar': 'c',
        'parouTitulo': 'd',
        'parouTexto': 'e',
      };
      const doAviso = {...canais, 'titulo': 'd', 'texto': 'e'};
      expect(
        [for (final c in chamadas) (c.method, c.arguments)].toString(),
        [
          ('ligar', doAndamento),
          ('atualizar', doAndamento),
          ('mostrarPronta', doAviso),
          ('mostrarParou', doAviso),
          ('tirarAvisos', null),
          ('pedirPermissao', null),
          ('usarToque', null),
          ('desligar', null),
        ].toString(),
      );
    });

    test('cada código vira ErroDoSegundoPlano, cujo texto é só ele', () async {
      for (final codigo in codigos) {
        responder(
          (_) => throw PlatformException(code: codigo, message: 'segredo'),
        );
        await expectLater(
          servico.ligar(andamento),
          throwsA(
            isA<ErroDoSegundoPlano>().having((e) => '$e', 'texto', codigo),
          ),
        );
      }
    });

    test('de volta: "parar" e "tocou"', () async {
      final ouvidos = <String>[];
      servico.escutar(
        aoParar: () => ouvidos.add('parar'),
        aoTocar: () => ouvidos.add('tocou'),
      );
      for (final metodo in ['parar', 'tocou']) {
        await mensageiro.handlePlatformMessage(
          canal.name,
          canal.codec.encodeMethodCall(MethodCall(metodo)),
          (_) {},
        );
      }
      expect(ouvidos, ['parar', 'tocou']);
    });

    test('o lado Android usa os mesmos nomes e códigos, e só escreve no canal: '
        'nada no log e nenhum texto de tela', () async {
      const pasta = 'android/app/src/main/kotlin/app/icheckmate';
      String ler(String nome) => File('$pasta/$nome.kt').readAsStringSync();
      final doCanal = ler('CanalDaAnalise');
      responder(
        (c) => const {'ligar', 'usarToque'}.contains(c.method) ? true : null,
      );
      await tudo();
      await servico.situacao();
      for (final texto in [
        canal.name,
        ...codigos,
        'parar',
        'tocou',
        for (final c in chamadas) ...[
          c.method,
          ...?(c.arguments as Map<Object?, Object?>?)?.keys.cast<String>(),
        ],
      ]) {
        expect(doCanal, contains('"$texto"'));
      }
      expect(ler('MainActivity'), contains('CanalDaAnalise('));
      final servicoKt = ler('ServicoDaAnalise');
      final notificacoes = ler('NotificacoesDaAnalise');
      for (final kotlin in [doCanal, servicoKt, notificacoes]) {
        for (final log in ['Log.', 'println', 'printStackTrace']) {
          expect(kotlin, isNot(contains(log)));
        }
        // Os textos vêm do .arb: aqui, só nomes sem espaço nem acento.
        final semComentarios = kotlin.replaceAll(
          RegExp(r'/\*.*?\*/|//[^\n]*', dotAll: true),
          '',
        );
        for (final m in RegExp('"([^"]*)"').allMatches(semComentarios)) {
          expect(m.group(1), matches(RegExp(r'^[\w./:]+$')));
        }
      }
      // Liga com o app na tela, e toda PendingIntent é imutável.
      expect(servicoKt, contains('contexto.startService('));
      expect(
        servicoKt.replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), ''),
        isNot(contains('startForegroundService(')),
      );
      expect(
        'PendingIntent.get'.allMatches(notificacoes).length,
        'PendingIntent.FLAG_IMMUTABLE'.allMatches(notificacoes).length,
      );
    });
  });
}
