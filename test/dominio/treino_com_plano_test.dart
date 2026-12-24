// O treino num repertório com planos (R08a): o app joga a espera, a pessoa
// responde cada passo, e as contas da folha batem com o treino feito.
import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/treino.dart';

import '../apoio/arvore_com_planos.dart';

const _pretas = CorDoRepertorio.pretas;

/// Joga tudo certo; devolve, em ordem, o passo do plano (ou o SAN) de cada
/// pergunta e quantas linhas foram.
({List<String> perguntas, int linhas}) _treinar(SessaoDeTreino s) {
  final perguntas = <String>[];
  var linhas = s.total == 0 ? 0 : 1;
  while (true) {
    switch (s.vez) {
      case FimDoTreino():
        return (perguntas: perguntas, linhas: linhas);
      case FimDaLinha():
        linhas++;
        s.proximaLinha();
      case VezDoApp():
        expect(s.passoDoPlano, isNull);
        s.jogarDoApp();
      case SuaVez():
        final passo = s.passoDoPlano;
        final r = s.responder(Move.parse(s.verResposta().uci)!);
        final san = (r as LanceRespondido).resposta.lance.san;
        perguntas.add(passo == null ? san : '$san ${passo.passo}/${passo.de}');
    }
  }
}

void main() {
  final plano = arvoreComPlanos([linhaComPlano]);

  test('cada passo é um lance da pessoa, com o número no plano', () {
    final s = SessaoDeTreino(plano, _pretas);
    expect((s.total, s.totalDeLinhas), (11, 1));
    final (:perguntas, :linhas) = _treinar(s);
    expect(perguntas, [
      ...'e5 Nc6 Bc5 Nf6 d6 O-O a6'.split(' '),
      'Ba7 1/4',
      'h6 2/4',
      'Re8 3/4',
      'Be6 4/4',
    ]);
    expect((s.respostas.length, linhas), (11, 1));
  });

  test('da posição do plano, ou do meio dele, o número conta para trás na '
      'linha', () {
    SessaoDeTreino de(String sans) =>
        SessaoDeTreino(plano, _pretas, comeco: linhaDe(plano, sans));
    expect(_treinar(de(linhaAntesDoPlano)).perguntas.first, 'Ba7 1/4');
    expect(_treinar(de('$linhaAntesDoPlano — Ba7 — h6 —')).perguntas, [
      'Re8 3/4',
      'Be6 4/4',
    ]);
  });

  test('"A rever" que começa no meio de um plano: o app joga os outros', () {
    final alvo = plano.lances.singleWhere((l) => l.san == 'Re8').id;
    final s = SessaoDeTreino(plano, _pretas, alvos: {alvo});
    expect((s.total, s.totalDeLinhas), (1, 1));
    expect(_treinar(s).perguntas, ['Re8 3/4']);
  });

  test('2 lances depois de uma espera: 2 linhas, e o total segue o que se '
      'pergunta', () {
    final dois = arvoreComPlanos([
      '$linhaAntesDoPlano — Ba7 — h6',
      '$linhaAntesDoPlano — Be6 — h6 — Re8',
    ]);
    final s = SessaoDeTreino(dois, _pretas);
    final previsto = s.totalDeLinhas;
    final (:perguntas, :linhas) = _treinar(s);
    expect(linhas, previsto);
    expect(perguntas.skip(7), [
      'Ba7 1/2',
      'h6 2/2',
      'Be6 1/3',
      'h6 2/3',
      'Re8 3/3',
    ]);
  });

  test('tamanho que acaba num plano: vai até o fim da linha', () {
    final arvore = arvoreComPlanos([linhaComPlano, 'e4 c5 Nf3 d6 — g6 — Bg7']);
    final s = SessaoDeTreino(arvore, _pretas, tamanho: 9);
    expect((s.total, s.totalDeLinhas), (11, 1));
    final (:perguntas, :linhas) = _treinar(s);
    expect((perguntas.length, linhas), (11, 1));
    expect(s.paraDepois, hasLength(4));
    final resto = SessaoDeTreino(
      arvore,
      _pretas,
      alvos: s.paraDepois,
      tamanho: 9,
    );
    expect(_treinar(resto).perguntas, ['c5', 'd6', 'g6 1/2', 'Bg7 2/2']);
  });

  test('os totais da folha são os do treino feito, com sorteio e com '
      'tamanho', () {
    final arvore = arvoreComPlanos([
      '$linhaComPlano h3 Qd7',
      '$linhaAntesDoPlano — Ba7 — Be6',
      '$linhaAntesDoPlano h3 h6 — Ba7',
      'e4 c5 — a6 — e6',
      'e4 c5 Nf3 d6 — g6 — Bg7',
    ]);
    for (var semente = 0; semente < 30; semente++) {
      for (final tamanho in [null, 3, 8]) {
        final s = SessaoDeTreino(
          arvore,
          _pretas,
          tamanho: tamanho,
          sorteio: Random(semente),
        );
        final (total, previstas) = (s.total, s.totalDeLinhas);
        final feito = _treinar(s);
        expect(
          (feito.perguntas.length, feito.linhas),
          (total, previstas),
          reason: 'semente $semente, tamanho $tamanho',
        );
      }
    }
  });

  test('errar um passo: fora do repertório, e a pergunta continua', () {
    final s = SessaoDeTreino(
      plano,
      _pretas,
      comeco: linhaDe(plano, linhaAntesDoPlano),
    );
    s.jogarDoApp();
    expect(s.linha.lances.last.ehEspera, isTrue);
    expect(s.responder(Move.parse('h7h6')!), isA<ForaDoRepertorio>());
    expect(s.passoDoPlano, (passo: 1, de: 4));
    final r = s.responder(Move.parse('c5a7')!) as LanceRespondido;
    expect(r.resposta.resultado, ResultadoDoLance.errado);
    expect(lanceNumerado(r.resposta.indice, r.resposta.lance.san), '8… Ba7');
  });

  test('sem plano, nenhuma pergunta é de um passo', () {
    final s = SessaoDeTreino(arvoreComPlanos([linhaAntesDoPlano]), _pretas);
    expect(_treinar(s).perguntas.where((p) => p.contains('/')), isEmpty);
  });
}
