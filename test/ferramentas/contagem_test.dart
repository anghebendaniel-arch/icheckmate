// Leitura do PGN em fluxo e regras da contagem da base de lances (R09a).
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';

import '../../ferramentas/base_de_lances/arvore_de_contagem.dart';
import '../../ferramentas/base_de_lances/contagem.dart';
import '../../ferramentas/base_de_lances/leitor_de_partidas.dart';
import '../apoio/partidas_de_teste.dart';

const _pasta = 'test/amostras/base_de_lances';

ResultadoDaLeitura _lerArquivo(
  Contagem contagem,
  String nome, {
  int pedaco = 1 << 20,
}) {
  final arquivo = File('$_pasta/$nome').openSync();
  addTearDown(arquivo.closeSync);
  return contagem.lerTudo(arquivo, pedaco: pedaco);
}

/// "e4 e5" → partidas por faixa de cada caminho da árvore.
Map<String, List<int>> _caminhos(ArvoreDeContagem arvore) {
  final caminhos = <String, List<int>>{};
  void visitar(int no, String caminho) {
    caminhos[caminho] = [
      for (var f = 0; f < arvore.faixas; f++) arvore.contagem(no, f),
    ];
    for (var f = arvore.filho(no); f != 0; f = arvore.irmao(f)) {
      visitar(
        f,
        '$caminho ${arvore.vocabulario.texto(arvore.lance(f))}'.trim(),
      );
    }
  }

  visitar(0, '');
  return caminhos;
}

ContagemDasComuns _comuns({int porFaixa = 1000}) =>
    ContagemDasComuns(porFaixa: porFaixa, visitasAntesDoFilho: 0);

/// Guarda o que o leitor entrega, sem filtro nenhum.
class _Anotador implements OuvinteDePartidas {
  final vocabulario = Vocabulario();
  final partidas = <String>[];

  @override
  bool cabecalhosProntos(Cabecalhos cabecalhos) => true;

  @override
  bool partida(Uint16List lances, int quantos) {
    partidas.add(lances.take(quantos).map(vocabulario.texto).join(' '));
    return true;
  }
}

List<String> _lerTexto(String pgn) {
  final anotador = _Anotador();
  final bytes = Uint8List.fromList(pgn.codeUnits);
  LeitorDePartidas(anotador.vocabulario, anotador)
    ..ler(bytes, bytes.length)
    ..terminar();
  return anotador.partidas;
}

