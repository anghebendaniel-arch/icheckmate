// O treino em pausa com o repertório mudado e o "Continuar" depois do ramo
// mais fraco (T16b). O "Continuar" da T16: rodada_do_treino_test.dart.
import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/rodada_do_treino.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino.dart';
import 'package:icheckmate/dominio/treino_feito.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/caro_kann_do_treino.dart';

const _pretas = CorDoRepertorio.pretas;

void _ateAPergunta(RodadaDoTreino r) {
  while (true) {
    switch (r.sessao.vez) {
      case VezDoApp():
        r.sessao.jogarDoApp();
      case FimDaLinha():
        r.sessao.proximaLinha();
      case SuaVez() || FimDoTreino():
        return;
    }
  }
}

/// Joga certos [quantos] lances (nulo: até o fim) e devolve os SAN; para na
/// pergunta seguinte.
List<String> _acertar(RodadaDoTreino r, [int? quantos]) {
  final sans = <String>[];
  while (true) {
    _ateAPergunta(r);
    if (r.sessao.vez is FimDoTreino || sans.length == quantos) return sans;
    final s = r.sessao;
    final respondidos = {for (final x in s.respostas) x.lance.id};
    for (final l in s.linha.lancesDaPosicao(s.arvore)) {
      if (respondidos.contains(l.id)) continue;
      final retorno = r.responder(Move.parse(l.uci)!);
      if (retorno is! LanceRespondido) continue; // fora da conta do treino
      sans.add(l.san);
      break;
    }
  }
}

RodadaDoTreino _inteiro(ArvoreDoRepertorio arvore, {int? tamanho}) =>
    RodadaDoTreino(
      SessaoDeTreino(arvore, _pretas, tamanho: tamanho),
      tipo: TipoDeTreino.repertorioInteiro,
    );

/// Um treino só com os lances [alvos], aberto do fim de [de].
RodadaDoTreino _so(
  RodadaDoTreino de,
  ArvoreDoRepertorio arvore,
  Iterable<LanceDaArvore> alvos, {
  TipoDeTreino tipo = TipoDeTreino.ramoMaisFraco,
}) => RodadaDoTreino(
  SessaoDeTreino(arvore, _pretas, alvos: {for (final l in alvos) l.id}),
  tipo: tipo,
  anterior: de,
);

LanceDaArvore _lance(ArvoreDoRepertorio arvore, String sans) =>
    linhaDe(arvore, sans).lances.last;

/// A [arvore] como o app a deixa ao apagar [lance].
ArvoreDoRepertorio _apagando(ArvoreDoRepertorio arvore, LanceDaArvore lance) {
  final p = arvore.planoDeApagar(lance);
  return ArvoreDoRepertorio(
    arvore.posicoes.where((x) => !p.posicaoIds.contains(x.id)),
    arvore.lances.where((x) => !p.lanceIds.contains(x.id)),
  );
}

ArvoreDoRepertorio _trocando(
  ArvoreDoRepertorio arvore,
  LanceDaArvore lance, {
  String? comentario,
}) => ArvoreDoRepertorio(
  [...arvore.posicoes],
  [
    for (final l in arvore.lances)
      l.id != lance.id
          ? l
          : LanceDaArvore(
              id: l.id,
              dePosicaoId: l.dePosicaoId,
              paraPosicaoId: l.paraPosicaoId,
              uci: l.uci,
              san: l.san,
              ordem: l.ordem,
              comentario: comentario,
            ),
  ],
);

