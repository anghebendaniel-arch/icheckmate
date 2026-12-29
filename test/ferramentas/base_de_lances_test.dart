// Da contagem ao arquivo da base de lances (R09a), conferido contra uma conta
// simples feita só com o dartchess.
import 'dart:io';
import 'dart:typed_data';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';

import '../../ferramentas/base_de_lances/arvore_de_contagem.dart';
import '../../ferramentas/base_de_lances/contagem.dart';
import '../../ferramentas/base_de_lances/escritor_da_base.dart';
import '../../ferramentas/base_de_lances/leitor_de_partidas.dart';
import '../../ferramentas/base_de_lances/listas.dart';
import '../../ferramentas/base_de_lances/montagem.dart';
import '../../ferramentas/base_de_lances/relatorio.dart';
import '../apoio/partidas_de_teste.dart';

const _pasta = 'test/amostras/base_de_lances';

ContagemDasComuns _contar(List<PartidaDeTeste> partidas, {int corte = 0}) {
  final contagem = ContagemDasComuns(
    porFaixa: 1000000,
    visitasAntesDoFilho: corte,
  );
  final bytes = Uint8List.fromList(pgnDe(partidas).codeUnits);
  LeitorDePartidas(contagem.arvore.vocabulario, contagem)
    ..ler(bytes, bytes.length)
    ..terminar();
  return contagem;
}

ArvoreDeContagem _mestres(List<PartidaDeTeste> partidas) {
  final arvore = ArvoreDeContagem(faixas: 1);
  for (final p in partidas) {
    final lances = [
      for (final l in p.lances.take(lancesPorPartida))
        arvore.vocabulario.numero(
          l
              .replaceAll(RegExp('[+#]'), '')
              .codeUnits
              .fold(0, (n, b) => n << 8 | b),
        ),
    ];
    arvore.somar(Uint16List.fromList(lances), lances.length, 0);
  }
  return arvore;
}

Montagem _montar(
  ArvoreDeContagem comuns, {
  ArvoreDeContagem? mestres,
  Set<String> doScid = const {},
  Set<String> doLichess = const {},
}) => Montagem(
  comuns: comuns,
  mestres: mestres ?? ArvoreDeContagem(faixas: 1),
  doScid: doScid,
  doLichess: doLichess,
);

Totais _totais(List<int> partidas, {int mestres = 0, int data = 20261226}) =>
    Totais(mes: '2026-11', data: data, partidas: partidas, mestres: mestres);

String _chave(String linha) => chaveDaPosicao(posicoesDaLinha(linha).last);

/// A conta simples: por posição, as partidas e os lances em cada faixa, e os
/// caminhos diferentes que chegam a ela.
class _ContaSimples {
  _ContaSimples(List<PartidaDeTeste> partidas) {
    for (final p in partidas) {
      final faixa = FaixaDeRating.dosRatings(p.brancas, p.pretas).index;
      Position posicao = Chess.initial;
      var caminho = '';
      _somar(chaveDaPosicao(posicao), faixa, caminho);
      for (final san in p.lances.take(lancesPorPartida)) {
        final antes = chaveDaPosicao(posicao);
        final feito = normalizarLance(posicao, posicao.parseSan(san)!)!;
        posicao = feito.destino;
        caminho = '$caminho $san'.trim();
        _somar(chaveDaPosicao(posicao), faixa, caminho);
        ((lances[antes] ??= {})[feito.uci] ??= List.filled(7, 0))[faixa]++;
      }
    }
  }

  final posicoes = <String, List<int>>{};
  final lances = <String, Map<String, List<int>>>{};
  final caminhos = <String, Set<String>>{};

  void _somar(String chave, int faixa, String caminho) {
    (posicoes[chave] ??= List.filled(7, 0))[faixa]++;
    (caminhos[chave] ??= {}).add(caminho);
  }
}

