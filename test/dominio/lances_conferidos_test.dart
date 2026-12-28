// O que já foi conferido (E06): o JSON e o que a tela mostra com a árvore de
// agora.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/lances_a_conferir.dart';
import 'package:icheckmate/dominio/lances_conferidos.dart';
import 'package:icheckmate/dominio/regua_da_perda.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/saida_do_motor.dart';

import '../apoio/arvore_de_teste.dart';
import '../apoio/caro_kann_do_treino.dart';

final ChaveDoLance _c6 = (origem: chaveDepoisDe('e4'), uci: 'c7c6');
final ChaveDoLance _d5 = (origem: chaveDepoisDe('e4 c6 d4'), uci: 'd7d5');

PerdaDoLance _perda(int antes, int depois, String linha) => PerdaDoLance(
  antes: Avaliacao.centipeoes(antes),
  depois: Avaliacao.centipeoes(depois),
  linha: linha.split(' '),
);

RetratoDaConferencia _retrato(LancesConferidos conferidos, String linha) =>
    RetratoDaConferencia(
      arvoreDasLinhas([linha]),
      CorDoRepertorio.pretas,
      conferidos,
    );

void main() {
  test('ida e volta: os conferidos, as avaliações, a linha, os mantidos e o '
      'fim', () {
    final antes = LancesConferidos()
      ..marcar(_c6, _perda(20, 170, 'e7e5 g1f3'))
      ..marcar(
        _d5,
        PerdaDoLance(
          antes: const Avaliacao.centipeoes(40),
          depois: const Avaliacao.mate(3),
          linha: ['g7g6'],
        ),
      )
      ..manter(_d5)
      ..terminouEm = DateTime(2026, 12, 26, 11, 52);
    final depois = LancesConferidos.doJson(antes.paraJson());
    expect(depois.paraJson(), antes.paraJson());
    expect(depois.perdaDe(_c6)!.antes, const Avaliacao.centipeoes(20));
    expect(depois.perdaDe(_c6)!.linha, ['e7e5', 'g1f3']);
    expect(depois.perdaDe(_d5)!.depois, const Avaliacao.mate(3));
    expect(depois.foiMantido(_c6), isFalse);
    expect(depois.foiMantido(_d5), isTrue);
    expect(depois.terminouEm, DateTime(2026, 12, 26, 11, 52));
  });

  test('abaixo de 5 pontos, guarda só que foi conferido', () {
    final lances = LancesConferidos()
      ..marcar(_c6, _perda(20, 50, 'e7e5'))
      ..marcar(_d5, null);
    expect(lances.contem(_c6), isTrue);
    expect(lances.perdaDe(_c6), isNull);
    expect(lances.paraJson(), isNot(contains('cp')));
  });

  test('corrompido, vazio ou de outra versão: do zero', () {
    final certo = (LancesConferidos()..marcar(_c6, null)).paraJson();
    expect(LancesConferidos.doJson(certo).contem(_c6), isTrue);
    for (final texto in [
      '',
      '{"versao":1,"lances":[',
      '[]',
      'null',
      certo.replaceFirst('"versao":1', '"versao":2'),
      certo.replaceFirst('"versao":1,', ''),
    ]) {
      final lido = LancesConferidos.doJson(texto);
      expect(lido.contem(_c6), isFalse, reason: texto);
      expect(lido.terminouEm, isNull);
    }
  });

  test('item que não se entende é ignorado, e os outros ficam', () {
    Map<String, Object?> item(Object? antes, Object? linha, {String? de}) => {
      'de': de ?? _c6.origem,
      'uci': 'c7c6',
      'antes': antes,
      'depois': {'cp': 200},
      'linha': linha,
    };
    for (final ruim in <Object?>[
      7,
      null,
      {'de': 3, 'uci': 'c7c6'},
      {'uci': 'c7c6'},
      item({'peoes': 2}, 'e7e5'),
      item({'mate': 0}, 'e7e5'),
      item({'cp': '20'}, 'e7e5'),
      item({'cp': 20}, null),
      item({'cp': 20}, ''),
      item({'cp': 20}, 'e2e4'),
      item({'cp': 20}, 'e7e5', de: 'não é uma posição'),
    ]) {
      final lido = LancesConferidos.doJson(
        jsonEncode({
          'versao': 1,
          'terminou_em': 5,
          'lances': [
            ruim,
            {'de': _d5.origem, 'uci': 'd7d5'},
          ],
        }),
      );
      expect(lido.contem(_c6), isFalse, reason: '$ruim');
      expect(lido.contem(_d5), isTrue);
      expect(lido.terminouEm, isNull);
    }
  });

  test('o retrato: os grupos, o melhor lance numerado e os mantidos', () {
    final conferidos = LancesConferidos()
      ..marcar(_c6, _perda(20, 80, 'e7e5 g1f3 b8c6'))
      ..marcar(_d5, _perda(40, 260, 'g7g6'));
    var retrato = _retrato(conferidos, 'e4 c6 d4 d5 Nc3 dxe4');
    expect((retrato.total, retrato.conferidos), (3, 2));
    expect(retrato.faltam.single.numerado, '3… dxe4');
    // Do mais grave ao menos, não pela ordem da árvore.
    expect(
      [for (final l in retrato.perdem) l.lance.numerado],
      ['2… d5', '1… c6'],
    );
    expect(retrato.perdem.last.melhor.numerado, '1… e5');
    expect(retrato.perdem.last.melhor.continuacao, '2. Nf3 Nc6');
    expect(
      (retrato.perdem.last.naTela.antes, retrato.perdem.last.naTela.depois),
      (const Avaliacao.centipeoes(20), const Avaliacao.centipeoes(80)),
    );

    conferidos.manter(_d5);
    retrato = _retrato(conferidos, 'e4 c6 d4 d5');
    expect(retrato.mantidos.single.gravidade, Gravidade.erroGrave);
    expect(retrato.grupos[Gravidade.erroGrave], isEmpty);
    expect(retrato.perdem, hasLength(1));
    conferidos.desfazerManter(_d5);
    expect(_retrato(conferidos, 'e4 c6 d4 d5').perdem, hasLength(2));
  });

  test('o que saiu da árvore não conta nem aparece, mas continua no JSON e '
      'volta com o lance', () {
    final conferidos = LancesConferidos()
      ..marcar(_c6, null)
      ..marcar(_d5, _perda(40, 260, 'g7g6'));
    final sem = _retrato(conferidos, 'e4 c6');
    expect((sem.total, sem.conferidos, sem.perdem.length), (1, 1, 0));
    final relido = LancesConferidos.doJson(conferidos.paraJson());
    expect(_retrato(relido, 'e4 c6 d4 d5').perdem, hasLength(1));
  });
}
