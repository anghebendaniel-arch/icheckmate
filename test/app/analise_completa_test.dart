// O dono da análise completa (C02b2): começar, parar, continuar, falhar, as
// partidas que chegam e saem, e o arquivo, que nada perde.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/analise_completa.dart';
import 'package:icheckmate/app/arquivo_da_analise.dart';
import 'package:icheckmate/app/arquivo_sem_backup.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/analise_guardada.dart';
import 'package:icheckmate/dominio/calor_do_celular.dart';
import 'package:icheckmate/dominio/partida_online.dart';

import '../apoio/motor_falso.dart';
import '../apoio/partidas_no_app.dart';
import '../apoio/partidas_online_de_teste.dart';
import '../apoio/tabela_de_niveis_de_teste.dart';

const _chessCom = SiteDePartidas.chessCom;

List<PartidaOnline> _varias(
  int quantas, {
  String prefixo = 'x',
  int dia = 20,
}) => variasPartidas(
  quantas,
  data: DateTime.utc(2026, 12, dia, 12),
  prefixo: prefixo,
);

/// O app aberto uma vez: as partidas de [pasta] ou [guardadas], e a análise do
/// arquivo.
class _App {
  _App(
    this.pasta, {
    PartidasGuardadas guardadas = const {},
    MotorFalso? motor,
    Object? erroDaTabela,
  }) : motor = motor ?? MotorFalso() {
    if (guardadas.isNotEmpty) {
      preferencias.guardarContas({
        for (final site in guardadas.keys) site: contaDeExemplo,
      });
    }
    partidas = MinhasPartidas.emMemoria(
      preferencias: preferencias,
      abrirConexao: rede.abrir,
      agora: () => agora,
      guardadas: guardadas,
    );
    analise = AnaliseCompleta(
      partidas: partidas,
      motor: this.motor,
      arquivo: ArquivoDaAnalise(
        foraDaTela: naMesmaLinha,
        pasta: () async => pasta,
      ),
      carregarTabela: () async =>
          erroDaTabela == null ? tabelaDaAnalise : throw erroDaTabela,
      manterTelaAcesa: ({required acesa}) async => telaAcesa.add(acesa),
      calor: calor,
    );
    _apps.add(this);
  }

  final Directory pasta;
  final MotorFalso motor;
  final preferencias = Preferencias.emMemoria();
  final rede = RedeFalsa();
  final List<bool> telaAcesa = [];
  final calor = ValueNotifier(CalorDoCelular.normal);
  DateTime agora = hojeDosTestes();
  late final MinhasPartidas partidas;
  late final AnaliseCompleta analise;

  Future<void> carregar() => partidas.carregar((
    aberturas: () => throw StateError('sem a base'),
    lances: () => throw StateError('sem a base'),
  ));

  /// Troca as partidas pelas do Chess.com de [conta].
  Future<void> buscar(
    List<PartidaOnline> novas, {
    String conta = contaDeExemplo,
  }) async {
    rede.porNoChessCom(novas, conta: conta);
    await partidas.buscar({_chessCom: conta});
    await _assentar();
  }

  (SituacaoDaAnalise, int, int) get onde =>
      (analise.situacao, analise.vistas, analise.total);

  File get arquivo => File('${pasta.path}/$nomeDoArquivoDaAnalise');
  AnaliseGuardada get gravada => analiseDoJson(arquivo.readAsStringSync());
}

/// Os abertos no teste.
final List<_App> _apps = [];

/// O que está em curso termina, com os arquivos.
Future<void> _assentar() async {
  for (var i = 0; i < 3; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
    for (final app in _apps) {
      await app.analise.arquivo.gravado;
    }
  }
}

