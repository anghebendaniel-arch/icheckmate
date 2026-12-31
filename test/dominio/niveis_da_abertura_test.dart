// Os níveis de Aprender (R14): em que nível cada posição fica, o nome da
// variante, a ordem e o que conta como treinado. Também com a base do app.
import 'package:dartchess/dartchess.dart' show Role;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/aberturas_para_montar.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/conta_dos_niveis.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';
import 'package:icheckmate/dominio/lance_treinado.dart';
import 'package:icheckmate/dominio/andamento_da_abertura.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/nome_da_variante.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import '../apoio/lances_de_teste.dart';
import '../apoio/niveis_de_teste.dart';

const _bronze = NivelDaAbertura.bronze;
const _prata = NivelDaAbertura.prata;
const _ouro = NivelDaAbertura.ouro;

Abertura _a(String nome) => Abertura('A00', nome);

void main() {
  final aberturas = baseDeAberturasDeVerdade();

  test('as bordas dos cortes: cada chance num nível só', () {
    for (final nivel in NivelDaAbertura.values) {
      expect(NivelDaAbertura.daChance(1 / nivel.umaEmCada), nivel);
      expect(
        NivelDaAbertura.daChance(1 / nivel.umaEmCada - 1e-9),
        NivelDaAbertura.values.elementAtOrNull(nivel.index + 1),
      );
    }
    expect(NivelDaAbertura.daChance(1), _bronze);
  });

  test('a chave que a prova grava nunca muda: é o nome de antes da R12c', () {
    const gravadas = ['latao', 'bronze', 'prata', 'ouro', 'platina'];
    expect(NivelDaAbertura.values.map((n) => n.name), [
      'bronze',
      'prata',
      'ouro',
      'platina',
      'diamante',
    ]);
    expect(NivelDaAbertura.values.map((n) => n.chaveGravada), gravadas);
    expect(gravadas.map(NivelDaAbertura.daChave), NivelDaAbertura.values);
    expect(NivelDaAbertura.daChave('diamante'), isNull);
    expect(NivelDaAbertura.daChave(null), isNull);
  });

  test('o nome próprio: 1ª parte, família, 2ª parte e o que não conta', () {
    final partida = _a('Caro-Kann Defense');
    expect(
      nomeProprio(_a('Caro-Kann Defense: Advance Variation, Short'), partida),
      (familia: 'Caro-Kann Defense', curto: 'Advance Variation'),
    );
    expect(nomeProprio(_a('Slav Defense'), partida), (
      familia: 'Slav Defense',
      curto: 'Slav Defense',
    ));
    expect(nomeProprio(partida, partida), isNull);
    expect(nomeProprio(null, partida), isNull);
    final comRamo = _a('Sicilian Defense: Najdorf Variation');
    expect(
      nomeProprio(
        _a('Sicilian Defense: Najdorf Variation, English Attack'),
        comRamo,
      ),
      (familia: 'Sicilian Defense', curto: 'English Attack'),
    );
    expect(nomeProprio(comRamo, comRamo), isNull);
    // O nome da própria abertura da lista não diz nada.
    expect(
      nomeProprio(
        _a("King's Indian Defense"),
        _a('Indian Defense: West Indian Defense'),
        daLista: "King's Indian Defense",
      ),
      isNull,
    );
  });

  group('na Caro-Kann pequena', () {
    final base = baseDaCaroKann();
    MapaDosNiveis mapa([ArvoreDoRepertorio? arvore]) =>
        mapaDe(base, aberturas, partida: 'e4 c6', arvore: arvore);

    test('níveis, nomes, tronco, chance e a ordem', () {
      final m = mapa();
      // 2. d4 d5 não tem nome e entra na Advance, que é a mais provável; a
      // chance dela não conta.
      expect(resumoDoNivel(m, _bronze), [
        // A única toda de teoria (R14e).
        'Advance Variation 20% 2-3',
        '2. Nf3 30% 2-3',
        // Desce até 2… d5 3. Nf3: 3. d4 cai na 2. d4.
        '2. Nc3 15% 2-3',
        // 3. Nc3 também não tem nome, e nenhuma variante passa por ali.
        '2. d4 10% 3-3',
        'Exchange Variation 10% 3-3',
      ]);
      final advance = m.variantes[_bronze]!.first;
      expect(advance.posicoes.map((p) => p.doTronco), [true, false]);
      expect(advance.maisProvavel.posicao.lance!.san, 'e5');
      expect(
        [
          for (final l in advance.primeirosLances(m.montagem.consulta))
            l.lance.san,
        ],
        ['d5', 'Bf5'],
      );
      // Uma posição, um nível só.
      final chaves = [
        for (final v in m.todas) ...v.posicoes.map((p) => p.posicao.chave),
      ];
      expect(chaves.toSet().length, chaves.length);
      // 2. a4 tem 20 de 1.000 partidas: 1 em 50, bem na borda.
      expect(m.variantes[_ouro]!.map((v) => v.nomeNaTela), contains('2. a4'));
    });

    test('a posição de partida na vez da pessoa: "Primeiro lance"', () {
      final m = mapaDe(
        base,
        BaseDeAberturas.deTsv(const []),
        partida: 'e4',
        arvore: arvoreCom(['e4 c6']),
      );
      // A base não tem partidas de 1. e4: nada a contar.
      expect(m.todas, isEmpty);
      final n = mapaDe(
        base,
        BaseDeAberturas.deTsv(const []),
        partida: 'e4 c6 d4',
      );
      expect(n.variantes[_bronze]!.first.nome, primeiroLance);
      expect(n.variantes[_bronze]!.first.chance, 1);
    });

    test(
      'sem teoria nenhuma, nenhuma está no livro, e a ordem é a da chance',
      () {
        final semTeoria = mapaDe(
          baseDeLancesPequena(const {
            'e4 c6': {'Nf3': 600, 'd4': 400},
            'e4 c6 d4': {'d5': 400},
            'e4 c6 Nf3': {'d5': 600},
          }),
          aberturas,
          partida: 'e4 c6',
        );
        expect(semTeoria.todas.map((v) => v.noLivro).toSet(), {false});
        expect(semTeoria.variantes[_bronze]!.map((v) => v.nomeNaTela), [
          '2. Nf3',
          '2. d4',
        ]);
      },
    );

    test('feita, completa e reaberta por uma troca de lance', () {
      final arvore = arvoreCom([
        'e4 c6 d4 d5 e5 Bf5',
        'e4 c6 Nf3 d5 exd5 cxd5',
      ]);
      final m = mapa(arvore);
      final advance = m.variantes[_bronze]!.firstWhere(
        (v) => v.nomeNaTela == 'Advance Variation',
      );
      final d5 = idDe(arvore, 'e4 c6 d4 d5');
      final bf5 = idDe(arvore, 'e4 c6 d4 d5 e5 Bf5');
      expect(advance.feita({d5}), isFalse);
      expect(advance.feita({d5, bf5}), isTrue);
      final andamento = AndamentoDaAbertura(m, {d5, bf5});
      expect(andamento.atual, _bronze);
      expect(andamento.feitas, 1);
      expect(andamento.porCento, 100 ~/ m.todas.length);
      // Outro lance na mesma posição: todos os guardados contam.
      final trocada = arvoreCom(['e4 c6 d4 d5 e5 Bf5', 'e4 c6 d4 d5 e5 c5']);
      final depois = mapa(trocada);
      expect(
        depois.variante(_bronze, advance.nome)!.feita({
          idDe(trocada, 'e4 c6 d4 d5'),
          idDe(trocada, 'e4 c6 d4 d5 e5 Bf5'),
        }),
        isFalse,
      );
    });
  });

  test(
    'um nível sem nenhuma variante conta como completo e é pulado, sem prova',
    () {
      final m = mapaDe(
        baseDeLancesPequena(const {
          'e4 c6': {'d4': 970, 'a4': 30},
          'e4 c6 d4': {'d5': 970},
          'e4 c6 a4': {'d5': 30},
        }),
        BaseDeAberturas.deTsv(const []),
        partida: 'e4 c6',
        arvore: arvoreCom(['e4 c6 d4 d5']),
      );
      expect(m.niveis, [_bronze, _ouro]);
      final andamento = AndamentoDaAbertura(
        m,
        {idDe(m.arvore, 'e4 c6 d4 d5')},
        medalhas: const {_bronze},
      );
      expect(andamento.completo(_prata), isTrue);
      expect(andamento.atual, _ouro);
      expect(
        (andamento.aVez! as VarianteEscolhida).variante.nomeNaTela,
        '2. a4',
      );
    },
  );

  test('o cartão da variante: profundidade, peça que chegou e os lances', () {
    final m = mapaDe(
      baseDaCaroKann(),
      aberturas,
      partida: 'e4 c6',
      arvore: arvoreCom(['e4 c6 d4 d5']),
    );
    final avanco = m.variantes[_bronze]!.firstWhere(
      (v) => v.nomeNaTela == 'Advance Variation',
    );
    expect(m.profundidade(avanco), 2);
    // O peão do 3. e5; o 2… d5, do tronco, vem antes e já está guardado.
    expect(avanco.maisProvavel.pecaQueChegou, Role.pawn);
    final cavalo = m.variantes[_bronze]!.firstWhere(
      (v) => v.nomeNaTela == '2. Nf3',
    );
    expect(cavalo.maisProvavel.pecaQueChegou, Role.knight);
  });

  test('um lance guardado que a base não tem conta, e o caminho para nele', () {
    final m = mapaDe(
      baseDaCaroKann(),
      aberturas,
      partida: 'e4 c6',
      arvore: arvoreCom(['e4 c6 Nf3 h6']),
    );
    final v = m.variantes[_bronze]!.firstWhere((v) => v.nomeNaTela == '2. Nf3');
    expect(v.posicoes, hasLength(1));
    expect(v.feita({idDe(m.arvore, 'e4 c6 Nf3 h6')}), isTrue);
  });

  test('treinado: um acerto ou dois treinos; um erro só, não; errar depois '
      'não desfaz', () {
    expect(lanceTreinado(acertou: true, respostas: 1), isTrue);
    expect(lanceTreinado(acertou: false, respostas: 2), isTrue);
    expect(lanceTreinado(acertou: false, respostas: 1), isFalse);
    expect(lanceTreinado(acertou: true, respostas: 5), isTrue);
  });

  group('na base do app', () {
    final base = baseDeLancesDeVerdade();
    final consulta = ConsultaDaBase(base, FaixaDeRating.de1400a1599);

    test('a mesma variante em dois níveis: uma bolinha em cada, e a que volta '
        'vem primeiro na parte dela', () {
      final m = mapaDe(base, aberturas, partida: 'e4 c6', consulta: consulta);
      final prata = m.variantes[_prata]!;
      expect(prata.first.jaApareceu, isTrue);
      for (final noLivro in [true, false]) {
        final volta = [
          for (final v in prata)
            if (v.noLivro == noLivro) v.jaApareceu,
        ];
        expect(volta, [...volta]..sort((a, b) => a == b ? 0 : (a ? -1 : 1)));
      }
      for (final v in prata.where((v) => v.jaApareceu)) {
        expect(v.antes.single, same(m.variante(_bronze, v.nome)));
      }
    });

    test('as do livro primeiro, e em cada parte a ordem em que descem; cada '
        'nível ensina o mesmo que antes (R14e)', () {
      final achados = <bool>{};
      for (final linha in [
        'd4 d5 Bf4',
        'e4 c6',
        'e4 e5 Nf3 Nc6 Bc4',
        'e4 c5',
      ]) {
        for (final faixa in [
          FaixaDeRating.de1400a1599,
          FaixaDeRating.values.last,
        ]) {
          final conta = ContaDosNiveis(
            MontagemDoRepertorio(
              consulta: ConsultaDaBase(base, faixa),
              linha: linhaDe(linha),
              cor: aberturasParaMontar.firstWhere((a) => a.linha == linha).cor,
            ),
            arvoreCom([linha]),
            aberturas: aberturas,
          );
          final m = conta.deUmaVez();
          final livro = <NomeDaVariante, bool>{};
          for (final nivel in NivelDaAbertura.values) {
            // A descida, que não mudou, na ordem dela.
            final desce = conta.descida.variantes[nivel]!;
            final mostra = m.variantes[nivel]!;
            String texto(NomeDaVariante n, List<PosicaoDaVariante> posicoes) =>
                '$n ${[for (final p in posicoes) '${p.posicao.chave} ${p.sugerido?.uci}']}';
            expect(mostra.map((v) => texto(v.nome, v.posicoes)), [
              for (final noLivro in [true, false])
                for (final v in desce)
                  if (v.noLivro == noLivro) texto(v.nome, v.posicoes),
            ]);
            for (final v in mostra) {
              expect(livro.putIfAbsent(v.nome, () => v.noLivro), v.noLivro);
            }
          }
          achados.addAll(livro.values);
        }
      }
      expect(achados, {true, false});
    });

    test('a London e a Caro-Kann no Bronze: quem está no livro', () {
      List<(String, bool)> bronze(String linha, CorDoRepertorio cor) => [
        for (final v in mapaDe(
          base,
          aberturas,
          partida: linha,
          cor: cor,
          consulta: consulta,
        ).variantes[_bronze]!)
          (v.nomeNaTela, v.noLivro),
      ];
      expect(bronze('d4 d5 Bf4', CorDoRepertorio.brancas), [
        ('2… Nf6', true),
        ('2… e6', true),
        ('2… Bf5', true),
        ('2… Nc6', false),
      ]);
      expect(bronze('e4 c6', CorDoRepertorio.pretas), [
        ('2. Nf3', true),
        ('Advance Variation', true),
        ('Exchange Variation', true),
      ]);
    });

    test('a Caro-Kann sozinha: só "Advance Variation"; numa partida de 1. e4, '
        'a dela e a da French, cada uma com a família', () {
      final caro = mapaDe(
        base,
        aberturas,
        partida: 'e4 c6',
        consulta: consulta,
      );
      expect(resumoDoNivel(caro, _bronze), [
        '2. Nf3 31% 2-6',
        'Advance Variation 19% 2-6',
        'Exchange Variation 10% 3-6',
      ]);
      expect(caro.todas.where((v) => v.nomeNaTela.contains(':')), isEmpty);

      final e4 = mapaDe(
        base,
        aberturas,
        partida: 'e4',
        cor: CorDoRepertorio.brancas,
        // A 1ª sugestão pode ser outra: com 3. e5 guardado nas duas.
        arvore: arvoreCom(['e4 e6 d4 d5 e5', 'e4 c6 d4 d5 e5']),
        consulta: consulta,
      );
      final advance = {
        for (final v in e4.todas)
          if (v.nome.curto == 'Advance Variation') v.nomeNaTela,
      };
      expect(advance, {
        'French Defense: Advance Variation',
        'Caro-Kann Defense: Advance Variation',
      });
      expect(
        e4.todas.where(
          (v) => v.nome.familia == v.nome.curto && v.nomeNaTela.contains(':'),
        ),
        isEmpty,
      );
    });
  });
}
