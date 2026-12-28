import 'package:flutter/widgets.dart';
import 'package:multistockfish/multistockfish.dart';

import 'conversa_com_o_motor.dart';

/// Abre o Stockfish do aparelho, com a rede pequena que já vem nele (main.dart).
/// Só um pode estar aberto: quem o usa é o ServicoDoMotor.
Future<ProcessoDoMotor> abrirStockfish({
  required void Function(String linha) aoLer,
  required VoidCallback aoMorrer,
}) async {
  final motor = await Stockfish.create(
    flavor: StockfishFlavor.light,
    onStdout: aoLer,
  );
  return _ProcessoDoStockfish(motor, aoMorrer);
}

class _ProcessoDoStockfish implements ProcessoDoMotor {
  _ProcessoDoStockfish(this._motor, this._aoMorrer) {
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

  @override
  Future<void> fechar() {
    _motor.state.removeListener(_aoMudar);
    return _motor.dispose();
  }
}
