// De onde a montagem com ajuda parte (R09c): as três regras do cartão, a linha
// jogada no tabuleiro e o nome sugerido.
import 'package:dartchess/dartchess.dart' show Move;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/comeco_da_montagem.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';
import 'package:icheckmate/dominio/linha_jogada.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/arvore_de_teste.dart';
import '../apoio/montagem_de_teste.dart';

const _brancas = CorDoRepertorio.brancas;
const _pretas = CorDoRepertorio.pretas;

void main() {
  group('de onde continuar', () {
    String de(List<String> linhas, CorDoRepertorio cor, {String? guardada}) =>
        deOndeContinuar(
          arvoreComPlanos(linhas),
          cor,
          guardada: guardada?.split(' '),
        ).map((l) => l.san).join(' ');

    test('1) a linha guardada, também quando sobrou uma linha só', () {
      const linhas = ['d4 Nf6 Bf4 g6 Nc3 d5 e3'];
      expect(de(linhas, _brancas, guardada: 'd2d4 g8f6 c1f4'), 'd4 Nf6 Bf4');
      expect(de(linhas, _brancas), 'd4 Nf6 Bf4 g6 Nc3 d5 e3');
      // Vale mesmo com a árvore ramificada antes do fim dela.
      expect(
        de(['d4 Nf6 Bf4 g6', 'd4 d5 c4'], _brancas, guardada: 'd2d4 g8f6 c1f4'),
        'd4 Nf6 Bf4',
      );
    });

    test('a guardada que saiu da árvore, ainda que em parte, não vale', () {
      expect(
        de(['e4 c6 d4 d5'], _pretas, guardada: 'd2d4 g8f6'),
        'e4 c6',
        reason: 'a regra 2',
      );
      expect(
        de(['d4 Nf6 Nf3'], _brancas, guardada: 'd2d4 g8f6 c1f4'),
        'd4 Nf6 Nf3',
      );
    });

    test('2) a abertura mais longa da lista que é o começo do tronco, da mesma '
        'cor', () {
      expect(de(['d4 Nf6 c4 g6', 'd4 Nf6 Nf3 g6'], _pretas), 'd4 Nf6');
      // A Caro-Kann é das pretas: de brancas, o tronco inteiro.
      expect(de(['e4 c6 d4 d5 e5'], _pretas), 'e4 c6');
      expect(de(['e4 c6 d4 d5 e5'], _brancas), 'e4 c6 d4 d5 e5');
    });

    test('3) o fim do tronco, que para antes de uma bifurcação ou de uma '
        'espera', () {
      expect(de(['d4 a6 e4 b5', 'd4 a6 e4 e6'], _pretas), 'd4 a6 e4');
      expect(de(['d4 a6 e4 b5 — Bb7'], _pretas), 'd4 a6 e4 b5');
      expect(de(['d4 a6', 'e4 a6'], _pretas), '', reason: 'a inicial');
      expect(deOndeContinuar(ArvoreDoRepertorio.vazia, _pretas), isEmpty);
    });

    test('os lances são os da árvore, na forma da montagem', () {
      final arvore = arvoreComPlanos(['e4 a6 Nf3 b5 Be2 Bb7 O-O']);
      final linha = deOndeContinuar(arvore, _brancas);
      expect(linha, linhaDaMontagem('e4 a6 Nf3 b5 Be2 Bb7 O-O'));
      expect(linha.last.uci, 'e1g1');
    });
  });

  group('a linha do tabuleiro', () {
    LinhaJogada jogar(String ucis) => ucis
        .split(' ')
        .fold(
          LinhaJogada.inicial(),
          (linha, uci) => linha.jogar(Move.parse(uci)!)!,
        );

    test('o roque com o rei na torre vai para a forma padrão', () {
      final linha = jogar('e2e4 e7e5 g1f3 b8c6 f1c4 f8c5 e1h1');
      expect(linha.lances.last.uci, 'e1h1');
      final lances = linhaAteAMostrada(linha);
      expect(lances, linhaDaMontagem('e4 e5 Nf3 Nc6 Bc4 Bc5 O-O'));
      expect(lances.last.uci, 'e1g1');
    });

    test('com a posição mostrada no meio, o que vem depois não conta', () {
      final linha = jogar('d2d4 g8f6 c1f4 g7g6').voltar();
      expect(linhaAteAMostrada(linha), linhaDaMontagem('d4 Nf6 Bf4'));
      expect(linhaAteAMostrada(linha.irAoInicio()), isEmpty);
    });

    test('voltar a uma posição da linha repete', () {
      expect(jogar('g1f3 g8f6 f3g1').repete, isFalse);
      expect(jogar('g1f3 g8f6 f3g1 f6g8').repete, isTrue);
    });
  });

  test('o começo: a posição, a linha numerada e a da lista', () {
    final comeco = ComecoDaMontagem(
      nome: 'Londres',
      cor: _brancas,
      lances: linhaDaMontagem('d4 Nf6 Bf4'),
    );
    expect(comeco.chave, chaveDepoisDe('d4 Nf6 Bf4'));
    expect(comeco.numerada, '1. d4 Nf6 2. Bf4');
    final vazio = ComecoDaMontagem(nome: '', cor: _pretas, lances: const []);
    expect(vazio.chave, chaveInicial);
    expect(vazio.numerada, '');
    final daLista = ComecoDaMontagem.daLista(aberturaDeNome('London System'));
    expect(daLista.cor, _brancas);
    expect(daLista.nome, 'London System');
  });

  group('o nome sugerido', () {
    String nome(String abertura, [String sans = 'd4']) =>
        nomeSugerido(Abertura('A00', abertura), sans.split(' '));

    test('só a ramificação, se ela é um sistema ou um gambito', () {
      expect(
        nome('Indian Defense: Accelerated London System'),
        'Accelerated London System',
      );
      expect(nome('Italian Game: Evans Gambit'), 'Evans Gambit');
      expect(
        nome('Caro-Kann Defense: Exchange Variation'),
        'Caro-Kann Defense: Exchange Variation',
      );
      expect(nome('Italian Game'), 'Italian Game');
      expect(nome('London System'), 'London System');
    });

    test('grande demais: corta na última vírgula que couber', () {
      expect(
        nome(
          "King's Indian Defense: Fianchetto Variation, Classical Variation, "
          'Classical Main Line',
        ),
        "King's Indian Defense: Fianchetto Variation",
      );
      final justo = 'A' * limiteDoNome;
      expect(nome(justo), justo);
      expect(nome('$justo, B'), justo);
      expect(nome('Abc ${'d' * limiteDoNome}'), 'Abc');
    });

    test('sem nome: a linha numerada, cortada num lance inteiro', () {
      expect(nomeSugerido(null, ['d4', 'Nf6', 'Bf4']), '1. d4 Nf6 2. Bf4');
      expect(nomeSugerido(null, const []), '');
      const sans = [
        'a3', 'a6', 'b3', 'b6', 'c3', 'c6', 'd3', 'd6', 'e3', 'e6', //
        'f3', 'f6', 'g3', 'g6', 'h3', 'h6',
      ];
      final cortado = nomeSugerido(null, sans);
      expect(cortado.length, lessThanOrEqualTo(limiteDoNome));
      expect(textoDosLances(sans), startsWith(cortado));
      expect(cortado, isNot(endsWith('.')));
      expect(cortado, isNot(endsWith(' ')));
    });
  });
}
