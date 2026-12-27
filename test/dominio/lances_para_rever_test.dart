// "Rever no fim" e a lista "Lances para rever" (T22): a marca da rodada, a
// ordem da lista e o lance da pessoa em cada caso. Com a tela:
// treino_aviso_test.dart e treino_posicao_test.dart.
import 'package:dartchess/dartchess.dart' show Move;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/lances_para_rever.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/rodada_do_treino.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino.dart';
import 'package:icheckmate/dominio/treino_antigo.dart';
import 'package:icheckmate/dominio/treino_feito.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/caro_kann_do_treino.dart';
import '../apoio/montagem_de_teste.dart' show linhaDaMontagem;

RodadaDoTreino _rodada(
  ArvoreDoRepertorio arvore, {
  LinhaDoEstudo comeco = LinhaDoEstudo.inicial,
}) => RodadaDoTreino(
  SessaoDeTreino(arvore, CorDoRepertorio.pretas, comeco: comeco),
  tipo: TipoDeTreino.repertorioInteiro,
);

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

/// O lance [uci] na pergunta aberta.
LanceDaMontagem _lance(RodadaDoTreino r, String uci) => lanceDaMontagem(
  r.sessao.linha.chaveAtual(r.sessao.arvore),
  Move.parse(uci)!,
)!;

/// Erra com [erros], marca [marca], pede a ajuda e responde [uci].
void _responder(
  RodadaDoTreino r,
  String uci, {
  List<String> erros = const [],
  String? marca,
  bool dica = false,
  bool resposta = false,
}) {
  _ateAPergunta(r);
  if (dica) r.sessao.dica();
  if (resposta) r.sessao.verResposta();
  for (final erro in erros) {
    expect(r.responder(Move.parse(erro)!), isA<ForaDoRepertorio>());
  }
  if (marca != null) r.marcarOuDesmarcar(_lance(r, marca));
  expect(r.responder(Move.parse(uci)!), isA<LanceRespondido>());
}

/// "3… Bf5 ← 3… c5 *": o lance, o da pessoa e se está marcado.
List<String> _lista(TreinoFeito treino, ArvoreDoRepertorio arvore) => [
  for (final i in lancesParaRever(treino, arvore))
    [
      i.numerado,
      if (i.jogado case final jogado?) '← $jogado',
      if (i.marcado) '*',
    ].join(' '),
];

