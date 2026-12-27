/// O que é igual na leitura das partidas do Chess.com e do Lichess (C02a).
library;

import 'dart:convert';

import 'package:dartchess/dartchess.dart';

import 'erro_da_rede.dart';
import 'partida_online.dart';

/// O que uma resposta trouxe.
class LeituraDePartidas {
  const LeituraDePartidas({
    required this.passaram,
    required this.lidas,
    required this.partidas,
  });

  /// As de xadrez normal, no ritmo certo e valendo rating.
  final int passaram;

  /// Das que passaram, as que se leem, mesmo que não sirvam (curtas demais).
  final int lidas;

  /// As que servem.
  final List<PartidaOnline> partidas;
}

/// O resultado de ler uma partida que passou no filtro. [partida] nula: lida,
/// mas não serve.
typedef PartidaLida = ({PartidaOnline? partida});

/// Lê cada item. [ler] devolve nulo se a partida não passa no filtro e lança se
/// ela não se lê; nesse caso, só ela fica de fora.
LeituraDePartidas lerCadaUma<T>(
  Iterable<T> itens,
  PartidaLida? Function(T) ler,
) {
  var passaram = 0;
  var lidas = 0;
  final partidas = <PartidaOnline>[];
  for (final item in itens) {
    try {
      final lida = ler(item);
      if (lida == null) continue;
      lidas++;
      if (lida.partida case final serve?) partidas.add(serve);
    } catch (_) {
      // Campo faltando ou lance ilegal: conta em [passaram], e a busca inteira
      // em que nenhuma se lê vira resposta_invalida.
    }
    passaram++;
  }
  return LeituraDePartidas(
    passaram: passaram,
    lidas: lidas,
    partidas: partidas,
  );
}

/// O texto de uma resposta; `resposta_invalida` se não é UTF-8.
String textoDaResposta(List<int> bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    throw const ErroDaRede(ErroDaRede.respostaInvalida);
  }
}

/// Confere os lances desde a posição inicial. Lance ilegal lança.
void conferirLances(List<String> sans) {
  Position posicao = Chess.initial;
  for (final san in sans) {
    final lance = posicao.parseSan(san);
    if (lance == null) throw const FormatException('Lance ilegal na partida');
    posicao = posicao.playUnchecked(lance);
  }
}
