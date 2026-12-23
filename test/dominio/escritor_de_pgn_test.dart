// Escritor de PGN (P04): as amostras do Chess Prep lidas e escritas de novo,
// transposições, ciclo, o corte de 2 MB e o nome do arquivo.
import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/escritor_de_pgn.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';

String _arquivo(String nome) =>
    io.File('test/amostras/chess_prep/$nome').readAsStringSync();

/// A árvore do app com o que foi lido, como a importação grava.
ArvoreDoRepertorio _arvoreDe(PgnLido lido) {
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
        comentario: l.comentario,
      ),
  ];
  return ArvoreDoRepertorio([
    for (final MapEntry(:key, :value) in ids.entries)
      PosicaoDaArvore(id: value, chave: key),
  ], lances);
}

/// Os lances guardados, sem depender da ordem do texto entre ramos.
Set<String> _lances(PgnLido lido) => {
  for (final l in lido.lances)
    '${l.chaveDeOrigem}|${l.uci}|${l.san}|${l.ordem}|${l.chaveDeDestino}|'
        '${l.comentario}',
};

String _escrever(
  ArvoreDoRepertorio arvore, {
  String nome = 'Teste',
  bool comentarios = true,
  int limite = limiteDeBytesDoPgn,
}) => escreverPgn((
  arvore: arvore,
  nome: nome,
  data: DateTime(2026, 3, 7, 23, 59),
  incluirComentarios: comentarios,
), limiteDeBytes: limite);

/// O texto dos lances: a linha depois da linha vazia.
String _textoDosLances(String pgn) => pgn.split('\n\n').last.trimRight();

/// 8 grupos de 2 lances de peão de cada lado, que se jogam em 4 ordens: 4
/// caminhos por grupo, 65.536 no fim. Poucas posições, texto enorme.
PgnLido _muitasTransposicoes() {
  const brancas = [
    ('a3', 'b3'), ('c3', 'd3'), ('e3', 'f3'), ('g3', 'h3'), //
    ('a4', 'b4'), ('c4', 'd4'), ('e4', 'f4'), ('g4', 'h4'), //
  ];
  const pretas = [
    ('a6', 'b6'), ('c6', 'd6'), ('e6', 'f6'), ('g6', 'h6'), //
    ('a5', 'b5'), ('c5', 'd5'), ('e5', 'f5'), ('g5', 'h5'), //
  ];
  final jogos = StringBuffer();
  final antes = <String>[];
  for (var i = 0; i < brancas.length; i++) {
    final (b1, b2) = brancas[i];
    final (p1, p2) = pretas[i];
    for (final linha in [
      [b1, p1, b2, p2],
      [b1, p2, b2, p1],
      [b2, p1, b1, p2],
      [b2, p2, b1, p1],
    ]) {
      jogos.writeln('[Event "x"]\n');
      // No fim, uma continuação comum aos 65.536 caminhos.
      final sans = [
        ...antes,
        ...linha,
        if (i == brancas.length - 1) ...['Nc3', 'Nc6', 'Nf3', 'Nf6'],
      ];
      for (final (j, san) in sans.indexed) {
        if (j.isEven) jogos.write('${j ~/ 2 + 1}. ');
        jogos.write('$san ');
      }
      jogos.writeln('*\n');
    }
    antes.addAll([b1, p1, b2, p2]);
  }
  return lerPgn(jogos.toString());
}

