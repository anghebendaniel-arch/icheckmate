// O ramo mais fraco de um treino (T19), o tamanho (T16) e a situação dos
// lances (T08): as regras, sem tela e sem banco.
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';
import 'package:icheckmate/dominio/ramo_mais_fraco.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/revisao_do_dia.dart';
import 'package:icheckmate/dominio/rodada_do_treino.dart';
import 'package:icheckmate/dominio/situacao_dos_lances.dart';
import 'package:icheckmate/dominio/tamanho_do_treino.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino.dart';

import '../apoio/caro_kann_do_treino.dart';

/// Os nomes das 4 defesas, como na base do Lichess.
final _base = BaseDeAberturas.deTsv([
  [
    "C20\tKing's Pawn Game\t1. e4 e5",
    'C50\tItalian Game: Classical Variation\t1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 '
        '4. c3',
    'C54\tItalian Game: Classical Variation, Giuoco Pianissimo\t1. e4 e5 '
        '2. Nf3 Nc6 3. Bc4 Bc5 4. c3 Nf6 5. d3',
    'B20\tSicilian Defense\t1. e4 c5',
    'B10\tCaro-Kann Defense\t1. e4 c6',
    'B12\tCaro-Kann Defense: Advance Variation\t1. e4 c6 2. d4 d5 3. e5',
    'B12\tCaro-Kann Defense: Advance Variation, Short Variation\t1. e4 c6 '
        '2. d4 d5 3. e5 Bf5 4. Nf3',
  ].join('\n'),
]);

void main() {
  final arvore = defesasDoTreino();

  /// O repertório inteiro, com erro nos [errados] ("3… Bf5").
  RodadaDoTreino treinar(Set<String> errados) {
    final r = RodadaDoTreino(
      SessaoDeTreino(arvore, CorDoRepertorio.pretas),
      tipo: TipoDeTreino.repertorioInteiro,
    );
    final sessao = r.sessao;
    while (sessao.vez is! FimDoTreino) {
      switch (sessao.vez) {
        case VezDoApp():
          sessao.jogarDoApp();
        case FimDaLinha():
          sessao.proximaLinha();
        case SuaVez():
          final lance = sessao.linha
              .lancesDaPosicao(arvore)
              .firstWhere(
                (l) => sessao.respostas.every((x) => x.lance.id != l.id),
              );
          if (errados.contains(
            lanceNumerado(sessao.linha.lances.length, lance.san),
          )) {
            sessao.dica();
          }
          r.responder(Move.parse(lance.uci)!);
        case FimDoTreino():
      }
    }
    return r;
  }

  RamoMaisFraco? ramoDe(Set<String> errados, [BaseDeAberturas? base]) =>
      RamoMaisFraco.de(treinar(errados).paraRever(arvore), base ?? _base);

  test('o grupo vai até a 1ª vírgula; vale o de mais lances', () {
    final ramo = ramoDe({'2… Nc6', '3… Bf5', '5… Nd7', '5… d6'})!;
    expect((ramo.nome, ramo.quantos), ('Advance Variation', 2));
  });

  test('empate: o que aparece primeiro na lista', () {
    final ramo = ramoDe({'4… Nf6', '5… d6', '3… Bf5', '5… Nd7'})!;
    expect((ramo.nome, ramo.quantos), ('Classical Variation', 2));
  });

  test('sem ramificação, a família; 1 lance só ou sem nome, nenhum', () {
    final ramo = ramoDe({'1… c5', '7… Be6', '3… Bf5'})!;
    expect((ramo.nome, ramo.quantos), ('Sicilian Defense', 2));
    expect(ramoDe({'1… c5', '3… Bf5'}), isNull);
    expect(ramoDe(const {}), isNull);
    // A Francesa não está nesta base.
    expect(ramoDe({'1… e6', '2… d5', '3… Nf6'}), isNull);
  });

  test('o treino pede todos os lances do ramo, da posição inicial, e conta '
      'como treino do ramo', () {
    final r = treinar({'3… Bf5', '5… Nd7'});
    final ramo = RamoMaisFraco.de(r.paraRever(arvore), _base)!;
    final treino = ramo.treinar(arvore, r, _base, anterior: r)!;
    expect(treino.tipo, TipoDeTreino.ramoMaisFraco);
    expect((treino.rotulo, treino.anterior), ('Advance Variation', r));
    expect(treino.comeco.naInicial, isTrue);
    expect(treino.sessao.total, 5);
    while (treino.sessao.vez is VezDoApp) {
      treino.sessao.jogarDoApp();
    }
    expect(
      textoDoCaminho(treino.sessao.linha.lances),
      '1. e4 c6 2. d4 d5 3. e5',
    );
    // Com tamanho, o resto fica para o "Continuar", do mesmo ramo.
    expect(ramo.treinar(arvore, r, _base, tamanho: 1)!.sessao.total, 5);
    // Os lances saíram do repertório.
    expect(ramo.treinar(arvoreDasLinhas(['d4 d5']), r, _base), isNull);
  });

  test('o nome pelas chaves é o mesmo que pelas posições', () {
    for (final posicao in arvore.posicoes) {
      final chaves = LinhaDoEstudo(arvore.caminhoMaisCurto(posicao)!)
          .chaves(arvore);
      expect(
        _base.daLinhaDeChaves(chaves),
        _base.daLinha(posicoesDasChaves(chaves)),
      );
    }
    expect(_base.daLinhaDeChaves(const []), isNull);
  });

  test('tamanho: 20, 50 e tudo; ausente ou desconhecido, 50', () {
    expect(
      [for (final t in TamanhoDoTreino.values) (t.texto, t.lances)],
      [('20', 20), ('50', 50), ('tudo', null)],
    );
    for (final t in TamanhoDoTreino.values) {
      expect(TamanhoDoTreino.doTexto(t.texto), t);
    }
    for (final outro in [null, 20, '', 'Tudo', '100']) {
      expect(TamanhoDoTreino.doTexto(outro), TamanhoDoTreino.cinquenta);
    }
  });

  test('situação: a rever é o que não foi certo; novo, o nunca '
      'respondido', () {
    final ids = [for (final l in arvore.lances) l.id];
    final situacao = SituacaoDosLances({
      ids[1]: const PrazoDoLance(0, 1),
      ids[3]: const PrazoDoLance.semDegrau(),
      ids[5]: const PrazoDoLance.semDegrau(),
      ids[7]: const PrazoDoLance.semDegrau(),
    });
    expect(situacao.aRever, {ids[3], ids[5], ids[7]});
    final novos = SessaoDeTreino(
      arvore,
      CorDoRepertorio.pretas,
      alvos: situacao.novos(arvore),
    );
    expect(novos.total, 22);
  });
}