void main() {
  test('partidas comuns: quem conta, em que faixa, e por que o resto sai', () {
    final contagem = _comuns();
    final r = _lerArquivo(contagem, 'comuns.pgn');
    expect(r.lidas, 17);
    expect(r.contadas, [3, 2, 1, 2]);
    expect(r.descartes, {
      Descarte.rapidaDemais: 2,
      Descarte.correspondencia: 1,
      Descarte.bot: 1,
      Descarte.semRating: 2,
      Descarte.poucosLances: 2,
      Descarte.posicaoOuVariante: 1,
    });
    expect(r.parada, Parada.fim);
    final caminhos = _caminhos(contagem.arvore);
    expect(caminhos['e4 e5'], [2, 1, 0, 0]);
    // Os sinais saíram ("Nc6?!", "c5!?"), e as variantes não contaram.
    expect(caminhos['e4 e5 Nf3 Nc6'], [2, 1, 0, 0]);
    expect(caminhos['e4 c5 Nf3 d6'], [0, 1, 1, 0]);
    expect(caminhos.keys.where((c) => c.startsWith('e4 e5 f4')), isEmpty);
    // A última partida, sem linha em branco depois.
    expect(caminhos['d4 d5 c4 e6'], [0, 0, 0, 1]);
  });

  test('CRLF e pedaços de qualquer tamanho dão a mesma conta', () {
    expect(
      File('$_pasta/comuns_crlf.pgn').readAsStringSync(),
      contains('\r\n'),
    );
    for (final nome in ['comuns.pgn', 'comuns_crlf.pgn']) {
      for (final pedaco in [1, 7, 64]) {
        final inteiro = _comuns();
        final picado = _comuns();
        final a = _lerArquivo(inteiro, 'comuns.pgn');
        final b = _lerArquivo(picado, nome, pedaco: pedaco);
        expect(b.contadas, a.contadas, reason: '$nome em $pedaco');
        expect(b.descartes, a.descartes);
        expect(_caminhos(picado.arvore), _caminhos(inteiro.arvore));
      }
    }
  });

  test('transmissões: texto livre em várias linhas, variantes e filtros', () {
    for (final pedaco in [1, 1 << 20]) {
      final contagem = ContagemDosMestres();
      final r = _lerArquivo(contagem, 'transmissoes.pgn', pedaco: pedaco);
      expect(r.lidas, 10);
      expect(r.contadas, [3]);
      expect(r.descartes, {
        Descarte.posicaoOuVariante: 2,
        Descarte.ratingBaixo: 1,
        Descarte.semRating: 1,
        Descarte.poucosLances: 3,
      });
      final caminhos = _caminhos(contagem.arvore);
      const londres = 'd4 d5 Bf4 Nf6 Nf3 Bf5 e3 Nc6 Bd3 Bxd3 Qxd3 e6 O-O Bd6';
      expect(caminhos['$londres Bxd6 Qxd6'], [2]);
      expect(caminhos['d4 Nf6'], [1]);
      expect(caminhos.keys.where((c) => c.contains('Nf3 e6')), isEmpty);
    }
  });

  test('o leitor separa as partidas em casos de formato', () {
    expect(
      _lerTexto('[Event "a"]\n\n1.e4 e5 2.Nf3 *\n\n[Event "b"]\n\n1. d4 *'),
      ['e4 e5 Nf3', 'd4'],
    );
    // Sem resultado: acaba na linha em branco seguida de "[".
    expect(_lerTexto('[Event "a"]\n\n1. e4 e5\n\n[Event "b"]\n\n1. d4\n'), [
      'e4 e5',
      'd4',
    ]);
    // Resultado dentro de variante não acaba a partida.
    expect(_lerTexto('[Event "a"]\n\n1. e4 (1. d4 1-0) 1... e5 1-0'), [
      'e4 e5',
    ]);
    // Comentário antes do 1º lance e comentário de linha (;).
    expect(_lerTexto('[Event "a"]\n\n{ x }\n\n1. e4 ; e5 {\n1... c5 0-1\n'), [
      'e4 c5',
    ]);
    // Só cabeçalho.
    expect(_lerTexto('[Event "a"]\n\n\n[Event "b"]\n\n1. d4 *\n'), ['', 'd4']);
    // Só os 40 primeiros meios-lances.
    final longa = List.filled(30, 'Nf3 Nf6').join(' ');
    expect(_lerTexto('[Event "a"]\n\n$longa 1-0\n').single.split(' '), [
      for (var i = 0; i < 20; i++) ...['Nf3', 'Nf6'],
    ]);
  });

  test('limites do ritmo e das faixas', () {
    expect(segundosDoRitmo('180+0'), 180);
    expect(segundosDoRitmo('60+3'), 180);
    expect(segundosDoRitmo('-'), isNull);
    expect(segundosDoRitmo(''), isNull);
    expect(
      [
        for (final (a, b) in [
          (1399, 1399),
          (1399, 1400),
          (1400, 1400),
          (1699, 1700),
          (1700, 1700),
          (1999, 2000),
          (1950, 2050),
        ])
          FaixaDeRating.dosRatings(a, b).index,
      ],
      [0, 0, 1, 1, 2, 2, 3],
    );
  });

  group('parada', () {
    final pasta = Directory.systemTemp.createTempSync('base_de_lances_');
    tearDownAll(() => pasta.deleteSync(recursive: true));

    ResultadoDaLeitura ler(Contagem contagem, List<PartidaDeTeste> partidas) {
      final arquivo = File('${pasta.path}/partidas.pgn')
        ..writeAsStringSync(pgnDe(partidas));
      final aberto = arquivo.openSync();
      try {
        return contagem.lerTudo(aberto, pedaco: 512);
      } finally {
        aberto.closeSync();
      }
    }

    PartidaDeTeste de(int rating) =>
        (brancas: rating, pretas: rating, lances: ['e4', 'e5']);

    test('pela cota: na ordem do arquivo, e faixa cheia é ignorada', () {
      final r = ler(_comuns(porFaixa: 2), [
        for (final rating in [1000, 1000, 1000, 1500, 1500, 1800, 2100])
          de(rating),
        for (final rating in [1800, 2100]) de(rating),
        for (var i = 0; i < 50; i++) de(1500),
      ]);
      expect(r.parada, Parada.cota);
      expect(r.contadas, [2, 2, 2, 2]);
      expect(r.lidas, 9);
      expect(r.descartes, {Descarte.faixaCheia: 1});
    });

    test('no fim, com faixa que não encheu', () {
      final r = ler(_comuns(porFaixa: 2), [de(1000), de(1000), de(1500)]);
      expect(r.parada, Parada.fim);
      expect(r.contadas, [2, 1, 0, 0]);
    });

    test('pelo tempo, guardando o que já contou', () {
      var agora = Duration.zero;
      final contagem = ContagemDasComuns(
        porFaixa: 1000,
        limite: const Duration(minutes: 200),
        relogio: () => agora += const Duration(minutes: 90),
      );
      final r = ler(contagem, [for (var i = 0; i < 100; i++) de(1500)]);
      expect(r.parada, Parada.tempo);
      expect(r.contadas[1], inInclusiveRange(1, 99));
    });
  });

  test('a árvore gravada e lida é a mesma; cortada, falha', () {
    final pasta = Directory.systemTemp.createTempSync('base_de_lances_');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final contagem = _comuns();
    _lerArquivo(contagem, 'comuns.pgn');
    final caminho = '${pasta.path}/a.arvore';
    contagem.arvore.gravar(caminho);
    expect(
      _caminhos(ArvoreDeContagem.ler(caminho)),
      _caminhos(contagem.arvore),
    );
    final bytes = File(caminho).readAsBytesSync();
    File(caminho).writeAsBytesSync(bytes.sublist(0, bytes.length - 1));
    expect(() => ArvoreDeContagem.ler(caminho), throwsFormatException);
  });
}
