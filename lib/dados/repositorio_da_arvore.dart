import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:drift/drift.dart';

import '../dominio/arvore.dart';
import '../dominio/comentario.dart';
import '../dominio/espera.dart';
import '../dominio/plano.dart';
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

/// Resultado de [RepositorioDaArvore.gravarPasso]: a espera e o lance, novos ou
/// já guardados; nulos se o passo não vale ([TipoDeJogada.repete] ou ilegal).
class ResultadoDoPasso {
  const ResultadoDoPasso(this.tipo, {this.esperaId, this.lanceId, this.criou});

  final TipoDeJogada tipo;
  final int? esperaId;
  final int? lanceId;

  /// O lance a apagar para desfazer só o que este passo gravou: a espera, se
  /// foi ele que a criou; senão, o lance. Nulo se nada gravou.
  final int? criou;
}

/// O que [RepositorioDaArvore.apagarRamo] tirou, linha por linha, para
/// desfazer com [RepositorioDaArvore.restaurarRamo].
class RamoApagado {
  const RamoApagado({
    required this.repertorioId,
    required this.posicoes,
    required this.lances,
    required this.atualizadoEmAntes,
    required this.atualizadoEmDoApagar,
    required this.maiorLanceIdQueFicou,
    required this.quantidadeDePosicoes,
  });

  final int repertorioId;
  final List<LinhaDePosicao> posicoes;
  final List<LinhaDeLance> lances;

  /// atualizado_em do repertório antes de apagar: o desfazer o devolve.
  final DateTime atualizadoEmAntes;

  /// atualizado_em que o apagar gravou (como o banco o guarda, em segundos)
  /// e o maior id de lance do repertório que ficou (0 se nenhum): o desfazer
  /// só vale se os dois continuam iguais, isto é, se nada mudou depois
  /// (R02c). O id pega o lance gravado no mesmo segundo do apagar, porque o
  /// autoIncrement nunca reusa id.
  final DateTime atualizadoEmDoApagar;
  final int maiorLanceIdQueFicou;

  /// Posições que saíram, sem contar a inicial (PlanoDeApagar).
  final int quantidadeDePosicoes;
}

