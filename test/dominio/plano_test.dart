// Os planos (R08a) na árvore e na linha: a espera, os passos, apagar, a capa,
// os saltos do ◀ e do ▶, o "Anotar plano" e a árvore que vai para o PGN.
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/escritor_de_pgn.dart';
import 'package:icheckmate/dominio/espera.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';
import 'package:icheckmate/dominio/plano.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import '../apoio/arvore_com_planos.dart';

const _pretas = CorDoRepertorio.pretas;
const _brancas = CorDoRepertorio.brancas;

String _depois(String fen) => chaveDepoisDaEspera(fen) ?? 'não pode';

LanceDaArvore _lance(ArvoreDoRepertorio arvore, String san) =>
    arvore.lances.singleWhere((l) => l.san == san);

List<String> _passos(ArvoreDoRepertorio arvore, String sans) => [
  for (final l in arvore.passosDepois(
    linhaDe(arvore, sans).posicaoAtual(arvore)!,
  ))
    l.san,
];

String _texto(LinhaDoEstudo linha) => linha.lances.map((l) => l.san).join(' ');

void main() {
  group('a espera', () {
    test('troca a vez e tira o en passant', () {
      expect(
        _depois('4k3/8/8/8/4Pp2/8/8/4K3 b - e3'),
        '4k3/8/8/8/4Pp2/8/8/4K3 w - -',
      );
      expect(
        _depois('r3k2r/8/8/8/8/8/8/R3K2R w KQkq -'),
        'r3k2r/8/8/8/8/8/8/R3K2R b KQkq -',
      );
    });

    test('não vale em xeque, no fim da partida, nem se o outro lado ficaria '
        'sem lance', () {
      expect(_depois('4k3/8/8/8/8/8/4r3/4K3 w - -'), 'não pode');
      // Mate e afogamento.
      expect(_depois('4k3/8/8/8/8/8/5PPP/3r2K1 w - -'), 'não pode');
      expect(_depois('7k/5Q2/6K1/8/8/8/8/8 b - -'), 'não pode');
      // Brancas esperam, e as pretas não têm lance.
      expect(_depois('7k/5Q2/6K1/8/8/8/8/8 w - -'), 'não pode');
    });

    test('não é um lance para o dartchess: nenhum outro caminho a joga', () {
      expect(Move.parse(uciDaEspera), isNull);
    });
  });

  group('um passo', () {
    const base = 'e4 e5 Nf3 Nc6';
    TipoDeJogada tipo(ArvoreDoRepertorio arvore, String sans, String uci) =>
        arvore
            .oQueAconteceNoPasso(
              linhaDe(arvore, sans).chaveAtual(arvore),
              Move.parse(uci)!,
            )
            .tipo;

    test('novo, já guardado e ilegal', () {
      final semPlano = arvoreComPlanos([base]);
      expect(tipo(semPlano, base, 'a7a6'), TipoDeJogada.novo);
      expect(tipo(semPlano, base, 'a7a3'), TipoDeJogada.ilegal);
      final comPlano = arvoreComPlanos(['$base — a6']);
      expect(tipo(comPlano, base, 'a7a6'), TipoDeJogada.jaExiste);
      expect(tipo(comPlano, base, 'h7h6'), TipoDeJogada.novo);
    });

    test('que volta a uma posição de antes repete: ir e voltar a peça', () {
      final arvore = arvoreComPlanos(['$base — Rb8']);
      // O Ra8 perdeu o roque: não é a mesma posição. O Rb8 de novo, sim.
      const ida = '$base — Rb8';
      expect(tipo(arvore, ida, 'b8a8'), TipoDeJogada.novo);
      final volta = arvoreComPlanos(['$base — Rb8 — Ra8']);
      expect(tipo(volta, '$ida — Ra8', 'a8b8'), TipoDeJogada.repete);
    });

    test('transposição para dentro de um plano: a mesma posição, e o resto do '
        'plano continua dali', () {
      final arvore = arvoreComPlanos(['$base — a6 — h6 — d6']);
      expect(tipo(arvore, base, 'h7h6'), TipoDeJogada.novo);
      final outra = arvoreComPlanos([
        '$base — a6 — h6 — d6',
        '$base — h6 — a6',
      ]);
      expect(_passos(outra, '$base — h6 — a6'), ['d6']);
      expect(outra.totalDePosicoes, arvore.totalDePosicoes + 2);
    });
  });

  group('os passos', () {
    final arvore = arvoreComPlanos([linhaComPlano, '$linhaAntesDoPlano h3 h6']);

    test('da posição até o fim; no meio, só o que falta', () {
      expect(_passos(arvore, linhaAntesDoPlano), ['Ba7', 'h6', 'Re8', 'Be6']);
      expect(_passos(arvore, '$linhaAntesDoPlano — Ba7 — h6'), ['Re8', 'Be6']);
      expect(_passos(arvore, linhaComPlano), isEmpty);
      expect(_passos(arvore, '$linhaAntesDoPlano h3'), isEmpty);
    });

    test('2 lances depois de uma espera: vale o 1º guardado', () {
      final dois = arvoreComPlanos([
        '$linhaAntesDoPlano — Ba7 — h6',
        '$linhaAntesDoPlano — Be6 — h6 — Re8',
      ]);
      expect(_passos(dois, linhaAntesDoPlano), ['Ba7', 'h6']);
    });

    test('na linha: os do plano em que ela acaba, também parada na espera', () {
      List<String> ate(String sans) => [
        for (final l in linhaDe(arvore, sans).passosAteAqui) l.san,
      ];
      expect(ate(linhaComPlano), ['Ba7', 'h6', 'Re8', 'Be6']);
      expect(ate('$linhaAntesDoPlano — Ba7 —'), ['Ba7']);
      expect(ate(linhaAntesDoPlano), isEmpty);
      expect(ate('$linhaAntesDoPlano h3 h6'), isEmpty);
    });

    test('as fichas: o número com a bandeira ou, com as pretas, só ela', () {
      final linha = linhaDe(arvore, '$linhaAntesDoPlano — Ba7 — h6');
      expect(linha.fichas.skip(13), ['a6', '8.', 'Ba7', '9.', 'h6']);
      expect(linha.esperas, {14, 16});
      final deBrancas = arvoreComPlanos(['e4 — d4']);
      expect(linhaDe(deBrancas, 'e4 — d4').fichas, ['1. e4', '', '2. d4']);
    });
  });

  test('"Anotar plano": só na vez do adversário, que pode esperar, fora da '
      'inicial e sem um plano que já saia dali', () {
    final arvore = arvoreComPlanos([
      '$linhaAntesDoPlano — Ba7 — h6',
      'e4 e5 d4 Bb4+ c3',
    ]);
    bool pode(String sans, [CorDoRepertorio cor = _pretas]) =>
        linhaDe(arvore, sans).podeAnotarPlano(arvore, cor);
    expect(LinhaDoEstudo.inicial.podeAnotarPlano(arvore, _pretas), isFalse);
    expect(pode('e4'), isFalse);
    expect(pode('e4 e5'), isTrue);
    expect(pode('e4 e5', _brancas), isFalse);
    expect(pode('e4', _brancas), isTrue);
    expect(pode('e4 e5 d4 Bb4+'), isFalse, reason: 'xeque');
    expect(pode(linhaAntesDoPlano), isFalse, reason: 'já sai um plano');
    expect(pode('$linhaAntesDoPlano — Ba7'), isFalse);
    expect(pode('$linhaAntesDoPlano — Ba7 — h6'), isTrue, reason: 'o último');
  });

  group('◀ e ▶', () {
    final arvore = arvoreComPlanos([
      '$linhaAntesDoPlano — Ba7 — h6',
      '$linhaAntesDoPlano — Ba7 — Be6',
    ]);
    final antes = linhaDe(arvore, linhaAntesDoPlano);

    test('não param na espera de onde sai um lance só', () {
      final depois = antes.avancarSemParar(arvore);
      expect(_texto(depois), '$linhaAntesDoPlano — Ba7');
      expect(_texto(depois.voltarSemParar(arvore)), linhaAntesDoPlano);
      expect(_texto(antes.voltarSemParar(arvore)), endsWith('Re1'));
    });

    test('param na de onde saem 2', () {
      final espera = linhaDe(
        arvore,
        '$linhaAntesDoPlano — Ba7',
      ).avancarSemParar(arvore);
      expect(espera.naEspera, isTrue);
      final h6 = espera.avancarSemParar(arvore);
      expect(h6.lances.last.san, 'h6');
      expect(h6.voltarSemParar(arvore).naEspera, isTrue);
      expect(_texto(espera.voltarSemParar(arvore)), '$linhaAntesDoPlano — Ba7');
    });

    test('tocar no plano entra nele do mesmo jeito', () {
      final espera = arvore.esperaDe(antes.posicaoAtual(arvore)!)!;
      expect(antes.entrando(espera, arvore).lances.last.san, 'Ba7');
    });

    test('no fim e no começo, ficam onde estão', () {
      final fim = linhaDe(arvore, '$linhaAntesDoPlano — Ba7 — h6');
      expect(fim.avancarSemParar(arvore), same(fim));
    });
  });

  group('apagar', () {
    final arvore = arvoreComPlanos([linhaComPlano]);

    test('o único passo leva a espera, que não entra na conta', () {
      final p = arvore.planoDeApagar(_lance(arvore, 'Be6'));
      expect(p.lanceIds, hasLength(2));
      expect(p.posicaoIds, hasLength(2));
      expect(p.quantidadeDePosicoes, 1, reason: 'pergunta só "Apagar Be6?"');
    });

    test('com outro lance depois da espera, ela fica', () {
      final dois = arvoreComPlanos([linhaComPlano, '$linhaAntesDoPlano — Be6']);
      final p = dois.planoDeApagar(_lance(dois, 'Ba7'));
      final esperas = dois.lances.where((l) => l.ehEspera);
      final primeira = dois.esperaDe(
        linhaDe(dois, linhaAntesDoPlano).posicaoAtual(dois)!,
      )!;
      expect(p.lanceIds, isNot(contains(primeira.id)));
      expect(p.lanceIds, contains(esperas.last.id));
    });

    test('a espera leva o plano inteiro', () {
      final espera = arvore.esperaDe(
        linhaDe(arvore, linhaAntesDoPlano).posicaoAtual(arvore)!,
      )!;
      expect(arvore.planoDeApagar(espera).lanceIds, hasLength(8));
    });

    test('desfazer o passo volta para antes da espera', () {
      final linha = linhaDe(arvore, linhaComPlano);
      final ids = arvore.planoDeApagar(_lance(arvore, 'Be6')).lanceIds;
      expect(
        _texto(linha.semOsDesfeitos(ids)),
        '$linhaAntesDoPlano — Ba7 — h6 — Re8',
      );
    });
  });

  test('capa: a automática para antes do plano; a escolhida, em qualquer '
      'posição, marca o último lance de verdade', () {
    final arvore = arvoreComPlanos(['e4 e5 — a6 — h6']);
    expect(arvore.capa(null).ultimoLance!.san, 'e5');
    final naEspera = linhaDe(arvore, 'e4 e5 —').chaveAtual(arvore);
    final escolhida = arvore.capa(naEspera);
    expect(escolhida.chave, naEspera);
    expect(escolhida.ultimoLance!.san, 'e5');
  });

  group('para o PGN', () {
    test('sem plano, a mesma árvore', () {
      final arvore = arvoreComPlanos(['e4 e5']);
      final (arvore: igual, :planos) = arvore.semPlanos();
      expect(igual, same(arvore));
      expect(planos, 0);
    });

    test('saem as esperas e o que só se alcança por elas; conta um plano por '
        'sequência', () {
      final arvore = arvoreComPlanos(
        [
          '$linhaComPlano h3 Qd7',
          '$linhaAntesDoPlano h3 h6',
          'e4 c5 — a6',
          'e4 c5 Nf3 d6 — g6 — Bg7',
        ],
        comentarios: {'Ba7': 'Só no plano.', 'c5': 'Fica.'},
      );
      final (arvore: semEles, :planos) = arvore.semPlanos();
      expect(planos, 3);
      expect(
        [for (final l in semEles.lances) l.san],
        [...linhaAntesDoPlano.split(' '), 'h3', 'h6', 'c5', 'Nf3', 'd6'],
      );
      expect(semEles.lances.any((l) => l.comentario == 'Só no plano.'), false);
      // O que sai no arquivo é o que o leitor aceita.
      final lido = lerPgn(
        escreverPgn((
          nome: 'x',
          data: DateTime(2026),
          arvore: semEles,
          incluirComentarios: true,
        )),
      );
      expect(lido.lances, hasLength(semEles.lances.length));
    });

    test('o que também se alcança sem o plano fica', () {
      // 1. e3 e5 2. e4 chega à posição de depois da espera.
      final arvore = arvoreComPlanos(['e4 e5 — a6 Nf3', 'e3 e5 e4']);
      final (arvore: semEles, :planos) = arvore.semPlanos();
      expect(planos, 1);
      expect(
        [for (final l in semEles.lances) l.san],
        ['e4', 'e5', 'a6', 'Nf3', 'e3', 'e5', 'e4'],
      );
    });
  });

  test('toda espera guardada tem um lance depois, qualquer que seja o '
      'apagado', () {
    final arvore = arvoreComPlanos([
      linhaComPlano,
      '$linhaAntesDoPlano — Ba7 — Be6',
      '$linhaAntesDoPlano — Be6 — Ba7',
      '$linhaAntesDoPlano h3 h6 — Ba7',
    ]);
    for (final l in arvore.lances) {
      final p = arvore.planoDeApagar(l);
      final resto = ArvoreDoRepertorio(
        arvore.posicoes.where((x) => !p.posicaoIds.contains(x.id)),
        arvore.lances.where((x) => !p.lanceIds.contains(x.id)),
      );
      for (final e in resto.lances.where((x) => x.ehEspera)) {
        final depois = resto.posicaoPorId(e.paraPosicaoId)!;
        expect(resto.lancesDe(depois), isNotEmpty, reason: 'apagou $l');
      }
      for (final x in resto.lances) {
        expect(resto.alcanca(resto.posicaoPorId(x.dePosicaoId)!), isTrue);
      }
    }
  });
}
