// Leitor de PGN (P01a): as 4 amostras do Chess Prep, com os números da
// árvore juntada (contados pelo chat com python-chess em 22/12), e os casos
// de borda, cada um com um PGN curto.
import 'dart:convert';
import 'dart:io' as io;
import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';
import 'package:icheckmate/dominio/repertorio.dart';

PgnLido amostra(String nome) =>
    lerPgnDosBytes(io.File('test/amostras/chess_prep/$nome').readAsBytesSync());

/// A árvore sem os comentários, para comparar duas leituras.
List<String> arvoreDe(PgnLido lido) => [
  for (final l in lido.lances)
    '${l.chaveDeOrigem}|${l.uci}|${l.san}|${l.ordem}|${l.chaveDeDestino}',
];

/// Chave da posição depois dos lances em SAN (números de lance ignorados).
String chaveDepois(String lances) {
  Position p = Chess.initial;
  for (final san in lances.split(' ')) {
    if (san.isEmpty || RegExp(r'^\d+\.').hasMatch(san)) continue;
    p = p.play(p.parseSan(san)!);
  }
  return chaveDaPosicao(p);
}

LanceLido lance(PgnLido lido, String antes, String san) => lido.lances
    .singleWhere((l) => l.chaveDeOrigem == chaveDepois(antes) && l.san == san);

Matcher erro(TipoDeErroDePgn tipo, {int? jogo, String? lance}) =>
    isA<ErroDePgn>()
        .having((e) => e.tipo, 'tipo', tipo)
        .having((e) => e.jogo, 'jogo', jogo)
        .having((e) => e.lance, 'lance', lance);

const italiana = 'amostra-italiana-brancas.pgn';
const italianaComentada = 'amostra-italiana-brancas-comentarios.pgn';
const albin = 'amostra-albin-pretas.pgn';
const albinTexto = 'amostra-albin-pretas-texto.txt';
const empate = 'amostra-empate-com-avisos.pgn';

/// Um PGN com exatamente [quantos] lances diferentes: linhas curtas a partir
/// da posição inicial, uma por jogo.
String pgnComLances(int quantos) {
  final pgn = StringBuffer();
  final vistos = <String>{};
  void descer(Position p, List<String> sans, int fundo) {
    for (final MapEntry(key: de, value: destinos) in p.legalMoves.entries) {
      for (final para in destinos.squares) {
        if (vistos.length == quantos) return;
        // Só peões: nenhum lance volta a uma posição anterior.
        if (p.board.roleAt(de) != Role.pawn) continue;
        final (depois, san) = p.makeSan(NormalMove(from: de, to: para));
        final linha = [...sans, san];
        if (vistos.add('${chaveDaPosicao(p)} $san')) {
          pgn.write('[Round "1"]\n\n${linha.join(' ')} *\n\n');
        }
        if (fundo > 1) descer(depois, linha, fundo - 1);
      }
    }
  }

  for (var fundo = 1; vistos.length < quantos; fundo++) {
    descer(Chess.initial, const [], fundo);
  }
  return '$pgn';
}

