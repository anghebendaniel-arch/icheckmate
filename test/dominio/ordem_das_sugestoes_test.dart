// A ordem das sugestões (R14c): teoria, duração, vantagem, máquina e o mais
// jogado; e a ordem decidida, que não muda mais.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/ordem_das_sugestoes.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/saida_do_motor.dart';
import 'package:icheckmate/dominio/sugestoes_da_montagem.dart';

Sugestao _s(
  String uci, {
  bool teoria = false,
  bool maquina = false,
  double parte = 0.1,
}) => Sugestao(
  (origem: '', uci: uci, san: uci, destino: uci),
  parte: parte,
  ehTeoria: teoria,
  ehDaMaquina: maquina,
);

LinhasNaTela _linhas(
  List<Sugestao> aVista, {
  int? sugeridas,
  int? reserva,
  List<Sugestao> mais = const [],
}) => (
  aVista: aVista,
  sugeridas: sugeridas ?? aVista.length,
  reserva: reserva,
  mais: mais,
);

List<String> _ordem(
  List<Sugestao> aVista, {
  Map<String, Avaliacao> avaliacoes = const {},
  Map<String, double>? duracoes = const {},
  CorDoRepertorio cor = CorDoRepertorio.brancas,
  int? sugeridas,
}) => ordemDasSugestoes(
  _linhas(aVista, sugeridas: sugeridas),
  cor: cor,
  avaliacaoDe: (l) => avaliacoes[l.uci],
  duracao: duracoes == null ? null : (l) => duracoes[l.uci]!,
);

