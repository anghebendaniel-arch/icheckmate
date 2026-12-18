import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/linha_jogada.dart';

NormalMove _lance(String uci) => NormalMove.fromUci(uci);

LinhaJogada _jogar(List<String> lances) {
  var linha = LinhaJogada.inicial();
  for (final uci in lances) {
    final proxima = linha.jogar(_lance(uci));
    expect(proxima, isNotNull, reason: 'lance $uci deveria ser legal');
    linha = proxima!;
  }
  return linha;
}

void main() {
  test('começa na posição inicial, sem último lance', () {
    final linha = LinhaJogada.inicial();
    expect(linha.posicoes, [Chess.initial]);
    expect(linha.ultimoLance, isNull);
    expect(linha.terminou, isFalse);
  });

  test('lance legal acrescenta a posição; ilegal devolve null', () {
    final linha = LinhaJogada.inicial();
    final depois = linha.jogar(_lance('e2e4'))!;
    expect(depois.posicoes, hasLength(2));
    expect(depois.ultimoLance, _lance('e2e4'));
    expect(linha.posicoes, hasLength(1), reason: 'a linha antiga não muda');
    expect(linha.jogar(_lance('e2e5')), isNull);
    expect(depois.jogar(_lance('d2d4')), isNull, reason: 'vez das pretas');
  });

  test('roque pela casa final e pela torre dá a mesma posição', () {
    const antes = ['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1c4', 'g8f6'];
    final peloG1 = _jogar([...antes, 'e1g1']);
    final pelaTorre = _jogar([...antes, 'e1h1']);
    expect(chaveDaPosicao(peloG1.atual), chaveDaPosicao(pelaTorre.atual));
    expect(peloG1.atual.board.kingOf(Side.white), Square.g1);
  });

  test('promoção com qualquer peça é aceita', () {
    // 1. h4 g5 2. hxg5 h6 3. gxh6 Nf6 4. h7 Rg8 e o peão chega a h8.
    const antes = [
      'h2h4', 'g7g5', 'h4g5', 'h7h6', 'g5h6', 'g8f6', 'h6h7', 'h8g8', //
    ];
    for (final peca in ['q', 'r', 'b', 'n']) {
      final linha = _jogar([...antes, 'h7h8$peca']);
      expect(linha.atual.board.roleAt(Square.h8)?.letter, peca);
    }
  });

  test('depois do xeque-mate a linha não aceita lances', () {
    // Mate do louco: 1. f3 e5 2. g4 Qh4#.
    final linha = _jogar(['f2f3', 'e7e5', 'g2g4', 'd8h4']);
    expect(linha.terminou, isTrue);
    expect(linha.jogar(_lance('a2a3')), isNull);
  });
}