void main() {
  group('amostras do Chess Prep (árvore juntada)', () {
    test('Italiana, com e sem comentários: 88 lances, cor Brancas', () {
      for (final (nome, comentarios, evento) in [
        (italiana, 0, 'Amostra Italiana Brancas'),
        (italianaComentada, 3, 'Amostra Italiana Brancas (comentários)'),
      ]) {
        final lido = amostra(nome);
        expect(lido.nome, evento, reason: nome);
        expect(lido.lances, hasLength(88), reason: nome);
        expect(lido.totalDePosicoes, 88, reason: nome);
        expect(lido.posicoesComMaisDeUmCaminho, 0, reason: nome);
        expect(lido.bifurcacoesDasBrancas, 1, reason: nome);
        expect(lido.bifurcacoesDasPretas, 3, reason: nome);
        expect(lido.corSugerida, CorDoRepertorio.brancas, reason: nome);
        expect(
          lido.lances.where((l) => l.comentario != null),
          hasLength(comentarios),
          reason: nome,
        );
        expect(lido.avisos, isEmpty, reason: nome);
      }
    });

    test('Albin, .pgn e .txt: 50 lances, 49 posições, cor Pretas', () {
      for (final (nome, evento) in [
        (albin, 'Amostra Contragambito Albin Pretas'),
        (albinTexto, null),
      ]) {
        final lido = amostra(nome);
        expect(lido.nome, evento, reason: nome);
        expect(lido.lances, hasLength(50), reason: nome);
        expect(lido.totalDePosicoes, 49, reason: nome);
        expect(lido.posicoesComMaisDeUmCaminho, 1, reason: nome);
        expect(lido.bifurcacoesDasBrancas, 3, reason: nome);
        expect(lido.bifurcacoesDasPretas, 1, reason: nome);
        expect(lido.corSugerida, CorDoRepertorio.pretas, reason: nome);
        expect(lido.lances.where((l) => l.comentario != null), isEmpty);
        expect(lido.avisos, isEmpty, reason: nome);
      }
    });

    test('a mesma árvore do .pgn e do .txt (CRLF) da Albin', () {
      expect(
        io.File('test/amostras/chess_prep/$albinTexto').readAsStringSync(),
        contains('\r\n'),
      );
      expect(arvoreDe(amostra(albinTexto)), arvoreDe(amostra(albin)));
    });

    test('a mesma árvore da Italiana com e sem comentários', () {
      expect(arvoreDe(amostra(italianaComentada)), arvoreDe(amostra(italiana)));
    });

    test('comentário com acento e espaço sobrando; número repetido', () {
      final lido = amostra(italianaComentada);
      expect(
        lance(lido, '1. e4', 'e5').comentario,
        'ideia: centro e desenvolvimento rápido',
      );
      expect(lance(lido, '1. e4 e5 2. Nf3 Nc6', 'Bc4').comentario, 'teste 2');
      expect(
        lance(lido, '1. e4 e5 2. Nf3 Nc6 3. Bc4', 'Bc5').comentario,
        'lance principal das pretas',
      );
    });

    test('subpromoção com xeque, roque grande, mate e desambiguação', () {
      final a = amostra(albin);
      final promocao = a.lances.singleWhere((l) => l.san == 'fxg1=N+');
      expect(promocao.uci, 'f2g1n');
      final roques = a.lances.where((l) => l.uci == 'e8c8');
      expect(roques.map((l) => l.san).toSet(), {'O-O-O'});
      expect(a.lances.where((l) => l.san == 'Nbd2'), hasLength(1));
      final i = amostra(italiana);
      expect(i.lances.singleWhere((l) => l.uci == 'e1c1').san, 'O-O-O');
      expect(i.lances.where((l) => l.san == 'Nd5#'), hasLength(1));
      expect(i.lances.where((l) => l.san == 'Nbxd2'), hasLength(1));
      expect(i.lances.where((l) => l.san == 'Nce7'), hasLength(1));
    });

    test('transposição da Albin: um nó, um lance por origem e uci', () {
      final lido = amostra(albin);
      const comeco = '1. d4 d5 2. c4 e5 3. dxe5 d4';
      final noh = chaveDepois('$comeco 4. g3 Nc6 5. Nf3');
      expect(chaveDepois('$comeco 4. Nf3 Nc6 5. g3'), noh);
      final chegam = lido.lances.where((l) => l.chaveDeDestino == noh);
      expect(chegam.map((l) => l.san), unorderedEquals(['Nf3', 'g3']));
      final pares = {
        for (final l in lido.lances) '${l.chaveDeOrigem}|${l.uci}',
      };
      expect(pares, hasLength(lido.lances.length));
      final saem = lido.lances.where((l) => l.chaveDeOrigem == noh);
      expect(saem.map((l) => l.san), ['Be6']);
    });
  });

  test('amostra de empate: sem sugestão, 3 comentários e 2 avisos, em ordem '
      '(P01b)', () {
    final lido = amostra(empate);
    expect(lido.nome, 'Amostra empate com avisos');
    expect(lido.lances, hasLength(9));
    expect(lido.totalDePosicoes, 9);
    expect(lido.corSugerida, isNull);
    expect((lido.bifurcacoesDasBrancas, lido.bifurcacoesDasPretas), (1, 1));
    expect(lido.posicoesComMaisDeUmCaminho, 0);
    expect(lido.lances.where((l) => l.comentario != null), hasLength(3));
    expect(lido.avisos, const [
      AvisoDoPgn(TipoDeAviso.repete, jogo: 1, lance: '3… Nb8'),
      AvisoDoPgn(TipoDeAviso.posicaoInicialDiferente, jogo: 2),
    ]);
  });

  group('limites (P01b)', () {
    List<int> comBytes(int total) {
      const antes = '1. e4 e5 {';
      const depois = '} *';
      return utf8.encode(
        '$antes${'a' * (total - antes.length - depois.length)}$depois',
      );
    }

    test('2 MB passa; um byte a mais é arquivoGrande', () {
      expect(limiteDeBytesDoPgn, 2097152);
      expect(lerPgnDosBytes(comBytes(limiteDeBytesDoPgn)).lances, hasLength(2));
      expect(
        () => lerPgnDosBytes(comBytes(limiteDeBytesDoPgn + 1)),
        throwsA(erro(TipoDeErroDePgn.arquivoGrande)),
      );
    });

    test('10.000 lances passam; um a mais é muitosLances', () {
      expect(limiteDeLancesDoPgn, 10000);
      expect(
        lerPgn(pgnComLances(limiteDeLancesDoPgn)).lances,
        hasLength(limiteDeLancesDoPgn),
      );
      expect(
        () => lerPgn(pgnComLances(limiteDeLancesDoPgn + 1)),
        throwsA(erro(TipoDeErroDePgn.muitosLances)),
      );
    });
  });

  group('símbolos soltos de outros programas (P01b)', () {
    const simbolos = [
      '+-', '-+', '=', '+=', '=+', '+/-', '-/+', '±', '∓', '∞', 'e.p.', //
    ];

    test('cada um é ignorado: a árvore é a mesma, sem aviso', () {
      final sem = lerPgn('1. e4 e5 ( 1... c5 2. Nf3 ) 2. Nf3 Nc6 *');
      for (final s in simbolos) {
        final com = lerPgn(
          '1. e4 $s e5 $s ( 1... c5 $s 2. Nf3 $s ) 2. Nf3 $s {ok} Nc6 $s *',
        );
        expect(arvoreDe(com), arvoreDe(sem), reason: s);
        expect(com.avisos, isEmpty, reason: s);
        expect(lance(com, '1. e4 e5', 'Nf3').comentario, 'ok', reason: s);
      }
    });

    test('en passant com e.p.; palavra parecida continua sendo erro', () {
      final lido = lerPgn('1. e4 a6 2. e5 d5 3. exd6 e.p. +- *');
      expect(lido.lances.last.san, 'exd6');
      expect(
        () => lerPgn('1. e4 =) e5 ep *'),
        throwsA(erro(TipoDeErroDePgn.lanceIlegal, jogo: 1, lance: '2. ep')),
      );
    });
  });

  group('nome', () {
    test('Event sem espaços nas pontas; "?", vazio ou ausente dão nulo', () {
      expect(
        lerPgn('[Event "  Índia do Rei "]\n\n1. e4 *').nome,
        'Índia do Rei',
      );
      expect(lerPgn('[Event "?"]\n\n1. e4 *').nome, isNull);
      expect(lerPgn('[Event ""]\n\n1. e4 *').nome, isNull);
      expect(lerPgn('[Site "x"]\n\n1. e4 *').nome, isNull);
      expect(lerPgn('1. e4 *').nome, isNull);
    });
  });

  group('vários jogos e posição inicial', () {
    test('dois jogos na mesma árvore, em ordem; nome do 1º Event válido', () {
      final lido = lerPgn(
        '[Event "?"]\n\n1. e4 e5 *\n\n[Event "B"]\n\n1. d4 d5 2. c4 *\n',
      );
      expect(lido.nome, 'B');
      expect(lido.lances.map((l) => l.san), ['e4', 'e5', 'd4', 'd5', 'c4']);
      expect(lance(lido, '', 'd4').ordem, 2);
    });

    test('jogo com FEN diferente ou inválido fica de fora, com aviso', () {
      final lido = lerPgn(
        '[Event "A"]\n[FEN "k7/4P3/8/8/8/8/8/4K3 w - - 0 1"]\n\n1. e8=Q+ *\n\n'
        '[Event "B"]\n[FEN "isto não é FEN"]\n\n1. e4 *\n\n'
        '[Event "C"]\n'
        '[FEN "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"]\n\n'
        '1. d4 *\n\n'
        '[Event "D"]\n[Variant "Atomic"]\n\n1. c4 *\n',
      );
      expect(lido.nome, 'A');
      expect(lido.lances.map((l) => l.san), ['d4']);
      expect(lido.avisos, [
        const AvisoDoPgn(TipoDeAviso.posicaoInicialDiferente, jogo: 1),
        const AvisoDoPgn(TipoDeAviso.posicaoInicialDiferente, jogo: 2),
        const AvisoDoPgn(TipoDeAviso.posicaoInicialDiferente, jogo: 4),
      ]);
    });

    test('nenhum jogo sobrou: semLances', () {
      expect(
        () => lerPgn('[FEN "k7/4P3/8/8/8/8/8/4K3 w - - 0 1"]\n\n1. e8=Q+ *'),
        throwsA(erro(TipoDeErroDePgn.semLances)),
      );
    });
  });

  group('erros', () {
    test('lance ilegal no meio de uma variante, no 2º jogo', () {
      expect(
        () => lerPgn(
          '[Event "A"]\n\n1. e4 *\n\n'
          '[Event "B"]\n\n1. e4 e5 ( 1... c5 2. Nf3 d6 3. Ke3 ) 2. Nf3 *',
        ),
        throwsA(erro(TipoDeErroDePgn.lanceIlegal, jogo: 2, lance: '3. Ke3')),
      );
    });

    test('lance nulo (--, Z0) é lanceIlegal', () {
      for (final nulo in ['--', 'Z0', '0000', '@@@@']) {
        expect(
          () => lerPgn('1. e4 e5 2. Nf3 $nulo 3. d4 *'),
          throwsA(erro(TipoDeErroDePgn.lanceIlegal, jogo: 1, lance: '2… --')),
          reason: nulo,
        );
      }
    });

    test('promoção sem a peça é lanceIlegal', () {
      expect(
        () => lerPgn('1. e4 d5 2. exd5 c6 3. dxc6 Qd7 4. cxb7 Kd8 5. bxa8 *'),
        throwsA(erro(TipoDeErroDePgn.lanceIlegal, jogo: 1, lance: '5. bxa8')),
      );
    });

    test('arquivo vazio, só espaços ou só cabeçalho: semLances', () {
      for (final texto in [
        '',
        '  \n\t\r\n ',
        '[Event "A"]\n[Site "B"]\n',
        '*',
      ]) {
        expect(
          () => lerPgn(texto),
          throwsA(erro(TipoDeErroDePgn.semLances)),
          reason: texto,
        );
      }
    });
  });

  group('conferência do texto de lances', () {
    test('o que é válido não é acusado', () {
      final lido = lerPgn(
        '[Event "Válidos"]\n'
        '[Site "Cf3 xyz no cabeçalho"]\n'
        '\n'
        '% escape com Cf3 xyz\n'
        '; comentário de linha com Cf3\n'
        '1.e4!? 1...e5 2. Nf3 \$1 Nc6 (2...d6 3. d4) 3. Bc4 {Cf3 e\n'
        'xyz em duas linhas} 3... Nf6?! 4. Ng5 d5 5. exd5 Nxd5 6. Nxf7 Kxf7 '
        '7. Qf3+ Ke6 ; resto da linha com Cf3\n'
        '8. Nc3 !! 1-0\n'
        '\n'
        '[Event "Mate"]\n\n1. f3 e5 2. g4 Qh4# 0-1\n'
        '\n'
        '[Event "Promoção"]\n[FEN "k7/4P3/8/8/8/8/8/4K3 w - - 0 1"]\n\n'
        '1. e8=Q+ Kb7 1/2-1/2\n'
        '\n'
        '[Event "Roque"]\n\n'
        '1. d4 d5 (1...Nf6 2. c4) 2. Nc3 Nc6 3. Bf4 Bf5 4. Qd2 Qd7 '
        '5. 0-0-0 O-O-O *\n',
      );
      expect(lido.lances.map((l) => l.san), contains('Qh4#'));
      expect(lido.lances.map((l) => l.san), contains('Qf3+'));
      expect(lido.lances.where((l) => l.uci == 'e8c8'), hasLength(1));
      expect(lido.lances.where((l) => l.uci == 'e1c1'), hasLength(1));
      expect(lance(lido, '1. e4 e5 2. Nf3', 'Nc6').ordem, 1);
      expect(lance(lido, '1. e4 e5 2. Nf3', 'd6').ordem, 2);
      expect(lido.avisos, [
        const AvisoDoPgn(TipoDeAviso.posicaoInicialDiferente, jogo: 3),
      ]);
    });

    test('"3. Cf3" e "3. Nf3xyz" são lanceIlegal com o lance numerado', () {
      expect(
        () => lerPgn('1. e4 e5 2. Nf3 Nc6 3. Cf3 *'),
        throwsA(erro(TipoDeErroDePgn.lanceIlegal, jogo: 1, lance: '3. Cf3')),
      );
      expect(
        () => lerPgn('1. e4 e5 2. Nc3 Nc6 3. Nf3xyz *'),
        throwsA(erro(TipoDeErroDePgn.lanceIlegal, jogo: 1, lance: '3. Nf3xyz')),
      );
      expect(
        () => lerPgn(
          '[Event "A"]\n\n1. d4 *\n\n[Event "B"]\n\n'
          '1. e4 e5 (1... c5 2.Cf3) *',
        ),
        throwsA(erro(TipoDeErroDePgn.lanceIlegal, jogo: 2, lance: '2. Cf3')),
      );
    });
  });

  group('regras da árvore', () {
    test('repete: o lance não entra, aviso, e a linha segue do destino', () {
      final lido = lerPgn('1. Nf3 Nf6 2. Ng1 Ng8 3. e4 e5 *');
      expect(lido.lances.map((l) => l.san), ['Nf3', 'Nf6', 'Ng1', 'e4', 'e5']);
      expect(lance(lido, '', 'e4').ordem, 2);
      expect(lido.avisos, [
        const AvisoDoPgn(TipoDeAviso.repete, jogo: 1, lance: '2… Ng8'),
      ]);
      // O mesmo lance jogado na ArvoreDoRepertorio também dá repete.
      final ids = <String, int>{};
      int id(String chave) => ids.putIfAbsent(chave, () => ids.length + 1);
      final lances = [
        for (final (i, l) in lido.lances.indexed)
          LanceDaArvore(
            id: i + 1,
            dePosicaoId: id(l.chaveDeOrigem),
            paraPosicaoId: id(l.chaveDeDestino),
            uci: l.uci,
            san: l.san,
            ordem: l.ordem,
          ),
      ];
      final arvore = ArvoreDoRepertorio([
        for (final MapEntry(:key, :value) in ids.entries)
          PosicaoDaArvore(id: value, chave: key),
      ], lances);
      expect(
        arvore
            .oQueAconteceAoJogar(
              chaveDepois('1. Nf3 Nf6 2. Ng1'),
              NormalMove.fromUci('f6g8'),
            )
            .tipo,
        TipoDeJogada.repete,
      );
    });

    test('ordem começa em 1, na ordem do texto', () {
      final lido = lerPgn('1. e4 (1. d4) (1. c4) e5 (1... c5) *');
      expect(lido.lances.map((l) => '${l.san}${l.ordem}'), [
        'e41',
        'd42',
        'c43',
        'e51',
        'c52',
      ]);
    });

    test('cor empatada, inclusive 0 a 0: nula', () {
      expect(lerPgn('1. e4 e5 *').corSugerida, isNull);
      final lido = lerPgn('1. e4 (1. d4 d5) e5 (1... c5) *');
      expect(lido.bifurcacoesDasBrancas, 1);
      expect(lido.bifurcacoesDasPretas, 1);
      expect(lido.corSugerida, isNull);
    });
  });

  group('comentários', () {
    test(
      'tira [%cal], [%csl], [%clk] e [%eval]; vazio fica sem comentário',
      () {
        final lido = lerPgn(
          '1. e4 { [%cal Ge2e4] boa  abertura [%clk 0:05:00] } '
          'e5 { [%csl Ge5][%eval 0.3] } *',
        );
        expect(lido.lances[0].comentario, 'boa  abertura');
        expect(lido.lances[1].comentario, isNull);
        expect(lido.avisos, isEmpty);
      },
    );

    test('vários comentários seguidos viram um, separados por espaço', () {
      expect(
        lerPgn('1. e4 { um } {dois } *').lances.single.comentario,
        'um dois',
      );
    });

    test('comentário antes do lance (jogo e variante): de fora, com aviso', () {
      final lido = lerPgn('{ antes } 1. e4 e5 ( { na variante } 1... c5 ) *');
      expect(lido.lances.every((l) => l.comentario == null), isTrue);
      expect(lido.avisos, [
        const AvisoDoPgn(TipoDeAviso.comentarioIgnorado, jogo: 1),
        const AvisoDoPgn(
          TipoDeAviso.comentarioIgnorado,
          jogo: 1,
          lance: '1… c5',
        ),
      ]);
    });

    test('comentários diferentes no mesmo lance: fica o 1º não vazio', () {
      final diferentes = lerPgn('1. e4 {um} ( 1. e4 {dois} e5 ) *');
      expect(diferentes.lances.first.comentario, 'um');
      expect(diferentes.avisos, [
        const AvisoDoPgn(
          TipoDeAviso.comentarioDiferente,
          jogo: 1,
          lance: '1. e4',
        ),
      ]);
      final iguais = lerPgn('1. e4 {um} ( 1. e4 {um} e5 ) *');
      expect(iguais.avisos, isEmpty);
      final primeiroVazio = lerPgn('1. e4 ( 1. e4 {dois} e5 ) *');
      expect(primeiroVazio.lances.first.comentario, 'dois');
      expect(primeiroVazio.avisos, isEmpty);
    });

    test('comentário de um lance que repete: de fora, com aviso', () {
      final lido = lerPgn('1. Nf3 Nf6 2. Ng1 Ng8 {volta} *');
      expect(lido.avisos, [
        const AvisoDoPgn(TipoDeAviso.repete, jogo: 1, lance: '2… Ng8'),
        const AvisoDoPgn(
          TipoDeAviso.comentarioIgnorado,
          jogo: 1,
          lance: '2… Ng8',
        ),
      ]);
    });
  });

  group('codificação', () {
    test('BOM no texto e nos bytes', () {
      expect(lerPgn('\uFEFF[Event "A"]\n\n1. e4 *').nome, 'A');
      final bytes = [
        0xEF,
        0xBB,
        0xBF,
        ...utf8.encode('[Event "Á"]\n\n1. e4 *'),
      ];
      expect(lerPgnDosBytes(bytes).nome, 'Á');
    });

    test('Latin-1 quando o UTF-8 é inválido', () {
      final bytes = latin1.encode('[Event "Índia do Rei"]\r\n\r\n1. d4 Nf6 *');
      expect(lerPgnDosBytes(bytes).nome, 'Índia do Rei');
    });
  });

  test('custo: 3.000 lances, variantes em 250 níveis, em menos de 5 s', () {
    // Cada nível: um lance e, entre parênteses, a alternativa, que segue a
    // linha; posições sempre novas, para todo lance entrar na árvore. Jogos
    // de até 250 níveis, até somar 1.500 níveis (3.000 lances).
    final sorteio = Random(7);
    final texto = StringBuffer();
    final vistas = <String>{chaveInicial};
    List<LanceNormalizado> novos(Position p) => {
      for (final MapEntry(:key, :value) in p.legalMoves.entries)
        for (final destino in value.squares)
          for (final peca in [null, Role.queen])
            if (normalizarLance(
                  p,
                  NormalMove(from: key, to: destino, promotion: peca),
                )
                case final l? when !vistas.contains(l.chaveDeDestino))
              l.uci: l,
    }.values.toList()..shuffle(sorteio);
    var niveis = 0;
    while (niveis < 1500) {
      Position p = Chess.initial;
      var nivelDoJogo = 0;
      while (nivelDoJogo < 250 && niveis < 1500) {
        final candidatos = novos(p);
        if (candidatos.length < 2) break;
        // A alternativa, que segue a linha, não pode levar a um beco.
        final alternativa = candidatos.firstWhere(
          (l) => novos(l.destino).length >= 3,
          orElse: () => candidatos.first,
        );
        final principal = candidatos.firstWhere((l) => l != alternativa);
        final numero =
            '${nivelDoJogo ~/ 2 + 1}${nivelDoJogo.isEven ? '.' : '...'}';
        texto.write('$numero ${principal.san} ( $numero ${alternativa.san} ');
        vistas.addAll([principal.chaveDeDestino, alternativa.chaveDeDestino]);
        p = alternativa.destino;
        nivelDoJogo++;
        niveis++;
      }
      texto.write('${')' * nivelDoJogo} *\n\n[Event "?"]\n\n');
    }
    expect(niveis, 1500);
    final relogio = Stopwatch()..start();
    final lido = lerPgn(texto.toString());
    relogio.stop();
    expect(lido.lances, hasLength(3000));
    expect(lido.avisos, isEmpty);
    expect(relogio.elapsed, lessThan(const Duration(seconds: 5)));
  });
}