void main() {
  test(
    'a teoria vem antes, mesmo com menos vantagem; entre as de teoria, a que '
    'dura mais',
    () {
      final lista = [
        _s('a', maquina: true, parte: 0.6),
        _s('b', teoria: true),
        _s('c', teoria: true),
      ];
      const avaliacoes = {
        'a': Avaliacao.centipeoes(90),
        'b': Avaliacao.centipeoes(50),
        'c': Avaliacao.centipeoes(0),
      };
      expect(
        _ordem(lista, avaliacoes: avaliacoes, duracoes: {'b': 2, 'c': 5}),
        ['c', 'b', 'a'],
      );
      // Sem a duração, a vantagem.
      expect(_ordem(lista, avaliacoes: avaliacoes, duracoes: null), [
        'b',
        'c',
        'a',
      ]);
    },
  );

  test('a duração empata no meio lance mais próximo', () {
    final lista = [_s('a', teoria: true), _s('b', teoria: true)];
    const avaliacoes = {
      'a': Avaliacao.centipeoes(0),
      'b': Avaliacao.centipeoes(30),
    };
    // 5,31 e 5,27 são 5,5; 5,2 é 5.
    expect(
      _ordem(lista, avaliacoes: avaliacoes, duracoes: {'a': 5.31, 'b': 5.27}),
      ['b', 'a'],
    );
    expect(
      _ordem(lista, avaliacoes: avaliacoes, duracoes: {'a': 5.31, 'b': 5.2}),
      ['a', 'b'],
    );
  });

  test('a vantagem é de quem joga, pelo número da caixa, e 0,1 já decide', () {
    final lista = [_s('a', parte: 0.9), _s('b'), _s('c')];
    const avaliacoes = {
      'a': Avaliacao.centipeoes(20),
      'b': Avaliacao.centipeoes(30),
      'c': Avaliacao.centipeoes(-10),
    };
    expect(_ordem(lista, avaliacoes: avaliacoes), ['b', 'a', 'c']);
    expect(_ordem(lista, avaliacoes: avaliacoes, cor: CorDoRepertorio.pretas), [
      'c',
      'a',
      'b',
    ]);
    // +0.2 e +0.2 (16 e 24) são o mesmo número: a mais jogada.
    expect(
      _ordem(
        lista,
        avaliacoes: const {
          'a': Avaliacao.centipeoes(16),
          'b': Avaliacao.centipeoes(24),
        },
      ),
      ['a', 'b', 'c'],
    );
    // "0.0" dos dois lados do zero também.
    expect(
      _ordem(
        lista,
        avaliacoes: const {
          'a': Avaliacao.centipeoes(-4),
          'b': Avaliacao.centipeoes(4),
        },
      ),
      ['a', 'b', 'c'],
    );
  });

  test('mate a favor é o melhor, o mais curto primeiro; contra, o pior', () {
    final lista = [_s('a'), _s('b'), _s('c'), _s('d'), _s('e')];
    const avaliacoes = {
      'a': Avaliacao.mate(-2),
      'b': Avaliacao.mate(5),
      'c': Avaliacao.centipeoes(900),
      'd': Avaliacao.mate(2),
      'e': Avaliacao.mate(-7),
    };
    expect(_ordem(lista, avaliacoes: avaliacoes), ['d', 'b', 'c', 'e', 'a']);
    expect(_ordem(lista, avaliacoes: avaliacoes, cor: CorDoRepertorio.pretas), [
      'a',
      'e',
      'c',
      'b',
      'd',
    ]);
  });

  test(
    'no mesmo número, a da máquina; depois, a mais jogada; depois, o UCI',
    () {
      final lista = [
        _s('d', parte: 0.2),
        _s('c', parte: 0.2),
        _s('b', parte: 0.5),
        _s('a', parte: 0.01, maquina: true),
      ];
      expect(
        _ordem(
          lista,
          avaliacoes: {
            for (final s in lista) s.lance.uci: const Avaliacao.centipeoes(10),
          },
        ),
        ['a', 'b', 'c', 'd'],
      );
    },
  );

  test('sem avaliação, no fim do empate dela, e não da lista', () {
    final lista = [_s('a', teoria: true), _s('b', teoria: true), _s('c')];
    expect(
      _ordem(
        lista,
        avaliacoes: const {
          'b': Avaliacao.mate(-1),
          'c': Avaliacao.centipeoes(50),
        },
        duracoes: {'a': 3, 'b': 3},
      ),
      ['b', 'a', 'c'],
    );
  });

  test('as guardadas que não estão entre as sugestões ficam depois', () {
    expect(
      _ordem(
        [_s('a'), _s('b'), _s('z', parte: 0.9)],
        avaliacoes: const {
          'a': Avaliacao.centipeoes(0),
          'b': Avaliacao.centipeoes(10),
          'z': Avaliacao.centipeoes(90),
        },
        sugeridas: 2,
      ),
      ['b', 'a', 'z'],
    );
  });

  test(
    'decidida, quem chega entra no fim, quem sai não reordena as outras, e a '
    'reserva vai para o fim',
    () {
      List<String> ucis(List<Sugestao> l) => [for (final s in l) s.lance.uci];
      final ordem = ['c', 'a', 'b'];
      var linhas = naOrdem(
        _linhas([_s('a'), _s('b'), _s('c')], reserva: 3, mais: [_s('d')]),
        ordem,
      );
      expect(ucis(linhas.aVista), ['c', 'a', 'b']);
      expect(linhas.reserva, 3);
      // O 'a' perdeu vantagem, o 'd' subiu, e o da máquina chegou.
      linhas = naOrdem(
        _linhas([_s('b'), _s('c'), _s('d'), _s('m')], mais: [_s('e')]),
        ordem,
      );
      expect(ucis(linhas.aVista), ['c', 'b', 'd', 'm']);
      expect(linhas.reserva, isNull);
      expect(ucis(linhas.mais), ['e']);
      // Uma que a lista de baixo empurrou para o "Mais N" fica onde estava.
      linhas = naOrdem(_linhas([_s('x'), _s('a')], mais: [_s('b')]), ordem);
      expect(ucis(linhas.aVista), ['a', 'b', 'x']);
      expect(linhas.mais, isEmpty);
    },
  );
}
