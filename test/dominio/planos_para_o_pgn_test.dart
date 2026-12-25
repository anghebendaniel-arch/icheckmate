// Planos na exportação (R08b): cada espera vira um lance do rei de quem espera.
import 'dart:io' as io;

import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/escritor_de_pgn.dart';
import 'package:icheckmate/dominio/espera.dart';
import 'package:icheckmate/dominio/esperas_do_rei.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';
import 'package:icheckmate/dominio/planos_para_o_pgn.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/arvore_do_pgn.dart';
import '../apoio/arvores_sorteadas.dart';

const _base = 'e4 e5 Nf3 Nc6 Bc4 Bc5 O-O Nf6';
const _pretas = CorDoRepertorio.pretas;

String _escrito(ArvoreDoRepertorio arvore) {
  final texto = escreverPgn((
    arvore: arvore,
    nome: 'x',
    data: DateTime(2026),
    incluirComentarios: true,
  ));
  return texto.substring(texto.indexOf('\n\n') + 2, texto.length - 3);
}

/// Os lances no arquivo e quantos planos ficaram de fora.
(String, int) _exportar(
  List<String> linhas, {
  Map<String, String> comentarios = const {},
}) {
  final (:arvore, :deFora) = planosEmLancesDoRei(
    arvoreComPlanos(linhas, comentarios: comentarios),
  );
  conferirArvore(arvore, reason: '$linhas');
  expect(arvore.lances.any((l) => l.ehEspera), isFalse);
  return (_escrito(arvore), deFora);
}

/// O arquivo exportado, lido de novo com os planos.
PgnLido _deVolta(ArvoreDoRepertorio arvore, [CorDoRepertorio cor = _pretas]) {
  final lido = lerPgn(_escrito(planosEmLancesDoRei(arvore).arvore));
  return trocarEsperasPorPlanos(lido, cor)?.lido ?? lido;
}

Set<String> _tudo(ArvoreDoRepertorio arvore) => {
  for (final l in arvore.lances)
    '${arvore.posicaoPorId(l.dePosicaoId)!.chave}|${l.uci}|${l.san}|${l.ordem}'
        '|${l.comentario}|${arvore.posicaoPorId(l.paraPosicaoId)!.chave}',
};