void main() {
  final arvore = caroKannDoTreino();
  int id(String san, [ArvoreDoRepertorio? em]) =>
      (em ?? arvore).lances.singleWhere((l) => l.san == san).id;

  group('a marca', () {
    test('uma por pergunta: marca, troca e desmarca; ao responder, fica com o '
        'lance do repertório', () {
      final r = _rodada(arvore);
      _ateAPergunta(r);
      final (e5, c5) = (_lance(r, 'e7e5'), _lance(r, 'c7c5'));
      expect(r.marcaAberta, isNull);
      r.marcarOuDesmarcar(e5);
      expect(r.marcaAberta, e5);
      r.marcarOuDesmarcar(e5);
      expect(r.marcaAberta, isNull);
      r
        ..marcarOuDesmarcar(e5)
        ..marcarOuDesmarcar(c5);
      expect(r.marcaAberta, c5);
      expect(r.marcaDe(id('c6')), isNull, reason: 'a pergunta segue aberta');
      _responder(r, 'c7c6');
      expect(r.marcaDe(id('c6')), c5);
      expect(r.marcaAberta, isNull, reason: 'a próxima começa sem marca');
      expect(r.sessao.certos, 1, reason: 'a marca não conta como erro');
    });

    test('em pausa: fica se a pergunta continua, também com outra árvore; se '
        'ela sumiu, some; a das respondidas não muda', () {
      final r = _rodada(arvore);
      _responder(r, 'c7c6', erros: ['e7e5'], marca: 'e7e5');
      _ateAPergunta(r);
      final e6 = _lance(r, 'e7e6');
      r.marcarOuDesmarcar(e6);
      // Guardado na lista: o lance novo não muda a pergunta.
      final comE6 = arvore.comLances([e6]);
      r.seguirEm(comE6);
      expect(r.marcaAberta, e6);
      expect(identical(r.continuar(comE6), r), isTrue);
      expect(r.marcaAberta, e6);

      r.seguirEm(semOLance(arvore, 'd5'));
      expect(r.marcaAberta, isNull);
      expect(r.marcaDe(id('c6'))?.san, 'e5');
    });

    test('"Repetir os N" e um treino antigo começam sem marcas', () {
      final r = _rodada(arvore);
      _responder(r, 'c7c6', erros: ['e7e5'], marca: 'e7e5');
      final nova = r.repetir(arvore)!;
      expect(nova.marcaAberta, isNull);
      expect(nova.marcaDe(id('c6')), isNull);
      expect(_lista(nova, arvore), isEmpty);
    });
  });

  test('a lista: os marcados primeiro e, em cada parte, a ordem de sempre; o '
      'lance da pessoa é o marcado ou, no errado, o 1º erro', () {
    final r = _rodada(arvore);
    _responder(r, 'c7c6', erros: ['e7e5']);
    _responder(r, 'd7d5', erros: ['e7e6', 'g7g6'], marca: 'g7g6');
    _responder(r, 'd5e4', dica: true);
    _responder(r, 'g8f6', dica: true, erros: ['c8f5'], marca: 'c8f5');
    _responder(r, 'e7f6', resposta: true);
    expect(_lista(r, arvore), [
      '2… d5 ← 2… g6 *',
      '4… Nf6 ← 4… Bf5 *',
      '1… c6 ← 1… e5',
      '3… dxe4',
      '5… exf6',
    ]);
    // A ordem do "Repetir os N" e do ramo mais fraco não muda.
    expect(
      [for (final x in r.paraRever(arvore)) x.resposta.lance.san],
      ['c6', 'd5', 'dxe4', 'Nf6', 'exf6'],
    );
    final itens = lancesParaRever(r, arvore);
    expect(itens[1].resultado, ResultadoDoLance.comDica);
    expect(itens[1].paraAvaliar, (origem: itens[1].origem, uci: 'c8f5'));
    expect(itens[3].paraAvaliar, isNull);
    expect(itens.map((i) => i.guardado), everyElement(isNull));
  });

  group('de um treino antigo', () {
    List<LanceParaRever> antigo(
      ArvoreDoRepertorio arvore,
      List<(String, String?)> erros,
    ) => lancesParaRever(
      TreinoAntigo(
        TreinoGuardado(
          id: 1,
          tipo: TipoDeTreino.repertorioInteiro,
          comeco: const [],
          desde: null,
          primeiraRespostaEm: DateTime(2026, 12, 23, 21, 10),
          numeros: const NumerosDoFim(
            certos: 0,
            errados: 1,
            comDica: 0,
            viuAResposta: 0,
            total: 1,
            linhas: 1,
          ),
        ),
        CorDoRepertorio.pretas,
        [
          for (final (san, jogou) in erros)
            RespostaGuardada(
              lanceId: id(san, arvore),
              resultado: ResultadoDoLance.errado,
              jogadoNoLugar: jogou,
            ),
        ],
      ),
      arvore,
    );

    test('o texto que não se lê aparece, mas não vira lance', () {
      final [c6, d5] = antigo(arvore, [('c6', 'Qh4'), ('d5', null)]);
      expect(c6.jogado, '1… Qh4');
      expect(c6.daPessoa, isNull);
      expect(c6.paraAvaliar, isNull);
      expect((d5.jogado, d5.daPessoa), (null, null));
    });

    test('roque e promoção: o lance como o app grava', () {
      final comRoque = arvoreDasLinhas(const [
        'e4 e5 Nf3 Nc6 Bc4 Bc5 O-O Nf6 d3 d6',
        'a4 b5 axb5 a6 bxa6 c5 a7 h6 axb8=Q Rxb8',
      ]);
      final [roque] = antigo(comRoque, [('d6', 'O-O')]);
      expect(roque.daPessoa?.uci, 'e8g8');
      expect(roque.jogado, '5… O-O');

      // Brancas: a pergunta é a do 5. axb8=Q; a pessoa pôs um cavalo.
      final promocao = lanceDaMontagem(
        antigo(comRoque, [('axb8=Q', 'axb8=N')]).single.origem,
        Move.parse('a7b8n')!,
      )!;
      final [item] = antigo(comRoque, [('axb8=Q', 'axb8=N')]);
      expect(item.daPessoa, promocao);
      expect(item.jogado, '5. axb8=N');
    });

    test('já guardado: sai da árvore, e a montagem parte de depois dele', () {
      final c5 = linhaDaMontagem('e4 c5').last;
      expect(antigo(arvore, [('c6', 'c5')]).single.guardado, isNull);
      expect(antigo(arvore, [('c6', 'c5')]).single.paraMontar, isNull);
      final comC5 = arvore.comLances([c5]);
      final [item] = antigo(comC5, [('c6', 'c5')]);
      expect(item.guardado?.san, 'c5');
      expect([for (final l in item.paraMontar!.lances) l.san], ['e4', 'c5']);
      expect(item.repete, isFalse);
    });

    test(
      'lance que volta a uma posição de onde se chega à pergunta: repete',
      () {
        final volta = arvoreDasLinhas(const ['Nf3 Nf6 Ng1 e6 e4']);
        final [item] = antigo(volta, [('e6', 'Ng8')]);
        expect(item.repete, isTrue);
        expect(item.guardado, isNull);
      },
    );

    test('passo de plano: sem lance para avaliar; e a linha com espera não se '
        'monta', () {
      final plano = arvoreComPlanos(const [linhaComPlano]);
      final r = _rodada(plano, comeco: linhaDe(plano, linhaAntesDoPlano));
      _responder(r, 'c5a7', erros: ['c8g4']);
      final [ba7] = lancesParaRever(r, plano);
      expect(ba7.noPlano, isTrue);
      expect(ba7.jogado, endsWith('Bg4'));
      expect(ba7.paraAvaliar, isNull);
      expect(ba7.paraMontar, isNull);
    });
  });
}
