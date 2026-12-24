import 'package:drift/drift.dart';

import '../dominio/datas_do_treino.dart';
import '../dominio/gravador_do_treino.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/tipo_de_treino.dart';
import '../dominio/treino.dart';
import '../dominio/treino_antigo.dart';
import '../dominio/treino_feito.dart';
import 'banco.dart';

/// Os treinos de um repertório no cartão (T13).
class ResumoDosTreinos {
  const ResumoDosTreinos({
    this.treinos = 0,
    this.ultimoEm,
    this.seus = 0,
    this.certos = 0,
    this.aRever = 0,
  });

  /// Quantos treinos, sem as repetições, e a 1ª resposta do último.
  final int treinos;
  final DateTime? ultimoEm;

  /// Os lances da cor do repertório e, pela última vez que cada um apareceu
  /// (também nas repetições), quantos estão certos e quantos a rever.
  final int seus;
  final int certos;
  final int aRever;
}

/// Leitura e gravação dos treinos (T06). Gravar não muda o atualizado_em do
/// repertório: o DESFAZER do ramo depende dele. As leituras esperam as
/// gravações em curso acabarem, com ou sem sucesso. Não há Stream: com um, a
/// tela de baixo releria a cada resposta.
class RepositorioDeTreinos {
  RepositorioDeTreinos(this._banco, {DateTime Function()? agora})
    : agora = agora ?? DateTime.now;

  final BancoDoApp _banco;

  /// O relógio dos treinos: a hora gravada, o "hoje" e os dias seguidos.
  final DateTime Function() agora;

  /// A última gravação pedida, de qualquer treino. Nunca termina com erro.
  Future<void> _fila = Future.value();

  /// Uma gravação por vez, na ordem. Quem chama recebe o erro; a fila segue.
  Future<void> _naFila(Future<void> Function() gravar) {
    final vez = _fila.then((_) => gravar());
    // erro-ignorado: a tela que pediu a gravação recebe o erro e o relata.
    _fila = vez.then((_) {}, onError: (Object _, StackTrace _) {});
    return vez;
  }

  /// Um treino novo, que só vai ao banco com a 1ª resposta. [comeco]: de onde
  /// a sessão partiu; [pedidos]: quantos lances ela pede.
  GravadorDoTreino comecar(
    int repertorioId, {
    required TipoDeTreino tipo,
    required LinhaDoEstudo comeco,
    required int pedidos,
  }) => _Gravador(this, repertorioId, tipo, comeco, pedidos);

  static const _repeticao = TipoDeTreino.repeticao;

  /// Os resumos de todos os repertórios que têm lance da cor deles ou treino.
  Future<Map<int, ResumoDosTreinos>> lerResumos() async {
    await _fila;
    return _banco.transaction(() async {
      // Com MAX(id), o SQLite tira as outras colunas da linha do último.
      final treinos = {
        for (final l
            in await _banco
                .customSelect(
                  'SELECT repertorio_id, COUNT(*) AS treinos, MAX(id), '
                  'primeira_resposta_em FROM treinos '
                  "WHERE tipo <> '${_repeticao.name}' GROUP BY repertorio_id",
                )
                .get())
          l.read<int>('repertorio_id'): l,
      };
      final certo = ResultadoDoLance.certo.name;
      final lances = {
        for (final l
            in await _banco
                .customSelect(
                  'SELECT l.repertorio_id, COUNT(*) AS seus, '
                  "SUM(u.resultado = '$certo') AS certos, "
                  'SUM(u.resultado IS NOT NULL '
                  "AND u.resultado <> '$certo') AS a_rever "
                  'FROM lances l '
                  'JOIN repertorios r ON r.id = l.repertorio_id '
                  'JOIN posicoes p ON p.id = l.de_posicao_id '
                  'LEFT JOIN respostas u ON u.id = '
                  '(SELECT MAX(id) FROM respostas WHERE lance_id = l.id) '
                  "WHERE p.chave LIKE CASE r.cor WHEN 'brancas' "
                  "THEN '% w %' ELSE '% b %' END "
                  'GROUP BY l.repertorio_id',
                )
                .get())
          l.read<int>('repertorio_id'): l,
      };
      return {
        for (final id in {...treinos.keys, ...lances.keys})
          id: ResumoDosTreinos(
            treinos: treinos[id]?.read<int>('treinos') ?? 0,
            ultimoEm: treinos[id]?.read<DateTime>('primeira_resposta_em'),
            seus: lances[id]?.read<int>('seus') ?? 0,
            // SUM sem nenhuma resposta dá NULL.
            certos: lances[id]?.readNullable<int>('certos') ?? 0,
            aRever: lances[id]?.readNullable<int>('a_rever') ?? 0,
          ),
      };
    });
  }

  /// O repertório tem algum treino em "Treinos anteriores".
  Future<bool> temTreinos(int repertorioId) async {
    await _fila;
    final um = await (_doRepertorio(repertorioId)..limit(1)).get();
    return um.isNotEmpty;
  }

  /// Os treinos do repertório, sem as repetições, do mais novo ao mais antigo.
  Future<List<TreinoGuardado>> lerTreinos(int repertorioId) async {
    await _fila;
    return [
      for (final t in await _doRepertorio(repertorioId).get()) _paraDominio(t),
    ];
  }

  SimpleSelectStatement<$TreinosTable, LinhaDeTreino> _doRepertorio(int id) =>
      _banco.select(_banco.treinos)
        ..where(
          (t) =>
              t.repertorioId.equals(id) & t.tipo.equalsValue(_repeticao).not(),
        )
        ..orderBy([(t) => OrderingTerm.desc(t.id)]);

