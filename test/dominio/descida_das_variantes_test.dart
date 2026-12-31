// A profundidade das variantes de Aprender (R14b): até onde cada uma desce, por
// onde e de quem é a posição a que ela chega. Também com a base do app.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/aberturas_para_montar.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/conta_dos_niveis.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import '../apoio/lances_de_teste.dart';
import '../apoio/niveis_de_teste.dart';

const _bronze = NivelDaAbertura.bronze;
const _prata = NivelDaAbertura.prata;

/// As linhas até cada posição da variante [nome], sem a de partida.
List<String> _linhas(MapaDosNiveis mapa, NivelDaAbertura nivel, String nome) =>
    [
      for (final p
          in mapa.variantes[nivel]!
              .firstWhere((v) => v.nomeNaTela == nome)
              .posicoes)
        p.posicao.caminho.skip(2).map((l) => l.san).join(' '),
    ];

void main() {
  final aberturas = baseDeAberturasDeVerdade();

  group('numa base pequena, de 1. e4 c6 2. Nf3 d5 em diante', () {
    // 2. Nf3 tem todas as partidas: sem a descida, ela já iria até o fim. As
    // respostas raras (12%) são as que só entram descendo.
    const respostas = {
      'e4 c6': {'Nf3': 1000, 'a4': 30},
      'e4 c6 Nf3': {'d5': 1000},
      'e4 c6 Nf3 d5': {
        'a3': 95,
        'b3': 90,
        'c3': 88,
        'd3': 86,
        'g3': 84,
        'h3': 82,
        'a4': 80,
        'b4': 78,
        'c4': 76,
        'd4': 74,
        'h4': 72,
        'exd5': 125,
      },
      'e4 c6 Nf3 d5 exd5': {'cxd5': 100, 'Qxd5': 25},
      'e4 c6 Nf3 d5 exd5 cxd5': {'d4': 60, 'c4': 40},
      'e4 c6 Nf3 d5 exd5 cxd5 d4': {'Nc6': 60},
      'e4 c6 Nf3 d5 exd5 cxd5 d4 Nc6': {'c4': 60},
      'e4 c6 Nf3 d5 exd5 cxd5 d4 Nc6 c4': {'Nf6': 60},
      'e4 c6 Nf3 d5 exd5 cxd5 d4 Nc6 c4 Nf6': {'h3': 31, 'b3': 29},
      'e4 c6 Nf3 d5 exd5 cxd5 d4 Nc6 c4 Nf6 h3': {'e6': 60},
      'e4 c6 Nf3 d5 exd5 cxd5 c4': {'Nf6': 40},
      'e4 c6 Nf3 d5 exd5 Qxd5': {'Nc3': 25},
      'e4 c6 Nf3 d5 exd5 Qxd5 Nc3': {'Qa5': 25},
    };
    MapaDosNiveis mapa(
      Map<String, Map<String, int>> trocas, {
      String guardado = 'e4 c6',
      Set<String> puladas = const {},
      NivelDaAbertura ate = NivelDaAbertura.diamante,
    }) => mapaDe(
      baseDeLancesPequena({...respostas, ...trocas}),
      BaseDeAberturas.deTsv(const []),
      partida: 'e4 c6',
      arvore: arvoreCom([guardado]),
      puladas: puladas,
      ate: ate,
    );
    const ateOTerceiro = ['Nf3', 'Nf3 d5 exd5'];
    const ateOQuarto = [...ateOTerceiro, 'Nf3 d5 exd5 cxd5 d4'];
    const ateOQuinto = [...ateOQuarto, 'Nf3 d5 exd5 cxd5 d4 Nc6 c4'];
    const ateOSexto = [...ateOQuinto, 'Nf3 d5 exd5 cxd5 d4 Nc6 c4 Nf6 h3'];

    test('desce até o lance 6, pela resposta mais jogada, e a posição da '
        'própria variante serve de passo', () {
      final m = mapa(const {});
      expect(_linhas(m, _bronze, '2. Nf3'), ateOSexto);
      final v = m.variantes[_bronze]!.single;
      expect((v.primeiroLance, v.ultimoLance), (2, 6));
      // Abaixo do corte do Bronze.
      expect(v.posicoes.last.posicao.chance, lessThan(_bronze.corte));
      expect(v.posicoes.last.sugerido!.san, 'e6');
    });

    test('resposta com menos de 1 em 10: a descida para', () {
      final m = mapa(const {
        'e4 c6 Nf3 d5 exd5 cxd5 d4 Nc6': {
          'c4': 9, 'a3': 9, 'b3': 9, 'c3': 9, 'g3': 9, 'h3': 9, //
          'a4': 9, 'b4': 9, 'h4': 9, 'Be2': 9, 'Bd3': 9, 'Nc3': 9,
        },
      });
      expect(_linhas(m, _bronze, '2. Nf3'), ateOQuarto);
    });

    test('poucas partidas depois da resposta: não tenta a outra', () {
      final m = mapa(const {
        'e4 c6 Nf3 d5 exd5 cxd5 d4 Nc6': {'c4': 60, 'h3': 50},
        'e4 c6 Nf3 d5 exd5 cxd5 d4 Nc6 c4': {'Nf6': 19},
      });
      expect(_linhas(m, _bronze, '2. Nf3'), ateOQuarto);
    });

    test('poucas partidas depois do lance da pessoa: para', () {
      final m = mapa(const {
        'e4 c6 Nf3 d5 exd5 cxd5 d4 Nc6 c4 Nf6': {'h3': 19},
      });
      expect(_linhas(m, _bronze, '2. Nf3'), ateOQuinto);
    });

    test('a partida acaba: para', () {
      final m = mapaDe(
        baseDeLancesPequena(const {
          'f3': {'e5': 100},
          'f3 e5': {'g4': 100},
          'f3 e5 g4': {'Qh4': 100},
        }),
        aberturas,
        partida: 'f3 e5',
        cor: CorDoRepertorio.brancas,
      );
      expect(m.variantes[_bronze]!.single.ultimoLance, 2);
    });

    test('com lance guardado, a linha é a dele, e não a da sugestão', () {
      final m = mapa(const {}, guardado: 'e4 c6 Nf3 d5 exd5 Qxd5');
      expect(_linhas(m, _bronze, '2. Nf3'), [
        ...ateOTerceiro,
        'Nf3 d5 exd5 Qxd5 Nc3',
      ]);
      // Um que a base não tem: para nele.
      expect(
        _linhas(
          mapa(const {}, guardado: 'e4 c6 Nf3 d5 exd5 Nf6'),
          _bronze,
          '2. Nf3',
        ),
        ateOTerceiro,
      );
    });

    test('numa posição pulada, para', () {
      expect(
        _linhas(
          mapa(
            const {},
            puladas: {linhaDe('e4 c6 Nf3 d5 exd5 cxd5 d4').last.destino},
          ),
          _bronze,
          '2. Nf3',
        ),
        ateOQuarto,
      );
    });

    test('a que desceu não volta no nível seguinte, e a variante desce de onde '
        'parou; a chance é a mesma', () {
      final m = mapa(const {
        'e4 c6 Nf3 d5 exd5 cxd5 d4 Nc6 c4 Nf6 h3 e6': {'a3': 60},
        'e4 c6 Nf3 d5 exd5 cxd5 d4 Nc6 c4 Nf6 h3 e6 a3': {'a6': 60},
      });
      final prata = m.variantes[_prata]!.single;
      expect(prata.nomeNaTela, '2. Nf3');
      expect(prata.jaApareceu, isTrue);
      expect(prata.chance, m.variantes[_bronze]!.single.chance);
      expect(prata.ultimoLance, 7);
      expect(prata.posicoes.last.posicao.chance, lessThan(_prata.corte));
      expect(
        _linhas(m, _prata, '2. Nf3').toSet().intersection(ateOSexto.toSet()),
        isEmpty,
      );
      // Só com o Bronze, ele é o mesmo.
      final soBronze = mapa(const {}, ate: _bronze);
      expect(_linhas(soBronze, _bronze, '2. Nf3'), ateOSexto);
      expect(soBronze.niveis, [_bronze]);
    });
  });

  test('a resposta que cai em outra variante do nível é passada: vale a '
      'seguinte', () {
    // 2. d4 d5 3. Nf3 e 2. Nf3 d5 3. d4 são a mesma posição.
    final m = mapaDe(
      baseDeLancesPequena(const {
        'e4 c6': {'d4': 600, 'Nf3': 400},
        'e4 c6 d4': {'d5': 600},
        'e4 c6 d4 d5': {'Nf3': 600},
        'e4 c6 Nf3': {'d5': 400},
        'e4 c6 Nf3 d5': {'d4': 300, 'a3': 100},
        'e4 c6 Nf3 d5 a3': {'Nf6': 100},
        'e4 c6 d4 d5 Nf3': {'Nf6': 900},
      }),
      BaseDeAberturas.deTsv(const []),
      partida: 'e4 c6',
    );
    expect(_linhas(m, _bronze, '2. d4'), ['d4', 'd4 d5 Nf3']);
    expect(_linhas(m, _bronze, '2. Nf3'), ['Nf3', 'Nf3 d5 a3']);
  });

  group('na base do app, de 1400 a 1600', () {
    final base = baseDeLancesDeVerdade();
    final consulta = ConsultaDaBase(base, FaixaDeRating.de1400a1599);
    MapaDosNiveis mapa(String linha) => mapaDe(
      base,
      aberturas,
      partida: linha,
      cor: aberturasParaMontar.firstWhere((a) => a.linha == linha).cor,
      consulta: consulta,
    );

    test('variantes e respostas da pessoa por nível', () {
      String quantas(String linha) {
        final niveis = mapa(linha).variantes.values;
        final respostas = [
          for (final v in niveis) v.fold(0, (n, v) => n + v.posicoes.length),
        ];
        return '${[for (final v in niveis) v.length]} $respostas';
      }

      expect(quantas('e4 c6'), '[3, 5, 7, 14, 7] [14, 20, 26, 51, 35]');
      expect(quantas('d4 d5 Bf4'), '[4, 3, 5, 7, 9] [16, 5, 21, 24, 35]');
      expect(quantas('d4 Nf6 c4 g6'), '[2, 1, 8, 7, 9] [8, 2, 29, 23, 29]');
      expect(
        quantas('e4 e5 Nf3 Nc6 Bc4'),
        '[5, 6, 9, 6, 10] [14, 10, 30, 33, 58]',
      );
      expect(quantas('e4 c5'), '[3, 6, 8, 9, 14] [14, 27, 23, 25, 55]');
    });

    test('a Caro-Kann: os lances do Bronze e da Prata', () {
      final m = mapa('e4 c6');
      Map<String, List<int>> lances(NivelDaAbertura nivel) => {
        for (final v in m.variantes[nivel]!)
          v.nomeNaTela: [for (final p in v.posicoes) p.numero]..sort(),
      };
      expect(lances(_bronze), {
        '2. Nf3': [2, 3, 4, 5, 6],
        'Advance Variation': [2, 3, 4, 5, 6],
        'Exchange Variation': [3, 4, 5, 6],
      });
      expect(lances(_prata), {
        '2. Nf3': [3, 4, 7],
        'Advance Variation': [7],
        'Hillbilly Attack': [2, 3, 4, 5, 6, 7],
        '2. Nc3': [2, 3, 4, 5, 6],
        'Main Line': [3, 4, 5, 6, 7],
      });
    });

    test('em todas as aberturas: uma posição num nível só, a mesma chance em '
        'todos, a ordem da tela, e a conta até um nível dá o mesmo', () {
      for (final a in aberturasParaMontar) {
        final m = mapa(a.linha);
        final chaves = [
          for (final v in m.todas) ...v.posicoes.map((p) => p.posicao.chave),
        ];
        expect(chaves.toSet().length, chaves.length, reason: a.nome);
        for (final v in m.todas) {
          expect(v.antes.map((o) => o.chance).toSet(), {
            if (v.jaApareceu) v.chance,
          });
        }
        for (final doNivel in m.variantes.values) {
          for (var i = 1; i < doNivel.length; i++) {
            final (antes, v) = (doNivel[i - 1], doNivel[i]);
            expect(
              antes.jaApareceu && !v.jaApareceu ||
                  antes.jaApareceu == v.jaApareceu &&
                      antes.chance >= v.chance ||
                  antes.noLivro && !v.noLivro,
              isTrue,
            );
            expect(antes.noLivro || !v.noLivro, isTrue);
          }
        }
        for (final ate in [_bronze, _prata, NivelDaAbertura.platina]) {
          final so = mapaDe(
            base,
            aberturas,
            partida: a.linha,
            cor: a.cor,
            consulta: consulta,
            ate: ate,
          );
          String texto(VarianteDoNivel v) =>
              '${v.nome} ${v.posicoes.map((p) => p.posicao.chave)}';
          expect(
            so.todas.map(texto),
            m.todas.where((v) => v.nivel.index <= ate.index).map(texto),
            reason: '${a.nome} até ${ate.name}',
          );
        }
      }
    });

    test('a conta anda em passos também na descida', () {
      final linha = linhaDe('e4 c6');
      final arvore = ArvoreDoRepertorio.vazia.comLances(linha);
      final montagem = MontagemDoRepertorio(
        consulta: consulta,
        linha: linha,
        cor: CorDoRepertorio.pretas,
      );
      var daChance = 0;
      final andar = montagem.andar(
        arvore,
        corte: NivelDaAbertura.diamante.corte,
        responder: (_) => null,
      );
      while (andar.passo()) {
        daChance++;
      }
      var todos = 0;
      final conta = ContaDosNiveis(montagem, arvore, aberturas: aberturas);
      while (conta.passo()) {
        todos++;
      }
      expect(todos, greaterThan(daChance));
      expect(conta.mapa.niveis, NivelDaAbertura.values);
    });
  });
}
