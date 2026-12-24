// As datas dos treinos (T13, T17, T18): como dizer o dia e os dias seguidos.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/datas_do_treino.dart';

void main() {
  final agora = DateTime(2026, 12, 24, 14, 32);

  group('o dia', () {
    (DiaDoTreino, String, String) dia(DateTime quando, [DateTime? de]) {
      final (:dia, :data, :hora) = diaDoTreino(quando, de ?? agora);
      return (dia, data, hora);
    }

    test('hoje e ontem pela meia-noite, não por 24 horas', () {
      expect(dia(DateTime(2026, 12, 24)), (DiaDoTreino.hoje, '24/12', '00:00'));
      expect(dia(DateTime(2026, 12, 23, 23, 59)), (
        DiaDoTreino.ontem,
        '23/12',
        '23:59',
      ));
      expect(dia(DateTime(2026, 12, 23, 0, 5)).$1, DiaDoTreino.ontem);
      expect(dia(DateTime(2026, 12, 22, 23, 59)).$1, DiaDoTreino.data);
    });

    test('ontem na virada do ano; de outro ano, a data leva o ano', () {
      final anoNovo = DateTime(2027, 1, 1, 9);
      expect(dia(DateTime(2026, 12, 31, 9, 5), anoNovo), (
        DiaDoTreino.ontem,
        '31/12/2026',
        '09:05',
      ));
      expect(dia(DateTime(2025, 12, 16, 8), agora), (
        DiaDoTreino.data,
        '16/12/2025',
        '08:00',
      ));
    });

    test('no futuro (relógio atrasado), uma data comum', () {
      expect(dia(DateTime(2026, 12, 25, 10)), (
        DiaDoTreino.data,
        '25/12',
        '10:00',
      ));
    });
  });

  group('dias seguidos', () {
    int dias(List<DateTime> momentos, [DateTime? de]) =>
        diasSeguidos(momentos, de ?? agora);

    test('nenhum treino, só hoje, só ontem e só anteontem', () {
      expect(dias([]), 0);
      expect(dias([DateTime(2026, 12, 24, 8)]), 1);
      expect(dias([DateTime(2026, 12, 23, 23, 59)]), 1);
      expect(dias([DateTime(2026, 12, 22, 23)]), 0);
    });

    test('sem treino hoje, conta a partir de ontem', () {
      expect(dias([DateTime(2026, 12, 23, 8), DateTime(2026, 12, 22, 8)]), 2);
    });

    test('para no buraco, e dois treinos no mesmo dia contam um', () {
      expect(
        dias([
          DateTime(2026, 12, 24, 8),
          DateTime(2026, 12, 24, 13),
          DateTime(2026, 12, 23, 9),
          DateTime(2026, 12, 21, 9),
          DateTime(2026, 12, 20, 9),
        ]),
        2,
      );
    });

    test('um treino que passa da meia-noite conta os 2 dias', () {
      expect(
        dias([DateTime(2026, 12, 23, 23, 50), DateTime(2026, 12, 24, 0, 10)]),
        2,
      );
    });

    test('atravessa a virada do mês e a do ano', () {
      final todos = [
        for (var d = 0; d < 40; d++) DateTime(2027, 1, 5 - d, 22, 40),
      ];
      expect(todos.last, DateTime(2026, 11, 27, 22, 40));
      expect(dias(todos, DateTime(2027, 1, 5, 23)), 40);
    });

    test('um treino no futuro não conta nem atrapalha', () {
      expect(dias([DateTime(2026, 12, 26), DateTime(2026, 12, 24)]), 1);
    });
  });
}
