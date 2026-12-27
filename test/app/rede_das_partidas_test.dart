// A rede de verdade (C02a) contra um servidor local: o único trecho do app que
// usa a internet. Sem TestWidgetsFlutterBinding, de propósito: com ele, o
// HttpClient do teste responde 400 a tudo. Nada daqui sai da máquina.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/rede_das_partidas.dart';
import 'package:icheckmate/app/versao.dart';
import 'package:icheckmate/dominio/erro_da_rede.dart';

Matcher _erro(String codigo) =>
    throwsA(isA<ErroDaRede>().having((e) => e.codigo, 'codigo', codigo));

void main() {
  late HttpServer servidor;
  late HttpServer outroSite;
  late Uri aqui;
  late List<HttpRequest> pedidos;
  late FutureOr<void> Function(HttpRequest) responder;

  setUp(() async {
    // Dentro da suíte, outro arquivo pode ter posto o dublê do Flutter.
    HttpOverrides.global = null;
    pedidos = [];
    servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    servidor.listen((pedido) {
      pedidos.add(pedido);
      responder(pedido);
    });
    outroSite = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    aqui = Uri.parse('http://127.0.0.1:${servidor.port}');
  });
  tearDown(() async {
    await servidor.close(force: true);
    await outroSite.close(force: true);
  });

  ConexaoDeVerdade abrir({
    LeitorDeVersao? lerVersao,
    int limite = 1000,
    Duration prazo = const Duration(seconds: 5),
  }) {
    final conexao = ConexaoDeVerdade(
      lerVersao:
          lerVersao ??
          () async => const VersaoDoApp(versao: '1.2.3', build: '4'),
      chessCom: aqui,
      lichess: aqui,
      limite: limite,
      prazoSemReceber: prazo,
    );
    addTearDown(conexao.fechar);
    return conexao;
  }

  Future<void> texto(HttpRequest pedido, String corpo, {int status = 200}) {
    pedido.response
      ..statusCode = status
      ..write(corpo);
    return pedido.response.close();
  }

  test(
    '200: os meses, pelo nome em minúsculas, com o User-Agent do app',
    () async {
      responder = (p) => texto(p, '{"archives": []}');
      final bytes = await abrir().mesesDoChessCom('Jogador_Exemplo');
      expect(utf8.decode(bytes), '{"archives": []}');
      final pedido = pedidos.single;
      expect(pedido.method, 'GET');
      expect(pedido.uri.path, '/pub/player/jogador_exemplo/games/archives');
      expect(
        pedido.headers.value('user-agent'),
        'iCheckmate/1.2.3 (+https://github.com/anghebendaniel-arch/icheckmate; '
        'ican.app.contato@gmail.com)',
      );
      expect(pedido.headers.value('cookie'), isNull);
    },
  );

  test('sem a versão, o pedido sai sem ela', () async {
    responder = (p) => texto(p, '{}');
    // Sem o binding do Flutter, o relatarErro só escreve no console.
    await abrir(lerVersao: () async => throw StateError('sem versão'))
        .mesesDoChessCom('ab');
    expect(
      pedidos.single.headers.value('user-agent'),
      startsWith('iCheckmate ('),
    );
  });

  test(
    'o Lichess: os filtros, o ndjson, o since e as linhas contadas',
    () async {
      responder = (p) async {
        p.response.write('{"id":"a"}\n{"id":"b"}\n');
        await p.response.flush();
        p.response.write('{"id":"c"}\n');
        await p.response.close();
      };
      final linhas = <int>[];
      final desde = DateTime.utc(2026, 12, 1);
      await abrir().partidasDoLichess(
        'jogador_exemplo',
        desde: desde,
        aoChegar: linhas.add,
      );
      final pedido = pedidos.single;
      expect(pedido.uri.path, '/api/games/user/jogador_exemplo');
      expect(pedido.uri.queryParameters, {
        'max': '300',
        'rated': 'true',
        'perfType': 'blitz,rapid,classical',
        'clocks': 'true',
        'since': '${desde.millisecondsSinceEpoch}',
      });
      expect(pedido.headers.value('accept'), 'application/x-ndjson');
      expect(linhas.last, 3);
    },
  );

  test('301 para o mesmo site é seguido; para outro, não', () async {
    responder = (p) => p.uri.path == '/novo'
        ? texto(p, 'certo')
        : p.response.redirect(aqui.resolve('/novo'), status: 301);
    expect(utf8.decode(await abrir().mesesDoChessCom('ab')), 'certo');

    var visitas = 0;
    outroSite.listen((p) {
      visitas++;
      texto(p, 'errado');
    });
    responder = (p) => p.response.redirect(
      Uri.parse('http://127.0.0.1:${outroSite.port}/novo'),
      status: 301,
    );
    await expectLater(abrir().mesesDoChessCom('ab'), _erro('status_301'));
    expect(visitas, 0);
  });

  test('301 sem fim para', () async {
    responder = (p) =>
        p.response.redirect(aqui.resolve('/de-novo'), status: 302);
    await expectLater(abrir().mesesDoChessCom('ab'), _erro('conexao_falhou'));
    expect(pedidos, hasLength(5));
  });

  test('404, 410, 429 e 500', () async {
    for (final (status, codigo) in [
      (404, 'status_404'),
      (410, 'status_410'),
      (429, 'muitos_pedidos'),
      (500, 'status_500'),
    ]) {
      responder = (p) => texto(p, 'corpo', status: status);
      await expectLater(abrir().mesesDoChessCom('ab'), _erro(codigo));
    }
  });

  test('silêncio até o prazo: antes da resposta e no meio dela', () async {
    const prazo = Duration(milliseconds: 200);
    responder = (_) {};
    await expectLater(
      abrir(prazo: prazo).mesesDoChessCom('ab'),
      _erro('tempo_esgotado'),
    );
    responder = (p) {
      p.response.bufferOutput = false;
      p.response.write('{"archives"');
      return p.response.flush();
    };
    await expectLater(
      abrir(prazo: prazo).mesesDoChessCom('ab'),
      _erro('tempo_esgotado'),
    );
  });

  test('o prazo é sem receber nada, não no total', () async {
    responder = (p) async {
      p.response.bufferOutput = false;
      for (var i = 0; i < 8; i++) {
        p.response.write('x\n');
        await p.response.flush();
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      await p.response.close();
    };
    final bytes = await abrir(prazo: const Duration(milliseconds: 500))
        .partidasDoLichess('ab', aoChegar: (_) {});
    expect(bytes, hasLength(16));
  });

  test('resposta grande demais', () async {
    responder = (p) => texto(p, 'x' * 1001);
    await expectLater(abrir().mesesDoChessCom('ab'), _erro('grande_demais'));
    responder = (p) => texto(p, 'x' * 1000);
    expect(await abrir().mesesDoChessCom('ab'), hasLength(1000));
  });

  test('fechar no meio termina o pedido na hora, com um código', () async {
    final chegou = Completer<void>();
    responder = (_) => chegou.complete();
    final conexao = abrir();
    final resposta = conexao.mesesDoChessCom('ab');
    final confere = expectLater(resposta, _erro('conexao_falhou'));
    await chegou.future;
    conexao.fechar();
    await confere;
    await expectLater(conexao.mesesDoChessCom('ab'), _erro('conexao_falhou'));
  });

  test('ninguém atende: um código, sem o endereço', () async {
    await servidor.close(force: true);
    await expectLater(
      abrir().mesesDoChessCom('nome_secreto'),
      throwsA(
        isA<ErroDaRede>()
            .having((e) => e.codigo, 'codigo', 'conexao_falhou')
            .having((e) => '$e', 'texto', isNot(contains('nome_secreto'))),
      ),
    );
  });

  test('mês só do mesmo site e dentro dos jogadores', () async {
    responder = (p) => texto(p, '{"games": []}');
    final conexao = abrir();
    await conexao.mesDoChessCom('$aqui/pub/player/ab/games/2026/12');
    expect(pedidos, hasLength(1));
    for (final fora in [
      'http://127.0.0.1:${outroSite.port}/pub/player/ab/games/2026/12',
      'https://127.0.0.1:${servidor.port}/pub/player/ab/games/2026/12',
      '$aqui/pub/club/ab',
      '$aqui/pub/player/../club/ab',
      '::nada::',
    ]) {
      await expectLater(
        conexao.mesDoChessCom(fora),
        _erro('resposta_invalida'),
        reason: fora,
      );
    }
    expect(pedidos, hasLength(1));
  });
}
