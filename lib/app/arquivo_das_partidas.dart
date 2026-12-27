import 'dart:io';

import '../dominio/diagnostico.dart';
import '../dominio/partida_online.dart';
import 'pasta_sem_backup.dart';
import 'relatar_erro.dart';

/// Roda [conta] com [pedido] fora da linha da tela; no app, `compute`. A conta é
/// uma função de topo, e o pedido e a resposta atravessam de um isolate a outro.
typedef ForaDaTela = Future<R> Function<Q, R>(R Function(Q) conta, Q pedido);

/// Na própria linha (testes de tela, em que o relógio é falso).
Future<R> naMesmaLinha<Q, R>(R Function(Q) conta, Q pedido) async =>
    conta(pedido);

/// O arquivo das partidas, na pasta que o Android deixa fora do backup.
const nomeDoArquivoDasPartidas = 'partidas.json';

/// As partidas guardadas no aparelho (C02a), num JSON. Falha vai ao Diagnóstico
/// e nunca sai daqui: sem o arquivo, elas valem até fechar o app.
class ArquivoDasPartidas {
  ArquivoDasPartidas({
    required this.foraDaTela,
    this._pasta = pastaSemBackupDoAparelho,
  });

  /// Sem arquivo (testes e cenários).
  ArquivoDasPartidas.emMemoria() : foraDaTela = naMesmaLinha, _pasta = null;

  final ForaDaTela foraDaTela;
  final Future<Directory> Function()? _pasta;

  /// Uma leitura ou gravação por vez, na ordem dos pedidos.
  Future<void> _fila = Future.value();

  /// Termina quando não há nada pela metade (testes).
  Future<void> get gravado => _fila;

  Future<PartidasGuardadas> ler() async {
    var lidas = <SiteDePartidas, PartidasDaConta>{};
    await _naFila(AcaoDoApp.lerPartidas, (arquivo) async {
      if (!arquivo.existsSync()) return;
      lidas = await foraDaTela(partidasDoJson, await arquivo.readAsString());
    });
    return lidas;
  }

  Future<void> gravar(PartidasGuardadas partidas) =>
      _naFila(AcaoDoApp.gravarPartidas, (arquivo) async {
        final texto = await foraDaTela(jsonDasPartidas, partidas);
        final temporario = _temporario(arquivo);
        await temporario.writeAsString(texto, flush: true);
        await temporario.rename(arquivo.path);
      });

  Future<void> apagar() => _naFila(AcaoDoApp.apagarPartidas, (arquivo) async {
    for (final a in [arquivo, _temporario(arquivo)]) {
      if (a.existsSync()) await a.delete();
    }
  });

  File _temporario(File arquivo) => File('${arquivo.path}.tmp');

  Future<void> _naFila(AcaoDoApp acao, Future<void> Function(File) fazer) {
    final pasta = _pasta;
    if (pasta == null) return Future.value();
    return _fila = _fila.then((_) async {
      try {
        final diretorio = await pasta();
        await fazer(
          File(
            '${diretorio.path}${Platform.pathSeparator}'
            '$nomeDoArquivoDasPartidas',
          ),
        );
      } catch (erro, pilha) {
        relatarErro(erro, pilha, acao);
      }
    });
  }
}
