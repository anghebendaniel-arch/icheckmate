import 'package:drift/drift.dart';

import '../dominio/datas_do_treino.dart';
import '../dominio/gravador_do_treino.dart';
import '../dominio/lance_treinado.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/revisao_do_dia.dart';
import '../dominio/situacao_dos_lances.dart';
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
    this.prazos = const {},
  });

  /// Quantos treinos, sem as repetições, e a 1ª resposta do último.
  final int treinos;
  final DateTime? ultimoEm;

  /// Os lances da cor do repertório e, pela última vez que cada um apareceu
  /// (também nas repetições), quantos estão certos e quantos a rever.
  final int seus;
  final int certos;
  final int aRever;

  /// Quando voltam à revisão (T07) os lances já respondidos.
  final PrazosJuntos prazos;
}

/// Ver [RepositorioDeTreinos.lerTreinados].
typedef TreinadosDoRepertorio = ({Set<int> lances, bool temTreinos});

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

  /// As respostas que ainda não estão no banco, de todos os treinos, na ordem
  /// em que foram dadas (T06b): uma velha gravada depois de uma nova viraria a
  /// "última vez" do lance. Só se perdem quando o app fecha.
  final _pendentes = <_Pendente>[];

  /// A última passada pedida pelos [_pendentes]. Nunca termina com erro.
  Future<void> _fila = Future.value();

  /// Uma passada por vez, na ordem em que foram pedidas. [de], o treino de
  /// quem pediu, recebe o erro; a fila segue.
  Future<void> _gravar(_Gravador de) {
    final vez = _fila.then((_) => _passar(de));
    // erro-ignorado: a tela que pediu a gravação recebe o erro e o relata.
    _fila = vez.then((_) {}, onError: (Object _, StackTrace _) {});
    return vez;
  }

  /// Tenta tudo o que está pendente, uma transação por resposta: com falha,
  /// nada dela entra. Falhou uma, as seguintes do mesmo treino esperam, e as
  /// dos outros seguem.
  Future<void> _passar(_Gravador de) async {
    final falhas = <_Gravador, (Object, StackTrace)>{};
    for (final p in [..._pendentes]) {
      if (falhas.containsKey(p.gravador)) continue;
      try {
        await p.gravador._gravar(p);
        _pendentes.remove(p);
      } catch (erro, pilha) {
        // erro-ignorado: o de outro treino a tela dele já relatou, quando a
        // resposta foi dada ou o fim abriu; o de quem pediu sai no fim daqui.
        falhas[p.gravador] = (erro, pilha);
      }
    }
    if (falhas[de] case (final erro, final pilha)) {
      Error.throwWithStackTrace(erro, pilha);
    }
  }

  /// Um treino novo, que só vai ao banco com a 1ª resposta. [comeco]: de onde
  /// a sessão partiu; [rotulo]: o que a lista mostra dele
  /// ([TreinoGuardado.desde]).
  GravadorDoTreino comecar(
    int repertorioId, {
    required TipoDeTreino tipo,
    required LinhaDoEstudo comeco,
    required String? rotulo,
  }) => _Gravador(this, repertorioId, tipo, comeco, rotulo);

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
      final prazos = <int, Map<int, PrazoDoLance>>{};
      _contarPrazos(
        await _banco
            .customSelect(
              'SELECT l.repertorio_id, u.lance_id, u.resultado, u.treino_id, '
              't.ultima_resposta_em FROM respostas u '
              'JOIN treinos t ON t.id = u.treino_id '
              'JOIN lances l ON l.id = u.lance_id '
              'JOIN repertorios r ON r.id = l.repertorio_id '
              'JOIN posicoes p ON p.id = l.de_posicao_id '
              "WHERE p.chave LIKE CASE r.cor WHEN 'brancas' "
              "THEN '% w %' ELSE '% b %' END "
              'ORDER BY u.id',
            )
            .get(),
        (l) => prazos[l.read<int>('repertorio_id')] ??= {},
      );
      return {
        for (final id in {...treinos.keys, ...lances.keys})
          id: ResumoDosTreinos(
            treinos: treinos[id]?.read<int>('treinos') ?? 0,
            ultimoEm: treinos[id]?.read<DateTime>('primeira_resposta_em'),
            seus: lances[id]?.read<int>('seus') ?? 0,
            // SUM sem nenhuma resposta dá NULL.
            certos: lances[id]?.readNullable<int>('certos') ?? 0,
            aRever: lances[id]?.readNullable<int>('a_rever') ?? 0,
            prazos: SituacaoDosLances(prazos[id] ?? const {}).prazosJuntos,
          ),
      };
    });
  }

  /// Os ids dos lances já treinados (R14), de cada repertório que tem algum
  /// lance respondido, e se ele tem treinos em "Treinos anteriores". Numa
  /// consulta só para todos.
  Future<Map<int, TreinadosDoRepertorio>> lerTreinados() async {
    await _fila;
    final certo = ResultadoDoLance.certo.name;
    final linhas = await _banco
        .customSelect(
          'SELECT t.repertorio_id, u.lance_id, COUNT(*) AS respostas, '
          "MAX(u.resultado = '$certo') AS acertou, "
          "MAX(t.tipo <> '${_repeticao.name}') AS em_treino "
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
    return {
      for (final MapEntry(key: id, value: treinados) in lances.entries)
        id: (lances: treinados, temTreinos: comTreinos.contains(id)),
    };
  }

  /// Quando volta à revisão cada lance do repertório já respondido (T07), pelas
  /// respostas dele, também as das repetições: a mesma regra do cartão. O lance
  /// apagado fica de fora, e volta com o DESFAZER.
  Future<SituacaoDosLances> lerSituacao(int repertorioId) async {
    await _fila;
    final prazos = <int, PrazoDoLance>{};
    _contarPrazos(
      await _banco
          .customSelect(
            'SELECT u.lance_id, u.resultado, u.treino_id, '
            't.ultima_resposta_em FROM lances l '
            'JOIN respostas u ON u.lance_id = l.id '
            'JOIN treinos t ON t.id = u.treino_id '
            'WHERE l.repertorio_id = ? ORDER BY u.id',
            variables: [Variable.withInt(repertorioId)],
          )
          .get(),
      (_) => prazos,
    );
    return SituacaoDosLances(prazos);
  }

  /// Passa pelas [respostas], na ordem em que foram dadas, e deixa em [onde] o
  /// prazo de cada lance. O dia de uma resposta é o da última do treino dela:
  /// com o da 1ª, um treino que passa da meia-noite deixaria na revisão um
  /// lance que acabou de ser acertado.
  static void _contarPrazos(
    List<QueryRow> respostas,
    Map<int, PrazoDoLance> Function(QueryRow) onde,
  ) {
    final certo = ResultadoDoLance.certo.name;
    final dias = <int, int>{};
    for (final l in respostas) {
      final lance = l.read<int>('lance_id');
      final prazos = onde(l);
      prazos[lance] = PrazoDoLance.depoisDe(
        prazos[lance],
        certo: l.read<String>('resultado') == certo,
        dia: dias[l.read<int>('treino_id')] ??= numeroDoDia(
          l.read<DateTime>('ultima_resposta_em'),
        ),
      );
    }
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
class _Pendente {
  _Pendente(
    this.gravador,
    this.resposta, {
    required this.quando,
    required this.linhas,
    required this.pedidos,
  });

  final _Gravador gravador;
  final LanceTreinado resposta;
  final DateTime quando;
  final int linhas;
  final int pedidos;
}

class _Gravador implements GravadorDoTreino {
  _Gravador(
    this._treinos,
    this._repertorioId,
    this._tipo,
    this._comeco,
    this._rotulo,
  );

  final RepositorioDeTreinos _treinos;
  final int _repertorioId;
  final TipoDeTreino _tipo;
  final LinhaDoEstudo _comeco;
  final String? _rotulo;

  @override
  int? treinoId;

  @override
  DateTime? primeiraRespostaEm;

  @override
  bool get faltaGravar => _treinos._pendentes.any((p) => p.gravador == this);

  @override
  Future<void> responder(
    LanceTreinado resposta, {
    required int linhas,
    required int pedidos,
  }) {
    _treinos._pendentes.add(
      _Pendente(
        this,
        resposta,
        quando: _treinos.agora(),
        linhas: linhas,
        pedidos: pedidos,
      ),
    );
    return gravarOQueFalta();
  }

  @override
  Future<void> gravarOQueFalta() => _treinos._gravar(this);

  /// Uma resposta deste treino, a 1ª das que faltam. O id só vale depois do
  /// commit.
  Future<void> _gravar(_Pendente p) async {
    final id = await _treinos._banco.transaction(() => _inserir(p));
    treinoId = id;
    primeiraRespostaEm ??= p.quando;
  }

  Future<int> _inserir(_Pendente p) async {
    final banco = _treinos._banco;
    final id =
        treinoId ??
        await banco
            .into(banco.treinos)
            .insert(
              TreinosCompanion.insert(
                repertorioId: _repertorioId,
                tipo: _tipo,
                comeco: textoDoComeco(_comeco),
                desde: Value(_rotulo),
                primeiraRespostaEm: p.quando,
                ultimaRespostaEm: p.quando,
                pedidos: p.pedidos,
                linhas: p.linhas,
                certos: 0,
                errados: 0,
                comDica: 0,
                viuAResposta: 0,
              ),
            );
    await banco
        .into(banco.respostas)
        .insert(
          RespostasCompanion.insert(
            treinoId: id,
            lanceId: p.resposta.lance.id,
            resultado: p.resposta.resultado,
            jogadoNoLugar: Value(p.resposta.jogadoNoLugar),
          ),
          // Sem o target, o DoNothing vale só para a chave primária, e a
          // resposta repetida daria erro.
          onConflict: DoNothing(
            target: [banco.respostas.treinoId, banco.respostas.lanceId],
          ),
        );
    await _atualizarTotais(id, p);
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
        pedidos: Value(ultima.pedidos),
        certos: Value(de(ResultadoDoLance.certo)),
        errados: Value(de(ResultadoDoLance.errado)),
        comDica: Value(de(ResultadoDoLance.comDica)),
        viuAResposta: Value(de(ResultadoDoLance.resposta)),
      ),
    );
  }
}
