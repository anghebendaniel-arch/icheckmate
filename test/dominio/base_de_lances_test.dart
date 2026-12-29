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
  List<int> partidas = const [0, 0, 0, 0, 0, 0, 0],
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
        partidas: const [1000, 2000, 3000, 4000, 5000, 6000, 7000],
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
          partidas: [0, 1000, 200, 0, 0, 0, 4],
          mestres: 70000,
          lichess: true,
          lances: {
            'e2e4': [0, 500, 50, 0, 0, 0, 2],
            'd2d4': [0, 300, 70, 0, 0, 0, 2],
            'g1f3': [0, 0, 50, 0, 0, 0, 0],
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
      5000,
      6000,
      7000,
    ]);
    final p = base.daChave(chaveInicial)!;
    expect(p.partidas(FaixaDeRating.de1200a1399), 1000);
    expect(p.partidasDeMestres, 70000);
    expect([p.naListaDoLichess, p.naListaDoScid], [true, false]);
    expect(p.lancesDaFaixa(FaixaDeRating.de1200a1399), [
      (uci: 'e2e4', partidas: 500, parte: 0.5),
      (uci: 'd2d4', partidas: 300, parte: 0.3),
    ]);
    // Empate (e4 e Nf3 com 50): ordem do UCI.
    expect(p.lancesDaFaixa(FaixaDeRating.de1400a1599).map((l) => l.uci), [
      'd2d4',
      'e2e4',
      'g1f3',
    ]);
    expect(p.lancesDaFaixa(FaixaDeRating.de2200).map((l) => l.partidas), [
      2,
      2,
    ]);
    expect(p.lancesDaFaixa(FaixaDeRating.de1800a1999), isEmpty);
    expect(base.daChave(_chaves('e4').last), isNull);
  });

  test('uma faixa só ou as sete: lidas iguais, e só o que existe ocupa '
      'espaço', () {
    List<int> so(int faixa, int n) => [
      for (var f = 0; f < 7; f++) f == faixa ? n : 0,
    ];
    int tamanho(List<int> partidas) => _base([
      _posicao(chaveInicial, partidas: partidas, lances: {'e2e4': partidas}),
    ]).length;
    // Cabeçalho, 1 bloco no índice, resumo, tamanho e marcas; e, no lance, o
    // código e as faixas.
    const semContagens = 84 + 10 + 6 + 1 + 2 + 3;
    for (var f = 0; f < 7; f++) {
      expect(tamanho(so(f, 100)), semContagens + 2, reason: 'faixa $f');
    }
    const todas = [100, 101, 102, 103, 104, 105, 106];
    expect(tamanho(todas), semContagens + 14);

    // Misturadas no mesmo bloco, com e sem mestres.
    final chaves = [for (var i = 0; i < 16; i++) 'chave $i'];
    List<int> de(int i) => i % 8 == 7 ? todas : so(i % 8, 300 + i);
    final base = BaseDeLances.abrir(
      _base([
        for (final (i, chave) in chaves.indexed)
          _posicao(
            chave,
            partidas: de(i),
            mestres: i,
            scid: i.isOdd,
            lances: {'e2e4': de(i), 'a7a8q': todas},
          ),
      ]),
    );
    for (final (i, chave) in chaves.indexed) {
      final p = base.daChave(chave)!;
      expect(p.partidasPorFaixa, de(i));
      expect([p.partidasDeMestres, p.naListaDoScid], [i, i.isOdd]);
      expect(
        {for (final l in p.lances) l.uci: l.partidasPorFaixa},
        {'e2e4': de(i), 'a7a8q': todas},
      );
    }
  });

  test(
    'as sete faixas: as bordas pela média, e as pontas nas duas escalas',
    () {
      FaixaDeRating media(int brancas, int pretas) =>
          FaixaDeRating.dosRatings(brancas, pretas);
      expect(media(0, 0), FaixaDeRating.ate1199);
      expect(media(1199, 1200), FaixaDeRating.ate1199); // 1199,5
      expect(media(1200, 1200), FaixaDeRating.de1200a1399);
      expect(media(1399, 1400), FaixaDeRating.de1200a1399);
      expect(media(1300, 1500), FaixaDeRating.de1400a1599);
      expect(media(1599, 1599), FaixaDeRating.de1400a1599);
      expect(media(1600, 1600), FaixaDeRating.de1600a1799);
      expect(media(1800, 1800), FaixaDeRating.de1800a1999);
      expect(media(2000, 2000), FaixaDeRating.de2000a2199);
      expect(media(2199, 2200), FaixaDeRating.de2000a2199); // 2199,5
      expect(media(2200, 2200), FaixaDeRating.de2200);
      expect(media(3000, 3000), FaixaDeRating.de2200);
      expect(
        [for (final f in FaixaDeRating.values) (f.noChessCom, f.noLichess)],
        const [
          ((de: null, ate: 700), (de: null, ate: 1200)),
          ((de: 700, ate: 1000), (de: 1200, ate: 1400)),
          ((de: 1000, ate: 1300), (de: 1400, ate: 1600)),
          ((de: 1300, ate: 1600), (de: 1600, ate: 1800)),
          ((de: 1600, ate: 1900), (de: 1800, ate: 2000)),
          ((de: 1900, ate: 2200), (de: 2000, ate: 2200)),
          ((de: 2200, ate: null), (de: 2200, ate: null)),
        ],
      );
    },
  );

  test('acha todas as posições de uma base com vários blocos', () {
    final chaves = [for (var i = 0; i < 1000; i++) 'chave $i'];
    final base = BaseDeLances.abrir(
      _base([
        for (final (i, chave) in chaves.indexed)
          _posicao(chave, partidas: [i + 1, 0, 0, 0, 0, 0, 300 * i]),
      ]),
    );
    for (final (i, chave) in chaves.indexed) {
      expect(base.daChave(chave)?.partidasPorFaixa, [
        i + 1,
        ...[0, 0, 0, 0, 0],
        300 * i,
      ]);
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
    for (final tamanho in [0, 7, 20, 83, bytes.length - 1]) {
      expect(
        () => BaseDeLances.abrir(Uint8List.sublistView(bytes, 0, tamanho)),
        throwsFormatException,
        reason: '$tamanho bytes',
      );
    }
    for (final versao in [1, 3]) {
      expect(
        () => BaseDeLances.abrir(mudando(8, versao)),
        throwsFormatException,
      );
    }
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