void main() {
  final partidas = partidasDeTeste(3000);
  final conta = _ContaSimples(partidas);
  final contagem = _contar(partidas);
  final totais = _totais(contagem.contadas);
  final montagem = _montar(contagem.arvore);

  List<int> partidasDe(Montagem m, String chave) {
    final i = m.posicoes.procurar(resumoDaChave(chave));
    return [for (var f = 0; f < 7; f++) i < 0 ? 0 : m.posicoes.partidas(i, f)];
  }

  test('sem o corte de memória, posição por posição, a conta é a mesma', () {
    expect(contagem.contadas.every((n) => n > 100), isTrue);
    expect(montagem.posicoes.quantas, conta.posicoes.length);
    // Todas entram com o corte no máximo e 5 partidas ou mais: os lances saem
    // de lá, antes do filtro de 1%.
    final escolhidas = {
      for (final p in montagem.escolher(totais, corteDaCompleta)) p.resumo64: p,
    };
    var comLances = 0;
    for (final MapEntry(key: chave, value: esperado)
        in conta.posicoes.entries) {
      expect(partidasDe(montagem, chave), esperado, reason: chave);
      final escolhida = escolhidas[resumoDaChave(chave)];
      expect(escolhida != null, esperado.any((n) => n >= 5), reason: chave);
      if (escolhida == null) continue;
      comLances++;
      expect(
        escolhida.lances.map(
          (codigo, n) => MapEntry(FormatoDaBase.lanceDoCodigo(codigo), n),
        ),
        conta.lances[chave] ?? <String, List<int>>{},
        reason: chave,
      );
    }
    expect(comLances, greaterThan(100));
  });

  test('com o corte de memória, um nó na profundidade d perde até 2 × d', () {
    final cortada = _contar(partidas, corte: 2);
    expect(cortada.arvore.nos, lessThan(contagem.arvore.nos ~/ 2));
    final m = _montar(cortada.arvore);
    expect(cortada.contadas, contagem.contadas); // na raiz nada se perde
    var perdaTotal = 0;
    for (final MapEntry(key: chave, value: exato) in conta.posicoes.entries) {
      final achado = partidasDe(m, chave);
      var perda = 0;
      for (var f = 0; f < 7; f++) {
        expect(achado[f], lessThanOrEqualTo(exato[f]), reason: chave);
        perda += exato[f] - achado[f];
      }
      final limite = conta.caminhos[chave]!.fold(
        0,
        (soma, c) => soma + (c.isEmpty ? 0 : 2 * c.split(' ').length),
      );
      expect(perda, lessThanOrEqualTo(limite), reason: chave);
      perdaTotal += perda;
    }
    expect(perdaTotal, greaterThan(0));
  });

  test('no arquivo: transposição, roque, en passant e promoção', () {
    final base = BaseDeLances.abrir(
      escreverBase(
        montagem.escolher(totais, corteDaCompleta),
        totais,
        corteDaCompleta,
      ),
    );
    int soma(String linha) =>
        base.daChave(_chave(linha))!.partidasPorFaixa.fold(0, (a, b) => a + b);
    Set<String> ucis(String linha) =>
        base.daChave(_chave(linha))!.lances.map((l) => l.uci).toSet();

    // Os dois caminhos da Italiana e a contagem direta das partidas.
    const italiana = 'e4 e5 Nf3 Nc6 Bc4 Bc5';
    expect(ucis(italiana), contains('e1g1'));
    expect(
      soma('$italiana O-O Nf6'),
      conta.posicoes[_chave('Nf3 Nc6 e4 e5 Bc4 Nf6 O-O Bc5')]!.fold<int>(
        0,
        (a, b) => a + b,
      ),
    );
    expect(ucis('$italiana O-O Nf6 d3'), contains('e8g8'));
    const londres = 'd4 d5 Bf4 Nc6 Nc3 Bf5 Qd2 Qd7';
    expect(ucis(londres), contains('e1c1'));
    expect(ucis('$londres O-O-O'), contains('e8c8'));
    expect(ucis('e4 Nf6 e5 d5'), contains('e5d6'));
    expect(ucis('e4 a6 e5 f5'), contains('e5f6'));
    expect(
      ucis('a4 b5 axb5 a6 bxa6 Bb7 axb7 Nc6'),
      containsAll(['b7a8q', 'b7a8n']),
    );
    expect(base.posicoes, base.todas.length);
    expect(base.lances, base.todas.fold(0, (n, p) => n + p.lances.length));
  });

  test('a mesma entrada dá os mesmos bytes, fora a data', () {
    Uint8List gerar(int data) {
      final c = _contar(partidas, corte: 2);
      final t = _totais(c.contadas, data: data);
      return escreverBase(_montar(c.arvore).escolher(t, 1000), t, 1000);
    }

    final primeira = gerar(20261226);
    expect(gerar(20261226), primeira);
    final outroDia = gerar(20270101);
    expect(outroDia.length, primeira.length);
    expect([
      for (var i = 0; i < primeira.length; i++)
        if (primeira[i] != outroDia[i]) i,
    ], everyElement(inInclusiveRange(32, 35)));
  });

  test('o corte feito a partir da completa é igual ao gerado direto', () {
    final mestres = _mestres(partidasDeTeste(200, semente: 2));
    final chaves = chavesDasLinhas([
      ...linhasDoScid(File('$_pasta/lista_scid.eco').readAsStringSync()),
    ]);
    final m = _montar(contagem.arvore, mestres: mestres, doScid: chaves);
    final t = _totais(contagem.contadas, mestres: 200 * corteDosMestres * 3);
    final completa = escreverBase(
      m.escolher(t, corteDaCompleta),
      t,
      corteDaCompleta,
    );
    final base = BaseDeLances.abrir(completa);
    final tamanhos = {completa.length};
    for (final corte in [5, 20, 60]) {
      final direto = escreverBase(m.escolher(t, corte), t, corte);
      expect(cortarBase(base, corte), direto, reason: 'corte $corte');
      expect(BaseDeLances.abrir(direto).corte, corte);
      tamanhos.add(direto.length);
    }
    expect(tamanhos.length, greaterThan(2)); // os cortes mudam a base
    expect(
      () => cortarBase(BaseDeLances.abrir(cortarBase(base, 20)), 60),
      throwsA(isA<ErroDaBase>()),
    );
  });

  test('dois resumos de 64 bits com os mesmos 48 de cima: falha', () {
    PosicaoParaGravar com(int resumo) => PosicaoParaGravar(
      resumo64: resumo,
      partidas: [9, 0, 0, 0, 0, 0, 0],
      mestres: 0,
      marcas: 0,
    );
    final posicoes = PosicoesContadas();
    // Na contagem elas não se misturam: a junção é pelos 64 bits.
    expect(posicoes.indice(0x123456789abc0001), 0);
    expect(posicoes.indice(0x123456789abc0002), 1);
    expect(posicoes.indice(0x123456789abc0001), 0);
    final t = _totais([9, 0, 0, 0, 0, 0, 0]);
    expect(
      () => escreverBase(
        [com(0x123456789abc0001), com(5 << 16), com(0x123456789abc0002)],
        t,
        10,
      ),
      throwsA(
        isA<ErroDaBase>().having(
          (e) => e.mensagem,
          'mensagem',
          contains('mesmo resumo de 48 bits'),
        ),
      ),
    );
    expect(
      escreverBase([com(0x123456789abc0001), com(0x123456789abd0001)], t, 10),
      isNotEmpty,
    );
  });

  test('lance recusado: o ramo sai, e mais de 0,1% das partidas falha', () {
    PartidaDeTeste jogo(String lances) =>
        (brancas: 1500, pretas: 1500, lances: lances.split(' '));
    Montagem com(int boas) => _montar(
      _contar([
        for (var i = 0; i < boas; i++) jogo('e4 e5 Nf3'),
        jogo('e4 e5 Ke3 d5 d4'),
      ]).arvore,
    );
    final m = com(999)..conferirRecusados(); // 1 em 1.000: no limite
    expect(m.recusadasNasComuns, 1);
    expect(m.exemplosRecusados, ['e4 e5 Ke3']);
    expect(m.posicoes.quantas, 4);
    final escolhidas = m.escolher(
      _totais([0, 0, 1000, 0, 0, 0, 0]),
      corteDaCompleta,
    );
    final depoisDeE5 = escolhidas.singleWhere(
      (p) => p.resumo64 == resumoDaChave(_chave('e4 e5')),
    );
    expect(depoisDeE5.partidas[2], 1000);
    expect(depoisDeE5.lances.values.single[2], 999);
    final inicial = escolhidas.singleWhere(
      (p) => p.resumo64 == resumoDaChave(chaveInicial),
    );
    expect(inicial.lances, hasLength(1)); // nada do ramo cai na inicial
    expect(com(998).conferirRecusados, throwsA(isA<ErroDaBase>()));
  });

  test('o que entra: corte com 5 partidas, mestres, listas e lances de 1%', () {
    final t = _totais([1000, 0, 0, 0, 0, 0, 1000], mestres: 120000);
    bool entra(int n, {int mestres = 0, bool lista = false, int corte = 100}) =>
        entraNaBase([0, 0, 0, 0, 0, 0, n], mestres, lista, t, corte);
    expect([entra(9), entra(10)], [false, true]);
    expect([entra(4, corte: 1000), entra(5, corte: 1000)], [false, true]);
    expect([entra(0, mestres: 1), entra(0, mestres: 2)], [false, true]);
    expect([entra(0), entra(0, lista: true)], [false, true]);

    int lance(String uci) => FormatoDaBase.codigoDoLance(uci);
    final base = BaseDeLances.abrir(
      escreverBase(
        [
          PosicaoParaGravar(
            resumo64: resumoDaChave(chaveInicial),
            partidas: [1000, 0, 0, 0, 0, 0, 100],
            mestres: 0,
            marcas: 0,
            lances: {
              lance('e2e4'): [10, 0, 0, 0, 0, 0, 0],
              lance('d2d4'): [9, 0, 0, 0, 0, 0, 1], // 0,9% e 1 partida só
              lance('c2c4'): [0, 0, 0, 0, 0, 0, 2],
            },
          ),
        ],
        t,
        100,
      ),
    );
    expect(
      {
        for (final l in base.daChave(chaveInicial)!.lances)
          l.uci: l.partidasPorFaixa,
      },
      {
        'e2e4': [10, 0, 0, 0, 0, 0, 0],
        'c2c4': [0, 0, 0, 0, 0, 0, 2],
      },
    );
  });

  test('as listas: entrada em duas linhas, comentário e as marcas', () {
    final scid = linhasDoScid(
      File('$_pasta/lista_scid.eco').readAsStringSync(),
    );
    expect(scid.map((l) => l.split(RegExp(r'\s+')).join(' ')), [
      'd4',
      'd4 d5 Bf4 Nf6 Nf3 Bf5 e3',
      'e4',
    ]);
    final doScid = chavesDasLinhas(scid);
    final doLichess = chavesDasLinhas(
      linhasDoLichess(File('$_pasta/lista_lichess.tsv').readAsStringSync()),
    );
    expect(doScid, hasLength(9)); // a inicial, 7 da Londres e 1. e4
    expect(doLichess, hasLength(5));
    expect(() => linhasDoScid('A00 "x" 1.e4'), throwsFormatException);

    final m = _montar(
      ArvoreDeContagem(faixas: 7),
      doScid: doScid,
      doLichess: doLichess,
    );
    final t = _totais([0, 0, 0, 0, 0, 0, 0]);
    final base = BaseDeLances.abrir(escreverBase(m.escolher(t, 10), t, 10));
    (bool, bool) marcas(String linha) {
      final p = base.daChave(_chave(linha))!;
      return (p.naListaDoScid, p.naListaDoLichess);
    }

    expect(marcas('d4 d5'), (true, true));
    expect(marcas('d4 d5 Bf4'), (true, false));
    expect(marcas('e4 c5'), (false, true));
  });

  test('as listas do app e o relatório', () {
    final doLichess = chavesDasLinhas([
      for (final letra in ['a', 'b', 'c', 'd', 'e'])
        ...linhasDoLichess(
          File('assets/aberturas/$letra.tsv').readAsStringSync(),
        ),
    ]);
    expect(doLichess, hasLength(posicoesDoLichess));

    final m = _montar(contagem.arvore, doLichess: doLichess);
    final completa = escreverBase(
      m.escolher(totais, corteDaCompleta),
      totais,
      corteDaCompleta,
    );
    ResultadoDaLeitura leitura(List<int> contadas) => ResultadoDaLeitura.deJson(
      ResultadoDaLeitura(
        lidas: 1500,
        contadas: contadas,
        descartes: {Descarte.bot: 7},
        parada: Parada.tempo,
        nos: 1234567,
        milissegundos: 61000,
        picoDeMemoria: 1500000,
      ).paraJson(),
    );
    final texto = escreverRelatorio(
      completa: completa,
      doApp: cortarBase(BaseDeLances.abrir(completa), 50),
      dados: DadosDoRelatorio(
        comuns: leitura(contagem.contadas),
        mestres: leitura([0]),
        porFaixa: 5000,
        posicoesVistas: m.posicoes.quantas,
        recusadasNasComuns: 0,
        recusadasNosMestres: 0,
        exemplosRecusados: const [],
        segundosDaMontagem: 5,
        picoDaMontagem: 1500000,
      ),
    );
    expect(texto, contains('parou pelo limite de tempo, depois de 1 min 1 s.'));
    for (final faixa in [
      'abaixo de 1200',
      '1200 a 1399',
      '1400 a 1599',
      '1600 a 1799',
      '1800 a 1999',
      '2000 a 2199',
      '2200 ou mais',
    ]) {
      expect(texto, contains('| Contadas, $faixa |'));
    }
    for (final corte in ['30.000', '40.000', '50.000', '100.000']) {
      expect(texto, contains('| (só o tamanho) | $corte |'));
    }
    expect(texto, isNot(contains('A base do app passou')));
    expect(texto, contains('| Fora: com BOT | 7 | 7 |'));
    expect(texto, contains('| Nós | 1.234.567 |'));
    expect(texto, contains('não encheu'));
    expect(texto, contains('devia acabar em 14')); // sem a lista do Scid
    expect(texto, contains('| Lichess | 7.983 | 7.983 | ok |'));
    expect(texto, contains('| Scid | 0 | 12.324 | **diferente** |'));
    expect(texto, contains('### Depois de d4 d5 Bf4'));
  });
}
