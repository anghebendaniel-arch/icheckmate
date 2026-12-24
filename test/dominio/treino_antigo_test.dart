// O treino lido do banco (T18): as linhas montadas na árvore de agora, com
// lance apagado, transposição e começo cortado; o rótulo; e as alturas do
// gráfico (T17). As regras da lista e do "Repetir os N" são as da rodada:
// rodada_do_treino_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/grafico_dos_treinos.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino.dart';
import 'package:icheckmate/dominio/treino_antigo.dart';
import 'package:icheckmate/dominio/treino_feito.dart';

import '../apoio/arvore_do_pgn.dart';
import '../apoio/caro_kann_do_treino.dart';
import '../apoio/treinos_de_teste.dart';

TreinoGuardado _guardado({
  int id = 1,
  int certos = 5,
  int errados = 3,
  List<int> comeco = const [],
  String? desde,
  TipoDeTreino tipo = TipoDeTreino.repertorioInteiro,
}) => TreinoGuardado(
  id: id,
  tipo: tipo,
  comeco: comeco,
  desde: desde,
  primeiraRespostaEm: DateTime(2026, 12, 23, 21, 10),
  numeros: NumerosDoFim(
    certos: certos,
    errados: errados,
    comDica: 0,
    viuAResposta: 0,
    total: certos + errados,
    linhas: 2,
  ),
);

