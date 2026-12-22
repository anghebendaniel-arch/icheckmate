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

  group('navegação (A03)', () {
    const italiana = ['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1c4'];

    test('guarda os lances em SAN e mostra a última posição', () {
      final linha = _jogar(italiana);
      expect(linha.sans, ['e4', 'e5', 'Nf3', 'Nc6', 'Bc4']);
      expect(linha.indice, 5);
      expect(linha.noFim, isTrue);
      expect(linha.ateAMostrada, linha.posicoes);
    });

    test('voltar, avançar, início, fim e ir para i', () {
      final linha = _jogar(italiana);
      final voltou = linha.voltar().voltar();
      expect(voltou.indice, 3);
      expect(voltou.atual, linha.posicoes[3]);
      expect(voltou.ultimoLance, _lance('g1f3'));
      expect(voltou.ateAMostrada, hasLength(4));
      expect(voltou.posicoes, hasLength(6), reason: 'a linha não some');
      expect(voltou.avancar().indice, 4);
      expect(voltou.irAoFim().indice, 5);
      final inicio = voltou.irAoInicio();
      expect(inicio.indice, 0);
      expect(inicio.noInicio, isTrue);
      expect(inicio.ultimoLance, isNull);
      expect(inicio.atual, Chess.initial);
      expect(linha.irPara(1).ultimoLance, _lance('e2e4'));
    });

    test('voltar no início e avançar no fim não mudam nada', () {
      final linha = _jogar(italiana);
      expect(identical(linha.avancar(), linha), isTrue);
      expect(identical(linha.irAoFim(), linha), isTrue);
      final inicio = linha.irAoInicio();
      expect(identical(inicio.voltar(), inicio), isTrue);
      expect(identical(inicio.irAoInicio(), inicio), isTrue);
      expect(LinhaJogada.inicial().avancar().indice, 0);
    });

    test('do meio, o mesmo lance só avança', () {
      final linha = _jogar(italiana).irPara(2);
      final depois = linha.jogar(_lance('g1f3'))!;
      expect(depois.indice, 3);
      expect(depois.posicoes, hasLength(6));
      expect(depois.sans, ['e4', 'e5', 'Nf3', 'Nc6', 'Bc4']);
    });

    test('do meio, outro lance corta a linha e acrescenta', () {
      final linha = _jogar(italiana).voltar().voltar();
      final depois = linha.jogar(_lance('d7d6'))!;
      expect(depois.sans, ['e4', 'e5', 'Nf3', 'd6']);
      expect(depois.posicoes, hasLength(5));
      expect(depois.lances, hasLength(4));
      expect(depois.indice, 4);
      expect(depois.noFim, isTrue);
      expect(depois.ultimoLance, _lance('d7d6'));
    });

    test('do início, um lance novo começa outra linha', () {
      final depois = _jogar(italiana).irAoInicio().jogar(_lance('d2d4'))!;
      expect(depois.sans, ['d4']);
      expect(depois.indice, 1);
    });

    test('roque pela torre conta como o mesmo lance que pela casa final', () {
      const antes = ['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1c4', 'g8f6'];
      final linha = _jogar([...antes, 'e1g1', 'f8c5']).irPara(6);
      final depois = linha.jogar(_lance('e1h1'))!;
      expect(depois.posicoes, hasLength(9), reason: 'só avançou');
      expect(depois.indice, 7);
    });

    test('depois do mate, voltar e jogar outro lance vale', () {
      final linha = _jogar(['f2f3', 'e7e5', 'g2g4', 'd8h4']);
      expect(linha.sans.last, 'Qh4#');
      final voltou = linha.voltar();
      expect(voltou.terminou, isFalse);
      final outra = voltou.jogar(_lance('g8f6'))!;
      expect(outra.terminou, isFalse);
      expect(outra.sans, ['f3', 'e5', 'g4', 'Nf6']);
    });
  });
}
