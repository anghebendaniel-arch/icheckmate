import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:drift/drift.dart';

import '../dominio/arvore.dart';
import 'banco.dart';

/// Para o cartão de Meus treinos (R02b): o "N posições" e a capa.
class ResumoDaArvore {
  const ResumoDaArvore({
    required this.repertorioId,
    required this.totalDePosicoes,
    required this.chaveDaCapa,
    required this.ultimoLanceDaCapa,
  });

  final int repertorioId;
  final int totalDePosicoes;
  final String chaveDaCapa;

  /// Último lance do caminho mais curto até a capa; nulo na inicial.
  final LanceDaArvore? ultimoLanceDaCapa;
}

/// Resultado de [RepositorioDaArvore.gravarLance]. [lanceId] só quando
/// gravou ([TipoDeJogada.novo]).
class ResultadoDaGravacao {
  const ResultadoDaGravacao(this.jogada, this.lanceId);

  final Jogada jogada;
  final int? lanceId;

  TipoDeJogada get tipo => jogada.tipo;
}

/// O que [RepositorioDaArvore.apagarRamo] tirou, linha por linha, para
/// desfazer com [RepositorioDaArvore.restaurarRamo].
class RamoApagado {
  const RamoApagado({
    required this.repertorioId,
    required this.posicoes,
    required this.lances,
    required this.atualizadoEmAntes,
    required this.quantidadeDePosicoes,
  });

  final int repertorioId;
  final List<LinhaDePosicao> posicoes;
  final List<LinhaDeLance> lances;

  /// atualizado_em do repertório antes de apagar: o desfazer o devolve.
  final DateTime atualizadoEmAntes;

  /// Posições que saíram, sem contar a inicial (PlanoDeApagar).
  final int quantidadeDePosicoes;
}

/// Leitura e gravação da árvore do repertório (R02a). As regras ficam em
/// [ArvoreDoRepertorio]; aqui, a árvore inteira é lida com uma consulta por
/// tabela. Gravar, apagar e restaurar exigem repertório ativo (na lixeira ou
/// inexistente: StateError e nada muda). Erros do banco chegam a quem chamou.
class RepositorioDaArvore {
  RepositorioDaArvore(this._banco, {DateTime Function()? agora})
    : _agora = agora ?? DateTime.now;

  final BancoDoApp _banco;
  final DateTime Function() _agora;

  /// A árvore do repertório, de novo a cada mudança em posições ou lances.
  Stream<ArvoreDoRepertorio> observarArvore(int repertorioId) => _observar({
    _banco.posicoes,
    _banco.lances,
  }, () async => _arvoreDe(await _lerLinhas(repertorioId)));

  /// Para cada repertório ativo, o total de posições e a capa.
  Stream<Map<int, ResumoDaArvore>> observarResumos() => _observar({
    _banco.repertorios,
    _banco.posicoes,
    _banco.lances,
  }, _lerResumos);

  /// Relê com [ler] logo ao ouvir e a cada mudança nas [tabelas], uma
  /// leitura por vez, numa transação (as tabelas vêm do mesmo momento). Ouve
  /// as mudanças antes da 1ª leitura, para não perder nenhuma.
  Stream<T> _observar<T>(
    Set<TableInfo<Table, Object?>> tabelas,
    Future<T> Function() ler,
  ) {
    late final StreamController<T> saida;
    StreamSubscription<Set<TableUpdate>>? mudancas;
    var fila = Future<void>.value();
    void reler() {
      fila = fila.then((_) async {
        if (saida.isClosed) return;
        try {
          final lido = await _banco.transaction(ler);
          if (!saida.isClosed) saida.add(lido);
        } catch (erro, pilha) {
          if (!saida.isClosed) saida.addError(erro, pilha);
        }
      });
    }

    saida = StreamController<T>(
      onListen: () {
        mudancas = _banco
            .tableUpdates(TableUpdateQuery.onAllTables(tabelas))
            .listen((_) => reler(), onError: saida.addError);
        reler();
      },
      onCancel: () {
        // Sem await: o close só termina depois deste onCancel.
        unawaited(saida.close());
        return mudancas?.cancel();
      },
    );
    return saida.stream;
  }

