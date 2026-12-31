// As sugestões da montagem com ajuda (R09b): quais entram, a ordem, os ícones, o
// "Mais N" e as 4 linhas da tela, com o que o Stockfish diz (R09c).
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/regua_da_perda.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/saida_do_motor.dart';
import 'package:icheckmate/dominio/sugestoes_da_montagem.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/montagem_de_teste.dart';

List<String> _sans(List<Sugestao> lista) => [
  for (final s in lista)
    '${s.lance.san}${s.ehTeoria ? ' T' : ''}${s.ehMaisJogado ? ' J' : ''}'
        '${s.ehDaMaquina ? ' M' : ''}',
];

/// A pergunta depois de 1. e4 c6 2. d4, com [respostas] e [teoria] (o lance).
MontagemDeTeste _comRespostas(
  Map<String, int> respostas, {
  List<String> teoria = const [],
  bool linhaDeTeoria = true,
}) => MontagemDeTeste(
  baseDeLancesPequena(
    {
      'e4 c6': {'d4': 1000},
      'e4 c6 d4': respostas,
    },
    teoria: [
      if (linhaDeTeoria) 'e4 c6 d4',
      for (final san in teoria) 'e4 c6 d4 $san',
    ],
  ),
  'Caro-Kann Defense',
);

const LanceConferido _bom = (
  avaliacao: Avaliacao.centipeoes(20),
  gravidade: null,
);
const LanceConferido _ruim = (
  avaliacao: Avaliacao.centipeoes(200),
  gravidade: Gravidade.imprecisao,
);

