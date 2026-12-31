// O que "Treinar" pede numa variante de Aprender (R14): as perguntas da montagem
// presa e os lances do treino. As contas dos níveis: niveis_da_abertura_test.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/sessao_da_variante.dart';
import 'package:icheckmate/dominio/treino.dart';

import '../apoio/arvore_de_teste.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/niveis_de_teste.dart';

const _bronze = NivelDaAbertura.bronze;

void main() {
  final aberturas = baseDeAberturasDeVerdade();
  final base = baseDaCaroKann();
  MapaDosNiveis mapa(ArvoreDoRepertorio arvore) =>
      mapaDe(base, aberturas, partida: 'e4 c6', arvore: arvore);
  VarianteDoNivel variante(MapaDosNiveis mapa, String nome) =>
      mapa.variantes[_bronze]!.firstWhere((v) => v.nomeNaTela == nome);
  Set<String> chaves(Iterable<String> linhas) => {
    for (final l in linhas) chaveDepoisDe(l),
  };

  SessaoDaVariante sessao(MapaDosNiveis m, String nome) => SessaoDaVariante(
    treinados: const {},
    mapa: m,
    variante: variante(m, nome),
    aberturas: aberturas,
  )..refazer(m.montagem, m.arvore, const {});

  group('a montagem presa', () {
    test('só as da variante, com o caminho até elas', () {
      final m = mapa(arvoreCom(['e4 c6']));
      final s = sessao(m, 'Advance Variation');
      expect(s.perguntas, chaves(['e4 c6 d4', 'e4 c6 d4 d5 e5']));
      expect(porMontar(m, s.variante), 2);
      expect(s.faltam(0), 2);
      // A Exchange também passa por 2. d4: a pergunta do caminho entra.
      expect(
        sessao(m, 'Exchange Variation').perguntas,
        chaves(['e4 c6 d4', 'e4 c6 d4 d5 exd5']),
      );
    });

    test('guardado 2… d5: a Exchange, que era outra variante, não entra', () {
      final m = mapa(arvoreCom(['e4 c6']));
      final s = sessao(m, 'Advance Variation');
      final depois = arvoreCom(['e4 c6', 'e4 c6 d4 d5']);
      s.refazer(m.montagem, depois, const {});
      expect(s.perguntas, chaves(['e4 c6 d4 d5 e5']));
      // Guardada a última, acabou.
      s.refazer(
        m.montagem,
        arvoreCom(['e4 c6', 'e4 c6 d4 d5 e5 Bf5']),
        const {},
      );
      expect(s.perguntas, isEmpty);
    });

    test(
      'outro lance no tronco: entra o que nem existia, com qualquer nome',
      () {
        final outra = baseDeLancesPequena(const {
          'e4 c6': {'d4': 700, 'Nf3': 300},
          'e4 c6 d4': {'d5': 600, 'g6': 100},
          'e4 c6 d4 d5': {'e5': 400, 'exd5': 200},
          'e4 c6 d4 d5 e5': {'Bf5': 400},
          'e4 c6 d4 d5 exd5': {'cxd5': 200},
          'e4 c6 d4 g6': {'Nc3': 60, 'Nf3': 30, 'c3': 10},
          'e4 c6 d4 g6 Nc3': {'Bg7': 60},
          'e4 c6 d4 g6 Nf3': {'Bg7': 30},
          'e4 c6 Nf3': {'d5': 300},
        });
        final m = mapaDe(outra, aberturas, partida: 'e4 c6');
        final s = sessao(m, 'Advance Variation');
        s.refazer(m.montagem, arvoreCom(['e4 c6', 'e4 c6 d4 g6']), const {});
        // 3. c3 é mais raro que 1 em 10: fica para outro nível.
        expect(s.perguntas, chaves(['e4 c6 d4 g6 Nc3', 'e4 c6 d4 g6 Nf3']));
      },
    );

    test('guardados nesta vez: os que a pessoa escolheu, e não os pulados '
        '(R14c)', () {
      final m = mapa(arvoreCom(['e4 c6']));
      final s = sessao(m, 'Advance Variation');
      expect(s.guardadosEm(m.arvore), 0);
      expect(s.guardadosEm(arvoreCom(['e4 c6 d4 d5'])), 1);
      expect(s.guardadosEm(arvoreCom(['e4 c6 d4 d5 e5 Bf5'])), 2);
    });

    test('a pulada sai, com o que vinha depois dela; no máximo 8', () {
      final m = mapa(arvoreCom(['e4 c6']));
      final s = sessao(m, 'Advance Variation');
      s.refazer(m.montagem, m.arvore, chaves(['e4 c6 d4']));
      expect(s.perguntas, isEmpty);

      final n = sessao(m, 'Advance Variation');
      expect(n.faltam(7), 1);
      expect(n.faltam(8), 0);
    });
  });

  group('o treino', () {
    final arvore = arvoreCom([
      'e4 c6 d4 d5 e5 Bf5',
      'e4 c6 d4 d5 exd5 cxd5',
      'e4 c6 Nf3 d5 exd5 cxd5',
    ]);
    List<String> pedidos(Set<int> alvos) {
      final sessao = SessaoDeTreino(
        arvore,
        CorDoRepertorio.pretas,
        alvos: alvos,
      );
      expect(sessao.total, alvos.length);
      return [for (final id in alvos) arvore.lancePorId(id)!.san]..sort();
    }

    test('por fazer: os que faltam e o caminho até eles, e só até eles', () {
      final m = mapa(arvore);
      final advance = variante(m, 'Advance Variation');
      expect(pedidos(alvosDoTreino(m, advance, const {})), ['Bf5', 'c6', 'd5']);
      // Com 3… Bf5 treinado, falta 2… d5: o treino para nele.
      expect(
        pedidos(
          alvosDoTreino(m, advance, {idDe(arvore, 'e4 c6 d4 d5 e5 Bf5')}),
        ),
        ['c6', 'd5'],
      );
    });

    test('feita: o caminho e todos os lances dela', () {
      final m = mapa(arvore);
      final advance = variante(m, 'Advance Variation');
      final feitos = {
        idDe(arvore, 'e4 c6 d4 d5'),
        idDe(arvore, 'e4 c6 d4 d5 e5 Bf5'),
      };
      expect(advance.feita(feitos), isTrue);
      expect(pedidos(alvosDoTreino(m, advance, feitos)), ['Bf5', 'c6', 'd5']);
    });

    test('depois da montagem: a variante e o que foi guardado, mesmo com outro '
        'nome', () {
      final antes = mapa(arvoreCom(['e4 c6']));
      final s = sessao(antes, 'Advance Variation');
      final nova = arvoreCom(['e4 c6', 'e4 c6 d4 g6']);
      final alvos = s.alvos(mapa(nova));
      expect(alvos, {idDe(nova, 'e4 c6'), idDe(nova, 'e4 c6 d4 g6')});
      // Nada guardado e nada a treinar: vazio.
      expect(s.alvos(antes), isEmpty);
    });
  });
}