  Future<(List<LinhaDePosicao>, List<LinhaDeLance>)> _lerLinhas(
    int repertorioId,
  ) async {
    final posicoes = await (_banco.select(
      _banco.posicoes,
    )..where((t) => t.repertorioId.equals(repertorioId))).get();
    final lances = await (_banco.select(
      _banco.lances,
    )..where((t) => t.repertorioId.equals(repertorioId))).get();
    return (posicoes, lances);
  }

  static ArvoreDoRepertorio _arvoreDe(
    (List<LinhaDePosicao>, List<LinhaDeLance>) linhas,
  ) => ArvoreDoRepertorio(
    linhas.$1.map((p) => PosicaoDaArvore(id: p.id, chave: p.chave)),
    linhas.$2.map(
      (l) => LanceDaArvore(
        id: l.id,
        dePosicaoId: l.dePosicaoId,
        paraPosicaoId: l.paraPosicaoId,
        uci: l.uci,
        san: l.san,
        ordem: l.ordem,
      ),
    ),
  );

  Future<Map<int, ResumoDaArvore>> _lerResumos() async {
    final repertorios = await (_banco.select(
      _banco.repertorios,
    )..where((t) => t.apagadoEm.isNull())).get();
    final posicoes = await _banco.select(_banco.posicoes).get();
    final lances = await _banco.select(_banco.lances).get();
    final resumos = <int, ResumoDaArvore>{};
    for (final r in repertorios) {
      final arvore = _arvoreDe((
        posicoes.where((p) => p.repertorioId == r.id).toList(),
        lances.where((l) => l.repertorioId == r.id).toList(),
      ));
      final capa = arvore.capa(r.capaFen);
      resumos[r.id] = ResumoDaArvore(
        repertorioId: r.id,
        totalDePosicoes: arvore.totalDePosicoes,
        chaveDaCapa: capa.chave,
        ultimoLanceDaCapa: capa.ultimoLance,
      );
    }
    return resumos;
  }

  Future<LinhaDeRepertorio> _repertorioAtivo(int id) async {
    final linha = await (_banco.select(
      _banco.repertorios,
    )..where((t) => t.id.equals(id) & t.apagadoEm.isNull())).getSingleOrNull();
    if (linha == null) {
      throw StateError(
        'repertório $id não está ativo (lixeira ou inexistente)',
      );
    }
    return linha;
  }

  Future<void> _mudarAtualizadoEm(int repertorioId, DateTime quando) =>
      (_banco.update(_banco.repertorios)
            ..where((t) => t.id.equals(repertorioId)))
          .write(RepertoriosCompanion(atualizadoEm: Value(quando)));

  /// Joga [uci] na posição [deChave] do repertório e grava se for lance
  /// novo. Árvore vazia: [deChave] tem de ser a inicial (a raiz nasce aqui).
  /// O roque vale com o rei na casa final ou na torre e é gravado com o rei
  /// na casa final. Já existe, repete ou ilegal: nada grava.
  Future<ResultadoDaGravacao> gravarLance(
    int repertorioId,
    String deChave,
    String uci,
  ) => _banco.transaction(() async {
    await _repertorioAtivo(repertorioId);
    final linhas = await _lerLinhas(repertorioId);
    final arvore = _arvoreDe(linhas);
    if (arvore.lances.isEmpty) {
      if (deChave != chaveInicial) {
        throw StateError('árvore vazia: o 1º lance sai da posição inicial');
      }
    } else if (arvore.posicaoDaChaveGuardada(deChave) == null) {
      throw StateError('a posição $deChave não está na árvore');
    }
    final lance = uci.length < 4 ? null : Move.parse(uci);
    final jogada = lance == null
        ? const Jogada.ilegal()
        : arvore.oQueAconteceAoJogar(deChave, lance);
    if (jogada.tipo != TipoDeJogada.novo) {
      return ResultadoDaGravacao(jogada, null);
    }

    final agora = _agora();
    Future<int> idDaPosicao(String chave) async {
      final guardada = arvore.posicaoDaChaveGuardada(chave);
      if (guardada != null) return guardada.id;
      return _banco
          .into(_banco.posicoes)
          .insert(
            PosicoesCompanion.insert(
              repertorioId: repertorioId,
              chave: chave,
              criadoEm: agora,
            ),
          );
    }

    final deId = await idDaPosicao(deChave);
    final paraId = await idDaPosicao(jogada.chaveDeDestino!);
    final ordens = linhas.$2
        .where((l) => l.dePosicaoId == deId)
        .map((l) => l.ordem);
    final ordem = ordens.fold(0, (a, b) => a > b ? a : b) + 1;
    final lanceId = await _banco
        .into(_banco.lances)
        .insert(
          LancesCompanion.insert(
            repertorioId: repertorioId,
            dePosicaoId: deId,
            paraPosicaoId: paraId,
            uci: jogada.uci!,
            san: jogada.san!,
            ordem: ordem,
            criadoEm: agora,
          ),
        );
    await _mudarAtualizadoEm(repertorioId, agora);
    return ResultadoDaGravacao(jogada, lanceId);
  });

