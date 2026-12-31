// Velocidade do treino (T03, T20, T03b, R14c): tempos, ordem dos toques e texto guardado.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';

void main() {
  test('os tempos de cada velocidade', () {
    expect(
      [
        for (final v in VelocidadeDoTreino.values)
          (
            v.texto,
            v.pausa.inMilliseconds,
            v.animacao.inMilliseconds,
            v.passoDoRever.inMilliseconds,
            v.passoDaRepeticao.inMilliseconds,
            v.animacaoDaRepeticao.inMilliseconds,
            v.esperaDoErro.inMilliseconds,
            v.passoDaCorrida.inMilliseconds,
            v.animacaoDaCorrida.inMilliseconds,
          ),
      ],
      [
        ('1x', 900, 600, 700, 450, 300, 1500, 250, 166),
        ('2x', 600, 400, 500, 300, 200, 1000, 200, 133),
        ('3x', 300, 200, 300, 150, 100, 700, 120, 80),
      ],
    );
    expect(lancesDaCorrida, 8);
  });

  test('cada toque passa para a próxima, e a 3x volta a 1x', () {
    var v = VelocidadeDoTreino.umaVez;
    final vistas = [for (var i = 0; i < 4; i++) (v = v.proxima).texto];
    expect(vistas, ['2x', '3x', '1x', '2x']);
  });

  test('o texto guardado volta à velocidade; desconhecido é 1x', () {
    for (final v in VelocidadeDoTreino.values) {
      expect(VelocidadeDoTreino.doTexto(v.texto), v);
    }
    for (final outro in [null, '', '4x', 2]) {
      expect(VelocidadeDoTreino.doTexto(outro), VelocidadeDoTreino.umaVez);
    }
  });
}
