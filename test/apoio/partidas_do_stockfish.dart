// As partidas de [lancesDoStockfish] como o app as recebe (C02b2), da mais nova
// para a mais velha, que é a ordem da análise.
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import 'lances_do_stockfish.dart';
import 'partidas_online_de_teste.dart';

final List<PartidaOnline> partidasDoStockfish = [
  for (final (n, lances) in lancesDoStockfish.indexed)
    partida(
      lances: lances,
      site: SiteDePartidas.lichess,
      endereco: 'https://lichess.org/stockfish$n',
      data: DateTime.utc(2026, 12, 20, 12, 59 - n),
      cor: n.isEven ? CorDoRepertorio.brancas : CorDoRepertorio.pretas,
      resultado: n < 2 || n % 3 == 0
          ? ResultadoDaPartida.vitoria
          : ResultadoDaPartida.derrota,
      meuRating: 1500,
    ),
];
