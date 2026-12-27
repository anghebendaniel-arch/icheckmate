// O único arquivo do app que usa a internet (C02a): as partidas públicas do
// Chess.com e do Lichess, só quando a pessoa toca. test/guarda_da_politica_test
// .dart confere isso.
import 'dart:async';
import 'dart:io' hide BytesBuilder;
import 'dart:typed_data' show BytesBuilder;

import 'package:flutter/foundation.dart';

import '../dominio/diagnostico.dart';
import '../dominio/erro_da_rede.dart';
import '../dominio/partida_online.dart';
import 'relatar_erro.dart';
import 'versao.dart';

/// A conexão de uma busca. Cada pedido devolve os bytes da resposta, já
/// descompactados, ou lança [ErroDaRede].
abstract interface class ConexaoDasPartidas {
  /// A lista dos meses em que [conta] jogou.
  Future<Uint8List> mesesDoChessCom(String conta);

  /// As partidas de um mês; [endereco] veio de [mesesDoChessCom].
  Future<Uint8List> mesDoChessCom(String endereco);

  /// As [limiteDePartidas] mais novas, uma por linha, só as criadas depois de
  /// [desde], se houver. [aoChegar] recebe quantas linhas já vieram.
  Future<Uint8List> partidasDoLichess(
    String conta, {
    DateTime? desde,
    required ValueChanged<int> aoChegar,
  });

  /// Na hora: o que estiver no meio termina com erro.
  void fechar();
}

typedef AbrirConexao = ConexaoDasPartidas Function();

final _chessCom = Uri.parse('https://api.chess.com');
final _lichess = Uri.parse('https://lichess.org');

class ConexaoDeVerdade implements ConexaoDasPartidas {
  /// Os endereços, os prazos e o [limite] só mudam nos testes. As regras de
  /// "só https" e "mesmo site" valem em relação a [chessCom] e a [lichess].
  ConexaoDeVerdade({
    required this.lerVersao,
    Uri? chessCom,
    Uri? lichess,
    Duration prazoParaConectar = const Duration(seconds: 15),
    this.prazoSemReceber = const Duration(seconds: 30),
    this.limite = 40 * 1024 * 1024,
  }) : _doChessCom = chessCom ?? _chessCom,
       _doLichess = lichess ?? _lichess {
    _cliente
      ..connectionTimeout = prazoParaConectar
      ..findProxy = null;
  }

  final LeitorDeVersao lerVersao;
  final Duration prazoSemReceber;

  /// Em bytes, por resposta.
  final int limite;
  final Uri _doChessCom;
  final Uri _doLichess;
  final HttpClient _cliente = HttpClient();
  late final Future<String> _nomeDoApp = _identificar();