void main() {
  test('primeiro a teoria, depois os outros com 5% ou mais, cada grupo do mais '
      'jogado para o menos', () {
    final m = _comRespostas(
      {'d6': 400, 'd5': 300, 'g6': 200, 'e6': 60, 'a6': 40},
      teoria: ['d5', 'g6'],
    );
    expect(_sans(m.sugestoes.aVista), ['d5 T', 'g6 T', 'd6 J']);
    expect(_sans(m.sugestoes.mais), ['e6'], reason: 'o 2… a6 tem 4%');
    expect(m.sugestoes.aVista[1].parte, 0.2);
  });

  test('o mais jogado toma o lugar da 3ª linha; o resto fica no "Mais N"', () {
    final m = _comRespostas(
      {
        'd6': 400, 'd5': 200, 'g6': 150, 'e6': 100, 'e5': 80, 'c5': 60, //
        'Nf6': 10,
      },
      teoria: ['d5', 'g6', 'e6', 'e5', 'c5'],
    );
    expect(_sans(m.sugestoes.aVista), ['d5 T', 'g6 T', 'd6 J']);
    expect(_sans(m.sugestoes.mais), ['e6 T', 'e5 T', 'c5 T']);
  });

  test('teoria com menos de 1%, ou fora da base, só no "Mais N", e no máximo 8 '
      'ao todo', () {
    final m = _comRespostas(
      {'d5': 994, 'g6': 6},
      teoria: ['d5', 'g6', 'a6', 'b6', 'c5', 'd6', 'e5', 'e6', 'f6', 'h6'],
    );
    expect(_sans(m.sugestoes.aVista), ['d5 T J']);
    expect(m.sugestoes.mais, hasLength(maximoDeSugestoes - 1));
    // A base não guarda o 2… g6, com 0,6%: entra como os outros, sem partidas.
    expect(_sans(m.sugestoes.mais).first, 'a6 T');
    expect(m.sugestoes.mais.map((s) => s.parte), everyElement(0));
  });

  test('o mais jogado aparece mesmo com menos de 5%', () {
    final m = _comRespostas({
      for (final san in [
        'a5', 'a6', 'b5', 'b6', 'c5', 'd5', 'd6', 'e5', 'e6', 'f5', //
        'f6', 'g5', 'g6', 'h5', 'h6', 'Na6', 'Nf6', 'Nh6', 'Qa5', 'Qb6',
        'Qc7',
      ])
        san: san == 'g6' ? 41 : 40,
    });
    expect(_sans(m.sugestoes.aVista), ['g6 J']);
  });

  test('depois que a linha saiu do livro, nenhum lance é teoria', () {
    final m = _comRespostas({'d5': 600, 'g6': 400}, linhaDeTeoria: false);
    expect(_sans(m.sugestoes.aVista), ['d5 J', 'g6']);
  });

  test('com a duração, a teoria vai da que dura mais para a que dura menos; no '
      'empate, a mais jogada; a rara segue no "Mais N"', () {
    final m = _comRespostas(
      {'d5': 400, 'g6': 300, 'e6': 200, 'd6': 500, 'a6': 60},
      teoria: ['d5', 'g6', 'e6', 'h6'],
    );
    SugestoesDaPosicao com(Map<String, double> dura) => sugestoesDaBase(
      m.montagem.consulta,
      m.pergunta!,
      m.arvore,
      duracao: (l) => dura[l.san]!,
    );
    var lista = com({'d5': 1, 'g6': 2, 'e6': 3});
    // O mais jogado tem sempre o lugar dele.
    expect(_sans(lista.aVista), ['e6 T', 'g6 T', 'd6 J']);
    expect(_sans(lista.mais), ['d5 T', 'h6 T']);
    lista = com({'d5': 2.9, 'g6': 1, 'e6': 3.1});
    expect(_sans(lista.aVista), ['d5 T', 'e6 T', 'd6 J']);
  });

  test('o lance que a conta segue é o da lista sem a duração, na base de '
      'verdade', () {
    final base = baseDeLancesDeVerdade();
    for (final nome in ['Caro-Kann Defense', 'London System', 'Italian Game']) {
      final m = MontagemDeTeste(base, nome);
      for (var i = 0; i < 25 && m.pergunta != null; i++) {
        final primeira = primeiraSugestao(
          m.montagem.consulta,
          m.pergunta!,
          m.arvore,
        );
        final daLista = m.sugestoes.aVista.first;
        expect(primeira!.lance, daLista.lance);
        expect(primeira.ehTeoria, daLista.ehTeoria);
        expect(primeira.ehMaisJogado, daLista.ehMaisJogado);
        m.aceitar();
      }
    }
  });

  group('com o Stockfish', () {
    final m = _comRespostas(
      {'d6': 400, 'd5': 300, 'g6': 150, 'e6': 60, 'a6': 50, 'c5': 40},
      teoria: ['d5', 'g6', 'c5'],
    );
    final daBase = m.sugestoes;
    Sugestao de(String san) {
      final p = m.pergunta!;
      final posicao = posicaoDaChave(p.chave);
      return sugestaoDoLance(
        m.montagem.consulta,
        p,
        m.arvore,
        m.montagem.consulta
            .lugar(p.chave)
            .legais
            .singleWhere((l) => l.uci == posicao.parseSan(san)!.uci),
      );
    }

    MelhorDoStockfish melhor(String san) => (sabido: true, lance: de(san));

    test('as 3 da base; o resto espera no "Mais N"', () {
      expect(_sans(daBase.aVista), ['d5 T', 'g6 T', 'd6 J']);
      expect(_sans(daBase.mais), ['c5 T', 'e6', 'a6']);
    });

    test('enquanto o melhor não se sabe, a 4ª fica reservada depois das 3', () {
      final lista = linhasNaTela(daBase, const {}, melhor: melhorPorSaber);
      expect(_sans(lista.aVista), ['d5 T', 'g6 T', 'd6 J']);
      expect(lista.reserva, 3);
      expect(_sans(lista.mais), ['c5 T', 'e6', 'a6']);
    });

    test('o melhor fora das 3 é a 4ª, com as etiquetas que tiver, e sai do '
        '"Mais N"', () {
      var lista = linhasNaTela(daBase, const {}, melhor: melhor('c5'));
      expect(_sans(lista.aVista), ['d5 T', 'g6 T', 'd6 J', 'c5 T M']);
      expect(lista.reserva, isNull);
      expect(_sans(lista.mais), ['e6', 'a6']);
      lista = linhasNaTela(daBase, const {}, melhor: melhor('Nf6'));
      expect(_sans(lista.aVista).last, 'Nf6 M');
      expect(lista.aVista.last.parte, 0);
      expect(lista.mais, hasLength(3));
    });

    test('o melhor entre as 3 leva a etiqueta no lugar dele, e a 4ª é a '
        'próxima do "Mais N"; reprovada, entra a seguinte', () {
      var lista = linhasNaTela(daBase, const {}, melhor: melhor('g6'));
      expect(_sans(lista.aVista), ['d5 T', 'g6 T M', 'd6 J', 'c5 T']);
      expect(_sans(lista.mais), ['e6', 'a6']);
      lista = linhasNaTela(daBase, {'c6c5': _ruim}, melhor: melhor('g6'));
      expect(_sans(lista.aVista), ['d5 T', 'g6 T M', 'd6 J', 'e6']);
      expect(_sans(lista.mais), ['a6']);
    });

    test('em falha, ou sem lance que sirva: a 4ª também é a próxima', () {
      final lista = linhasNaTela(daBase, const {}, melhor: semMelhor);
      expect(_sans(lista.aVista), ['d5 T', 'g6 T', 'd6 J', 'c5 T']);
      expect(lista.reserva, isNull);
    });

    test('reprovada uma das 3, a próxima sobe para o fim delas, acima da '
        'máquina', () {
      var lista = linhasNaTela(daBase, {
        'd7d5': _bom,
        'g7g6': _ruim,
      }, melhor: melhor('Nf6'));
      expect(_sans(lista.aVista), ['d5 T', 'd6 J', 'c5 T', 'Nf6 M']);
      expect(_sans(lista.mais), ['e6', 'a6']);
      // A que subiu também é reprovada: vai a seguinte.
      lista = linhasNaTela(daBase, {
        'g7g6': _ruim,
        'c6c5': _ruim,
      }, melhor: melhor('Nf6'));
      expect(_sans(lista.aVista), ['d5 T', 'd6 J', 'e6', 'Nf6 M']);
      // Antes de se saber o melhor, a reserva continua por último.
      lista = linhasNaTela(daBase, {'g7g6': _ruim}, melhor: melhorPorSaber);
      expect(_sans(lista.aVista), ['d5 T', 'd6 J', 'c5 T']);
      expect(lista.reserva, 3);
    });

    test('a que sobe é o melhor: leva a etiqueta ali, e a 4ª é a próxima', () {
      final lista = linhasNaTela(daBase, {'g7g6': _ruim}, melhor: melhor('c5'));
      expect(_sans(lista.aVista), ['d5 T', 'd6 J', 'c5 T M', 'e6']);
      expect(_sans(lista.mais), ['a6']);
    });

    test('o já guardado fica à vista, mesmo ruim e depois da 4ª', () {
      final lista = linhasNaTela(
        daBase,
        {'e7e6': _ruim, 'd7d5': _ruim},
        melhor: melhor('Nf6'),
        guardados: [de('e6')],
      );
      expect(_sans(lista.aVista), ['g6 T', 'd6 J', 'c5 T', 'Nf6 M', 'e6']);
      expect(_sans(lista.mais), ['a6']);
      // Entre as 3, no lugar dele.
      expect(
        _sans(
          linhasNaTela(
            daBase,
            {'d7d5': _ruim},
            melhor: semMelhor,
            guardados: [de('d5')],
          ).aVista,
        ),
        ['d5 T', 'g6 T', 'd6 J', 'c5 T'],
      );
    });

    test('todos reprovados: fica só o do Stockfish', () {
      final lista = linhasNaTela(daBase, {
        for (final s in [...daBase.aVista, ...daBase.mais]) s.lance.uci: _ruim,
      }, melhor: melhor('Nf6'));
      expect(_sans(lista.aVista), ['Nf6 M']);
      expect(lista.mais, isEmpty);
    });

    test('no máximo 8 ao todo, com a reserva na conta', () {
      final cheia = _comRespostas(
        {'d5': 994, 'g6': 6},
        teoria: ['d5', 'g6', 'a6', 'b6', 'c5', 'd6', 'e5', 'e6', 'f6', 'h6'],
      ).sugestoes;
      for (final m in [melhorPorSaber, semMelhor, melhor('Nf6')]) {
        final lista = linhasNaTela(cheia, const {}, melhor: m);
        expect(
          lista.aVista.length +
              lista.mais.length +
              (lista.reserva == null ? 0 : 1),
          lessThanOrEqualTo(maximoDeSugestoes),
        );
        expect(lista.mais, isNotEmpty);
      }
    });
  });

  test('num repertório que já existe, o lance que fecharia um círculo pelo '
      'caminho da pergunta, ainda sem gravar, não aparece (R09c)', () {
    final arvore = arvoreComPlanos(linhasDoCirculo);
    final m = MontagemDeTeste.daLinha(
      baseDoCirculo(),
      'Nf3 e5 e4',
      CorDoRepertorio.brancas,
      arvore: arvore,
    );
    expect(m.ondeEsta, 'Nf6');
    final ng1 = m.montagem.consulta
        .lugar(m.pergunta!.chave)
        .legais
        .singleWhere((l) => l.san == 'Ng1');
    expect(m.pergunta!.passouPor(ng1.destino), isFalse);
    expect(arvore.fechaCirculo(ng1.origem, ng1.destino), isFalse);
    expect(_sans(m.sugestoes.aVista), ['Nc3 J']);
    expect(m.sugestoes.mais, isEmpty);
  });
}
