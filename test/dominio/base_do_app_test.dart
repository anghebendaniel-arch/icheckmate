// A base de lances que vai no app (R09b): a teoria, a lista de aberturas e o
// tamanho das etapas, com os números da base de sete faixas (R12).
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/aberturas_para_montar.dart';
import 'package:icheckmate/dominio/arvore.dart' show chaveInicial;
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/comeco_da_montagem.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import '../../ferramentas/base_de_lances/relatorio.dart'
    show linhasDeConferencia;
import '../apoio/arvore_com_planos.dart';
import '../apoio/arvore_do_pgn.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/montagem_de_teste.dart';

void main() {
  final base = baseDeLancesDeVerdade();

  test('é a de novembro de 2026, no corte de 1 em 50.000', () {
    expect(base.corte, 50000);
    expect(base.posicoes, 202133);
    expect(base.lances, 883267);
    expect(base.mes, '2026-11');
  });

  test('as quatro linhas de conferência da teoria acabam no lance certo', () {
    expect([for (final (_, n) in linhasDeConferencia) n], [7, 8, 14, 15]);
    for (final (linha, n) in linhasDeConferencia) {
      final chaves = posicoesDaLinha(linha).map(chaveDaPosicao).toList();
      expect(base.lancesDeTeoria(chaves), n, reason: linha);
    }
  });

  // Folga de 2 lances: a base pode ser refeita com outro mês.
  const esperado = {
    'Caro-Kann Defense': [15, 30, 66],
    'London System': [10, 25, 44],
    'Italian Game': [15, 38, 74],
    "King's Indian Defense": [7, 26, 49],
  };
  for (final MapEntry(key: nome, value: tamanhos) in esperado.entries) {
    test('$nome, de 1400 a 1599: ${tamanhos.join(', ')} lances', () {
      final m = MontagemDeTeste(base, nome);
      for (final (i, etapa) in EtapaDaMontagem.values.indexed) {
        m.etapa = etapa;
        expect(m.uns, closeTo(tamanhos[i], 2), reason: etapa.name);
      }
    });
  }

  test('responder a Caro-Kann inteira dá o número prometido, sem deixar '
      'transposição para trás', () {
    final m = MontagemDeTeste(base, 'Caro-Kann Defense');
    for (final etapa in EtapaDaMontagem.values) {
      m.etapa = etapa;
      final total = m.uns;
      while (m.pergunta != null) {
        m.aceitar();
      }
      expect(m.montagem.guardados(m.arvore), total);
      expect(m.percurso.transposicoes, isEmpty);
    }
  });

  // R09c: os exemplos do plano da sprint, com a mesma folga.
  test('de 1. d4 Nf6 2. Bf4, de brancas: 13, 21 e 43 lances', () {
    final m = MontagemDeTeste.daLinha(
      base,
      'd4 Nf6 Bf4',
      CorDoRepertorio.brancas,
    );
    final comeco = m.montagem.comeco.chave;
    expect(m.montagem.consulta.lugar(comeco).partidas, closeTo(35909, 3000));
    for (final (i, etapa) in EtapaDaMontagem.values.indexed) {
      expect(
        m.montagem.faltam(m.arvore, etapa),
        closeTo(const [13, 21, 43][i], 2),
        reason: etapa.name,
      );
    }
  });

  test('continuar d4 Nf6 c4 g6 e d4 Nf6 Nf3 g6, de pretas: parte de 1. d4 Nf6 '
      'e faltam uns 9', () {
    final arvore = arvoreComPlanos(['d4 Nf6 c4 g6', 'd4 Nf6 Nf3 g6']);
    final comeco = ComecoDaMontagem(
      nome: 'Teste',
      cor: CorDoRepertorio.pretas,
      lances: deOndeContinuar(arvore, CorDoRepertorio.pretas),
      existente: (id: 1, arvore: arvore),
    );
    expect(comeco.numerada, '1. d4 Nf6');
    final m = MontagemDeTeste.de(base, comeco);
    final falta = m.montagem.oQueFalta(arvore)!;
    expect(falta.etapa, EtapaDaMontagem.primeira);
    expect(falta.lances, closeTo(9, 2));
    expect(falta.perguntas.map(m.montagem.rotuloDa), [
      '2… g6 3. Nc3', '2. Bf4', '2. Nc3', '2. e3', //
    ]);
    for (final (i, em100) in const [23, 22, 12, 8].indexed) {
      expect(falta.perguntas[i].chance * 100, closeTo(em100, 2));
    }
    expect(falta.seguintes, [
      EtapaDaMontagem.segunda,
      EtapaDaMontagem.terceira,
    ]);
  });

  test('os cursos prontos partem da abertura deles', () {
    for (final (curso, linha) in [
      ('caro-kann', '1. e4 c6'),
      ('london', '1. d4'),
    ]) {
      final pronto = arvoreDoPgn(
        lerPgn(File('assets/repertorios/$curso.pgn').readAsStringSync()),
      );
      final cor = curso == 'london'
          ? CorDoRepertorio.brancas
          : CorDoRepertorio.pretas;
      expect(
        ComecoDaMontagem(
          nome: curso,
          cor: cor,
          lances: deOndeContinuar(pronto, cor),
        ).numerada,
        linha,
      );
    }
  });

  group('a lista de aberturas', () {
    List<String> nomes(CorDoRepertorio cor, [String pesquisa = '']) => [
      for (final (grupo, aberturas) in aberturasNaLista(
        ConsultaDaBase(base, FaixaDeRating.de1400a1599),
        cor,
        pesquisa: pesquisa,
      )) ...[grupo.name, for (final a in aberturas) a.abertura.nome],
    ];

    test('27 linhas legais, que acabam no lance da pessoa e estão na base', () {
      expect(aberturasParaMontar, hasLength(27));
      for (final a in aberturasParaMontar) {
        expect(
          a.lances.length.isOdd,
          a.cor == CorDoRepertorio.brancas,
          reason: a.nome,
        );
        for (final faixa in FaixaDeRating.values) {
          expect(
            ConsultaDaBase(base, faixa).lugar(a.chave).partidas,
            greaterThan(partidasParaSeguir),
            reason: '${a.nome}, ${faixa.name}',
          );
        }
      }
      expect({for (final a in aberturasParaMontar) a.nome}, hasLength(27));
    });

    test('as seções de cada lado, da mais jogada para a menos', () {
      expect(nomes(CorDoRepertorio.brancas), [
        'comE4', 'Italian Game', 'Scotch Game', 'Ruy Lopez', 'Vienna Game', //
        "King's Gambit", 'Danish Gambit',
        'comD4', "Queen's Gambit", 'London System',
        'outras', 'English Opening',
      ]);
      final pretas = nomes(CorDoRepertorio.pretas);
      expect(pretas.first, 'contraE4');
      expect(pretas.sublist(1, 6), [
        "King's Pawn Game", 'Sicilian Defense', 'Scandinavian Defense', //
        'French Defense', 'Caro-Kann Defense',
      ]);
      expect(pretas[9], 'contraD4');
      expect(pretas[10], "Queen's Pawn Game");
    });

    test('a parte é a do último lance, na posição de antes dele', () {
      final caro = [
        for (final (_, lista) in aberturasNaLista(
          ConsultaDaBase(base, FaixaDeRating.de1400a1599),
          CorDoRepertorio.pretas,
        ))
          ...lista,
      ].singleWhere((a) => a.abertura.nome == 'Caro-Kann Defense');
      expect((caro.parte * 100).round(), 8);
      expect(caro.abertura.numerada, '1. e4 c6');
    });

    test('a pesquisa não liga para acento nem maiúscula', () {
      expect(nomes(CorDoRepertorio.pretas, ' grunfeld'), [
        'contraD4', 'Grünfeld Defense', //
      ]);
      expect(nomes(CorDoRepertorio.pretas, 'GRÜN'), hasLength(2));
      expect(nomes(CorDoRepertorio.brancas, 'gambit'), [
        'comE4', "King's Gambit", 'Danish Gambit', 'comD4', "Queen's Gambit", //
      ]);
      expect(nomes(CorDoRepertorio.brancas, 'xyz'), isEmpty);
    });
  });

  // As duas de cima não encheram na execução de 30/12: a leitura parou nos 300
  // minutos.
  test('cada uma das sete faixas tem partidas de sobra na posição inicial', () {
    for (final faixa in FaixaDeRating.values) {
      expect(
        ConsultaDaBase(base, faixa).lugar(chaveInicial).partidas,
        greaterThan(1000000),
        reason: faixa.name,
      );
    }
  });

  test('guardar um lance refaz a conta da etapa 3 em menos de 100 ms', () {
    final m = MontagemDeTeste(base, 'Italian Game')
      ..etapa = EtapaDaMontagem.terceira;
    // O mais lento de todos, o 1º fora: ele lê a base.
    var pior = 0;
    m.aceitar();
    while (m.pergunta != null) {
      final relogio = Stopwatch()..start();
      m
        ..aceitar()
        ..uns
        ..pergunta;
      pior = math.max(pior, relogio.elapsedMilliseconds);
    }
    expect(pior, lessThan(100));
  });
}
