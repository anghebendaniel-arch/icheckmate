// As sugestões da montagem com ajuda (R09b): quais entram, a ordem, os ícones, o
// "Mais N" e o que o Stockfish muda.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/regua_da_perda.dart';
import 'package:icheckmate/dominio/saida_do_motor.dart';
import 'package:icheckmate/dominio/sugestoes_da_montagem.dart';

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
    expect(_sans(m.sugestoes.aVista), ['d5 T', 'g6 T', 'd6 J', 'e6']);
    expect(m.sugestoes.mais, isEmpty, reason: 'o 2… a6 tem 4%');
    expect(m.sugestoes.aVista[1].parte, 0.2);
  });

  test('o mais jogado toma o lugar da 4ª linha; o resto fica no "Mais N"', () {
    final m = _comRespostas(
      {
        'd6': 400, 'd5': 200, 'g6': 150, 'e6': 100, 'e5': 80, 'c5': 60, //
        'Nf6': 10,
      },
      teoria: ['d5', 'g6', 'e6', 'e5', 'c5'],
    );
    expect(_sans(m.sugestoes.aVista), ['d5 T', 'g6 T', 'e6 T', 'd6 J']);
    expect(_sans(m.sugestoes.mais), ['e5 T', 'c5 T']);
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

  test('a 1ª sugestão da contagem é a 1ª da lista, na base de verdade', () {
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

    test('antes da conferência, a lista é a da base', () {
      expect(_sans(daBase.aVista), ['d5 T', 'g6 T', 'c5 T', 'd6 J']);
      expect(_sans(daBase.mais), ['e6', 'a6']);
      final lista = comOStockfish(daBase, const {}, melhor: null);
      expect(_sans(lista.aVista), _sans(daBase.aVista));
      expect(_sans(lista.mais), _sans(daBase.mais));
    });

    test('quem perde 5 pontos ou mais sai, também do "Mais N"; os outros não '
        'mudam de lugar', () {
      final lista = comOStockfish(daBase, {
        'd7d5': _bom,
        'g7g6': _ruim,
        'e7e6': _ruim,
      }, melhor: null);
      expect(_sans(lista.aVista), ['d5 T', 'c5 T', 'd6 J']);
      expect(_sans(lista.mais), ['a6']);
    });

    test('o melhor à vista leva o chip no lugar dele', () {
      final lista = comOStockfish(daBase, {
        for (final s in daBase.aVista) s.lance.uci: _bom,
      }, melhor: de('g6'));
      expect(_sans(lista.aVista), ['d5 T', 'g6 T M', 'c5 T', 'd6 J']);
    });

    test('o melhor fora da vista entra por último, com os ícones que tiver, e '
        'sai do "Mais N"', () {
      var lista = comOStockfish(daBase, const {}, melhor: de('e6'));
      expect(_sans(lista.aVista).last, 'e6 M');
      expect(_sans(lista.mais), ['a6']);
      lista = comOStockfish(daBase, const {}, melhor: de('Nf6'));
      expect(_sans(lista.aVista).last, 'Nf6 M');
      expect(lista.aVista.last.parte, 0);
    });

    test('o já guardado fica, mesmo ruim, e entra entre as linhas à vista', () {
      final comEle = comOsGuardados(daBase, [de('e6')]);
      expect(_sans(comEle.aVista).last, 'e6');
      expect(_sans(comEle.mais), ['a6']);
      final lista = comOStockfish(
        comEle,
        {'e7e6': _ruim, 'd7d5': _ruim},
        melhor: null,
        guardados: {'e7e6'},
      );
      expect(_sans(lista.aVista), ['g6 T', 'c5 T', 'd6 J', 'e6']);
    });

    test('todos reprovados: fica só o do Stockfish', () {
      final lista = comOStockfish(daBase, {
        for (final s in [...daBase.aVista, ...daBase.mais]) s.lance.uci: _ruim,
      }, melhor: de('Nf6'));
      expect(_sans(lista.aVista), ['Nf6 M']);
      expect(lista.mais, isEmpty);
    });
  });
}
