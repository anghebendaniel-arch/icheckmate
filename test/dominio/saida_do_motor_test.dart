// A saída do Stockfish (E01, E02): linhas reais do Stockfish 19 (sabor light),
// etiquetas e barra.
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/saida_do_motor.dart';

LinhaDoMotor? _ler(String texto, [Side vez = Side.white]) =>
    LinhaDoMotor.ler(texto, vez: vez);

void main() {
  test('lê uma linha com centipeões', () {
    final linha = _ler(
      'info depth 9 seldepth 15 multipv 2 score cp 24 nodes 9713 nps 971300 '
      'hashfull 3 tbhits 0 time 10 pv d2d4 g8f6 c2c4 e7e6',
    )!;
    expect((linha.ordem, linha.profundidade), (2, 9));
    expect(linha.avaliacao, const Avaliacao.centipeoes(24));
    expect(linha.lances, ['d2d4', 'g8f6', 'c2c4', 'e7e6']);
  });

  test('com as pretas a jogar, o sinal vira', () {
    const texto = 'info depth 5 seldepth 6 multipv 1 score cp 31 pv e7e5 g1f3';
    expect(_ler(texto)!.avaliacao.texto, '+0.3');
    expect(_ler(texto, Side.black)!.avaliacao.texto, '−0.3');
    const mate = 'info depth 5 seldepth 6 multipv 1 score mate -3 pv e8e7';
    expect(_ler(mate)!.avaliacao.texto, '−M3');
    expect(_ler(mate, Side.black)!.avaliacao.texto, 'M3');
  });

  test('limites, avisos e linhas sem lances não valem', () {
    for (final texto in [
      'info depth 20 multipv 1 score cp 24 lowerbound nodes 9 pv d2d4',
      'info depth 20 multipv 1 score cp 24 upperbound nodes 9 pv d2d4',
      'info string NNUE evaluation using nn-61e7af4bb97d.nnue pv e2e4',
      'info depth 20 currmove e2e4 currmovenumber 1',
      'info depth 0 score mate 0',
      'info depth 9 multipv 1 score cp 24 pv',
      'bestmove e2e4 ponder e7e5',
      'readyok',
      '',
    ]) {
      expect(_ler(texto), isNull, reason: texto);
    }
  });

  test('fim da busca', () {
    expect(ehFimDaBusca('bestmove e2e4 ponder e7e5'), isTrue);
    expect(ehFimDaBusca('bestmove (none)'), isTrue);
    expect(ehFimDaBusca('info depth 1 pv e2e4'), isFalse);
  });

  group('blocos', () {
    String linha(int ordem, String lance, {int d = 5, String limite = ''}) =>
        'info depth $d multipv $ordem score cp 10 $limite pv $lance';
    LeitorDeBlocos leitor(int quantas) =>
        LeitorDeBlocos(vez: Side.white, quantas: quantas);
    List<String>? lances(List<LinhaDoMotor>? bloco) =>
        bloco?.map((l) => l.lances.first).toList();

    test('só sai completo, da 1 à N; a profundidade é a da linha 1', () {
      final l = leitor(3);
      expect(l.ler(linha(1, 'e2e4')), isNull);
      expect(l.ler(linha(2, 'd2d4')), isNull);
      // No fim da busca, as linhas de baixo podem ser da profundidade de antes.
      final bloco = l.ler(linha(3, 'g1f3', d: 4));
      expect(lances(bloco), ['e2e4', 'd2d4', 'g1f3']);
      expect(bloco!.first.profundidade, 5);
      expect(l.noFim(), isNull);
    });

    test('bloco cortado pelo próximo, ou com um limite no meio, não sai', () {
      final l = leitor(3)
        ..ler(linha(1, 'e2e4'))
        ..ler(linha(2, 'd2d4'));
      expect(l.ler(linha(1, 'd2d4')), isNull);
      expect(l.ler(linha(2, 'e2e4', limite: 'lowerbound')), isNull);
      expect(l.ler(linha(3, 'g1f3')), isNull);
      expect(l.noFim(), isEmpty);
      l
        ..ler(linha(1, 'c2c4'))
        ..ler(linha(2, 'e2e4'));
      expect(lances(l.ler(linha(3, 'g1f3'))), ['c2c4', 'e2e4', 'g1f3']);
    });

    test('menos lances legais que linhas: sai com os que há', () {
      expect(lances(leitor(1).ler(linha(1, 'h1h2'))), ['h1h2']);
    });

    test('no fim sem bloco completo: as linhas em sequência que chegaram', () {
      final l = leitor(3)
        ..ler(linha(1, 'e2e4'))
        ..ler(linha(2, 'd2d4'));
      expect(lances(l.noFim()), ['e2e4', 'd2d4']);
      expect(leitor(3).noFim(), isEmpty);
    });
  });

  test('etiquetas', () {
    String cp(int n) => Avaliacao.centipeoes(n).texto;
    expect(
      [cp(16), cp(-10), cp(107), cp(-70)],
      ['+0.2', '−0.1', '+1.1', '−0.7'],
    );
    expect([cp(0), cp(4), cp(-4)], ['0.0', '0.0', '0.0']);
    expect(const Avaliacao.mate(3).texto, 'M3');
    expect(const Avaliacao.mate(-3).texto, '−M3');
    expect(const Avaliacao.centipeoes(-4).dasPretas, isFalse);
    expect(const Avaliacao.centipeoes(-10).dasPretas, isTrue);
    expect(const Avaliacao.mate(-1).dasPretas, isTrue);
  });

  test('a parte branca da barra', () {
    double cp(int n) => Avaliacao.centipeoes(n).parteBranca;
    expect(cp(0), 0.5);
    expect(cp(107), closeTo(0.60, 0.005));
    expect(cp(-107), closeTo(0.40, 0.005));
    expect(const Avaliacao.mate(5).parteBranca, 1);
    expect(const Avaliacao.mate(-1).parteBranca, 0);
  });
}