void main() {
  const antes = '1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 4. O-O Nf6';

  test('sem espera, a mesma árvore', () {
    final arvore = arvoreComPlanos([_base]);
    final (arvore: igual, :deFora) = planosEmLancesDoRei(arvore);
    expect(igual, same(arvore));
    expect(deFora, 0);
  });

  test('o rei vai e volta; o plano de 1 passo leva a volta', () {
    for (final (linhas, texto) in [
      (['$_base — d6'], '$antes 5. Kh1 d6 6. Kg1'),
      (['$_base — d6 — a6'], '$antes 5. Kh1 d6 6. Kg1 a6'),
      (['$_base — d6 — a6 — h6'], '$antes 5. Kh1 d6 6. Kg1 a6 7. Kh1 h6'),
      (['$_base — d6 — a6 d3 h6'], '$antes 5. Kh1 d6 6. Kg1 a6 7. d3 h6'),
      (
        ['$_base c3 d6', '$_base — d6 — a6'],
        '$antes 5. c3 ( 5. Kh1 d6 6. Kg1 a6 ) 5... d6',
      ),
      // Depois de uma bifurcação, o último passo fica sozinho: leva a volta.
      (
        ['$_base — d6 — a6 d3 h6', '$_base — d6 — a6 — b5'],
        '$antes 5. Kh1 d6 6. Kg1 a6 7. d3 ( 7. Kh1 b5 8. Kg1 ) 7... h6',
      ),
      // Um lance do adversário no meio do plano: a linha segue com o rei fora.
      (['$_base — d6 d3 h6'], '$antes 5. Kh1 d6 6. d3 h6'),
      // Sem casa ao lado, a 1ª legal, da a1 à h8.
      (['d4 Nf6 c4 g6 — Bg7 — d6'], '1. d4 Nf6 2. c4 g6 3. Kd2 Bg7 4. Ke1 d6'),
      // As pretas também esperam; da coluna c, para a b.
      (
        ['d4 d5 Bf4 Bf5 Nc3 Nc6 Qd2 Qd7 O-O-O O-O-O e3 — Bd3 — h3'],
        '1. d4 d5 2. Bf4 Bf5 3. Nc3 Nc6 4. Qd2 Qd7 5. O-O-O O-O-O '
            '6. e3 Kb8 7. Bd3 Kc8 8. h3',
      ),
    ]) {
      expect(_exportar(linhas), (texto, 0));
    }
  });

  test('não cabe: fica fora, com o que só se alcança por ele', () {
    for (final (linhas, texto, deFora) in [
      // g1 só tem h1, e o Kh1 já está guardado.
      (['$_base Kh1 d6', '$_base — d6'], '$antes 5. Kh1 d6', 1),
      // O rei não tem lance.
      (['Nf3 Nf6 — g6 — Bg7'], '1. Nf3 Nf6', 1),
      // Ir e voltar tira o roque que vem depois.
      (['e4 e5 Nf3 Nc6 — Nf6 — Bc5 Bc4 d6 O-O a6'], '1. e4 e5 2. Nf3 Nc6', 1),
      // Um por sequência; e um cabe.
      (
        ['Nf3 Nf6 — g6 — Bg7', 'Nf3 d5 — c5 Nc3 Nc6 — e5', 'd4 Nf6 — g6 — d6'],
        '1. Nf3 ( 1. d4 Nf6 2. Kd2 g6 3. Ke1 d6 ) 1... Nf6 ( 1... d5 )',
        3,
      ),
    ]) {
      expect(_exportar(linhas), (texto, deFora), reason: '$linhas');
    }
  });

  test('o passo que cairia numa posição de fora dos planos: tenta outra casa '
      'do rei; sem outra, o plano fica fora', () {
    // 4. O-O d6 5. Kh1 Nf6 é a posição de depois do 1º passo com o rei em h1.
    const outra = 'e4 e5 Nf3 Nc6 Bc4 Bc5 O-O d6 Kh1 Nf6 h3';
    expect(_exportar(['$_base — d6 — a6', outra]).$2, 1);
    // Com o f1 livre, o rei vai para lá.
    const comRe1 = 'e4 e5 Nf3 Nc6 Bc4 Bc5 O-O Nf6 Re1';
    const h1 = 'e4 e5 Nf3 Nc6 Bc4 Bc5 O-O a6 Re1 h6 Kh1 Nf6 h3';
    final (texto, deFora) = _exportar(['$comRe1 a6 — h6 — d6', h1]);
    expect(deFora, 0);
    expect(texto, contains('5. Re1 a6 6. Kf1 h6 7. Kg1 d6'));
  });

  test('ida e volta: a mesma árvore, com a ordem e os comentários', () {
    final albin = arvoreDoPgn(
      trocarEsperasPorPlanos(
        lerPgnDosBytes(
          io.File('test/amostras/chess_prep/amostra-albin-pretas.pgn')
              .readAsBytesSync(),
        ),
        _pretas,
      )!.lido,
    );
    final varios = arvoreComPlanos(
      [
        '$linhaComPlano h3 Qd7 — Kh8 — Ng8',
        '$linhaAntesDoPlano h3 h6 — Ba7',
        '$linhaAntesDoPlano — Ba7 — h6 a4 Kh7',
        'e4 c5 Nf3 d6 d4 cxd4 — e5 — Be7',
        'e4 e6 d4 d5 Nd2 c5 Ngf3 Nc6 Bb5 a6 O-O axb5 — b4 — b6 — Bb7',
      ],
      comentarios: {'Ba7': 'Guarda o bispo.', 'Ng8': 'No plano.', 'c5': 'c'},
    );
    for (final (nome, arvore) in [('albin', albin), ('varios', varios)]) {
      final (arvore: noArquivo, :deFora) = planosEmLancesDoRei(arvore);
      expect(deFora, 0, reason: nome);
      conferirArvore(noArquivo);
      final volta = _deVolta(arvore);
      conferirPlanos(volta, _pretas);
      expect(_tudo(arvoreDoPgn(volta)), _tudo(arvore), reason: nome);
    }
  });

  test('o que volta como lances normais do rei: nenhum passo se perde', () {
    for (final linhas in [
      // Dois lances guardados depois da mesma espera.
      ['$_base — d6', '$_base — a6'],
      // Número ímpar de passos e mais lances do adversário.
      ['$_base — d6 d3 h6'],
      // O rei ainda podia rocar.
      ['e4 e5 Nf3 Nc6 — Nf6 — Bc5 d3 d6'],
      // Dois planos que se encontram.
      ['$_base d3 d6 h3 a6 — h6 — Ba7', '$_base d3 h6 h3 a6 — d6 — Ba7'],
      // Um lance normal do rei encostado no plano: volta como um plano só.
      ['$_base Kh1 d6 — a6 — h6'],
    ]) {
      final arvore = arvoreComPlanos(linhas);
      expect(planosEmLancesDoRei(arvore).deFora, 0, reason: '$linhas');
      final volta = arvoreDoPgn(_deVolta(arvore));
      Set<String> passos(ArvoreDoRepertorio a) => {
        for (final l in a.lances)
          if (lanceDaCor(a, l, _pretas)) l.san,
      };
      expect(passos(volta), containsAll(passos(arvore)), reason: '$linhas');
    }
    final junto = trocarEsperasPorPlanos(
      lerPgn('$antes 5. Kh1 d6 6. Kg1 a6 7. Kh1 h6 *'),
      _pretas,
    )!;
    expect((junto.lancesDoRei, junto.planos), (3, 1));
  });

  test('um plano de 40 passos que não cabe termina na hora', () {
    // 40 lances das pretas sem repetir posição e, no fim, o roque do adversário:
    // só ali se descobre que nenhuma das casas do rei (d1 e f1) serve.
    var linha = 'd4 d6 Bf4 c6 Qd2 Qc7 Nf3 Be6 e3 Nd7 Be2 Nh6';
    final arvoreDeAntes = arvoreComPlanos([linha]);
    var chave = linhaDe(arvoreDeAntes, linha).chaveAtual(arvoreDeAntes);
    final vistas = {chave};
    for (var i = 0; i < 40; i++) {
      final posicao = posicaoDaChave(chaveDepoisDaEspera(chave)!);
      final lance =
          [
            for (final MapEntry(:key, :value) in posicao.legalMoves.entries)
              for (final para in value.squares)
                normalizarLance(posicao, NormalMove(from: key, to: para)),
          ].nonNulls.firstWhere(
            (l) =>
                chaveDepoisDaEspera(l.chaveDeDestino) != null &&
                !l.san.contains('x') &&
                vistas.add(l.chaveDeDestino),
          );
      linha = '$linha — ${lance.san}';
      chave = lance.chaveDeDestino;
    }
    final arvore = arvoreComPlanos(['$linha O-O']);
    final relogio = Stopwatch()..start();
    final feito = planosEmLancesDoRei(arvore);
    expect(feito.deFora, 1);
    expect(relogio.elapsed, lessThan(const Duration(seconds: 5)));
  });

  test('árvores sorteadas: o arquivo só tem lances legais, sem posição solta '
      'nem círculo, e o leitor aceita', () {
    var planos = 0;
    var fora = 0;
    for (var semente = 0; semente < 150; semente++) {
      final lido = lerPgn(pgnSorteado(semente));
      for (final cor in CorDoRepertorio.values) {
        final feito = trocarEsperasPorPlanos(lido, cor);
        if (feito == null) continue;
        final arvore = arvoreDoPgn(feito.lido);
        final (arvore: noArquivo, :deFora) = planosEmLancesDoRei(arvore);
        final motivo = 'semente $semente ${cor.name}';
        planos += feito.planos;
        fora += deFora;
        conferirArvore(noArquivo, reason: motivo);
        final relido = lerPgn(_escrito(noArquivo));
        expect(relido.avisos, isEmpty, reason: motivo);
        expect(relido.lances, hasLength(noArquivo.lances.length));
        if (deFora > 0) continue;
        // Pelo uci: com o rei fora de casa, um xeque pode deixar de ser.
        expect(
          {
            for (final l in noArquivo.lances)
              if (lanceDaCor(noArquivo, l, cor)) l.uci,
          },
          containsAll({
            for (final l in arvore.lances)
              if (lanceDaCor(arvore, l, cor)) l.uci,
          }),
          reason: motivo,
        );
      }
    }
    expect(planos, greaterThan(100));
    expect(fora, lessThan(planos ~/ 2));
  });
}
