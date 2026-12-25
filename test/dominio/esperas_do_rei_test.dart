// Planos na importação (R08b): as idas e voltas do rei do adversário viram
// esperas. Os resultados com nome saíram do chat, medidos com python-chess.
import 'dart:io' as io;

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/esperas_do_rei.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import '../apoio/arvore_do_pgn.dart';
import '../apoio/arvores_sorteadas.dart';

const _base = '1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 4. O-O Nf6';
const _pretas = CorDoRepertorio.pretas;

PgnComPlanos? _trocar(String pgn, [CorDoRepertorio cor = _pretas]) =>
    trocarEsperasPorPlanos(lerPgn('$pgn *'), cor);

/// Os lances na ordem do arquivo, "—" nas esperas.
String _sans(PgnLido lido) => [for (final l in lido.lances) l.san].join(' ');

PgnLido _amostra(String nome) =>
    lerPgnDosBytes(io.File('test/amostras/chess_prep/$nome').readAsBytesSync());

void main() {
  test('não vira plano', () {
    for (final pgn in [
      '$_base 5. Kh1 d6',
      '$_base 5. Kh1 d6 6. h3 a6',
      '$_base 5. Kh1 d6 ( 5... a6 ) 6. Kg1 a6',
      // Lance do rei com comentário fica, para não perder o texto.
      '$_base 5. Kh1 {ideia} d6 6. Kg1 a6',
      '$_base 5. Kh1 d6 6. Kg1 {ideia} a6',
      // Com o rei parado, o Nc6 repetiria a posição de depois do h6.
      '1. f4 e6 2. Nf3 Nf6 3. g3 b6 4. Bg2 Bb7 5. O-O Nc6 6. h3 a6 7. Kh1 h6 '
          '8. Kh2 Nb8 9. Kg1 Nc6 10. Kh1 g6',
      // O rei ainda podia rocar, e vem mais coisa: a posição não é a mesma.
      '1. e4 e5 2. Nf3 Nc6 3. Ke2 Nf6 4. Ke1 Bc5 5. Bc4 d6',
      // A posição refeita já está na árvore, por outra linha.
      '$_base 5. Kh1 a6 6. Kg1 h6 *\n\n[Event "x"]\n\n'
          '1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Bc4 Bc5 5. O-O Nf6',
    ]) {
      expect(_trocar(pgn), isNull, reason: pgn);
    }
    expect(
      _trocar('$_base 5. Kh1 d6 6. Kg1 a6', CorDoRepertorio.brancas),
      null,
    );
  });

  test('a maior sequência que serve vira um plano', () {
    for (final (pgn, reis, sans) in [
      ('5. Kh1 d6 6. Kg1 a6', 2, '— d6 — a6'),
      ('5. Kh1 d6 6. Kg1', 2, '— d6'),
      ('5. Kh1 d6 6. Kg1 a6 7. d3 b5', 2, '— d6 — a6 d3 b5'),
      ('5. Kh1 d6 6. Kg1 a6 7. Kh1 h6 8. d3 b5', 2, '— d6 — a6 Kh1 h6 d3 b5'),
      ('5. Kh1 d6 6. Kg1 a6 7. Kh1 h6', 3, '— d6 — a6 — h6'),
      ('5. c3 ( 5. Kh1 d6 6. Kg1 a6 ) 5... d6', 2, 'c3 — d6 — a6 d6'),
    ]) {
      final feito = _trocar('$_base $pgn')!;
      expect((feito.lancesDoRei, feito.planos), (reis, 1), reason: pgn);
      expect(_sans(feito.lido), 'e4 e5 Nf3 Nc6 Bc4 Bc5 O-O Nf6 $sans');
      conferirPlanos(feito.lido, _pretas);
    }
  });

  test('o que vem depois sai da posição do arquivo; os outros lances da '
      'posição ficam, na ordem', () {
    final depois = lerPgn('$_base 5. Kh1 d6 6. Kg1 a6 7. d3 b5 *');
    final feito = trocarEsperasPorPlanos(depois, _pretas)!.lido;
    LanceLido o(PgnLido lido, String san) =>
        lido.lances.singleWhere((l) => l.san == san);
    expect(o(feito, 'd3').chaveDeOrigem, o(depois, 'd3').chaveDeOrigem);
    expect(o(feito, 'a6').chaveDeDestino, o(depois, 'd3').chaveDeOrigem);

    final comC3 = _trocar('$_base 5. c3 ( 5. Kh1 a5 6. Kg1 a4 ) 5... d6')!.lido;
    expect((o(comC3, 'c3').ordem, o(comC3, 'a5').ordem), (1, 1));
    expect(
      [
        for (final l in comC3.lances)
          if (l.chaveDeOrigem == o(comC3, 'c3').chaveDeOrigem) (l.san, l.ordem),
      ],
      [('c3', 1), ('—', 2)],
    );
  });

  test('começa no lance do rei seguinte, se o 1º não serve', () {
    // Com o rei em g1, o Bc5 daria xeque: o 7. Kh1 fica normal.
    final feito = _trocar(
      '1. f4 e6 2. Nf3 Nf6 3. g3 b6 4. Bg2 Bb7 5. O-O Nc6 6. h3 a6 7. Kh1 Bc5 '
      '8. Kh2 h6 9. Kh1 O-O 10. Kh2 Re8',
    )!;
    expect((feito.lancesDoRei, feito.planos), (3, 1));
    expect(_sans(feito.lido), endsWith('Kh1 Bc5 — h6 — O-O — Re8'));
  });

  test('os comentários dos passos ficam', () {
    final feito = _trocar('$_base 5. Kh1 d6 {um} 6. Kg1 a6 {dois}')!.lido;
    expect([for (final l in feito.lances) ?l.comentario], ['um', 'dois']);
  });

  test('amostras: na Albin, um plano de 2 passos e as mesmas 49 posições; na '
      'Italiana, nada', () {
    final albin = _amostra('amostra-albin-pretas.pgn');
    final feito = trocarEsperasPorPlanos(albin, _pretas)!;
    expect((feito.lancesDoRei, feito.planos), (2, 1));
    expect(feito.lido.totalDePosicoes, 49);
    expect(_sans(feito.lido), contains('— h5 — h4'));
    expect(trocarEsperasPorPlanos(albin, CorDoRepertorio.brancas), isNull);
    for (final cor in CorDoRepertorio.values) {
      final italiana = _amostra('amostra-italiana-brancas.pgn');
      expect(trocarEsperasPorPlanos(italiana, cor), isNull);
    }
  });

  test('a leitura converte para as duas cores; se a conversão falha, o arquivo '
      'continua lido, com o erro', () {
    final bytes = io.File('test/amostras/chess_prep/amostra-albin-pretas.pgn')
        .readAsBytesSync();
    final certo = lerPgnComPlanos(bytes);
    expect(certo.comPlanos.keys, [_pretas]);
    expect(certo.falha, isNull);
    final falho = lerPgnComPlanos(
      bytes,
      trocar: (_, _) => throw StateError('de propósito'),
    );
    expect(falho.lido.totalDePosicoes, 49);
    expect(falho.comPlanos, isEmpty);
    expect(falho.falha!.$1, isStateError);
  });

  test('árvores sorteadas: nunca sai espera sem lance, da cor do repertório ou '
      'na inicial, círculo nem posição solta', () {
    var planos = 0;
    for (var semente = 0; semente < 150; semente++) {
      final lido = lerPgn(pgnSorteado(semente));
      for (final cor in CorDoRepertorio.values) {
        final feito = trocarEsperasPorPlanos(lido, cor);
        if (feito == null) continue;
        planos += feito.planos;
        expect(feito.lancesDoRei, greaterThanOrEqualTo(2 * feito.planos));
        conferirPlanos(feito.lido, cor, reason: 'semente $semente');
        // Nenhum lance da pessoa se perde.
        expect(
          _daPessoa(arvoreDoPgn(feito.lido), cor),
          _daPessoa(arvoreDoPgn(lido), cor),
          reason: 'semente $semente',
        );
      }
    }
    expect(planos, greaterThan(100), reason: 'o sorteio tem de achar planos');
  });
}

int _daPessoa(ArvoreDoRepertorio arvore, CorDoRepertorio cor) =>
    arvore.lances.where((l) => lanceDaCor(arvore, l, cor)).length;