void main() {
  // 26 lances em 4 linhas; a 1ª, 1. e4 e5, tem 7.
  final arvore = defesasDoTreino();

  group('em pausa, com o repertório mudado', () {
    test('nada mudou: a mesma sessão, sem sortear de novo', () {
      final r = _inteiro(arvore);
      _acertar(r, 3);
      final sessao = r.sessao;
      final igual = ArvoreDoRepertorio(
        [...arvore.posicoes],
        [...arvore.lances],
      );
      r.seguirEm(igual, sorteio: Random(1));
      expect(r.sessao, same(sessao));
    });

    test('só um comentário mudado também conta como mudança', () {
      final r = _inteiro(arvore);
      _acertar(r, 3);
      final sessao = r.sessao;
      final d6 = _lance(arvore, 'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d3 d6');
      final nova = _trocando(arvore, d6, comentario: 'Novo.');
      expect(arvore.igualA(nova), isFalse);
      r.seguirEm(nova);
      expect(r.sessao, isNot(same(sessao)));
      expect(r.sessao.arvore, same(nova));
      expect((r.numeros.total, r.sessao.respostas.length), (26, 3));
      expect(r.sessao.linha.lances.last.san, 'c3', reason: 'mesma pergunta');
    });

    test('lance apagado mais adiante sai da conta; a pergunta continua, com o '
        'erro que já tinha', () {
      final r = _inteiro(arvore);
      _acertar(r, 3);
      expect(r.responder(Move.parse('h7h6')!), isA<ForaDoRepertorio>());
      final nova = _apagando(arvore, _lance(arvore, 'e4 c6'));
      r.seguirEm(nova);
      expect(r.sessao.vez, isA<SuaVez>());
      expect((r.sessao.respostas.length, r.numeros.total), (3, 19));
      final retorno = r.responder(Move.parse('g8f6')!) as LanceRespondido;
      expect(retorno.resposta.resultado, ResultadoDoLance.errado);
      expect(retorno.resposta.jogadoNoLugar, 'h6');
      expect(_acertar(r), hasLength(15));
    });

    test('a ajuda também continua com a pergunta', () {
      final r = _inteiro(arvore);
      _acertar(r, 3);
      r.sessao.dica();
      r.seguirEm(_apagando(arvore, _lance(arvore, 'e4 c6')));
      final retorno = r.responder(Move.parse('g8f6')!) as LanceRespondido;
      expect(retorno.resposta.resultado, ResultadoDoLance.comDica);
    });

    test('o lance da pergunta apagado: direto à próxima linha, sem o erro nem '
        'a ajuda', () {
      final nf6 = _lance(arvore, 'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6');
      for (final ajudar in [false, true]) {
        final r = _inteiro(arvore);
        _acertar(r, 3);
        ajudar ? r.sessao.dica() : r.responder(Move.parse('h7h6')!);
        r.seguirEm(_apagando(arvore, nf6));
        expect(r.sessao.vez, isNot(isA<FimDaLinha>()));
        expect(r.sessao.linhaAtual, 2);
        expect(r.numeros.total, 26 - 4);
        _ateAPergunta(r);
        expect(r.sessao.linha.lances.map((l) => l.san), ['e4']);
        final retorno = r.responder(Move.parse('c7c5')!) as LanceRespondido;
        expect(retorno.resposta.resultado, ResultadoDoLance.certo);
        expect(retorno.resposta.jogadoNoLugar, isNull);
      }
    });

    test('lance gravado nesse meio-tempo não é pedido, mas jogá-lo é "também '
        'está no repertório"', () {
      final r = _inteiro(arvore);
      _acertar(r, 3);
      final nova = arvoreDasLinhas([
        ...defesasContraE4,
        'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 d6',
      ]);
      expect(nova.lances.length, arvore.lances.length + 1);
      r.seguirEm(nova);
      expect(r.numeros.total, 26);
      expect(r.responder(Move.parse('d7d6')!), isA<JaTreinado>());
      expect(_acertar(r), hasLength(23));
      expect(r.paraContinuar(nova), isNull);
    });

    test('se não sobrou nenhum, está completo', () {
      final r = _inteiro(arvore);
      _acertar(r, 3);
      expect(r.numeros.titulo, TituloDoFim.emPausa);
      // Só a 1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5, já respondida.
      var nova = arvore;
      for (final sans in [
        'e4 e5 Nf3 Nc6 Bc4 Bc5 c3',
        'e4 c5',
        'e4 c6',
        'e4 e6',
      ]) {
        nova = _apagando(nova, _lance(nova, sans));
      }
      r.seguirEm(nova);
      expect(r.sessao.vez, isA<FimDoTreino>());
      expect(r.numeros.interrompido, isFalse);
      expect((r.numeros.total, r.numeros.linhas), (3, 1));
      expect(r.paraContinuar(nova), isNull);
      expect(r.continuar(nova), isNull);
      // Nem com o repertório vazio.
      final vazio = _inteiro(arvore);
      _acertar(vazio, 3);
      vazio.seguirEm(ArvoreDoRepertorio.vazia);
      expect(vazio.numeros.interrompido, isFalse);
      expect(vazio.paraContinuar(ArvoreDoRepertorio.vazia), isNull);
    });

    test('o treino que acabou pelo tamanho fica com a sessão que tem: apagar '
        'um lance da última linha não o põe em pausa', () {
      final r = _inteiro(arvore, tamanho: 5);
      expect(_acertar(r), hasLength(7));
      final sessao = r.sessao;
      final numeros = r.numeros;
      // O 6. O-O sai com o resto da linha.
      final nova = _apagando(
        arvore,
        _lance(arvore, 'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d3 d6 O-O'),
      );
      r.seguirEm(nova);
      expect(r.sessao, same(sessao));
      expect(r.numeros.interrompido, isFalse);
      expect(r.numeros.titulo, numeros.titulo);
      final (:treino, :faltam, :outroTreino) = r.paraContinuar(nova)!;
      expect((treino, faltam, outroTreino), (r, 19, true));
    });

    test('em qualquer ponto e com qualquer lance apagado, o treino acaba, com '
        'cada lance pedido uma vez só', () {
      final comPlanos = arvoreComPlanos([
        linhaComPlano,
        '$linhaAntesDoPlano — Ba7 — Be6',
        'e4 c5 Nf3 d6 — g6 — Bg7',
        'e4 c5 Nc3 d6 Nf3 g6',
      ]);
      for (final base in [caroKannDoTreino(), comPlanos]) {
        final total = _inteiro(base).sessao.total;
        for (var n = 1; n < total; n++) {
          for (final apagado in base.lances) {
            for (final errar in [false, true]) {
              final r = _inteiro(base);
              _acertar(r, n);
              if (errar) r.sessao.dica();
              final antes = {for (final x in r.sessao.respostas) x.lance.id};
              final nova = _apagando(base, apagado);
              r.seguirEm(nova, sorteio: Random(n));
              final motivo = '$n respostas, sem $apagado';
              final esperado = {
                ...antes,
                for (final l in nova.lances)
                  if (_daPessoa(nova, l)) l.id,
              };
              expect(r.numeros.total, esperado.length, reason: motivo);
              final linhas = r.numeros.linhas;
              _acertar(r);
              final ids = [for (final x in r.sessao.respostas) x.lance.id];
              expect(ids.toSet(), esperado, reason: motivo);
              expect(ids, hasLength(esperado.length), reason: motivo);
              expect(r.numeros.linhas, greaterThan(0), reason: motivo);
              expect(r.numeros.interrompido, isFalse, reason: motivo);
              expect(linhas, greaterThan(0), reason: motivo);
              final comDica = r.numeros.comDica;
              expect(comDica, lessThanOrEqualTo(errar ? 1 : 0));
            }
          }
        }
      }
    });
  });

  group('"Continuar" depois do ramo', () {
    test('de um treino que acabou pelo tamanho: volta a ele, sem os lances já '
        'respondidos no ramo', () {
      final r = _inteiro(arvore, tamanho: 20);
      _acertar(r);
      // Um lance da linha já feita e 2 dos que ficaram.
      final francesa = linhaDe(arvore, 'e4 e6 d4 d5 Nc3 Nf6').lances;
      final ramo = _so(r, arvore, [
        arvore.lances.elementAt(1),
        francesa[1],
        francesa[3],
      ]);
      expect(_acertar(ramo), hasLength(3));
      final (:treino, :faltam, :outroTreino) = ramo.paraContinuar(arvore)!;
      expect((treino, faltam, outroTreino), (r, 3, true));
      final nova = ramo.continuar(arvore, tamanho: 20)!;
      expect(nova.tipo, TipoDeTreino.repertorioInteiro);
      expect(nova.anterior, ramo);
      expect(_acertar(nova), ['Nf6', 'Be7', 'Nfd7']);
      expect(nova.paraContinuar(arvore), isNull);
    });

    test('ramo em pausa: segue o próprio ramo', () {
      final r = _inteiro(arvore, tamanho: 20);
      _acertar(r);
      final ramo = _so(r, arvore, arvore.lances.take(6));
      _acertar(ramo, 1);
      final (:treino, :faltam, :outroTreino) = ramo.paraContinuar(arvore)!;
      expect((treino, faltam, outroTreino), (ramo, 2, false));
      expect(ramo.continuar(arvore), ramo);
    });

    test('ramo depois de repetição, e repetição depois de ramo: o 1º treino '
        'em que ainda falta algo', () {
      final r = _inteiro(arvore, tamanho: 20);
      _acertar(r);
      final repeticao = _so(r, arvore, [
        arvore.lances.elementAt(1),
      ], tipo: TipoDeTreino.repeticao);
      _acertar(repeticao);
      final francesa = linhaDe(arvore, 'e4 e6 d4 d5').lances;
      final ramo = _so(repeticao, arvore, [francesa[1]]);
      _acertar(ramo);
      expect(ramo.paraContinuar(arvore)!.treino, r);
      expect(ramo.paraContinuar(arvore)!.faltam, 4);
      final outra = _so(ramo, arvore, [
        francesa[3],
      ], tipo: TipoDeTreino.repeticao);
      _acertar(outra);
      expect(outra.paraContinuar(arvore)!.treino, r);
      expect(outra.paraContinuar(arvore)!.faltam, 3);
    });

    test('origem em pausa: a mesma pergunta, com o erro que tinha, e o total '
        'diminui', () {
      final r = _inteiro(arvore);
      _acertar(r, 3);
      r.responder(Move.parse('h7h6')!);
      final siciliana = linhaDe(arvore, 'e4 c5 Nf3 d6').lances;
      final ramo = _so(r, arvore, [siciliana[1], siciliana[3]]);
      _acertar(ramo);
      final (:treino, :faltam, :outroTreino) = ramo.paraContinuar(arvore)!;
      expect((treino, faltam, outroTreino), (r, 21, false));
      expect(r.numeros.total, 26, reason: 'olhar o fim não muda o treino');
      expect(ramo.continuar(arvore), r);
      expect((r.numeros.total, r.sessao.respostas.length), (24, 3));
      expect(r.sessao.linha.lances.last.san, 'c3');
      final retorno = r.responder(Move.parse('g8f6')!) as LanceRespondido;
      expect(retorno.resposta.resultado, ResultadoDoLance.errado);
      expect(_acertar(r), hasLength(20));
      expect(r.paraContinuar(arvore), isNull);
    });

    test('a pergunta aberta respondida no ramo: à próxima linha, sem o erro '
        'nem a ajuda', () {
      final linha = linhaDe(
        arvore,
        'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d3 d6 O-O O-O Re1 a6',
      ).lances;
      for (final ajudar in [false, true]) {
        final r = _inteiro(arvore);
        _acertar(r, 3);
        ajudar ? r.sessao.dica() : r.responder(Move.parse('h7h6')!);
        // Do 4… Nf6 em diante, tudo no ramo.
        final ramo = _so(r, arvore, linha.skip(7));
        expect(_acertar(ramo), hasLength(4));
        expect(ramo.continuar(arvore), r);
        expect(r.sessao.linhaAtual, 2);
        _ateAPergunta(r);
        expect(r.sessao.linha.lances.map((l) => l.san), ['e4']);
        final retorno = r.responder(Move.parse('c7c5')!) as LanceRespondido;
        expect(retorno.resposta.resultado, ResultadoDoLance.certo);
        expect(retorno.resposta.jogadoNoLugar, isNull);
      }
    });

    test('tudo respondido no ramo: sem "Continuar"', () {
      const linha = 'e4 e5 Nf3 Nc6 Bc4 Bc5';
      final curta = arvoreDasLinhas([linha, 'e4 c5 Nf3 d6']);
      final r = _inteiro(curta);
      _acertar(r, 2);
      final ramo = _so(r, curta, curta.lances);
      _acertar(ramo);
      expect(ramo.paraContinuar(curta), isNull);
      expect(ramo.continuar(curta), isNull);
      final pelo = _inteiro(curta, tamanho: 1);
      _acertar(pelo);
      final outro = _so(pelo, curta, curta.lances);
      _acertar(outro);
      expect(outro.paraContinuar(curta), isNull);
    });

    test('a pausa que acaba pelo desconto na última linha do tamanho: segue '
        'no que ficou para depois', () {
      final r = _inteiro(arvore, tamanho: 5);
      _acertar(r, 6);
      final a6 = _lance(
        arvore,
        'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d3 d6 O-O O-O Re1 a6',
      );
      final ramo = _so(r, arvore, [a6]);
      _acertar(ramo);
      final (:treino, :faltam, :outroTreino) = ramo.paraContinuar(arvore)!;
      expect((treino, faltam, outroTreino), (r, 19, true));
      final nova = ramo.continuar(arvore)!;
      expect(nova, isNot(r));
      expect(_acertar(nova), hasLength(19));
      expect(nova.paraContinuar(arvore), isNull);
    });

    test('o repertório muda no ramo de um treino em pausa: a origem também '
        'segue na árvore nova', () {
      final r = _inteiro(arvore);
      _acertar(r, 3);
      final siciliana = linhaDe(arvore, 'e4 c5').lances;
      final ramo = _so(r, arvore, [siciliana[1]]);
      _acertar(ramo);
      final nova = _apagando(arvore, _lance(arvore, 'e4 c6'));
      ramo.seguirEm(nova);
      expect(ramo.paraContinuar(nova)!.faltam, 26 - 3 - 1 - 7);
      expect(ramo.continuar(nova), r);
      expect(_acertar(r), hasLength(15));
    });

    test('aberto por um treino antigo, o ramo não oferece o dele', () {
      final ramo = RodadaDoTreino(
        SessaoDeTreino(arvore, _pretas, alvos: {arvore.lances.elementAt(1).id}),
        tipo: TipoDeTreino.ramoMaisFraco,
      );
      _acertar(ramo);
      expect(ramo.paraContinuar(arvore), isNull);
    });
  });
}

bool _daPessoa(ArvoreDoRepertorio arvore, LanceDaArvore l) =>
    arvore.posicaoPorId(l.dePosicaoId)!.chave.split(' ')[1] == 'b';
