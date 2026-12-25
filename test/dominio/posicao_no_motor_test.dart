// O que vai ao Stockfish e as linhas dele em SAN (E01, E02).
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/posicao_no_motor.dart';
import 'package:icheckmate/dominio/saida_do_motor.dart';

SituacaoNoMotor _situacao(String chave) => posicaoNoMotor(chave).situacao;

List<LanceDoMotor> _lances(String chave, int antes, List<String> pvs) =>
    lancesDoMotor(chave, [
      for (final (i, pv) in pvs.indexed)
        LinhaDoMotor(
          ordem: i + 1,
          profundidade: 9,
          avaliacao: const Avaliacao.centipeoes(10),
          lances: pv.split(' '),
        ),
    ], antes: antes);

void main() {
  test('peças que o motor aceita e que não aceita', () {
    const analisa = SituacaoNoMotor.analisa;
    const naoAceita = SituacaoNoMotor.naoAceita;
    const pretas = 'rnbqkbnr/pppppppp/8/8/8';
    for (final (chave, esperada) in [
      (chaveInicial, analisa),
      // 2 damas com 7 peões; 9 damas sem peões.
      ('$pretas/Q7/1PPPPPPP/RNBQKBNR w KQkq -', analisa),
      ('$pretas/QQQQQQQQ/8/RNBQKBNR w KQkq -', analisa),
      // 2 damas, 3 cavalos, 3 bispos ou 3 torres com 8 peões.
      ('$pretas/Q7/PPPPPPPP/RNBQKBNR w KQkq -', naoAceita),
      ('$pretas/N7/PPPPPPPP/RNBQKBNR w KQkq -', naoAceita),
      ('$pretas/B7/PPPPPPPP/RNBQKBNR w KQkq -', naoAceita),
      ('$pretas/R7/PPPPPPPP/RNBQKBNR w KQkq -', naoAceita),
      // 9 damas com 8 peões; 9 peões, também das pretas.
      ('$pretas/QQQQQQQQ/PPPPPPPP/RNBQKBNR w KQkq -', naoAceita),
      ('$pretas/P7/PPPPPPPP/RNBQKBNR w KQkq -', naoAceita),
      ('rnbqkbnr/pppppppp/p7/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -', naoAceita),
      // As peças a mais somam: 2 cavalos e 1 dama com 6 peões.
      ('$pretas/QNN5/2PPPPPP/RNBQKBNR w KQkq -', naoAceita),
      // Chave que não é uma posição.
      ('nada', naoAceita),
    ]) {
      expect(_situacao(chave), esperada, reason: chave);
    }
  });

  test('fim de partida', () {
    expect(
      _situacao('rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq -'),
      SituacaoNoMotor.xequeMate,
    );
    expect(_situacao('7k/5Q2/6K1/8/8/8/8/8 b - -'), SituacaoNoMotor.empate);
    expect(_situacao('7k/8/6K1/8/8/8/8/8 b - -'), SituacaoNoMotor.empate);
  });

  test('a vez e os lances legais, com 4 por promoção', () {
    final inicial = posicaoNoMotor(chaveInicial);
    expect((inicial.vez, inicial.lancesLegais), (Side.white, 20));
    // Rei com 5 casas e o peão com 4 promoções.
    final promove = posicaoNoMotor('8/P7/8/8/8/8/8/k2K4 w - -');
    expect(promove.lancesLegais, 9);
    // O roque é um lance só: 5 do rei, 1 roque e 9 da torre.
    final roque = posicaoNoMotor('4k3/8/8/8/8/8/8/4K2R w K -');
    expect(roque.lancesLegais, 15);
  });

  test('o comando leva sempre "0 1"', () {
    expect(comandoDaPosicao(chaveInicial), 'position fen $chaveInicial 0 1');
  });

  const italiana =
      'r1bqk1nr/pppp1ppp/2n5/2b1p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq -';

  test('numeração: brancas, pretas e um FEN no lance 12', () {
    final brancas = _lances(italiana, 6, [
      'd2d3 g8f6 c2c3 e8g8 e1g1',
      'e1g1 g8f6',
    ]);
    expect(brancas.map((l) => l.numerado), ['4. d3', '4. O-O']);
    expect(brancas.first.continuacao, 'Nf6 5. c3 O-O 6. O-O');
    expect(brancas[1].lance.uci, 'e1g1');

    const depoisDeE4 = 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -';
    final pretas = _lances(depoisDeE4, 1, ['d7d5 e4d5 d8d5']);
    expect(pretas.single.numerado, '1… d5');
    expect(pretas.single.continuacao, '2. exd5 Qxd5');

    final do12 = _lances(depoisDeE4, 23, ['e7e5 g1f3']);
    expect(do12.single.numerado, '12… e5');
    expect(do12.single.continuacao, '13. Nf3');
  });

  test('a continuação tem até 8 meios-lances', () {
    final linha = _lances(chaveInicial, 0, [
      'g1f3 g8f6 f3g1 f6g8 g1f3 g8f6 f3g1 f6g8 g1f3 g8f6 f3g1',
    ]).single;
    expect(linha.continuacao, 'Nf6 2. Ng1 Ng8 3. Nf3 Nf6 4. Ng1 Ng8 5. Nf3');
  });

  test('a continuação acaba no 1º lance ilegal; se é o 1º ou repete outra '
      'linha, a linha não aparece', () {
    final linhas = _lances(italiana, 6, [
      'd2d3 g8f6 a1a8 e8g8',
      'e1e5 g8f6',
      'd2d3 d7d6',
      'c2c3',
    ]);
    expect(linhas.map((l) => (l.numerado, l.continuacao)), [
      ('4. d3', 'Nf6'),
      ('4. c3', ''),
    ]);
  });

  test('promoção com a peça do motor', () {
    final linha = _lances('8/P7/8/8/8/8/8/k2K4 w - -', 0, ['a7a8q']).single;
    expect(linha.numerado, '1. a8=Q+');
    expect(linha.lance.uci, 'a7a8q');
  });
}
