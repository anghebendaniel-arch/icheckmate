import 'dart:io';

import '../dominio/diagnostico.dart';
import 'pasta_sem_backup.dart';
import 'relatar_erro.dart';

/// Roda [conta] com [pedido] fora da linha da tela; no app, `compute`. A conta é
/// uma função de topo, e o pedido e a resposta atravessam de um isolate a outro.
typedef ForaDaTela = Future<R> Function<Q, R>(R Function(Q) conta, Q pedido);

/// Na própria linha (testes de tela, em que o relógio é falso).
Future<R> naMesmaLinha<Q, R>(R Function(Q) conta, Q pedido) async =>
    conta(pedido);

/// Um arquivo de texto na pasta que o Android deixa fora do backup (C02a), com
/// uma leitura ou gravação por vez, na ordem dos pedidos. Falha vai ao
/// Diagnóstico e nunca sai daqui: sem o arquivo, os dados valem até fechar o
/// app.
class ArquivoSemBackup<T> {
  ArquivoSemBackup({
    required this.nome,
    required this.vazio,
    required this.doTexto,
    required this.paraTexto,
    required this.acoes,
    required this.foraDaTela,
    this._pasta = pastaSemBackupDoAparelho,
  });

  final String nome;

  /// O que vale sem arquivo ou com ele estragado.
  final T Function() vazio;

  /// Funções de topo: rodam fora da tela.
  final T Function(String) doTexto;
  final String Function(T) paraTexto;
  final ({AcaoDoApp ler, AcaoDoApp gravar, AcaoDoApp apagar}) acoes;
  final ForaDaTela foraDaTela;

  /// Nula: sem arquivo (testes e cenários).
  final Future<Directory> Function()? _pasta;

  Future<void> _fila = Future.value();

  /// Termina quando não há nada pela metade (testes).
  Future<void> get gravado => _fila;

  Future<T> ler() async {
    var lido = vazio();
    await _naFila(acoes.ler, (arquivo) async {
      if (!arquivo.existsSync()) return;
      lido = await foraDaTela(doTexto, await arquivo.readAsString());
    });
    return lido;
  }

  Future<void> gravar(T dados) => _naFila(acoes.gravar, (arquivo) async {
    final texto = await foraDaTela(paraTexto, dados);
    final temporario = _temporario(arquivo);
    await temporario.writeAsString(texto, flush: true);
    await temporario.rename(arquivo.path);
  });

  Future<void> apagar() => _naFila(acoes.apagar, (arquivo) async {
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
        await fazer(File('${diretorio.path}${Platform.pathSeparator}$nome'));
      } catch (erro, pilha) {
        relatarErro(erro, pilha, acao);
      }
    });
  }
}
