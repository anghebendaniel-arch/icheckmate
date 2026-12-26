// Leitor da base de lances e regra da teoria (R09a). As bases são escritas
// pela própria ferramenta.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';

import '../../ferramentas/base_de_lances/escritor_da_base.dart';

List<String> _chaves(String linha) =>
    posicoesDaLinha(linha).map(chaveDaPosicao).toList();

PosicaoParaGravar _posicao(
  String chave, {
  List<int> partidas = const [0, 0, 0, 0],
  int mestres = 0,
  bool scid = false,
  bool lichess = false,
  Map<String, List<int>> lances = const {},
}) => PosicaoParaGravar(
  resumo64: resumoDaChave(chave),
  partidas: partidas,
  mestres: mestres,
  marcas:
      (scid ? FormatoDaBase.marcaDoScid : 0) |
      (lichess ? FormatoDaBase.marcaDoLichess : 0),
  lances: {
    for (final MapEntry(key: uci, value: n) in lances.entries)
      FormatoDaBase.codigoDoLance(uci): n,
  },
);

Uint8List _base(List<PosicaoParaGravar> posicoes, {int mestres = 280000}) =>
    escreverBase(
      posicoes,
      Totais(
        mes: '2026-11',
        data: 20261226,
        partidas: const [1000, 2000, 3000, 4000],
        mestres: mestres,
      ),
      100000,
    );

void main() {
  test('o cabeçalho e uma posição, com os lances da faixa em ordem', () {
    final base = BaseDeLances.abrir(
      _base([
        _posicao(
          chaveInicial,
          partidas: [1000, 200, 0, 4],
          mestres: 70000,
          lichess: true,
          lances: {
            'e2e4': [500, 50, 0, 2],
            'd2d4': [300, 70, 0, 2],
            'g1f3': [0, 50, 0, 0],
          },
        ),
      ]),
    );
    expect(base.mes, '2026-11');
    expect(base.data, 20261226);
    expect(base.corte, 100000);
    expect(base.partidasDeMestres, 280000);
    expect(FaixaDeRating.values.map(base.partidasDaFaixa), [
      1000,
      2000,
      3000,
      4000,
    ]);
    final p = base.daChave(chaveInicial)!;
    expect(p.partidas(FaixaDeRating.ate1399), 1000);
    expect(p.partidasDeMestres, 70000);
    expect([p.naListaDoLichess, p.naListaDoScid], [true, false]);
    expect(p.lancesDaFaixa(FaixaDeRating.ate1399), [
      (uci: 'e2e4', partidas: 500, parte: 0.5),
      (uci: 'd2d4', partidas: 300, parte: 0.3),
    ]);
    // Empate (e4 e Nf3 com 50): ordem do UCI.
    expect(p.lancesDaFaixa(FaixaDeRating.de1400a1699).map((l) => l.uci), [
      'd2d4',
      'e2e4',
      'g1f3',
    ]);
    expect(p.lancesDaFaixa(FaixaDeRating.de1700a1999), isEmpty);
    expect(base.daChave(_chaves('e4').last), isNull);
  });

  test('acha todas as posições de uma base com vários blocos', () {
    final chaves = [for (var i = 0; i < 1000; i++) 'chave $i'];
    final base = BaseDeLances.abrir(
      _base([
        for (final (i, chave) in chaves.indexed)
          _posicao(chave, partidas: [i + 1, 0, 0, 300 * i]),
      ]),
    );
    for (final (i, chave) in chaves.indexed) {
      expect(base.daChave(chave)?.partidasPorFaixa, [i + 1, 0, 0, 300 * i]);
    }
    for (var i = 0; i < 1000; i++) {
      expect(base.daChave('outra $i'), isNull);
    }
    expect(BaseDeLances.abrir(_base([])).daChave('chave 1'), isNull);
  });

  test('arquivo cortado, de outra versão ou que não é a base', () {
    final bytes = _base([_posicao(chaveInicial, mestres: 1)]);
    Uint8List mudando(int onde, int valor) =>
        Uint8List.fromList(bytes)..[onde] = valor;
    expect(BaseDeLances.abrir(bytes).posicoes, 1);
    for (final tamanho in [0, 7, 20, bytes.length - 1]) {
      expect(
        () => BaseDeLances.abrir(Uint8List.sublistView(bytes, 0, tamanho)),
        throwsFormatException,
        reason: '$tamanho bytes',
      );
    }
    expect(() => BaseDeLances.abrir(mudando(8, 2)), throwsFormatException);
    expect(() => BaseDeLances.abrir(mudando(0, 0)), throwsFormatException);
    expect(() => BaseDeLances.abrir(mudando(36, 0)), throwsFormatException);
    expect(() => BaseDeLances.abrir(mudando(24, 9)), throwsFormatException);
  });

  test('código do lance: ida e volta, com promoção', () {
    for (final uci in ['e2e4', 'e1g1', 'h8a1', 'b7a8q', 'g2h1n', 'a7a8r']) {
      expect(
        FormatoDaBase.lanceDoCodigo(FormatoDaBase.codigoDoLance(uci)),
        uci,
      );
    }
  });

  group('teoria', () {
    const linha = 'd4 d5 Bf4 Nf6';
    final chaves = _chaves(linha);

    /// Uma base em que só as posições [teoria] (índices da linha) contam.
    BaseDeLances com(Set<int> teoria) => BaseDeLances.abrir(
      _base([
        for (var i = 1; i < chaves.length; i++)
          _posicao(chaves[i], scid: teoria.contains(i), lichess: true),
      ]),
    );

    test('a regra: lista do Scid ou 1 em 28.000 de mestres', () {
      final base = BaseDeLances.abrir(
        _base([
          _posicao(chaves[1], mestres: 10),
          _posicao(chaves[2], mestres: 9),
          _posicao(chaves[3], scid: true),
          _posicao(chaves[4], lichess: true),
        ]),
      );
      expect(chaves.map(base.ehTeoria), [true, true, false, true, false]);
      expect(base.ehTeoria('fora da base'), isFalse);
    });

    test('para no primeiro lance fora, de qualquer lado, e não volta', () {
      expect(com({1, 2, 3, 4}).lancesDeTeoria(chaves), 4);
      expect(com({1, 3, 4}).lancesDeTeoria(chaves), 1); // saíram as pretas
      expect(com({1, 2, 4}).lancesDeTeoria(chaves), 2); // saíram as brancas
      expect(com({2, 3, 4}).lancesDeTeoria(chaves), 0);
      expect(com({1}).lancesDeTeoria([chaveInicial]), 0);
      expect(com({1}).lancesDeTeoria([]), 0);
    });
  });
}
