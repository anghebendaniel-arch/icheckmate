import '../dominio/lance_treinado.dart';
import '../dominio/niveis_da_abertura.dart';
import '../dominio/prova.dart' show passaNaProva;
import '../dominio/tipo_de_treino.dart';
import '../dominio/treino.dart';
import 'banco.dart';

/// O que Aprender precisa dos treinos de um repertório: os ids dos lances já
/// treinados (R14), se ele tem treinos em "Treinos anteriores" e as medalhas
/// (R12b).
typedef TreinadosDoRepertorio = ({
  Set<int> lances,
  bool temTreinos,
  Set<NivelDaAbertura> medalhas,
});

/// De cada repertório que tem algum lance respondido: uma consulta para os
/// lances e outra para as medalhas, para todos. Quem chama espera antes as
/// gravações em curso.
Future<Map<int, TreinadosDoRepertorio>> lerTreinadosEm(BancoDoApp banco) =>
    banco.transaction(() async {
      final certo = ResultadoDoLance.certo.name;
      final linhas = await banco
          .customSelect(
            'SELECT t.repertorio_id, u.lance_id, COUNT(*) AS respostas, '
            "MAX(u.resultado = '$certo') AS acertou, "
            "MAX(t.tipo <> '${TipoDeTreino.repeticao.name}') AS em_treino "
            'FROM respostas u JOIN treinos t ON t.id = u.treino_id '
            'GROUP BY t.repertorio_id, u.lance_id',
          )
          .get();
      final lances = <int, Set<int>>{};
      final comTreinos = <int>{};
      for (final l in linhas) {
        final id = l.read<int>('repertorio_id');
        final doRepertorio = lances[id] ??= {};
        if (l.read<bool>('em_treino')) comTreinos.add(id);
        if (lanceTreinado(
          acertou: l.read<bool>('acertou'),
          respostas: l.read<int>('respostas'),
        )) {
          doRepertorio.add(l.read<int>('lance_id'));
        }
      }
      final medalhas = await _medalhas(banco);
      return {
        for (final MapEntry(key: id, value: treinados) in lances.entries)
          id: (
            lances: treinados,
            temTreinos: comTreinos.contains(id),
            medalhas: medalhas[id] ?? const {},
          ),
      };
    });

/// A medalha não é guardada em lugar nenhum: é haver uma prova do nível com
/// acertos que bastam, mesmo que a pessoa tenha saído antes do fim ou trocado
/// os lances depois.
Future<Map<int, Set<NivelDaAbertura>>> _medalhas(BancoDoApp banco) async {
  final provas = await banco
      .customSelect(
        'SELECT repertorio_id, desde, certos, pedidos FROM treinos '
        "WHERE tipo = '${TipoDeTreino.prova.name}'",
      )
      .get();
  final niveis = NivelDaAbertura.values.asNameMap();
  final medalhas = <int, Set<NivelDaAbertura>>{};
  for (final p in provas) {
    if (niveis[p.readNullable<String>('desde')] case final nivel?
        when passaNaProva(
          certos: p.read<int>('certos'),
          total: p.read<int>('pedidos'),
        )) {
      (medalhas[p.read<int>('repertorio_id')] ??= {}).add(nivel);
    }
  }
  return medalhas;
}
