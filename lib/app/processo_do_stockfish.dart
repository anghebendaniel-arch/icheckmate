import 'package:flutter/widgets.dart';
import 'package:multistockfish/multistockfish.dart';

import '../dominio/erro_do_motor.dart';
import 'conversa_com_o_motor.dart';

/// Abre o Stockfish do aparelho, com a rede pequena que já vem nele (main.dart).
/// Só um pode estar aberto: quem o usa é o ServicoDoMotor.
Future<ProcessoDoStockfish> abrirStockfish({
  required void Function(String linha) aoLer,
  required VoidCallback aoMorrer,
}) async {
  final motor = await Stockfish.create(
    flavor: StockfishFlavor.light,
    onStdout: aoLer,
  );
  return ProcessoDoStockfish(motor, aoMorrer);
}

class ProcessoDoStockfish implements ProcessoDoMotor {
  ProcessoDoStockfish(this._motor, this._aoMorrer) {
    _motor.state.addListener(_aoMudar);
    // Pode ter acabado entre ficar pronto e chegar aqui.
    _aoMudar();
  }

  final Stockfish _motor;
  final VoidCallback _aoMorrer;

  void _aoMudar() {
    if (_motor.state.value != StockfishState.ready) _aoMorrer();
  }

  @override
  void escrever(String comando) => _motor.stdin = comando;

  /// O dispose() do pacote desiste depois de 5 s e volta como se tivesse
  /// fechado: quem diz se fechou é a fase.
  @override
  Future<void> fechar() async {
    _motor.state.removeListener(_aoMudar);
    await _motor.dispose();
    await conferirQueFechou(() => fase);
  }

  /// Continua valendo depois do [fechar].
  StockfishPhase get fase => _motor.diagnostics.phase;

  @override
  bool get saiu => fechouNaFase(fase);
}

/// O motor não roda mais. Sem a fase (unknown), vale o que o pacote disse.
bool fechouNaFase(StockfishPhase fase) => switch (fase) {
  StockfishPhase.exited ||
  StockfishPhase.failed ||
  StockfishPhase.idle ||
  StockfishPhase.unknown => true,
  StockfishPhase.initializing ||
  StockfishPhase.initialized ||
  StockfishPhase.redirecting ||
  StockfishPhase.engineBooting ||
  StockfishPhase.uciLoop ||
  StockfishPhase.shuttingDown => false,
};

/// Lê a [fase] depois do dispose(), e de novo 1 s depois; lança se o motor
/// continua. O Android pode congelar o app no meio dos 5 s do pacote: na volta, a
/// fase já é outra.
Future<void> conferirQueFechou(StockfishPhase Function() fase) async {
  if (fechouNaFase(fase())) return;
  await Future<void>.delayed(const Duration(seconds: 1));
  if (!fechouNaFase(fase())) throw const ErroDoMotor.naoFechou();
}