void main() {
  const italiana = 'amostra-italiana-brancas.pgn';
  const comentada = 'amostra-italiana-brancas-comentarios.pgn';

  test('Italiana: lida e escrita de novo, o mesmo texto de lances', () {
    final original = _arquivo(italiana);
    final escrito = _escrever(_arvoreDe(lerPgn(original)));
    expect(_textoDosLances(escrito), _textoDosLances(original));
  });

  test('Italiana comentada: igual, sem o espaço antes de "}"; sem '
      'comentários, igual à Italiana', () {
    final original = _arquivo(comentada);
    final arvore = _arvoreDe(lerPgn(original));
    expect(
      _textoDosLances(_escrever(arvore)),
      _textoDosLances(original).replaceAll(' }', '}'),
    );
    final sem = _escrever(arvore, comentarios: false);
    expect(sem, isNot(contains('{')));
    expect(_textoDosLances(sem), _textoDosLances(_arquivo(italiana)));
  });

  test('Albin: escrita e lida de novo dá a mesma árvore, com a continuação '
      'nos dois caminhos da transposição', () {
    final lido = lerPgn(_arquivo('amostra-albin-pretas.pgn'));
    final escrito = _escrever(_arvoreDe(lido));
    final relido = lerPgn(escrito);
    expect(relido.totalDePosicoes, 49);
    expect(relido.posicoesComMaisDeUmCaminho, 1);
    expect(relido.avisos, isEmpty);
    expect(_lances(relido), _lances(lido));
    // Depois de 4. g3 Nc6 5. Nf3 e de 4. Nf3 Nc6 5. g3: a mesma, inteira.
    const continuacao =
        '5... Be6 6. Nbd2 ( 6. b3 Qd7 7. Bb2 O-O-O ) 6... Qd7 7. Bg2 O-O-O '
        '8. O-O Bh3 9. Kh1 h5 10. Kg1 h4';
    expect(
      escrito,
      contains('( 4. g3 Nc6 5. Nf3 ${continuacao.substring(5)} )'),
    );
    expect(escrito, endsWith('5. g3 ( 5. a3 a5 6. e3 Bc5 ) $continuacao *\n'));
  });

  test('cabeçalho exato, com o Event escapado e a data injetada; UTF-8 sem '
      'BOM e só LF', () {
    final arvore = _arvoreDe(lerPgn('1. e4 *'));
    const nome = r'Índia "do" Rei \ 1';
    const esperado =
        '[Event "Índia \\"do\\" Rei \\\\ 1"]\n'
        '[Site "iCheckmate"]\n'
        '[Date "2026.03.07"]\n'
        '[Round "?"]\n'
        '[White "?"]\n'
        '[Black "?"]\n'
        '[Result "*"]\n'
        '\n'
        '1. e4 *\n';
    final escrito = _escrever(arvore, nome: nome);
    expect(escrito, esperado);
    expect(lerPgn(escrito).nome, nome);
    final bytes = escreverPgnEmBytes((
      arvore: arvore,
      nome: nome,
      data: DateTime(2026, 3, 7),
      incluirComentarios: true,
    ));
    expect(bytes, utf8.encode(esperado));
    expect(bytes.first, '['.codeUnitAt(0));
  });

  test('ciclo entre ramos: a linha para na posição que já está no caminho', () {
    const posicoes = [1, 2, 3, 4];
    LanceDaArvore l(int id, int de, int para, String san, int ordem) =>
        LanceDaArvore(
          id: id,
          dePosicaoId: de,
          paraPosicaoId: para,
          uci: san,
          san: san,
          ordem: ordem,
        );
    final arvore = ArvoreDoRepertorio(
      [
        for (final p in posicoes)
          PosicaoDaArvore(id: p, chave: p == 1 ? chaveInicial : 'p$p'),
      ],
      [
        l(1, 1, 2, 'Nf3', 1),
        l(2, 2, 3, 'Nf6', 1),
        l(3, 3, 4, 'Ng1', 1),
        l(4, 4, 1, 'Ng8', 1),
        l(5, 4, 2, 'd5', 2),
      ],
    );
    const lances = '1. Nf3 Nf6 2. Ng1 Ng8 ( 2... d5 ) *';
    expect(_textoDosLances(_escrever(arvore)), lances);
    expect(_textoDosLances(_escrever(arvore, limite: 0)), lances);
  });

  test('texto expandido acima de 2 MB: cada continuação só na 1ª vez, e o '
      'arquivo reimporta igual', () {
    final lido = _muitasTransposicoes();
    final arvore = _arvoreDe(lido);
    // Sem o corte, ele passaria mesmo de 2 MB.
    final inteiro = _escrever(arvore, limite: 1 << 40);
    expect(inteiro.length, greaterThan(limiteDeBytesDoPgn));
    final escrito = _escrever(arvore);
    expect(utf8.encode(escrito).length, lessThan(limiteDeBytesDoPgn));
    final relido = lerPgn(escrito);
    expect(relido.avisos, isEmpty);
    expect(_lances(relido), _lances(lido));
  });

  test('o corte conta os bytes do UTF-8 do arquivo inteiro, não os '
      'caracteres', () {
    final arvore = _arvoreDe(
      lerPgn(
        '1. d4 d5 ( 1... Nf6 2. c4 {ação é útil} 2... d5 3. Nc3 ) '
        '2. c4 Nf6 3. Nc3 *',
      ),
    );
    final inteiro = _escrever(arvore, nome: 'Índia');
    final bytes = utf8.encode(inteiro).length;
    expect(bytes, greaterThan(inteiro.length));
    expect('3. Nc3'.allMatches(inteiro), hasLength(2));
    // No limite exato, inteiro; um byte a menos (ainda mais que os
    // caracteres), a continuação sai uma vez.
    expect(_escrever(arvore, nome: 'Índia', limite: bytes), inteiro);
    final cortado = _escrever(arvore, nome: 'Índia', limite: bytes - 1);
    expect('3. Nc3'.allMatches(cortado), hasLength(1));
  });

  test('comentário com quebra de linha sai em uma linha; o lance seguinte '
      'das pretas leva o número', () {
    final base = lerPgn('1. e4 e5 *').lances;
    final arvore = _arvoreDe(
      PgnLido(
        nome: null,
        lances: [
          LanceLido(
            chaveDeOrigem: base[0].chaveDeOrigem,
            chaveDeDestino: base[0].chaveDeDestino,
            uci: 'e2e4',
            san: 'e4',
            ordem: 1,
            comentario: 'centro\n\n  e  espaço',
          ),
          base[1],
        ],
        totalDePosicoes: 2,
        corSugerida: null,
        bifurcacoesDasBrancas: 0,
        bifurcacoesDasPretas: 0,
        posicoesComMaisDeUmCaminho: 0,
        avisos: const [],
      ),
    );
    expect(
      _textoDosLances(_escrever(arvore)),
      '1. e4 {centro e espaço} 1... e5 *',
    );
  });

  test('nome do arquivo: caracteres trocados, acento mantido, e o padrão '
      'quando não sobra nada', () {
    expect(nomeDoArquivoPgn('Índia do Rei'), 'Índia do Rei.pgn');
    expect(nomeDoArquivoPgn(r'a\b/c:d*e?f"g<h>i|j'), 'a-b-c-d-e-f-g-h-i-j.pgn');
    expect(nomeDoArquivoPgn('a\tb\u007Fc'), 'a-b-c.pgn');
    expect(nomeDoArquivoPgn('  Inglesa  '), 'Inglesa.pgn');
    expect(nomeDoArquivoPgn('1. e4'), '1. e4.pgn');
    for (final nada in ['', '   ', '.', ' ... ']) {
      expect(nomeDoArquivoPgn(nada), 'repertorio.pgn', reason: '"$nada"');
    }
  });
}
