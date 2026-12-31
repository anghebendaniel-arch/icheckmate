// O trabalho sem motivo (TEC-10): 2 minutos sem ninguém pedir nada, com mais da
// metade de um núcleo. As leituras vêm de fora; aqui, inventadas.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/vigia_do_processador.dart';

void main() {
  const meioMinuto = Duration(seconds: 30);

  /// Um app que usa sempre a mesma porcentagem.
  ({
    int? Function({Duration passou, bool comMotivo, double? porcento}) olhar,
    VigiaDoProcessador vigia,
  })
  comApp(double sempre) {
    final vigia = VigiaDoProcessador();
    var usado = const Duration(minutes: 7);
    var relogio = const Duration(hours: 5);
    return (
      vigia: vigia,
      olhar:
          ({
            Duration passou = meioMinuto,
            bool comMotivo = false,
            double? porcento,
          }) {
            relogio += passou;
            usado += passou * ((porcento ?? sempre) / 100);
            return vigia.receber((
              usado: usado,
              relogio: relogio,
            ), comMotivo: comMotivo);
          },
    );
  }

  List<int?> olhadas(
    int? Function({Duration passou, bool comMotivo, double? porcento}) olhar,
    int quantas,
  ) => [for (var i = 0; i < quantas; i++) olhar()];

  test('acima de 50% por 2 minutos: avisa na 5ª leitura; em 50%, não', () {
    expect(olhadas(comApp(92.4).olhar, 5), [null, null, null, null, 92]);
    expect(olhadas(comApp(200).olhar, 5).last, 200);
    expect(olhadas(comApp(50).olhar, 20), everyElement(isNull));
    expect(olhadas(comApp(2).olhar, 20), everyElement(isNull));
  });

  test('vale a média dos últimos 2 minutos, e não um pico', () {
    final app = comApp(1);
    olhadas(app.olhar, 5);
    // Um pico de 30 s, e outro.
    expect(app.olhar(porcento: 90), isNull);
    expect(app.olhar(porcento: 90), isNull);
    // Três em quatro.
    expect(app.olhar(porcento: 90), 68);
  });

  test('toque, busca do Stockfish ou de partidas no meio: recomeça dali', () {
    final app = comApp(90);
    olhadas(app.olhar, 4);
    expect(app.olhar(comMotivo: true), isNull);
    expect(olhadas(app.olhar, 4), [null, null, null, 90]);
  });

  test(
    'mais de 90 s entre duas leituras (dormindo ou congelado): recomeça',
    () {
      final app = comApp(90);
      olhadas(app.olhar, 4);
      expect(app.olhar(passou: const Duration(seconds: 91)), isNull);
      expect(olhadas(app.olhar, 4), [null, null, null, 90]);
      final outro = comApp(90);
      olhadas(outro.olhar, 3);
      expect(outro.olhar(passou: const Duration(seconds: 90)), 90);
    },
  );

  test('um aviso a cada 10 minutos', () {
    final app = comApp(80);
    final avisos = olhadas(app.olhar, 45);
    expect(
      [
        for (final (i, a) in avisos.indexed)
          if (a != null) i,
      ],
      [4, 24, 44],
    );
  });

  test('o Timer adianta um pouco: 2 minutos menos 1 s ainda valem', () {
    final app = comApp(80);
    const quase = Duration(milliseconds: 29750);
    expect(
      [for (var i = 0; i < 5; i++) app.olhar(passou: quase)],
      [null, null, null, null, 80],
    );
  });

  test('porcentoEntre: sem tempo ou com o processador para trás, nulo', () {
    LeituraDoProcessador em(int usado, int relogio) => (
      usado: Duration(milliseconds: usado),
      relogio: Duration(milliseconds: relogio),
    );
    expect(porcentoEntre(em(100, 1000), em(140, 3000)), 2);
    expect(porcentoEntre(em(100, 1000), em(140, 1000)), isNull);
    expect(porcentoEntre(em(100, 1000), em(90, 3000)), isNull);
  });

  group('o arquivo', () {
    final sem = TrabalhoSemMotivo(
      quando: DateTime(2026, 12, 31, 14, 5),
      porcento: 92,
      aba: 'aprender',
      stockfish: StockfishNoTrabalho.parado,
    );

    test('vai e volta, com e sem cada parte', () {
      final lida = medidaDoJson(jsonDaMedida((hoje: null, semMotivo: sem)));
      expect(lida.hoje, isNull);
      final de = lida.semMotivo!;
      expect(
        (de.quando, de.porcento, de.aba, de.stockfish),
        (sem.quando, 92, 'aprender', StockfishNoTrabalho.parado),
      );
      expect(jsonDaMedida((hoje: null, semMotivo: null)), '{}');
    });

    test('estragado: do zero, só o que não se lê', () {
      for (final texto in ['', 'x', '[]', '{"trabalho_sem_motivo": 3}']) {
        final lida = medidaDoJson(texto);
        expect((lida.hoje, lida.semMotivo), (null, null), reason: texto);
      }
      final semHoje = jsonDaMedida((hoje: null, semMotivo: sem))
          .replaceFirst('{', '{"stockfish_do_dia": {"dia": "ontem"}, ');
      expect(medidaDoJson(semHoje).semMotivo, isNotNull);
      expect(medidaDoJson(semHoje).hoje, isNull);
    });
  });
}
