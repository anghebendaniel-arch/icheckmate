// Quanto o Stockfish calculou no dia (TEC-10), e o calor pelos números do Android.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/calor_do_celular.dart';
import 'package:icheckmate/dominio/uso_do_dia.dart';
import 'package:icheckmate/dominio/uso_do_motor.dart';

void main() {
  final tarde = DateTime(2026, 12, 31, 14);

  test('soma por uso; os minutos sobem, do maior para o menor', () {
    final dia = UsoDoDia(tarde)
        .somar(UsoDoMotor.tabuleiro, const Duration(seconds: 1), tarde)
        .somar(UsoDoMotor.analise, const Duration(minutes: 8), tarde)
        .somar(UsoDoMotor.analise, const Duration(milliseconds: 1), tarde)
        .somar(UsoDoMotor.aprender, const Duration(seconds: 60), tarde)
        .somar(UsoDoMotor.conferir, const Duration(seconds: 61), tarde);
    expect(
      [for (final m in dia.minutos) '${m.uso.name} ${m.minutos}'],
      // Iguais: na ordem dos usos.
      ['analise 9', 'conferir 2', 'aprender 1', 'tabuleiro 1'],
    );
    expect(UsoDoDia(tarde).minutos, isEmpty);
  });

  test('tempo negativo ou nenhum não conta', () {
    final dia = UsoDoDia(tarde)
        .somar(UsoDoMotor.estudo, const Duration(seconds: -5), tarde)
        .somar(UsoDoMotor.estudo, Duration.zero, tarde);
    expect(dia.minutos, isEmpty);
  });

  test('virou o dia, ou o relógio foi para o dia anterior: do zero, e o tempo '
      'entra no dia em que a busca termina', () {
    final dia = UsoDoDia(tarde)
        .somar(UsoDoMotor.analise, const Duration(minutes: 3), tarde);
    expect(dia.em(DateTime(2026, 12, 31, 23, 59)), same(dia));
    for (final outro in [DateTime(2027), DateTime(2026, 12, 30, 20)]) {
      expect(dia.em(outro).minutos, isEmpty);
      final depois = dia.somar(
        UsoDoMotor.montar,
        const Duration(minutes: 1),
        outro,
      );
      expect(depois.minutos.single.uso, UsoDoMotor.montar);
    }
  });

  test('o JSON vai e volta; uso desconhecido é ignorado; do arquivo com o de '
      'agora, só no mesmo dia', () {
    final dia = UsoDoDia(tarde)
        .somar(UsoDoMotor.treinar, const Duration(milliseconds: 1500), tarde);
    final lido = UsoDoDia.deJson(dia.paraJson())!;
    expect(lido.dia, dia.dia);
    expect(lido.tempos, dia.tempos);
    expect(
      UsoDoDia.deJson({
        'dia': '2026-12-31',
        'milissegundos': {'do_futuro': 5, 'montar': 'x', 'treinar': 7},
      })!.tempos,
      {UsoDoMotor.treinar: const Duration(milliseconds: 7)},
    );
    for (final ruim in [
      null,
      3,
      {'dia': 'x', 'milissegundos': <String, int>{}},
      {'dia': '2026-12-31'},
    ]) {
      expect(UsoDoDia.deJson(ruim), isNull);
    }
    expect(dia.com(lido).tempos[UsoDoMotor.treinar]!.inMilliseconds, 3000);
    expect(dia.com(UsoDoDia(DateTime(2026, 12, 30))), same(dia));
  });

  test('o calor, pelo número do Android; sem número, não informa', () {
    expect(
      [
        for (final n in [0, 1, 2, 3, 4, 5, 6]) CalorDoCelular.doAndroid(n),
      ],
      [
        CalorDoCelular.normal,
        CalorDoCelular.morno,
        for (var i = 0; i < 5; i++) CalorDoCelular.quente,
      ],
    );
    expect(CalorDoCelular.doAndroid(null), CalorDoCelular.naoInforma);
    expect(CalorDoCelular.doAndroid(-1), CalorDoCelular.naoInforma);
  });
}