Future<_App> _abrir(
  Directory pasta, {
  List<PartidaOnline>? partidas,
  MotorFalso? motor,
  Object? erroDaTabela,
}) async {
  final app = _App(
    pasta,
    guardadas: guardadasDe(partidas ?? _varias(25)),
    motor: motor,
    erroDaTabela: erroDaTabela,
  );
  await app.carregar();
  await app.analise.pedir();
  return app;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory pasta;
  late List<String> relatados;
  setUp(() {
    pasta = Directory.systemTemp.createTempSync('analise');
    relatados = [];
    _apps.clear();
    final anterior = FlutterError.onError;
    FlutterError.onError = (detalhes) {
      if (detalhes is! DetalhesDoErroDoApp) return anterior!(detalhes);
      relatados.add(detalhes.acao.name);
    };
    addTearDown(() {
      FlutterError.onError = anterior;
      pasta.deleteSync(recursive: true);
    });
  });

  test(
    'começar, até o fim: da mais nova para a mais velha, e o motor que só ela '
    'usava é fechado',
    () async {
      final partidas = [
        for (final (i, p) in _varias(25).indexed)
          partida(
            endereco: p.endereco,
            data: p.data,
            lances: i == 0 ? 'd4 d5' : 'e4 e5 Nf3 Nc6',
          ),
      ];
      final app = await _abrir(pasta, partidas: partidas);
      expect(app.onde, (SituacaoDaAnalise.antes, 0, 25));
      expect(app.analise.tempoQueResta, const Duration(seconds: 75));
      expect(app.motor.partidasPedidas, isEmpty);
      expect(app.arquivo.existsSync(), isFalse);

      app.analise.comecar();
      expect(app.analise.situacao, SituacaoDaAnalise.rodando);
      await _assentar();
      expect(app.onde, (SituacaoDaAnalise.pronta, 25, 25));
      expect(app.motor.partidasPedidas, hasLength(25));
      expect(app.motor.partidasPedidas.first, hasLength(3));
      expect(app.analise.terminouEm, app.agora);
      expect(app.analise.leitura!.rating, (valor: 1560, estimado: true));
      expect(app.motor.vezesSemUso, 1);
      expect(app.gravada.vistas, hasLength(25));
      expect(app.gravada.terminouEm, app.agora);
      expect(relatados, isEmpty);
    },
  );

  test('com o motor ligado no Tabuleiro livre, ele fica aberto', () async {
    final app = await _abrir(pasta);
    app.preferencias.motorLigado = true;
    app.analise.comecar();
    await _assentar();
    expect(app.motor.vezesSemUso, 0);
  });

  test('parar guarda; app fechado e aberto, parado no mesmo ponto, sem '
      'recomeçar sozinho; continuar só vê o que falta', () async {
    final app = await _abrir(pasta, motor: MotorFalso(partidasAteSegurar: 7));
    app.analise.comecar();
    await _assentar();
    expect(app.onde, (SituacaoDaAnalise.rodando, 7, 25));
    // 2 s em cada uma: (30 + 14) ÷ 17 × 18.
    expect(app.analise.tempoQueResta.inSeconds, 46);
    app.analise.parar();
    expect(app.onde, (SituacaoDaAnalise.parada, 7, 25));
    expect(app.motor.partidaAberta!.acabou, isTrue);
    await _assentar();
    expect(app.gravada.vistas, hasLength(7));
    expect(app.gravada.terminouEm, isNull);

    final outro = await _abrir(pasta);
    await _assentar();
    expect(outro.onde, (SituacaoDaAnalise.parada, 7, 25));
    expect(outro.analise.leitura, isNotNull);
    expect(outro.motor.partidasPedidas, isEmpty);
    outro.analise.comecar();
    await _assentar();
    expect(outro.onde, (SituacaoDaAnalise.pronta, 25, 25));
    expect(outro.motor.partidasPedidas, hasLength(18));

    final terceiro = await _abrir(pasta);
    expect(terceiro.onde, (SituacaoDaAnalise.pronta, 25, 25));
    expect(terceiro.analise.terminouEm, outro.agora);
  });

  test('menos de 20 não começam', () async {
    final app = await _abrir(pasta, partidas: _varias(19));
    app.analise.comecar();
    expect(app.onde, (SituacaoDaAnalise.poucas, 0, 19));
    expect(app.motor.partidasPedidas, isEmpty);
  });

  test('o motor falha: quem relata é ela, o pronto fica, e tentar de novo '
      'segue', () async {
    final app = await _abrir(pasta, motor: MotorFalso(partidasAteSegurar: 5));
    app.analise.comecar();
    await _assentar();
    app.motor
      ..falhar = true
      ..partidaAberta!.falhar(StateError('morreu'), StackTrace.current);
    await _assentar();
    expect(app.onde, (SituacaoDaAnalise.falhou, 5, 25));
    expect(relatados, ['analisarPosicao']);
    expect(app.gravada.vistas, hasLength(5));
    app.motor
      ..falhar = false
      ..soltarPartidas();
    app.analise.comecar();
    await _assentar();
    expect(app.onde, (SituacaoDaAnalise.pronta, 25, 25));
  });

  test('a partida que o Stockfish não aceita ou com lance ilegal conta como '
      'vista, e fica fora das medidas', () async {
    final partidas = [
      partida(lances: 'e4 e5 Ke3', data: DateTime.utc(2026, 12, 26)),
      ..._varias(24),
    ];
    final app = await _abrir(pasta, partidas: partidas);
    app.analise.comecar();
    await _assentar();
    expect(app.onde, (SituacaoDaAnalise.pronta, 25, 25));
    expect(app.gravada.vistas[partidas.first.endereco], deFora);
    expect(relatados, isEmpty);
  });

  group('partidas que mudam', () {
    test('novas depois do fim: só elas são vistas, a pedido; as que saíram das '
        '300 saem do arquivo', () async {
      final velhas = _varias(300);
      final app = await _abrir(pasta, partidas: velhas);
      app.analise.comecar();
      await _assentar();
      await _assentar();
      expect(app.onde, (SituacaoDaAnalise.pronta, 300, 300));
      final fim = app.analise.terminouEm;
      final vistasAntes = app.motor.partidasPedidas.length;

      final novas = _varias(12, prefixo: 'novas', dia: 26);
      app.agora = app.agora.add(const Duration(days: 1));
      await app.buscar([...novas, ...velhas]);
      expect(app.onde, (SituacaoDaAnalise.novas, 288, 300));
      expect(app.analise.terminouEm, fim);
      expect(app.motor.partidasPedidas, hasLength(vistasAntes));
      expect(app.gravada.vistas.keys, contains(velhas.last.endereco));

      app.analise.comecar();
      await _assentar();
      expect(app.onde, (SituacaoDaAnalise.pronta, 300, 300));
      expect(app.motor.partidasPedidas, hasLength(vistasAntes + 12));
      expect(app.analise.terminouEm, app.agora);
      expect(app.gravada.vistas, hasLength(300));
      expect(app.gravada.vistas.keys, contains(novas.first.endereco));
      expect(app.gravada.vistas.keys, isNot(contains(velhas.last.endereco)));
    });

    test('no meio: a que está sendo vista termina, e as novas passam na '
        'frente', () async {
      final velhas = _varias(25);
      final app = await _abrir(
        pasta,
        partidas: velhas,
        motor: MotorFalso(partidasAteSegurar: 3),
      );
      app.analise.comecar();
      await _assentar();
      final emVista = app.motor.partidaAberta!;
      final nova = partida(
        endereco: 'https://www.chess.com/game/live/nova',
        data: DateTime.utc(2026, 12, 26),
        lances: 'd4 d5 c4 e6 Nc3 Nf6',
      );
      await app.buscar([nova, ...velhas]);
      expect(emVista.acabou, isFalse);
      expect(app.onde, (SituacaoDaAnalise.rodando, 3, 26));
      app.motor.soltarPartidas(1);
      await _assentar();
      expect(app.analise.vistas, 4);
      expect(app.motor.partidasPedidas.last, hasLength(7));
    });

    test('outra conta no meio: a em curso sai, e tudo é da nova', () async {
      final app = await _abrir(pasta, motor: MotorFalso(partidasAteSegurar: 3));
      app.analise.comecar();
      await _assentar();
      final emVista = app.motor.partidaAberta!;
      await app.buscar(_varias(22, prefixo: 'outra'), conta: 'outra_conta');
      expect(emVista.acabou, isTrue);
      expect(app.onde, (SituacaoDaAnalise.rodando, 0, 22));
      app.motor.soltarPartidas();
      await _assentar();
      expect(app.onde, (SituacaoDaAnalise.pronta, 22, 22));
      expect(app.gravada.vistas.keys.every((e) => e.contains('outra')), isTrue);
    });

    test(
      'outra conta depois do fim: volta ao começo, e não a "novas"',
      () async {
        final app = await _abrir(pasta);
        app.analise.comecar();
        await _assentar();
        await app.buscar(_varias(22, prefixo: 'outra'), conta: 'outra_conta');
        expect(app.onde, (SituacaoDaAnalise.antes, 0, 22));
        expect(app.analise.terminouEm, isNull);
      },
    );

    test('ficou com menos de 20 no meio: para', () async {
      final app = await _abrir(pasta, motor: MotorFalso(partidasAteSegurar: 3));
      app.analise.comecar();
      await _assentar();
      await app.buscar(_varias(5, prefixo: 'outra'), conta: 'outra_conta');
      expect(app.onde, (SituacaoDaAnalise.poucas, 0, 5));
    });
  });

  group('nada se perde', () {
    Future<String> comAnalise() async {
      final app = await _abrir(pasta);
      app.analise.comecar();
      await _assentar();
      return app.arquivo.readAsStringSync();
    }

    test('com as partidas ainda por ler', () async {
      final antes = await comAnalise();
      final app = _App(pasta, guardadas: guardadasDe(_varias(25)));
      await app.analise.pedir();
      expect(app.onde, (SituacaoDaAnalise.abrindo, 0, 0));
      app.analise
        ..comecar()
        ..parar();
      await _assentar();
      expect(app.arquivo.readAsStringSync(), antes);
      // Lidas depois da tela aberta: ela se completa sozinha.
      await app.carregar();
      await _assentar();
      expect(app.onde, (SituacaoDaAnalise.pronta, 25, 25));
    });

    test('com partidas.json estragado: a lista vazia não apaga nem regrava, e '
        'buscar de novo traz tudo de volta', () async {
      final antes = await comAnalise();
      // Sem nenhuma guardada, como depois de um arquivo que não se lê.
      final app = _App(pasta);
      await app.carregar();
      await app.analise.pedir();
      expect(app.onde, (SituacaoDaAnalise.poucas, 0, 0));
      app.analise
        ..comecar()
        ..parar();
      await _assentar();
      expect(app.arquivo.readAsStringSync(), antes);
      await app.buscar(_varias(25));
      expect(app.onde, (SituacaoDaAnalise.pronta, 25, 25));
      expect(app.motor.partidasPedidas, isEmpty);
    });

    test('partida com outro número de posições é refeita', () async {
      final app = await _abrir(pasta);
      app.analise.comecar();
      await _assentar();
      final (:vistas, :terminouEm) = app.gravada;
      final endereco = _varias(1).single.endereco;
      app.arquivo.writeAsStringSync(
        jsonDaAnalise((
          vistas: {...vistas, endereco: '0 e2e4|0'},
          terminouEm: terminouEm,
        )),
      );
      final outro = await _abrir(pasta);
      expect(outro.onde, (SituacaoDaAnalise.novas, 24, 25));
      expect(relatados, isEmpty);
    });

    test('arquivo estragado: Diagnóstico, e do começo', () async {
      await comAnalise();
      final arquivo = File('${pasta.path}/$nomeDoArquivoDaAnalise');
      arquivo.writeAsStringSync('{"versao":1');
      final app = await _abrir(pasta);
      expect(app.onde, (SituacaoDaAnalise.antes, 0, 25));
      expect(relatados, ['lerAnalise']);
    });
  });

  test('durante a análise, uma gravação a cada 10 s; no segundo plano, na '
      'hora', () async {
    final app = await _abrir(pasta, motor: MotorFalso(partidasAteSegurar: 3));
    app.analise.comecar();
    await _assentar();
    expect(app.arquivo.existsSync(), isFalse);
    app.agora = app.agora.add(const Duration(seconds: 10));
    app.motor.soltarPartidas(1);
    await _assentar();
    expect(app.gravada.vistas, hasLength(4));
    app.motor.soltarPartidas(1);
    await _assentar();
    expect(app.gravada.vistas, hasLength(4));
    final app2 = TestWidgetsFlutterBinding.instance
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await _assentar();
    expect(app.gravada.vistas, hasLength(5));
    app2
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    app.analise.parar();
  });

  test(
    'apagar: para, espera a gravação e apaga o arquivo; buscar de novo começa '
    'do zero',
    () async {
      final app = await _abrir(pasta, motor: MotorFalso(partidasAteSegurar: 3));
      app.analise.comecar();
      await _assentar();
      app.agora = app.agora.add(const Duration(seconds: 10));
      app.motor.soltarPartidas(1);
      // Com a gravação em curso.
      await Future.wait([app.analise.apagar(), app.partidas.apagar()]);
      await _assentar();
      expect(app.arquivo.existsSync(), isFalse);
      expect(app.motor.partidaAberta?.acabou ?? true, isTrue);
      expect(app.onde, (SituacaoDaAnalise.poucas, 0, 0));
      await app.buscar(_varias(25));
      expect(app.onde, (SituacaoDaAnalise.antes, 0, 25));
      expect(app.analise.leitura, isNull);
    },
  );

  test(
    'sem a tabela: os números ficam, sem comparação; abre de novo na próxima '
    'vez',
    () async {
      final app = await _abrir(pasta, erroDaTabela: StateError('sem o asset'));
      expect(relatados, ['abrirTabelaDeNiveis']);
      expect(app.analise.semTabela, isTrue);
      app.analise.comecar();
      await _assentar();
      final leitura = app.analise.leitura!;
      expect(leitura.tabela, isNull);
      expect(leitura.asQueFogem, isEmpty);
      await app.analise.pedir();
      expect(relatados, ['abrirTabelaDeNiveis', 'abrirTabelaDeNiveis']);
    },
  );

  test('a tela do aparelho: acesa só com ela rodando e uma tela dela na '
      'frente', () async {
    final app = await _abrir(pasta, motor: MotorFalso(partidasAteSegurar: 3));
    final (tela, detalhe) = (Object(), Object());
    app.analise.telaNaFrente(tela, naFrente: true);
    await _assentar();
    expect(app.telaAcesa, isEmpty);
    app.analise.comecar();
    await _assentar();
    expect(app.telaAcesa, [true]);
    // De uma tela à outra, sem apagar no meio.
    app.analise
      ..telaNaFrente(tela, naFrente: false)
      ..telaNaFrente(detalhe, naFrente: true);
    await _assentar();
    expect(app.telaAcesa, [true]);
    app.analise.telaNaFrente(detalhe, naFrente: false);
    await _assentar();
    expect(app.telaAcesa, [true, false]);
    app.analise.telaNaFrente(tela, naFrente: true);
    await _assentar();
    app.analise.parar();
    await _assentar();
    expect(app.telaAcesa, [true, false, true, false]);
  });

  group('a pausa por calor (TEC-10):', () {
    Future<_App> rodando({int ate = 8}) async {
      final app = await _abrir(
        pasta,
        motor: MotorFalso(partidasAteSegurar: ate),
      );
      app.analise.telaNaFrente(app, naFrente: true);
      app.analise.comecar();
      await _assentar();
      expect(app.onde, (SituacaoDaAnalise.rodando, ate, 25));
      return app;
    }

    test('quente solta o motor na hora, grava e apaga a tela; morno volta da '
        'mesma partida, sem repetir nem perder nenhuma', () async {
      final app = await rodando();
      expect(app.analise.pausadaPorCalor, isFalse);
      expect(app.analise.porcentoVisto, 32);
      app.calor.value = CalorDoCelular.quente;
      expect(app.motor.partidaAberta?.acabou ?? true, isTrue);
      await _assentar();
      expect(app.analise.pausadaPorCalor, isTrue);
      expect(app.onde, (SituacaoDaAnalise.rodando, 8, 25));
      expect(app.analise.porcentoVisto, 32);
      expect(app.gravada.vistas, hasLength(8));
      expect(app.telaAcesa, [true, false]);
      expect(app.motor.partidasPedidas, hasLength(9), reason: 'nada mais');

      app.motor.partidasAteSegurar = null;
      app.calor.value = CalorDoCelular.morno;
      await _assentar();
      expect(app.onde, (SituacaoDaAnalise.pronta, 25, 25));
      // A 9ª, interrompida, foi pedida de novo do começo; as outras, uma vez.
      expect(app.motor.partidasPedidas, hasLength(26));
      expect(app.motor.partidasPedidas[9], app.motor.partidasPedidas[8]);
      expect(app.telaAcesa, [true, false, true, false]);
      expect(app.analise.porcentoVisto, isNull);
      expect(relatados, isEmpty);
    });

    test('esquenta e esfria na mesma hora: uma partida por vez', () async {
      final app = await rodando();
      for (var i = 0; i < 3; i++) {
        app.calor.value = CalorDoCelular.quente;
        app.calor.value = CalorDoCelular.normal;
      }
      await _assentar();
      expect(app.motor.partidasPedidas, hasLength(10));
      app.motor.soltarPartidas(17);
      await _assentar();
      expect(app.onde, (SituacaoDaAnalise.pronta, 25, 25));
    });

    test('começar com o celular quente: já entra pausada', () async {
      final app = await _abrir(pasta);
      app.calor.value = CalorDoCelular.quente;
      app.analise.comecar();
      await _assentar();
      expect(app.onde, (SituacaoDaAnalise.rodando, 0, 25));
      expect(app.analise.pausadaPorCalor, isTrue);
      expect(app.motor.partidasPedidas, isEmpty);
      app.calor.value = CalorDoCelular.normal;
      await _assentar();
      expect(app.onde, (SituacaoDaAnalise.pronta, 25, 25));
    });

    test('"Parar" na pausa: esfriar não a traz de volta', () async {
      final app = await rodando();
      app.calor.value = CalorDoCelular.quente;
      await _assentar();
      app.analise.parar();
      expect(app.analise.pausadaPorCalor, isFalse);
      app.calor.value = CalorDoCelular.normal;
      await _assentar();
      expect(app.onde, (SituacaoDaAnalise.parada, 8, 25));
      expect(app.motor.partidasPedidas, hasLength(9));
      // E continuar depois segue dali.
      app.motor.partidasAteSegurar = null;
      app.analise.comecar();
      await _assentar();
      expect(app.onde, (SituacaoDaAnalise.pronta, 25, 25));
    });

    test('menos partidas que o mínimo, ou apagar, na pausa: para', () async {
      final app = await rodando();
      app.calor.value = CalorDoCelular.quente;
      await _assentar();
      await Future.wait([app.analise.apagar(), app.partidas.apagar()]);
      await _assentar();
      expect(app.onde, (SituacaoDaAnalise.poucas, 0, 0));
      expect(app.analise.porcentoVisto, isNull);
      app.calor.value = CalorDoCelular.normal;
      await _assentar();
      expect(app.motor.partidasPedidas, hasLength(9));
    });
  });
}
