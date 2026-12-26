// A regra da Revisão do dia (T07): em que dia cada lance volta, pelas respostas
// já guardadas. Os números da simulação do prompt e os casos de calendário.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/datas_do_treino.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/revisao_do_dia.dart';
import 'package:icheckmate/dominio/situacao_dos_lances.dart';

/// As respostas de um lance: o dia e se foi certa.
PrazoDoLance _depois(List<(DateTime, bool)> respostas) {
  PrazoDoLance? prazo;
  for (final (quando, certo) in respostas) {
    prazo = PrazoDoLance.depoisDe(
      prazo,
      certo: certo,
      dia: numeroDoDia(quando),
    );
  }
  return prazo!;
}

void main() {
  final hoje = DateTime(2026, 12, 26, 9);
  DateTime dia(int mais, [int hora = 9]) => DateTime(2026, 12, 26 + mais, hora);
  int faltam(PrazoDoLance prazo, [DateTime? visto]) =>
      prazo.diasAte(numeroDoDia(visto ?? hoje));

  test('acertando sempre no dia: 1, 3, 7, 14, 30, 60, 120 e 120', () {
    final respostas = <(DateTime, bool)>[];
    final esperas = <int>[];
    var quando = 0;
    for (var i = 0; i < 8; i++) {
      respostas.add((dia(quando), true));
      final dias = faltam(_depois(respostas), dia(quando));
      esperas.add(dias);
      quando += dias;
      expect(faltam(_depois(respostas), dia(quando)), 0, reason: 'no dia');
      expect(faltam(_depois(respostas), dia(quando - 1)), 1);
    }
    expect(esperas, [1, 3, 7, 14, 30, 60, 120, 120]);
  });

  test('dois acertos no mesmo dia: volta amanhã, e não sobe', () {
    expect(faltam(_depois([(dia(0), true), (dia(0, 22), true)])), 1);
  });

  test('certo, certo no dia, errado e certo no mesmo dia: volta amanhã', () {
    final antes = [(dia(-1), true), (dia(0), true)];
    expect(faltam(_depois(antes)), 3);
    expect(faltam(_depois([...antes, (dia(0), false)])), 0);
    expect(faltam(_depois([...antes, (dia(0), false), (dia(0), true)])), 1);
  });

  test('certo e, 40 dias depois, certo: volta em 3 dias, contados do dia da '
      'resposta', () {
    expect(faltam(_depois([(dia(-40), true), (dia(0), true)])), 3);
  });

  test('certo antes do dia: nada muda', () {
    final noSegundo = [(dia(-1), true), (dia(0), true)]; // volta em 29/12
    expect(_depois([...noSegundo, (dia(2), true)]), _depois(noSegundo));
  });

  test('sem acerto, fica na revisão todo dia até ser acertado', () {
    final prazo = _depois([(dia(-30), true), (dia(-9), false)]);
    expect(prazo, const PrazoDoLance.semDegrau());
    for (final visto in [-9, 0, 200]) {
      expect(faltam(prazo, dia(visto)), 0);
    }
  });

  test('pela meia-noite, não por 24 horas; virada de mês e de ano', () {
    for (final (de, ate) in [
      (DateTime(2026, 12, 26, 23, 59), DateTime(2026, 12, 27, 0, 1)),
      (DateTime(2026, 11, 30, 23), DateTime(2026, 12, 1, 1)),
      (DateTime(2026, 12, 31, 23), DateTime(2027, 1, 1, 1)),
      (DateTime(2028, 2, 28, 23), DateTime(2028, 2, 29, 1)),
    ]) {
      final prazo = _depois([(de, true)]);
      expect(faltam(prazo, de), 1);
      expect(faltam(prazo, ate), 0);
      expect(faltam(_depois([(de, true), (ate, true)]), ate), 3);
    }
  });

  test('horário de verão: todo dia do calendário vale 1, em qualquer hora', () {
    // Só prova o horário de verão num fuso que o tenha (rode com
    // TZ=America/New_York); em UTC, prova a conta do calendário.
    final comeco = numeroDoDia(DateTime(2024));
    for (var i = 0; i < 1500; i++) {
      for (final hora in [0, 1, 3, 12, 23]) {
        expect(numeroDoDia(DateTime(2024, 1, 1 + i, hora, 30)) - comeco, i);
      }
    }
  });

  group('relógio adiantado', () {
    final adiantado = DateTime(2027, 6, 1, 9);

    test('o lance entra na revisão de hoje, e não só no dia errado', () {
      expect(faltam(_depois([(adiantado, true)])), 0);
      expect(faltam(_depois([(adiantado, true)]), adiantado), 1);
    });

    test('acertado hoje, volta no dia desta resposta mais o degrau, também '
        'quando lido depois', () {
      final prazo = _depois([(adiantado, true), (hoje, true)]);
      expect(prazo, PrazoDoLance(0, numeroDoDia(DateTime(2026, 12, 27))));
      expect(faltam(prazo), 1);
      for (final lido in [27, 28, 31]) {
        expect(faltam(prazo, DateTime(2026, 12, lido)), 0);
      }
    });

    test('com as datas em ordem, o ajuste não muda nada', () {
      final sorteio = Random(7);
      for (var vez = 0; vez < 500; vez++) {
        PrazoDoLance? prazo;
        // A regra sem o ajuste.
        int? degrau;
        var volta = 0;
        var quando = 0;
        for (var i = 0; i < 25; i++) {
          quando += sorteio.nextBool() ? 0 : sorteio.nextInt(40);
          final certo = sorteio.nextInt(5) > 0;
          prazo = PrazoDoLance.depoisDe(prazo, certo: certo, dia: quando);
          if (!certo) {
            degrau = null;
          } else if (degrau == null || quando >= volta) {
            degrau = degrau == null ? 0 : min(degrau + 1, 6);
            volta = quando + degrausDaRevisao[degrau];
          }
          expect(
            prazo,
            degrau == null
                ? const PrazoDoLance.semDegrau()
                : PrazoDoLance(degrau, volta),
          );
        }
      }
    });
  });

  group('os números das telas', () {
    final d = numeroDoDia(hoje);
    PrazoDoLance em(int dias, [int degrau = 6]) =>
        PrazoDoLance(degrau, d + dias);
    const erro = PrazoDoLance.semDegrau();

    test('soma os repertórios; dos outros, só os do dia mais próximo', () {
      final r = RevisaoDoDia.de([
        {erro: 2, em(0): 3, em(-5): 1, em(3): 4, em(1): 5},
        {em(1, 0): 9, em(2): 7, em(50, 0): 1}, // o último, relógio adiantado
      ], hoje);
      expect((r.lances, r.voltam, r.emDias), (7, 14, 1));
      expect(r.semRespostas, isFalse);
    });

    test('os mesmos prazos vistos de outro dia', () {
      final prazos = [
        {em(1, 0): 9, em(3, 1): 4},
      ];
      (int, int, int) visto(int mais) {
        final r = RevisaoDoDia.de(prazos, dia(mais));
        return (r.lances, r.voltam, r.emDias);
      }

      expect(visto(0), (0, 9, 1));
      expect(visto(1), (9, 4, 2));
      expect(visto(3), (13, 0, 0));
      expect(visto(-1), (13, 0, 0), reason: 'o relógio voltou um dia');
    });

    test('sem nenhuma resposta', () {
      expect(RevisaoDoDia.de(const [], hoje).semRespostas, isTrue);
      expect(RevisaoDoDia.de(const [{}], hoje).semRespostas, isTrue);
    });

    test('as colunas do fim: 1 dia só, 5 e mais de 5', () {
      List<(int, int, bool)> colunas(Iterable<PrazoDoLance> prazos) => [
        for (final c in colunasDasVoltas(prazos, hoje))
          (c.dias, c.quantos, c.ouMais),
      ];
      expect(colunas([]), isEmpty);
      expect(colunas([em(3), em(3)]), [(3, 2, false)]);
      expect(colunas([em(14), erro, em(1), em(7), em(3), em(-2)]), [
        (0, 2, false),
        (1, 1, false),
        (3, 1, false),
        (7, 1, false),
        (14, 1, false),
      ]);
      expect(
        colunas([em(60), em(30), em(14), erro, em(1), em(7), em(3), em(60)]),
        [
          (0, 1, false),
          (1, 1, false),
          (3, 1, false),
          (7, 1, false),
          (14, 4, true),
        ],
      );
    });

    test('o repertório com mais lances; no empate, o 1º da lista', () {
      Repertorio r(int id, String nome) => Repertorio(
        id: id,
        nome: nome,
        descricao: '',
        cor: CorDoRepertorio.pretas,
        criadoEm: hoje,
        atualizadoEm: hoje,
      );
      final todos = [r(1, 'Siciliana'), r(2, 'Caro-Kann'), r(3, 'Índia')];
      (String, int)? mais(Map<int, int> lances, {int? menosO}) =>
          switch (maisParaRevisar(
            todos,
            (id) => lances[id] ?? 0,
            menosO: menosO,
          )) {
            (:final repertorio, :final lances) => (repertorio.nome, lances),
            null => null,
          };
      expect(mais({1: 4, 2: 4, 3: 9}), ('Índia', 9));
      expect(mais({1: 4, 2: 4, 3: 9}, menosO: 3), ('Caro-Kann', 4));
      expect(mais({1: 4}, menosO: 1), isNull);
      expect(mais({}), isNull);
    });

    test('a situação de um repertório', () {
      final s = SituacaoDosLances({1: erro, 2: em(0), 3: em(1), 4: em(1)});
      expect(s.naRevisao(hoje), {1, 2});
      expect(s.naRevisao(dia(1)), {1, 2, 3, 4});
      expect(s.aRever, {1});
      expect(s.prazosJuntos, {erro: 1, em(0): 1, em(1): 2});
    });
  });
}
