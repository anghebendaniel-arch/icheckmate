/// Os treinos guardados (T06, T18): o que o banco devolve e o treino antigo,
/// montado de novo na árvore de agora.
library;

import 'arvore.dart';
import 'linha_do_estudo.dart';
import 'repertorio.dart';
import 'tipo_de_treino.dart';
import 'treino.dart';
import 'treino_feito.dart';

/// Um treino do banco, sem as respostas.
class TreinoGuardado {
  const TreinoGuardado({
    required this.id,
    required this.tipo,
    required this.comeco,
    required this.desde,
    required this.primeiraRespostaEm,
    required this.numeros,
  });

  final int id;
  final TipoDeTreino tipo;

  /// Os ids dos lances da posição inicial até o começo; vazio = inicial.
  final List<int> comeco;

  /// O rótulo do treino: o último lance do começo, numerado quando o treino
  /// foi gravado ("5. Nxf6+"; não muda se ele sair do repertório), ou o nome
  /// do ramo mais fraco (T19) ou da variante (R14). Nulo nos outros que partem da inicial.
  final String? desde;
  final DateTime primeiraRespostaEm;
  final NumerosDoFim numeros;

  /// O lance do rótulo "Desde 5. Nxf6+"; nulo: "Repertório inteiro".
  String? get desdeNoRotulo =>
      tipo == TipoDeTreino.repertorioInteiro ? null : desde;
}

/// O que o fim do treino mostra além dos números dele (T17): os treinos do
/// repertório vêm do mais novo ao mais antigo, sem as repetições.
typedef HistoricoDoFim = ({int diasSeguidos, List<TreinoGuardado> treinos});

/// Uma resposta do banco: o lance pode ter saído do repertório.
class RespostaGuardada {
  const RespostaGuardada({
    required this.lanceId,
    required this.resultado,
    this.jogadoNoLugar,
  });

  final int lanceId;
  final ResultadoDoLance resultado;
  final String? jogadoNoLugar;
}

/// Os ids do começo como vão para o banco: "12 15 18"; '' na inicial.
String textoDoComeco(LinhaDoEstudo comeco) =>
    comeco.lances.map((l) => l.id).join(' ');

List<int> idsDoComeco(String texto) =>
    texto.isEmpty ? const [] : texto.split(' ').map(int.parse).toList();

/// O último lance do começo, numerado; nulo na inicial.
String? desdeDoComeco(LinhaDoEstudo comeco) => comeco.naInicial
    ? null
    : lanceNumerado(comeco.lances.length - 1, comeco.lances.last.san);

/// Um treino guardado, para o fim e a lista. O banco não guarda a linha de
/// cada resposta: ela é o caminho mais curto, na árvore de agora, até a
/// posição de onde o lance sai, mais o lance.
class TreinoAntigo extends TreinoFeito {
  TreinoAntigo(this.guardado, this.cor, this.respostas);

  final TreinoGuardado guardado;

  /// Na ordem do treino.
  final List<RespostaGuardada> respostas;

  @override
  final CorDoRepertorio cor;

  /// Os gravados: não mudam se um lance sair do repertório.
  @override
  NumerosDoFim get numeros => guardado.numeros;

  /// Cortado no 1º lance que saiu da [arvore].
  @override
  LinhaDoEstudo comecoEm(ArvoreDoRepertorio arvore) {
    final lances = <LanceDaArvore>[];
    for (final id in guardado.comeco) {
      final lance = arvore.lancePorId(id);
      if (lance == null) break;
      lances.add(lance);
    }
    return LinhaDoEstudo(lances).cortada(arvore);
  }

  /// Fica de fora o lance que saiu da [arvore] ou que não se alcança mais.
  @override
  Iterable<RespostaNaLinha> respostasEm(ArvoreDoRepertorio arvore) sync* {
    for (final r in respostas) {
      final lance = arvore.lancePorId(r.lanceId);
      final de = lance == null ? null : arvore.posicaoPorId(lance.dePosicaoId);
      final caminho = de == null ? null : arvore.caminhoMaisCurto(de);
      if (lance == null || caminho == null) continue;
      yield RespostaNaLinha(
        LanceTreinado(
          lance: lance,
          indice: caminho.length,
          resultado: r.resultado,
          jogadoNoLugar: r.jogadoNoLugar,
        ),
        LinhaDoEstudo(List.unmodifiable([...caminho, lance])),
        arvore,
      );
    }
  }
}