  /// "iCheckmate/1.0.0 (+endereço do código; contato)".
  Future<String> _identificar() async {
    var versao = '';
    try {
      versao = '/${(await lerVersao()).versao}';
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.lerVersao);
    }
    return 'iCheckmate$versao '
        '(+https://github.com/anghebendaniel-arch/icheckmate; '
        'ican.app.contato@gmail.com)';
  }

  static const _jogadores = '/pub/player/';

  @override
  Future<Uint8List> mesesDoChessCom(String conta) => _pedir(
    _doChessCom,
    _doChessCom.replace(
      path: '$_jogadores${conta.toLowerCase()}/games/archives',
    ),
  );

  @override
  Future<Uint8List> mesDoChessCom(String endereco) async {
    final uri = Uri.tryParse(endereco);
    if (uri == null ||
        !_mesmoSite(uri, _doChessCom) ||
        !uri.path.startsWith(_jogadores)) {
      throw const ErroDaRede(ErroDaRede.respostaInvalida);
    }
    return _pedir(_doChessCom, uri);
  }

  @override
  Future<Uint8List> partidasDoLichess(
    String conta, {
    DateTime? desde,
    required ValueChanged<int> aoChegar,
  }) => _pedir(
    _doLichess,
    _doLichess.replace(
      path: '/api/games/user/$conta',
      query: [
        'max=$limiteDePartidas',
        'rated=true',
        'perfType=blitz,rapid,classical',
        'clocks=true',
        if (desde != null) 'since=${desde.millisecondsSinceEpoch}',
      ].join('&'),
    ),
    aceita: 'application/x-ndjson',
    aoChegar: aoChegar,
  );

  @override
  void fechar() => _cliente.close(force: true);

  static bool _mesmoSite(Uri a, Uri b) =>
      a.scheme == b.scheme && a.host == b.host && a.port == b.port;

  /// Um pedido. A mensagem do erro do sistema traz o endereço, e nele o nome da
  /// pessoa: daqui só sai um [ErroDaRede].
  Future<Uint8List> _pedir(
    Uri site,
    Uri endereco, {
    String aceita = 'application/json',
    ValueChanged<int>? aoChegar,
  }) async {
    final nomeDoApp = await _nomeDoApp;
    try {
      var atual = endereco;
      for (var voltas = 0; voltas < 5; voltas++) {
        final pedido = await _cliente.getUrl(atual);
        pedido
          ..followRedirects = false
          ..headers.set(HttpHeaders.userAgentHeader, nomeDoApp)
          ..headers.set(HttpHeaders.acceptHeader, aceita);
        final resposta = await pedido.close().timeout(prazoSemReceber);
        if (resposta.statusCode == HttpStatus.ok) {
          return await _receber(resposta, aoChegar);
        }
        _largar(resposta);
        final para = resposta.headers.value(HttpHeaders.locationHeader);
        if (!resposta.isRedirect || para == null) {
          throw resposta.statusCode == HttpStatus.tooManyRequests
              ? const ErroDaRede(ErroDaRede.muitosPedidos)
              : ErroDaRede.status(resposta.statusCode);
        }
        atual = atual.resolve(para);
        if (!_mesmoSite(atual, site)) {
          throw ErroDaRede.status(resposta.statusCode);
        }
      }
      throw const ErroDaRede(ErroDaRede.conexaoFalhou);
    } on ErroDaRede {
      rethrow;
    } catch (erro, pilha) {
      Error.throwWithStackTrace(ErroDaRede(_codigoDe(erro)), pilha);
    }
  }

  Future<Uint8List> _receber(
    HttpClientResponse resposta,
    ValueChanged<int>? aoChegar,
  ) async {
    const fimDaLinha = 0x0A;
    final bytes = BytesBuilder(copy: false);
    var linhas = 0;
    await for (final pedaco in resposta.timeout(prazoSemReceber)) {
      bytes.add(pedaco);
      if (bytes.length > limite) {
        throw const ErroDaRede(ErroDaRede.grandeDemais);
      }
      if (aoChegar == null) continue;
      final novas = pedaco.where((b) => b == fimDaLinha).length;
      if (novas > 0) aoChegar(linhas += novas);
    }
    return bytes.takeBytes();
  }

  /// O corpo que não interessa.
  void _largar(HttpClientResponse resposta) => unawaited(
    resposta
        .listen(
          null,
          // erro-ignorado: a resposta já foi recusada pelo status dela
          onError: (Object _) {},
        )
        .cancel(),
  );

  /// Linux e Android: sem rota, sem rede, tempo esgotado.
  static const _semRede = {100, 101, 113};
  static const _esgotou = 110;

  static String _codigoDe(Object erro) => switch (erro) {
    TimeoutException() => ErroDaRede.tempoEsgotado,
    SocketException(:final message, :final osError) =>
      message.startsWith('Failed host lookup') ||
              _semRede.contains(osError?.errorCode)
          ? ErroDaRede.semInternet
          : message.contains('timed out') || osError?.errorCode == _esgotou
          ? ErroDaRede.tempoEsgotado
          : ErroDaRede.conexaoFalhou,
    _ => ErroDaRede.conexaoFalhou,
  };
}