/// Leitura e gravação da árvore do repertório (R02a). As regras ficam em
/// [ArvoreDoRepertorio]; aqui, a árvore inteira é lida com uma consulta por
/// tabela. Gravar, comentar, apagar e restaurar exigem repertório ativo (na
/// lixeira ou inexistente: StateError e nada muda). Erros do banco chegam a
/// quem chamou.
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
            .listen(
              (_) => reler(),
              onError: (Object erro, StackTrace pilha) {
                if (!saida.isClosed) saida.addError(erro, pilha);
              },
            );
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
        comentario: l.comentario,
      ),
    ),
  );

  Future<Map<int, ResumoDaArvore>> _lerResumos() async {
    final repertorios = await (_banco.select(
      _banco.repertorios,
    )..where((t) => t.apagadoEm.isNull())).get();
    // Agrupadas numa passada só: filtrar por repertório num laço percorria
    // todas as linhas uma vez por repertório.
    final posicoes = <int, List<LinhaDePosicao>>{};
    for (final p in await _banco.select(_banco.posicoes).get()) {
      (posicoes[p.repertorioId] ??= []).add(p);
    }
    final lances = <int, List<LinhaDeLance>>{};
    for (final l in await _banco.select(_banco.lances).get()) {
      (lances[l.repertorioId] ??= []).add(l);
    }
    final resumos = <int, ResumoDaArvore>{};
    for (final r in repertorios) {
      final arvore = _arvoreDe((
        posicoes[r.id] ?? const [],
        lances[r.id] ?? const [],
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
    final arvore = _arvoreDe(await _lerLinhas(repertorioId));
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
    final deId = await _idDaPosicao(repertorioId, arvore, deChave, agora);
    final lanceId = await _inserirLance(
      repertorioId,
      arvore,
      deId,
      agora,
      chaveDeDestino: jogada.chaveDeDestino!,
      uci: jogada.uci!,
      san: jogada.san!,
    );
    await _mudarAtualizadoEm(repertorioId, agora);
    return ResultadoDaGravacao(jogada, lanceId);
  });

  /// Grava um passo do plano (R08a): o adversário espera na posição [deChave] e
  /// a pessoa joga [uci]. A espera e o lance que faltarem entram juntos ou não
  /// entram. Só a cor que não é a do repertório espera, e nunca na posição
  /// inicial: senão, StateError. Já existe, repete ou ilegal: nada grava.
  Future<ResultadoDoPasso> gravarPasso(
    int repertorioId,
    String deChave,
    String uci,
  ) => _banco.transaction(() async {
    final repertorio = await _repertorioAtivo(repertorioId);
    if (vezDaCor(deChave, repertorio.cor) || deChave == chaveInicial) {
      throw StateError('ninguém espera na posição $deChave');
    }
    final arvore = _arvoreDe(await _lerLinhas(repertorioId));
    final de = arvore.posicaoDaChaveGuardada(deChave);
    if (de == null) throw StateError('a posição $deChave não está na árvore');
    final lance = uci.length < 4 ? null : Move.parse(uci);
    if (lance == null) return const ResultadoDoPasso(TipoDeJogada.ilegal);
    final passo = arvore.oQueAconteceNoPasso(deChave, lance);
    final jogada = passo.jogada;
    final existente = jogada.lanceExistente?.id;
    if (passo.tipo == TipoDeJogada.jaExiste) {
      return ResultadoDoPasso(
        passo.tipo,
        esperaId: passo.espera!.id,
        lanceId: existente,
      );
    }
    if (passo.tipo != TipoDeJogada.novo) return ResultadoDoPasso(passo.tipo);

    final agora = _agora();
    final esperaId =
        passo.espera?.id ??
        await _inserirLance(
          repertorioId,
          arvore,
          de.id,
          agora,
          chaveDeDestino: passo.chaveDaEspera!,
          uci: uciDaEspera,
          san: sanDaEspera,
        );
    final lanceId =
        existente ??
        await _inserirLance(
          repertorioId,
          arvore,
          (await _linhaDoLance(esperaId)).paraPosicaoId,
          agora,
          chaveDeDestino: jogada.chaveDeDestino!,
          uci: jogada.uci!,
          san: jogada.san!,
        );
    await _mudarAtualizadoEm(repertorioId, agora);
    return ResultadoDoPasso(
      passo.tipo,
      esperaId: esperaId,
      lanceId: lanceId,
      criou: passo.espera == null ? esperaId : lanceId,
    );
  });

  /// O id da posição de [chave]; cria a que falta na [arvore].
  Future<int> _idDaPosicao(
    int repertorioId,
    ArvoreDoRepertorio arvore,
    String chave,
    DateTime agora,
  ) async =>
      arvore.posicaoDaChaveGuardada(chave)?.id ??
      await _banco
          .into(_banco.posicoes)
          .insert(
            PosicoesCompanion.insert(
              repertorioId: repertorioId,
              chave: chave,
              criadoEm: agora,
            ),
          );

  /// Grava um lance que sai de [deId], depois dos que já saem dela na [arvore],
  /// e a posição de destino, se falta. Devolve o id do lance.
  Future<int> _inserirLance(
    int repertorioId,
    ArvoreDoRepertorio arvore,
    int deId,
    DateTime agora, {
    required String chaveDeDestino,
    required String uci,
    required String san,
  }) async {
    final para = await _idDaPosicao(
      repertorioId,
      arvore,
      chaveDeDestino,
      agora,
    );
    final ordens = arvore.lances
        .where((l) => l.dePosicaoId == deId)
        .map((l) => l.ordem);
    return _banco
        .into(_banco.lances)
        .insert(
          LancesCompanion.insert(
            repertorioId: repertorioId,
            dePosicaoId: deId,
            paraPosicaoId: para,
            uci: uci,
            san: san,
            ordem: ordens.fold(0, (a, b) => a > b ? a : b) + 1,
            criadoEm: agora,
          ),
        );
  }

  /// Grava o comentário do lance, já limpo (limparComentario): vazio ou nulo
  /// apaga. Igual ao gravado: nada muda, nem o atualizado_em. Lance
  /// inexistente: StateError.
  Future<void> gravarComentario(int lanceId, String? comentario) =>
      _banco.transaction(() async {
        final linha = await _linhaDoLance(lanceId);
        await _repertorioAtivo(linha.repertorioId);
        final limpo = limparComentario(comentario);
        if (limpo == linha.comentario) return;
        await (_banco.update(_banco.lances)..where((t) => t.id.equals(lanceId)))
            .write(LancesCompanion(comentario: Value(limpo)));
        await _mudarAtualizadoEm(linha.repertorioId, _agora());
      });

  Future<LinhaDeLance> _linhaDoLance(int lanceId) async {
    final linha = await (_banco.select(
      _banco.lances,
    )..where((t) => t.id.equals(lanceId))).getSingleOrNull();
    if (linha == null) throw StateError('lance $lanceId não encontrado');
    return linha;
  }

  /// Apaga o lance e o que deixar de se alcançar sem ele
  /// (ArvoreDoRepertorio.planoDeApagar). Devolve as linhas que saíram. Também
  /// é o DESFAZER da gravação de um lance novo.
  Future<RamoApagado> apagarRamo(int lanceId) => _banco.transaction(() async {
    final linha = await _linhaDoLance(lanceId);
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
      atualizadoEmDoApagar: (await _repertorioAtivo(repertorio.id))
          .atualizadoEm,
      maiorLanceIdQueFicou: await _maiorLanceId(repertorio.id),
      repertorioId: repertorio.id,
      posicoes: posicoes.toList()..sort((a, b) => a.id.compareTo(b.id)),
      lances: lances.toList()..sort((a, b) => a.id.compareTo(b.id)),
      atualizadoEmAntes: repertorio.atualizadoEm,
      quantidadeDePosicoes: plano.quantidadeDePosicoes,
    );
  });

  Future<int> _maiorLanceId(int repertorioId) async {
    final maior = _banco.lances.id.max();
    final linha =
        await (_banco.selectOnly(_banco.lances)
              ..addColumns([maior])
              ..where(_banco.lances.repertorioId.equals(repertorioId)))
            .getSingle();
    return linha.read(maior) ?? 0;
  }

  /// Põe de volta exatamente as linhas de [ramo] (mesmos ids, mesma ordem) e
  /// o atualizado_em de antes. Só vale se o repertório não mudou depois do
  /// apagar (outro lance gravado ou outro ramo apagado): se mudou, StateError
  /// e nada muda (R02c), porque o ramo poderia fechar um círculo que o
  /// gravarLance barraria. Se não der por outro motivo, nada muda e o erro
  /// chega a quem chamou.
  Future<void> restaurarRamo(RamoApagado ramo) => _banco.transaction(() async {
    final repertorio = await _repertorioAtivo(ramo.repertorioId);
    if (repertorio.atualizadoEm != ramo.atualizadoEmDoApagar ||
        await _maiorLanceId(ramo.repertorioId) > ramo.maiorLanceIdQueFicou) {
      throw StateError(
        'o repertório ${ramo.repertorioId} mudou depois de apagar o ramo: '
        'o desfazer não vale mais',
      );
    }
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
