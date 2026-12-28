// A régua da perda (E06): os cortes do Lichess, dos dois lados, e com mate.
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/regua_da_perda.dart';
import 'package:icheckmate/dominio/saida_do_motor.dart';

Avaliacao _cp(int cp) => Avaliacao.centipeoes(cp);
Avaliacao _mate(int n) => Avaliacao.mate(n);

/// A gravidade para as brancas e, com os sinais trocados, para as pretas: têm
/// de ser a mesma.
Gravidade? _dosDoisLados(Avaliacao antes, Avaliacao depois) {
  Avaliacao virada(Avaliacao a) => switch (a.mateEm) {
    final n? => _mate(-n),
    null => _cp(-a.centipeoes!),
  };
  final brancas = pontosPerdidos(antes, depois, lado: Side.white);
  final pretas = pontosPerdidos(
    virada(antes),
    virada(depois),
    lado: Side.black,
  );
  expect(pretas, closeTo(brancas, 1e-9));
  expect(
    perdaNaTela(virada(antes), virada(depois), lado: Side.black).tipo,
    _naTela(antes, depois).tipo,
  );
  return Gravidade.de(brancas);
}

PerdaNaTela _naTela(Avaliacao a, Avaliacao b) =>
    perdaNaTela(a, b, lado: Side.white);

void main() {
  test('os cortes exatos: 15, 10 e 5 pontos', () {
    expect(Gravidade.de(100), Gravidade.erroGrave);
    expect(Gravidade.de(15), Gravidade.erroGrave);
    expect(Gravidade.de(14.999), Gravidade.erro);
    expect(Gravidade.de(10), Gravidade.erro);
    expect(Gravidade.de(9.999), Gravidade.imprecisao);
    expect(Gravidade.de(5), Gravidade.imprecisao);
    expect(Gravidade.de(4.999), isNull);
    expect(Gravidade.de(0), isNull);
  });

  test('os exemplos do escopo, dos dois lados', () {
    expect(_dosDoisLados(_cp(0), _cp(-120)), Gravidade.erro);
    expect(_dosDoisLados(_cp(600), _cp(480)), isNull);
    expect(_dosDoisLados(_cp(20), _cp(-40)), Gravidade.imprecisao);
    expect(_dosDoisLados(_cp(0), _cp(-200)), Gravidade.erroGrave);
  });

  test('os lances do cenário do emulador (pretas)', () {
    Gravidade? pretas(int antes, int depois) =>
        Gravidade.de(pontosPerdidos(_cp(antes), _cp(depois), lado: Side.black));
    expect(pretas(30, 250), Gravidade.erroGrave);
    expect(pretas(40, 170), Gravidade.erro);
    expect(pretas(30, 100), Gravidade.imprecisao);
    expect(pretas(20, 80), Gravidade.imprecisao);
    expect(pretas(50, 120), Gravidade.imprecisao);
  });

  test('o lance que melhora a avaliação não perde nada', () {
    expect(pontosPerdidos(_cp(0), _cp(80), lado: Side.white), 0);
    expect(pontosPerdidos(_cp(0), _cp(-80), lado: Side.black), 0);
  });

  test('com mate, dos dois lados', () {
    // Passa a levar mate, de uma posição igual ou de um mate a favor.
    expect(_dosDoisLados(_cp(0), _mate(-3)), Gravidade.erroGrave);
    expect(_naTela(_cp(0), _mate(-3)).tipo, TipoDaPerda.levaMate);
    expect(_dosDoisLados(_mate(2), _mate(-3)), Gravidade.erroGrave);
    expect(_naTela(_mate(2), _mate(-3)).tipo, TipoDaPerda.levaMate);
    // Só a pessoa tinha mate.
    expect(_dosDoisLados(_mate(2), _cp(0)), Gravidade.erroGrave);
    expect(_naTela(_mate(2), _cp(0)).tipo, TipoDaPerda.perdeOMate);
    // Continua a dar mate, continua a levar, ou larga o mate ainda ganhando.
    expect(_dosDoisLados(_mate(2), _mate(5)), isNull);
    expect(_dosDoisLados(_mate(-5), _mate(-2)), isNull);
    expect(_dosDoisLados(_mate(2), _cp(1000)), isNull);
  });

  test('sem mate, a avaliação de antes e a de depois, do lado das brancas '
      'também para as pretas', () {
    expect(_naTela(_cp(30), _cp(-120)), (
      tipo: TipoDaPerda.avaliacao,
      antes: _cp(30),
      depois: _cp(-120),
    ));
    expect(perdaNaTela(_cp(-10), _cp(70), lado: Side.black), (
      tipo: TipoDaPerda.avaliacao,
      antes: _cp(-10),
      depois: _cp(70),
    ));
  });
}
