import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/conferencia_do_pgn.dart';
import 'package:icheckmate/dominio/linha_jogada.dart';
import 'package:icheckmate/dominio/texto_colado.dart';

/// Pretas a jogar no lance 12, com o rei e o bispo livres.
const _fenDasPretas = '4kb2/8/8/8/8/8/8/4K1N1 b - - 3 12';

/// O erro de [texto], como (tipo, lance).
(TipoDeErroDoTextoColado, String?) _erro(String texto) {
  try {
    lerTextoColado(texto);
  } on ErroDoTextoColado catch (e) {
    return (e.tipo, e.lance);
  }
  fail('deveria dar erro: $texto');
}

(TipoDeErroDoTextoColado, String?) _lance(String lance) =>
    (TipoDeErroDoTextoColado.lanceIlegal, lance);

const _naoEntendido = (TipoDeErroDoTextoColado.naoEntendido, null);
const _fenInvalido = (TipoDeErroDoTextoColado.fenInvalido, null);

/// Lê [texto] e confere que abriu no fim, com os lances [sans].
TextoColado _abre(String texto, String sans, {AvisoDoTextoColado? aviso}) {
  final lido = lerTextoColado(texto);
  expect(lido.linha.sans.join(' '), sans);
  expect(lido.linha.noFim, isTrue);
  expect(lido.aviso, aviso);
  return lido;
}