  /// Apaga o lance e o que deixar de se alcançar sem ele
  /// (ArvoreDoRepertorio.planoDeApagar). Devolve as linhas que saíram. Também
  /// é o DESFAZER da gravação de um lance novo.
  Future<RamoApagado> apagarRamo(int lanceId) => _banco.transaction(() async {
    final linha = await (_banco.select(
      _banco.lances,
    )..where((t) => t.id.equals(lanceId))).getSingleOrNull();
    if (linha == null) throw StateError('lance $lanceId não encontrado');
    final repertorio = await _repertorioAtivo(linha.repertorioId);
    final linhas = await _lerLinhas(repertorio.id);
    final arvore = _arvoreDe(linhas);
    final plano = arvore.planoDeApagar(arvore.lancePorId(lanceId)!);

    final lances = linhas.$2.where((l) => plano.lanceIds.contains(l.id));
    final posicoes = linhas.$1.where((p) => plano.posicaoIds.contains(p.id));
    await (_banco.delete(
      _banco.lances,
    )..where((t) => t.id.isIn(plano.lanceIds))).go();
    await (_banco.delete(
      _banco.posicoes,
    )..where((t) => t.id.isIn(plano.posicaoIds))).go();
    await _mudarAtualizadoEm(repertorio.id, _agora());
    return RamoApagado(
      repertorioId: repertorio.id,
      posicoes: posicoes.toList()..sort((a, b) => a.id.compareTo(b.id)),
      lances: lances.toList()..sort((a, b) => a.id.compareTo(b.id)),
      atualizadoEmAntes: repertorio.atualizadoEm,
      quantidadeDePosicoes: plano.quantidadeDePosicoes,
    );
  });

  /// Põe de volta exatamente as linhas de [ramo] (mesmos ids, mesma ordem) e
  /// o atualizado_em de antes. Se não der (ex.: o mesmo lance foi gravado de
  /// novo), nada muda e o erro chega a quem chamou.
  Future<void> restaurarRamo(RamoApagado ramo) => _banco.transaction(() async {
    await _repertorioAtivo(ramo.repertorioId);
    for (final p in ramo.posicoes) {
      await _banco.into(_banco.posicoes).insert(p, mode: InsertMode.insert);
    }
    for (final l in ramo.lances) {
      await _banco.into(_banco.lances).insert(l, mode: InsertMode.insert);
    }
    await _mudarAtualizadoEm(ramo.repertorioId, ramo.atualizadoEmAntes);
  });

  /// Escolhe a posição de [chave] como capa (nula = volta à automática).
  /// Não muda o atualizado_em.
  Future<void> escolherCapa(int repertorioId, String? chave) async {
    final mudados =
        await (_banco.update(_banco.repertorios)
              ..where((t) => t.id.equals(repertorioId)))
            .write(RepertoriosCompanion(capaFen: Value(chave)));
    if (mudados != 1) {
      throw StateError('repertório $repertorioId não encontrado');
    }
  }
}
