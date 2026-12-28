/// O que o Stockfish da ferramenta diz das 20 partidas do cenário
/// `analise_de_verdade` (C02b2), para o app ser comparado com ele:
///   dart run ferramentas/niveis/esperado_do_app.dart CAMINHO_DO_MOTOR
/// Escreve test/apoio/esperado_do_stockfish.dart. O motor sai de
/// compilar_motor.sh; se `provar` falhar, não é o do app.
library;

import 'dart:io';

import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/analise_guardada.dart';
import 'package:icheckmate/dominio/leitura_de_partidas.dart';

import '../../test/apoio/lances_do_stockfish.dart';
import 'motor_uci.dart';

Future<void> main(List<String> argumentos) async {
  final motor = await MotorUci.abrir(argumentos.single);
  final saida = StringBuffer()
    ..writeln(
      '// Escrito por ferramentas/niveis/esperado_do_app.dart: não edite.',
    )
    ..writeln('// Por partida, a avaliação e o melhor lance de cada posição.')
    ..writeln('const esperadoDoStockfish = [');
  try {
    await motor.provar();
    for (final lances in lancesDoStockfish) {
      await motor.partidaNova();
      final vistas = <PosicaoVista>[];
      for (final posicao in posicoesDaPartida(lances.split(' '))) {
        final (:avaliacao, :melhorLance) = (await motor.avaliar(
          chaveDaPosicao(posicao),
        ))!;
        vistas.add((avaliacao: avaliacao, linha: [?melhorLance]));
      }
      saida.writeln(
        "  '${textoDaVista(vistas).replaceAll('|', "|'\n      '")}',",
      );
    }
  } finally {
    motor.fechar();
  }
  saida.writeln('];');
  File('test/apoio/esperado_do_stockfish.dart').writeAsStringSync('$saida');
}
