import 'dart:async';

import '../dominio/aberturas.dart';
import '../dominio/analise_guardada.dart';
import '../dominio/leitura_de_partidas.dart';
import '../dominio/partida_online.dart';

/// Uma partida avaliada inteira, e o tempo que o motor levou nela, sem as
/// esperas.
typedef PartidaAvaliada = ({List<PosicaoVista> posicoes, Duration gasto});

/// O pedido de uma partida (MotorDeAnalise.avaliarPartida).
class PedidoDePartida {
  PedidoDePartida(this.chaves, {required this._aoCancelar});

  /// As posições, da inicial à última.
  final List<String> chaves;
  final void Function(PedidoDePartida) _aoCancelar;
  final _saida = Completer<PartidaAvaliada?>();

  /// Nula se foi cancelado; acaba com um ErroDoMotor se o motor falhou.
  Future<PartidaAvaliada?> get avaliada => _saida.future;
  bool get acabou => _saida.isCompleted;

  void entregar(PartidaAvaliada avaliada) => _saida.complete(avaliada);
  void falhar(Object erro, StackTrace pilha) =>
      _saida.completeError(erro, pilha);

  void cancelar() {
    if (acabou) return;
    _saida.complete(null);
    _aoCancelar(this);
  }
}

/// As posições de [partida], da inicial à última. Nulas se algum lance não é
/// legal: ela fica de fora.
List<String>? chavesDaPartida(PartidaOnline partida) {
  try {
    return [for (final p in posicoesDaPartida(partida.sans)) chaveDaPosicao(p)];
  } on FormatException {
    return null;
  }
}