void main() {
  final arvore = caroKannDoTreino();
  int id(ArvoreDoRepertorio a, String san) =>
      a.lances.singleWhere((l) => l.san == san).id;
  RespostaGuardada errou(ArvoreDoRepertorio a, String san, [String? jogou]) =>
      RespostaGuardada(
        lanceId: id(a, san),
        resultado: ResultadoDoLance.errado,
        jogadoNoLugar: jogou,
      );
  List<String> sans(TreinoAntigo t, ArvoreDoRepertorio a) => [
    for (final r in t.paraRever(a)) r.numerado,
  ];

  test('a linha é o caminho mais curto mais o lance; lance apagado sai da '
      'lista e do N, e os números não mudam', () {
    final treino = TreinoAntigo(_guardado(), CorDoRepertorio.pretas, [
      RespostaGuardada(
        lanceId: id(arvore, 'exf6'),
        resultado: ResultadoDoLance.comDica,
      ),
      errou(arvore, 'Nf6', 'Bf5'),
      errou(arvore, 'Bd6', 'Be7'),
    ]);
    expect(sans(treino, arvore), ['4… Nf6', '6… Bd6', '5… exf6']);
    final bd6 = treino.paraRever(arvore)[1];
    expect(bd6.jogadoNoLugar, '6… Be7');
    expect(bd6.pergunta.lances.last.san, 'c3');
    expect(bd6.linha.lances, hasLength(12));

    // Sem o 5… exf6, o 6… Bd6 continua na árvore, mas não se alcança.
    final sem = semOLance(arvore, 'exf6');
    expect(sem.lancePorId(id(arvore, 'Bd6')), isNotNull);
    expect(sans(treino, sem), ['4… Nf6']);
    expect(treino.sessaoParaRepetir(sem)!.total, 1);
    expect(treino.numeros.errados, 3);
  });

  test('transposição: vale o caminho mais curto da árvore de agora', () {
    // A Francesa das trocas (8 lances) e a Petrov (12) chegam à mesma posição.
    final duas = arvoreDoPgn(
      lerPgn(
        '[Event "x"]\n\n1. e4 e5 ( 1... e6 2. d4 d5 3. exd5 exd5 4. Nf3 Nf6 ) '
        '2. Nf3 Nf6 3. Nxe5 d6 4. Nf3 Nxe4 5. d3 Nf6 6. d4 d5 7. Bd3 *\n',
      ),
    );
    final bd3 = id(duas, 'Bd3');
    final treino = TreinoAntigo(_guardado(), CorDoRepertorio.brancas, [
      RespostaGuardada(lanceId: bd3, resultado: ResultadoDoLance.errado),
    ]);
    expect(sans(treino, duas), ['5. Bd3']);
    expect(sans(treino, semOLance(duas, 'e6')), ['7. Bd3']);
  });

  test('o começo é cortado onde um lance saiu, e o rótulo não muda', () {
    final nxf6 = linhaAte(arvore, 'Nxf6+');
    final guardado = _guardado(
      comeco: idsDoComeco(textoDoComeco(nxf6)),
      desde: desdeDoComeco(nxf6),
      tipo: TipoDeTreino.daquiParaAFrente,
    );
    final treino = TreinoAntigo(guardado, CorDoRepertorio.pretas, [
      errou(arvore, 'Bd6'),
      errou(arvore, 'c6'),
    ]);
    expect(guardado.desdeNoRotulo, '5. Nxf6+');
    expect(treino.comecoEm(arvore).lances.last.san, 'Nxf6+');
    // Do começo não se alcança o 1… c6: a repetição pede só o Bd6.
    final sessao = treino.sessaoParaRepetir(arvore)!;
    expect((sessao.linha.lances.length, sessao.total), (9, 1));

    final sem = semOLance(arvore, 'Nxe4');
    expect(treino.comecoEm(sem).lances.last.san, 'dxe4');
    expect(guardado.desdeNoRotulo, '5. Nxf6+');
    // Do começo cortado não sobra nada a pedir: vai da posição inicial.
    final outra = treino.sessaoParaRepetir(sem)!;
    expect((outra.linha.naInicial, outra.total), (true, 1));
    expect(
      treino.sessaoParaRepetir(semOLance(arvore, 'c6')),
      isNull,
      reason: 'nenhum dos dois se alcança',
    );
  });

  test('o começo no banco: ids separados por espaço, vazio na inicial', () {
    expect(textoDoComeco(linhaAte(arvore, 'c6')), '1 2');
    expect(desdeDoComeco(linhaAte(arvore, 'c6')), '1… c6');
    expect(idsDoComeco('1 2'), [1, 2]);
    expect(idsDoComeco(''), isEmpty);
    expect(_guardado().desdeNoRotulo, isNull);
  });

  group('o gráfico', () {
    test('a coluna mais alta soma 64; as outras, na proporção', () {
      expect(alturasDaColuna(48, 16, 64), (certos: 48.0, aRever: 16.0));
      expect(alturasDaColuna(24, 8, 64), (certos: 24.0, aRever: 8.0));
      expect(alturasDaColuna(8, 0, 8), (certos: 64.0, aRever: 0.0));
      expect(alturasDaColuna(0, 4, 8), (certos: 0.0, aRever: 32.0));
      expect(alturasDaColuna(0, 0, 8), (certos: 0.0, aRever: 0.0));
      expect(alturasDaColuna(0, 0, 0), (certos: 0.0, aRever: 0.0));
    });

    test('parte que não é 0 tem pelo menos 3, sem passar da soma', () {
      expect(alturasDaColuna(99, 1, 100), (certos: 61.0, aRever: 3.0));
      expect(alturasDaColuna(1, 99, 100), (certos: 3.0, aRever: 61.0));
      // Um treino minúsculo ao lado de um enorme.
      expect(alturasDaColuna(1, 0, 1000), (certos: 3.0, aRever: 0.0));
      expect(alturasDaColuna(1, 1, 1000), (certos: 3.0, aRever: 3.0));
    });

    test('os 10 últimos, do mais antigo ao mais novo, com o número do treino '
        'no repertório', () {
      final treinos = [for (var i = 37; i > 0; i--) _guardado(id: 100 + i)];
      final colunas = colunasDoGrafico(treinos);
      expect(
        [for (final c in colunas) c.numero],
        [for (var n = 28; n <= 37; n++) n],
      );
      expect(colunas.first.treino.id, 128);
      expect(colunas.last.treino.id, 137);
      expect(colunasDoGrafico([_guardado()]).single.numero, 1);
      expect(colunasDoGrafico(const []), isEmpty);
    });
  });
}
