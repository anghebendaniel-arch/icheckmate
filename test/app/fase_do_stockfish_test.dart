// Se o Stockfish fechou de verdade (TEC-10): o dispose() do pacote volta em 5 s
// mesmo com o motor vivo, e quem diz é a fase, lida até duas vezes. Num
// testWidgets pelo relógio dele.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/processo_do_stockfish.dart';
import 'package:icheckmate/dominio/erro_do_motor.dart';
import 'package:multistockfish/multistockfish.dart';

void main() {
  const fechadas = {
    StockfishPhase.exited,
    StockfishPhase.failed,
    StockfishPhase.idle,
    StockfishPhase.unknown,
  };

  /// "fechou", o código do erro ou "esperando", com as [fases] lidas uma por vez,
  /// [depois] da 1ª.
  Future<String> conferir(
    WidgetTester tester,
    List<StockfishPhase> fases, {
    Duration depois = const Duration(seconds: 1),
  }) async {
    final lidas = [...fases];
    var fim = 'esperando';
    unawaited(
      conferirQueFechou(() => lidas.removeAt(0)).then(
        (_) => fim = 'fechou',
        onError: (Object e) => fim = (e as ErroDoMotor).codigo,
      ),
    );
    await tester.pump(depois);
    final agora = fim;
    await tester.pump(const Duration(seconds: 1));
    return agora;
  }

  for (final fase in StockfishPhase.values) {
    final fechada = fechadas.contains(fase);
    testWidgets('${fase.name}: ${fechada ? 'fechou' : 'não fechou'}', (
      tester,
    ) async {
      expect(fechouNaFase(fase), fechada);
      if (fechada) {
        // Na hora, com uma leitura só.
        expect(await conferir(tester, [fase], depois: Duration.zero), 'fechou');
        return;
      }
      // Outra leitura depois de 1 s.
      expect(
        await conferir(tester, [
          fase,
          fase,
        ], depois: const Duration(milliseconds: 999)),
        'esperando',
      );
      expect(await conferir(tester, [fase, fase]), 'motor_nao_fechou');
      // Saiu entre as duas: o Android congelou o app no meio dos 5 s.
      expect(await conferir(tester, [fase, StockfishPhase.exited]), 'fechou');
    });
  }

  test('o processo de verdade confere a fase depois do dispose()', () {
    final fonte = File('lib/app/processo_do_stockfish.dart').readAsStringSync();
    expect(
      fonte,
      contains(
        'await _motor.dispose();\n'
        '    await conferirQueFechou(() => fase);',
      ),
    );
    expect(
      fonte,
      contains('StockfishPhase get fase => _motor.diagnostics.phase;'),
    );
  });
}