void main() {
  group('FEN', () {
    test('completo: a posição, sem lances, com o lado que joga embaixo', () {
      const fen = '8/8/8/4k3/8/8/4P3/4K3 b - - 0 40';
      final lido = _abre('  $fen\n', '');
      expect(lido.linha.atual.fen, fen);
      expect(lido.ladoEmbaixo, Side.black);
      expect(lido.linha.saiDaInicial, isFalse);
    });

    test('só com as peças: brancas a jogar, sem roque, lance 1', () {
      final lido = _abre('r3k2r/8/8/8/8/8/8/R3K2R', '');
      expect(lido.linha.atual.fen, 'r3k2r/8/8/8/8/8/8/R3K2R w - - 0 1');
      expect(lido.ladoEmbaixo, Side.white);
    });

    test('lance 0 conta como 1; en passant que não é legal sai', () {
      final zero = lerTextoColado('4k3/8/8/8/8/8/8/4K3 b - - 0 0').linha;
      expect(zero.atual.fullmoves, 1);
      const comE3 =
          'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1';
      expect(lerTextoColado(comE3).linha.atual.fen, contains(' KQkq - '));
    });

    test('da posição inicial: igual a recomeçar', () {
      final linha = lerTextoColado(kInitialFEN).linha;
      expect(linha.atual, Chess.initial);
      expect(linha.saiDaInicial, isTrue);
    });

    test('de mate: abre e não aceita lances', () {
      const mate =
          'rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq - 1 3';
      expect(lerTextoColado(mate).linha.terminou, isTrue);
    });

    test('que não é uma posição possível', () {
      for (final fen in [
        '8/8/8/8/8/8/8/4K3 w - - 0 1', // sem o rei preto
        '4k3/8/8/8/8/8/8/P3K3 w - - 0 1', // peão na 1ª fileira
        '4k3/8/8/8/8/8/4R3/4K3 w - - 0 1', // xeque na vez do outro
        '4k3/8/8/8/8/8/8/4K3 x - - 0 1', // vez
        '4k3/8/8/8/8/8/8/4K3 w - - 0 a', // número do lance
        '4k3/8/8/8/8/8/8/4K3 w - - 0 1 sobra',
        '4k3/9/8/8/8/8/8/4K3 w - - 0 1', // fileira com 9
        'rnbqkbnx/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
      ]) {
        expect(_erro(fen), _fenInvalido, reason: fen);
      }
    });
  });

  group('PGN', () {
    test('com variantes: só a linha principal, com aviso', () {
      final lido = _abre(
        '1. d4 Nf6 2. c4 g6 3. Nc3 Bg7 4. e4 d6 5. Nf3 O-O ( 5... c5 (5... a6) '
            '6. d5 ) 6. Be2 e5',
        'd4 Nf6 c4 g6 Nc3 Bg7 e4 d6 Nf3 O-O Be2 e5',
        aviso: AvisoDoTextoColado.semVariantes,
      );
      expect(lido.ladoEmbaixo, isNull);
      expect(lido.linha.saiDaInicial, isTrue);
      expect(lido.linha.fichas.last, 'e5');
    });

    test('com 2 jogos: só o 1º; com variante no 1º, o aviso é o dela', () {
      const jogo2 = '[Event "B"]\n\n1. d4 d5 *\n';
      for (final entre in ['\n\n', '\n', ' ']) {
        _abre(
          '[Event "A"]\n\n1. e4 e5 1-0$entre$jogo2',
          'e4 e5',
          aviso: AvisoDoTextoColado.soOPrimeiroJogo,
        );
      }
      _abre(
        '1. e4 e5 (1... c5) *\n\n$jogo2',
        'e4 e5',
        aviso: AvisoDoTextoColado.semVariantes,
      );
      // Variante só no 2º jogo: o aviso é o dos jogos.
      _abre(
        '1. e4 e5 *\n\n[Event "B"]\n\n1. d4 (1. c4) *',
        'e4 e5',
        aviso: AvisoDoTextoColado.soOPrimeiroJogo,
      );
    });

    test('2 jogos sem cabeçalho: o resultado separa', () {
      for (final fim in ['1-0', '0-1', '1/2-1/2', '*']) {
        _abre(
          '1. e4 e5 $fim\n1. d4 d5 2. c4',
          'e4 e5',
          aviso: AvisoDoTextoColado.soOPrimeiroJogo,
        );
      }
    });

    test('numa linha só: os lances depois dos cabeçalhos são conferidos', () {
      const cabecalhos = '[Event "Um ] dois"] [Site "?"] ';
      _abre('$cabecalhos 1. e4 e5 2. Nf3 *', 'e4 e5 Nf3');
      expect(_erro('$cabecalhos 1. e4 e5 2. d4 d5 3. Cf3'), _lance('3. Cf3'));
    });

    test('numa linha só: "[" depois dos lances começa o 2º jogo', () {
      for (final fim in [' ', ' 1-0 ', ' (1... c5) ', '']) {
        final lido = lerTextoColado(
          '[Event "A"] 1. e4 e5$fim[Event "e4"] 1. Cf3 d5',
        );
        expect(lido.linha.sans, ['e4', 'e5'], reason: fim);
        expect(lido.aviso, isNotNull);
      }
      // Dentro de comentário, não.
      _abre('1. e4 {[%cal Gg1f3] [Event "x"]} e5', 'e4 e5');
    });

    test('com FEN no cabeçalho: abre no fim, numerado pela partida', () {
      final lido = _abre(
        '[SetUp "1"]\n[FEN "$_fenDasPretas"]\n\n12... Bg7 13. Nf3 Kd7 *',
        'Bg7 Nf3 Kd7',
      );
      expect(lido.linha.fichas, ['12… Bg7', '13. Nf3', 'Kd7']);
      expect(lido.linha.irAoInicio().atual.fen, _fenDasPretas);
      expect(lido.ladoEmbaixo, isNull);
      // Sem o SetUp também.
      _abre('[FEN "$_fenDasPretas"]\n12... Bg7', 'Bg7');
    });

    test('só com cabeçalho FEN: abre a posição, como um FEN', () {
      for (final fim in ['', '\n\n*', '\n\n{ comentário } *']) {
        final lido = _abre('[Event "A"]\n[FEN "$_fenDasPretas"]$fim', '');
        expect(lido.linha.atual.fen, _fenDasPretas);
        expect(lido.ladoEmbaixo, Side.black);
      }
      expect(_erro('[FEN "8/8/8/8/8/8/8/8 w - - 0 1"]\n\n*'), _fenInvalido);
    });

    test('lance ilegal ou que não se entende, com o número certo', () {
      expect(_erro('1. e4 e5 2. Nf3 Nc6 3. Bb4'), _lance('3. Bb4'));
      expect(_erro('1. Cf3'), _lance('1. Cf3'));
      expect(_erro('1.Cf3'), _lance('1. Cf3'));
      expect(_erro('1. e4 e5 2. d4 d5 3. Cf3'), _lance('3. Cf3'));
      expect(_erro('e4 e5 Cf3'), _lance('2. Cf3'));
      expect(_erro('1. e4 --'), _lance('1… --'));
      const partida = '[FEN "$_fenDasPretas"]\n\n';
      expect(_erro('${partida}12... Kg8'), _lance('12… Kg8'));
      expect(_erro('${partida}12... Rg8'), _lance('12… Rg8'));
      expect(_erro('${partida}12... Bg7 13. Cf3'), _lance('13. Cf3'));
    });

    test('erro numa variante ou no 2º jogo não impede de abrir', () {
      _abre(
        '1. e4 e5 (1... Cf6 2. olá) 2. Nf3 (2. Ke4)',
        'e4 e5 Nf3',
        aviso: AvisoDoTextoColado.semVariantes,
      );
      for (final segundo in ['[Event "B"]\n\n1. Cf3', '1. Cf3', '1. Ke4']) {
        _abre(
          '1. e4 e5 *\n\n$segundo',
          'e4 e5',
          aviso: AvisoDoTextoColado.soOPrimeiroJogo,
        );
      }
    });

    test('comentários, NAGs e símbolos soltos são ignorados', () {
      _abre(
        '\uFEFF[Event "A"]\r\n\r\n{ intro (1. d4) }\r\n1. e4! \$1 +/- { d4 [x] '
            '\r\n (c5) } e5?! = ; resto Cf3\r\n% 9. Cf3\r\n2. Nf3 ± 1-0',
        'e4 e5 Nf3',
      );
    });

    test('lance que repete posição entra; roque na forma e1g1', () {
      _abre('1. Nf3 Nf6 2. Ng1 Ng8 3. Nf3', 'Nf3 Nf6 Ng1 Ng8 Nf3');
      final linha = _abre(
        '1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 4. 0-0',
        'e4 e5 Nf3 Nc6 Bc4 Bc5 O-O',
      ).linha;
      expect(linha.ultimoLance, NormalMove.fromUci('e1g1'));
      final antes = linha.voltar();
      final pelaTorre = antes.jogar(NormalMove.fromUci('e1h1'))!;
      expect(pelaTorre.posicoes, same(linha.posicoes), reason: 'só avançou');
    });

    test('variante do xadrez: só a comum entra', () {
      for (final v in ['Atomic', 'Chess960', 'Fischerandom', 'xyz']) {
        expect(_erro('[Variant "$v"]\n\n1. e4 e5'), _naoEntendido, reason: v);
      }
      _abre('[Variant "Standard"]\n\n1. e4', 'e4');
      _abre(
        '[Variant "From Position"]\n[FEN "$_fenDasPretas"]\n\n12... Bg7',
        'Bg7',
      );
    });
  });

  test('nem FEN nem PGN', () {
    for (final texto in [
      '',
      '  \n ',
      'olá',
      'olá 1. e4',
      'https://lichess.org/study/abc',
      'https://a.com/1/2/3/4/5',
      '[Event "A"]\n\n*',
      '{ só um comentário }',
      '1.',
      '4k3/8/8/8/8/8/4K3 w - - 0 1', // 7 fileiras
    ]) {
      expect(_erro(texto), _naoEntendido, reason: texto);
    }
  });

  test('mais de 20.000 caracteres; no limite, abre', () {
    final cheio = '1. e4 {${'a' * (limiteDoTextoColado - 8)}}';
    expect(cheio, hasLength(limiteDoTextoColado));
    _abre(cheio, 'e4');
    expect(_erro('$cheio '), (TipoDeErroDoTextoColado.grandeDemais, null));
  });

  test('sem os opcionais, a conferência olha as variantes e os outros jogos, '
      'do lance 1', () {
    for (final (texto, lance) in [
      ('1. e4 e5 (1... Cf6)', '1… Cf6'),
      ('1. e4 e5 *\n\n[Event "B"]\n\n1. Cf3', '1. Cf3'),
    ]) {
      expect(
        () => conferirTextoDosLances(texto),
        throwsA(isA<ErroDePgn>().having((e) => e.lance, 'lance', lance)),
      );
      conferirTextoDosLances(texto, soLinhaPrincipal: true);
    }
  });

  group('LinhaJogada com posição de partida', () {
    final linha = lerTextoColado(
      '[FEN "$_fenDasPretas"]\n\n12... Bg7 13. Nf3 Kd7',
    ).linha;

    test('◀ e ⏮ param na partida', () {
      final inicio = linha.irAoInicio();
      expect(inicio.indice, 0);
      expect(inicio.ultimoLance, isNull);
      expect(identical(inicio.voltar(), inicio), isTrue);
      expect(linha.voltar().ultimoLance, NormalMove.fromUci('g1f3'));
      expect(linha.irAoFim(), same(linha));
    });

    test('jogar do meio: o mesmo lance avança; outro corta', () {
      final meio = linha.irPara(1);
      expect(meio.jogar(NormalMove.fromUci('g1f3'))!.fichas, hasLength(3));
      final outra = meio.jogar(NormalMove.fromUci('g1h3'))!;
      expect(outra.fichas, ['12… Bg7', '13. Nh3']);
      expect(outra.irAoInicio().atual.fen, _fenDasPretas);
      final nova = linha.irAoInicio().jogar(NormalMove.fromUci('e8d8'))!;
      expect(nova.fichas, ['12… Kd8']);
    });

    test('saindo da inicial, as fichas são as de sempre', () {
      final daInicial = lerTextoColado('1. e4 e5 2. Nf3').linha;
      expect(daInicial.fichas, ['1. e4', 'e5', '2. Nf3']);
      expect(LinhaJogada.inicial().fichas, isEmpty);
    });
  });
}