  /// Os treinos do repertório e os dias seguidos, que somam todos os
  /// repertórios, inclusive na lixeira, e as repetições.
  Future<HistoricoDoFim> lerHistorico(int repertorioId) async {
    final treinos = await lerTreinos(repertorioId);
    final primeira = _banco.treinos.primeiraRespostaEm;
    final ultima = _banco.treinos.ultimaRespostaEm;
    final horas = await (_banco.selectOnly(
      _banco.treinos,
    )..addColumns([primeira, ultima])).get();
    return (
      diasSeguidos: diasSeguidos([
        for (final h in horas) ...[h.read(primeira)!, h.read(ultima)!],
      ], agora()),
      treinos: treinos,
    );
  }

  /// As respostas de um treino, na ordem em que foram dadas.
  Future<List<RespostaGuardada>> lerRespostas(int treinoId) async {
    await _fila;
    final linhas =
        await (_banco.select(_banco.respostas)
              ..where((t) => t.treinoId.equals(treinoId))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return [
      for (final r in linhas)
        RespostaGuardada(
          lanceId: r.lanceId,
          resultado: r.resultado,
          jogadoNoLugar: r.jogadoNoLugar,
        ),
    ];
  }

  static TreinoGuardado _paraDominio(LinhaDeTreino t) => TreinoGuardado(
    id: t.id,
    tipo: t.tipo,
    comeco: idsDoComeco(t.comeco),
    desde: t.desde,
    primeiraRespostaEm: t.primeiraRespostaEm,
    numeros: NumerosDoFim(
      certos: t.certos,
      errados: t.errados,
      comDica: t.comDica,
      viuAResposta: t.viuAResposta,
      total: t.pedidos,
      linhas: t.linhas,
    ),
  );
}

/// Uma resposta que ainda não está no banco.
typedef _Pendente = ({LanceTreinado resposta, DateTime quando, int linhas});

class _Gravador implements GravadorDoTreino {
  _Gravador(
    this._treinos,
    this._repertorioId,
    this._tipo,
    this._comeco,
    this._pedidos,
  );

  final RepositorioDeTreinos _treinos;
  final int _repertorioId;
  final TipoDeTreino _tipo;
  final LinhaDoEstudo _comeco;
  final int _pedidos;
  final _pendentes = <_Pendente>[];

  @override
  int? treinoId;

  @override
  DateTime? primeiraRespostaEm;

  @override
  bool get faltaGravar => _pendentes.isNotEmpty;

  @override
  Future<void> responder(LanceTreinado resposta, {required int linhas}) {
    _pendentes.add((
      resposta: resposta,
      quando: _treinos.agora(),
      linhas: linhas,
    ));
    return gravarOQueFalta();
  }

  @override
  Future<void> gravarOQueFalta() => _treinos._naFila(_gravar);

  /// Tudo o que está pendente, numa transação: com falha, nada entra e nada
  /// sai da memória. O id só vale depois do commit.
  Future<void> _gravar() async {
    final levadas = [..._pendentes];
    if (levadas.isEmpty) return;
    final id = await _treinos._banco.transaction(() => _inserir(levadas));
    treinoId = id;
    primeiraRespostaEm ??= levadas.first.quando;
    _pendentes.removeRange(0, levadas.length);
  }

  Future<int> _inserir(List<_Pendente> levadas) async {
    final banco = _treinos._banco;
    final ultima = levadas.last;
    final id =
        treinoId ??
        await banco
            .into(banco.treinos)
            .insert(
              TreinosCompanion.insert(
                repertorioId: _repertorioId,
                tipo: _tipo,
                comeco: textoDoComeco(_comeco),
                desde: Value(desdeDoComeco(_comeco)),
                primeiraRespostaEm: levadas.first.quando,
                ultimaRespostaEm: ultima.quando,
                pedidos: _pedidos,
                linhas: ultima.linhas,
                certos: 0,
                errados: 0,
                comDica: 0,
                viuAResposta: 0,
              ),
            );
    for (final (:resposta, quando: _, linhas: _) in levadas) {
      await banco
          .into(banco.respostas)
          .insert(
            RespostasCompanion.insert(
              treinoId: id,
              lanceId: resposta.lance.id,
              resultado: resposta.resultado,
              jogadoNoLugar: Value(resposta.jogadoNoLugar),
            ),
            // Sem o target, o DoNothing vale só para a chave primária, e a
            // resposta repetida daria erro.
            onConflict: DoNothing(
              target: [banco.respostas.treinoId, banco.respostas.lanceId],
            ),
          );
    }
    await _atualizarTotais(id, ultima);
    return id;
  }

  /// Os totais são recontados, não somados: batem sempre com as respostas.
  Future<void> _atualizarTotais(int id, _Pendente ultima) async {
    final banco = _treinos._banco;
    final quantos = banco.respostas.id.count();
    final resultado = banco.respostas.resultado;
    final linhas =
        await (banco.selectOnly(banco.respostas)
              ..addColumns([resultado, quantos])
              ..where(banco.respostas.treinoId.equals(id))
              ..groupBy([resultado]))
            .get();
    final porResultado = {
      for (final l in linhas)
        l.readWithConverter(resultado): l.read(quantos) ?? 0,
    };
    int de(ResultadoDoLance r) => porResultado[r] ?? 0;
    await (banco.update(banco.treinos)..where((t) => t.id.equals(id))).write(
      TreinosCompanion(
        ultimaRespostaEm: Value(ultima.quando),
        linhas: Value(ultima.linhas),
        certos: Value(de(ResultadoDoLance.certo)),
        errados: Value(de(ResultadoDoLance.errado)),
        comDica: Value(de(ResultadoDoLance.comDica)),
        viuAResposta: Value(de(ResultadoDoLance.resposta)),
      ),
    );
  }
}
