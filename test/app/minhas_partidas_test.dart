// A busca das partidas online (C02a), com a rede falsa: o que entra, o que fica
// guardado, cancelar, falhar e o que chega ao Diagnóstico e ao log.
import 'dart:async';
import 'dart:io';
import 'dart:ui' show ErrorCallback;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/arquivo_das_partidas.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/busca_de_partidas.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/erro_da_rede.dart';
import 'package:icheckmate/dominio/partida_online.dart';

import '../apoio/lances_de_teste.dart';
import '../apoio/partidas_online_de_teste.dart';

const _chessCom = SiteDePartidas.chessCom;
const _lichess = SiteDePartidas.lichess;
const _eu = contaDeExemplo;

final _aberturas = baseDeAberturasDeVerdade();
final _lances = baseDeLancesPequena(const {
  'e4': {'e5': 10},
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late RedeFalsa rede;
  late Preferencias preferencias;
  late RegistroDeErros registro;
  late Directory pasta;
  late FlutterExceptionHandler? anterior;
  late ErrorCallback? anteriorDaPlataforma;
  late List<String> log;

  setUp(() {
    rede = RedeFalsa();
    preferencias = Preferencias.emMemoria();
    registro = RegistroDeErros.emMemoria();
    pasta = Directory.systemTemp.createTempSync('minhas_partidas');
    anterior = FlutterError.onError;
    anteriorDaPlataforma = PlatformDispatcher.instance.onError;
    log = [];
    FlutterError.onError = (d) => log.add('${d.exception} ${d.stack}');
    instalarCapturadorDeErros(registro);
  });
  tearDown(() {
    FlutterError.onError = anterior;
    PlatformDispatcher.instance.onError = anteriorDaPlataforma;
    pasta.deleteSync(recursive: true);
  });

  Future<MinhasPartidas> abrir({
    Future<Directory> Function()? naPasta,
    Preferencias? com,
  }) async {
    final servico = MinhasPartidas(
      preferencias: com ?? preferencias,
      abrirConexao: rede.abrir,
      arquivo: ArquivoDasPartidas(
        foraDaTela: naMesmaLinha,
        pasta: naPasta ?? () async => pasta,
      ),
      foraDaTela: naMesmaLinha,
      agora: hojeDosTestes,
    );
    // Uma gravação que passasse do teste erraria no seguinte.
    addTearDown(() => servico.arquivo.gravado);
    await servico.carregar((
      aberturas: () async => _aberturas,
      lances: () async => _lances,
    ));
    return servico;
  }

  File arquivo() => File('${pasta.path}/$nomeDoArquivoDasPartidas');
  List<TipoDeAviso> tipos(MinhasPartidas s) => [
    for (final a in s.avisos) a.tipo,
  ];
  String? erroDe() => registro.erros[AreaDoDiagnostico.partidas]?.mensagem;

  test('Chess.com: do mês mais novo para trás, até 300 partidas', () async {
    rede.porNoChessCom([
      for (final (mes, quantas) in [(12, 120), (11, 120), (10, 120), (9, 5)])
        ...variasPartidas(
          quantas,
          data: DateTime.utc(2026, mes, 20),
          prefixo: 'm$mes-',
        ),
    ]);
    final servico = await abrir();
    final andamentos = <AndamentoDaBusca>[];
    servico.addListener(() {
      if (servico.andamento case final a?) andamentos.add(a);
    });
    await servico.buscar({_chessCom: _eu});
    expect(rede.pedidos, [
      'meses/$_eu',
      for (final mes in [12, 11, 10]) enderecoDoMes(2026, mes),
    ]);
    expect(servico.partidas, hasLength(300));
    expect(servico.partidas.first.endereco, endsWith('m12-0'));
    expect(servico.partidas.last.endereco, endsWith('m10-59'));
    expect(
      [for (final a in andamentos.skip(1)) (a.mes, a.partidas, a.parte)],
      [(12, 0, 0), (11, 120, 0.4), (10, 240, 0.8)],
    );
    expect(servico.contas, {_chessCom: _eu});
    expect(servico.avisos, isEmpty);
    expect(servico.buscasCertas, 1);
    expect(servico.andamento, isNull);
    expect(servico.analise!.geral.partidas, 300);
    expect(rede.fechadas, rede.abertas);
  });

  test('para no 24º mês; um mês que sumiu é pulado', () async {
    rede.porNoChessCom([
      for (var i = 0; i < 30; i++)
        partida(data: DateTime.utc(2024, 7 + i, 15), endereco: 'p$i'),
    ]);
    rede.respostas[enderecoDoMes(2026, 11)] = const ErroDaRede.status(410);
    final servico = await abrir();
    await servico.buscar({_chessCom: _eu});
    expect(rede.pedidos, hasLength(1 + 24));
    expect(rede.pedidos.last, enderecoDoMes(2025, 1));
    expect(servico.partidas, hasLength(23));
    expect(registro.erros, isEmpty);
  });

  test('Lichess: tudo num pedido, e o andamento de 10 em 10 linhas', () async {
    rede.porNoLichess(
      variasPartidas(35, data: DateTime.utc(2026, 12, 20), site: _lichess),
    );
    final servico = await abrir();
    final andamentos = <int?>[];
    servico.addListener(() => andamentos.add(servico.andamento?.partidas));
    await servico.buscar({_lichess: '  $_eu'.trim()});
    expect(rede.pedidos, ['lichess/$_eu']);
    expect(rede.desde, isNull);
    expect(servico.partidas, hasLength(35));
    expect(andamentos, containsAllInOrder([0, 10, 20, 30, null]));
    expect(andamentos, isNot(contains(35)));
  });

  test('atualizar não repete: Chess.com, pelo menos dois meses; Lichess, com '
      'since', () async {
    final velhas = [
      for (final mes in [8, 9, 10, 11])
        ...variasPartidas(
          3,
          data: DateTime.utc(2026, mes, 20),
          prefixo: 'm$mes-',
        ),
    ];
    final doLichess = variasPartidas(
      2,
      data: DateTime.utc(2026, 11, 25),
      site: _lichess,
    );
    rede
      ..porNoChessCom(velhas)
      ..porNoLichess(doLichess);
    final servico = await abrir();
    await servico.buscar({_chessCom: _eu, _lichess: _eu});
    expect(servico.total, 14);

    rede.pedidos.clear();
    final novas = variasPartidas(
      2,
      data: DateTime.utc(2026, 12, 5),
      prefixo: 'n',
    );
    rede.porNoChessCom([...velhas, ...novas]);
    final andamentos = <AndamentoDaBusca>[];
    void anotar() {
      if (servico.andamento case final a?) andamentos.add(a);
    }

    servico.addListener(anotar);
    await servico.atualizar();
    servico.removeListener(anotar);
    expect(rede.pedidos, [
      'meses/$_eu',
      enderecoDoMes(2026, 12),
      enderecoDoMes(2026, 11),
      'lichess/$_eu',
    ]);
    expect(rede.desde, DateTime.utc(2026, 11, 24));
    expect(servico.total, 16);
    expect(servico.avisos, isEmpty);
    // Ao atualizar, sem a contagem.
    expect(andamentos.map((a) => a.partidas).toSet(), {null});

    await servico.atualizar();
    expect(servico.total, 16);
    expect(tipos(servico), [TipoDeAviso.nenhumaNova]);
    expect(servico.nenhumaNova, isTrue);
    expect(servico.buscasCertas, 3, reason: 'nenhuma nova conta como certo');
  });

  test('mesmo nome com outras maiúsculas é atualizar', () async {
    rede.porNoChessCom(variasPartidas(3, data: DateTime.utc(2026, 12, 5)));
    final servico = await abrir();
    await servico.buscar({_chessCom: _eu});
    await servico.buscar({_chessCom: 'Jogador_EXEMPLO'});
    expect(tipos(servico), [TipoDeAviso.nenhumaNova]);
    expect(servico.contas, {_chessCom: 'Jogador_EXEMPLO'});
    expect(servico.total, 3);
  });

  /// Uma partida do Chess.com já guardada, com o nome.
  Future<MinhasPartidas> comUmaGuardada() async {
    rede.porNoChessCom([partida(endereco: 'velha')]);
    final servico = await abrir();
    await servico.buscar({_chessCom: _eu});
    await servico.arquivo.gravado;
    expect(servico.total, 1);
    return servico;
  }

  test('cancelar com um site já terminado: nada muda, e não é erro', () async {
    final servico = await comUmaGuardada();
    final antes = arquivo().readAsStringSync();
    rede.porNoChessCom([partida(endereco: 'velha'), partida(endereco: 'nova')]);
    rede.segurar['lichess/$_eu'] = Completer();
    final busca = servico.buscar({_chessCom: _eu, _lichess: _eu});
    await pumpEventQueue();
    expect(servico.andamento!.site, _lichess);

    servico.cancelar();
    expect(servico.andamento, isNull);
    expect(servico.buscando, isFalse);
    expect(rede.fechadas, 2);
    await busca;
    await servico.arquivo.gravado;
    expect(servico.total, 1);
    expect(servico.contas, {_chessCom: _eu});
    expect(servico.avisos, isEmpty);
    expect(servico.tentadas, isNull);
    expect(arquivo().readAsStringSync(), antes);
    expect(erroDe(), isNull);
    expect(log, isEmpty);
  });

  test('cancelar e buscar de novo na hora: vale só a segunda', () async {
    rede.porNoChessCom([partida(endereco: 'uma')]);
    rede.segurar['meses/$_eu'] = Completer();
    final servico = await abrir();
    final primeira = servico.buscar({_chessCom: _eu});
    await pumpEventQueue();
    servico.cancelar();
    rede.segurar.clear();
    final segunda = servico.buscar({_chessCom: _eu});
    expect(servico.buscando, isTrue);
    await Future.wait([primeira, segunda]);
    expect(servico.total, 1);
    expect(servico.buscasCertas, 1);
  });

  test('dois toques fazem uma busca só', () async {
    rede.porNoChessCom([partida(endereco: 'uma')]);
    final servico = await abrir();
    await Future.wait([
      servico.buscar({_chessCom: _eu}),
      servico.buscar({_chessCom: _eu}),
    ]);
    expect(rede.abertas, 1);
  });

  test(
    'um site falha e o outro grava; o que falhou fica como estava',
    () async {
      final servico = await comUmaGuardada();
      rede.respostas['meses/$_eu'] = const ErroDaRede('muitos_pedidos');
      rede.porNoLichess([partida(site: _lichess, endereco: 'l/x')]);
      await servico.buscar({_chessCom: _eu, _lichess: _eu});
      expect(servico.total, 2);
      expect(servico.contas, {_chessCom: _eu, _lichess: _eu});
      expect(servico.avisos, [
        (tipo: TipoDeAviso.esperar, site: _chessCom, conta: _eu),
      ]);
      expect(servico.buscasCertas, 1, reason: 'a tela das contas não fecha');
      expect(servico.tentadas, isNotNull);
    },
  );

  test('nome trocado que não existe: o antigo fica, sem ir ao '
      'Diagnóstico', () async {
    final servico = await comUmaGuardada();
    await servico.buscar({_chessCom: 'nao_existe'});
    expect(tipos(servico), [TipoDeAviso.nomeNaoExiste]);
    expect(servico.contas, {_chessCom: _eu});
    expect(servico.total, 1);
    await servico.buscar({_lichess: 'nao_existe'});
    expect(tipos(servico), [TipoDeAviso.nomeNaoExiste]);
    expect(servico.contas, {_chessCom: _eu});
    expect(registro.erros, isEmpty);
    expect(log, isEmpty);
  });

  test('nome trocado: as novas entram no lugar das antigas', () async {
    final servico = await comUmaGuardada();
    rede.porNoChessCom([
      partida(endereco: 'a'),
      partida(endereco: 'b'),
    ], conta: 'outra_conta');
    await servico.buscar({_chessCom: 'outra_conta'});
    expect(servico.partidas.map((p) => p.endereco).toSet(), {'a', 'b'});
    expect(servico.contas, {_chessCom: 'outra_conta'});
  });

  test('conta só de bullet: nenhuma serve, e nada muda', () async {
    final servico = await comUmaGuardada();
    rede.respostas['meses/so_bullet'] = corpoDosMeses([
      (2026, 12),
    ], conta: 'so_bullet');
    rede.respostas[enderecoDoMes(2026, 12, 'so_bullet')] = corpoDoMes(
      [partida()],
      conta: 'so_bullet',
      ritmo: 'bullet',
    );
    await servico.buscar({_chessCom: 'so_bullet'});
    expect(tipos(servico), [TipoDeAviso.nenhumaServe]);
    expect(servico.contas, {_chessCom: _eu});
    expect(servico.total, 1);
    expect(registro.erros, isEmpty);
  });

  test('campo esvaziado: sai se o outro site deu certo, e só então', () async {
    final servico = await comUmaGuardada();
    rede.respostas['lichess/$_eu'] = const ErroDaRede('sem_internet');
    await servico.buscar({_lichess: _eu});
    expect(servico.contas, {_chessCom: _eu});
    expect(servico.total, 1);

    rede.porNoLichess([partida(site: _lichess, endereco: 'l/x')]);
    await servico.buscar({_lichess: _eu});
    expect(servico.contas, {_lichess: _eu});
    expect(servico.partidas.single.site, _lichess);
  });

  test('cada código chega ao Diagnóstico, sem o nome da pessoa', () async {
    final servico = await abrir();
    for (final (codigo, tipo) in [
      ('sem_internet', TipoDeAviso.semInternet),
      ('tempo_esgotado', TipoDeAviso.falhou),
      ('muitos_pedidos', TipoDeAviso.esperar),
      ('status_500', TipoDeAviso.falhou),
      ('conexao_falhou', TipoDeAviso.falhou),
      ('grande_demais', TipoDeAviso.falhou),
    ]) {
      rede.respostas['meses/$_eu'] = ErroDaRede(codigo);
      await servico.buscar({_chessCom: _eu});
      expect(erroDe(), codigo);
      expect(tipos(servico), [tipo]);
    }
    rede.respostas['meses/$_eu'] = Uint8List.fromList('<html>'.codeUnits);
    await servico.buscar({_chessCom: _eu});
    expect(erroDe(), 'resposta_invalida');
    expect(
      registro.erros[AreaDoDiagnostico.partidas]!.acao,
      AcaoDoApp.buscarPartidas,
    );
    expect(log.join(), isNot(contains(_eu)));
    expect(jsonDosErros(registro.erros), isNot(contains(_eu)));
  });

  test('nenhuma das que passaram no filtro se lê: resposta_invalida', () async {
    rede.respostas['meses/$_eu'] = corpoDosMeses([(2026, 12)]);
    rede.respostas[enderecoDoMes(2026, 12)] = Uint8List.fromList(
      '{"games": [{"rules": "chess", "time_class": "blitz", '
              '"time_control": "300"}]}'
          .codeUnits,
    );
    rede.respostas['lichess/$_eu'] = Uint8List.fromList('<a>\n'.codeUnits);
    final servico = await abrir();
    for (final site in SiteDePartidas.values) {
      registro.limpar();
      await servico.buscar({site: _eu});
      expect(erroDe(), 'resposta_invalida', reason: site.name);
      expect(tipos(servico), [TipoDeAviso.falhou]);
    }
  });

  test('erro da rede solto, sem ação, não leva o nome ao log', () {
    final soltos = <Object>[
      HttpException('fechou', uri: Uri.parse('https://lichess.org/$_eu')),
      const SocketException('Failed host lookup: $_eu'),
      const HandshakeException('certificado $_eu'),
      TimeoutException('pedido de $_eu'),
    ];
    final daPlataforma = <Object>[];
    PlatformDispatcher.instance.onError = null;
    final desligar = instalarCapturadorDeErros(registro);
    addTearDown(desligar);
    final imprimir = debugPrint;
    debugPrint = (texto, {wrapWidth}) => daPlataforma.add('$texto');
    addTearDown(() => debugPrint = imprimir);
    for (final erro in soltos) {
      FlutterError.reportError(FlutterErrorDetails(exception: erro));
      expect(
        PlatformDispatcher.instance.onError!(erro, StackTrace.empty),
        isTrue,
        reason: '$erro',
      );
    }
    debugPrint = imprimir;
    expect(log, hasLength(greaterThanOrEqualTo(4)));
    expect(daPlataforma, hasLength(4));
    expect('$log $daPlataforma', isNot(contains(_eu)));
    expect(jsonDosErros(registro.erros), isNot(contains(_eu)));
  });

  group('o arquivo', () {
    test('fechar e abrir o app: as partidas e as contas voltam', () async {
      final servico = await comUmaGuardada();
      expect(arquivo().readAsStringSync(), isNot(contains('adversario_')));
      final outro = await abrir();
      expect(outro.partidas.single.endereco, 'velha');
      expect(outro.analise, isNull);
      await outro.pedirAnalise();
      expect(outro.analise!.geral.partidas, 1);
      expect(servico.total, outro.total);
    });

    test(
      'nome diferente do das preferências, ou nenhum: sem partidas',
      () async {
        await comUmaGuardada();
        final outras = Preferencias.emMemoria();
        expect((await abrir(com: outras)).total, 0);
        outras.guardarContas({_chessCom: 'outra_conta'});
        final servico = await abrir(com: outras);
        expect(servico.total, 0);
        expect(servico.contas, {_chessCom: 'outra_conta'});
      },
    );

    test('estragado: sem partidas, e o erro no Diagnóstico', () async {
      preferencias.guardarContas({_chessCom: _eu});
      arquivo().writeAsStringSync('{');
      final servico = await abrir();
      expect(servico.total, 0);
      expect(
        registro.erros[AreaDoDiagnostico.partidas]!.acao,
        AcaoDoApp.lerPartidas,
      );
    });

    test('sem a pasta, as partidas valem até fechar o app', () async {
      rede.porNoChessCom([partida(endereco: 'uma')]);
      final servico = await abrir(
        naPasta: () async => throw const FileSystemException('sem pasta'),
      );
      await servico.buscar({_chessCom: _eu});
      await servico.arquivo.gravado;
      expect(servico.total, 1);
      expect(
        registro.erros[AreaDoDiagnostico.partidas]!.acao,
        AcaoDoApp.gravarPartidas,
      );
    });

    test('apagar durante uma busca: ela é cancelada, e tudo some', () async {
      final servico = await comUmaGuardada();
      rede.segurar['meses/$_eu'] = Completer();
      final busca = servico.atualizar();
      await pumpEventQueue();
      await servico.apagar();
      await busca;
      await servico.arquivo.gravado;
      expect(servico.total, 0);
      expect(servico.contas, isEmpty);
      expect(servico.avisos, isEmpty);
      expect(servico.analise, isNull);
      expect(arquivo().existsSync(), isFalse);
      expect(pasta.listSync(), isEmpty);
    });

    test('apagar que falha vai ao Diagnóstico', () async {
      final servico = await abrir(
        naPasta: () async => throw const FileSystemException('sem pasta'),
      );
      await servico.apagar();
      expect(
        registro.erros[AreaDoDiagnostico.partidas]!.acao,
        AcaoDoApp.apagarPartidas,
      );
    });
  });

  test('uma base que falha: o erro na ação dela, e o resto aparece', () async {
    rede.porNoChessCom([partida(endereco: 'uma')]);
    final servico = MinhasPartidas.emMemoria(
      preferencias: preferencias,
      abrirConexao: rede.abrir,
    );
    await servico.carregar((
      aberturas: () async => _aberturas,
      lances: () async => throw const FormatException('cortada'),
    ));
    await servico.buscar({_chessCom: _eu});
    expect(servico.analise!.comTeoria, isFalse);
    expect(servico.analise!.aberturas, isNotNull);
    expect(
      registro.erros[AreaDoDiagnostico.aberturas]!.acao,
      AcaoDoApp.abrirBaseDeLances,
    );
  });
}
