import 'package:drift/drift.dart';

import '../dominio/arvore.dart';
import '../dominio/comentario.dart';
import '../dominio/leitor_de_pgn.dart';
import '../dominio/repertorio.dart';
import 'banco.dart';
import 'repositorio_de_repertorios.dart';

/// Grava um PGN lido como repertório novo (P01b).
class ImportacaoDeRepertorio {
  ImportacaoDeRepertorio(this._banco, {DateTime Function()? agora})
    : _agora = agora ?? DateTime.now;

  final BancoDoApp _banco;
  final DateTime Function() _agora;

  /// Cria o repertório com a árvore de [lido] e devolve o id. Uma transação
  /// só, com 4 comandos ao banco, seja qual for o tamanho: o repertório, as
  /// posições em lote, a leitura dos ids delas e os lances em lote. Falha em
  /// qualquer ponto: nada fica gravado.
  Future<int> importar(
    PgnLido lido, {
    required String nome,
    required String descricao,
    required CorDoRepertorio cor,
  }) => _banco.transaction(() async {
    final agora = _agora();
    final id = await RepositorioDeRepertorios(
      _banco,
      agora: () => agora,
    ).criar(nome: nome, descricao: descricao, cor: cor);
    final chaves = {
      chaveInicial,
      for (final l in lido.lances) l.chaveDeDestino,
    };
    await _banco.batch(
      (lote) => lote.insertAll(_banco.posicoes, [
        for (final chave in chaves)
          PosicoesCompanion.insert(
            repertorioId: id,
            chave: chave,
            criadoEm: agora,
          ),
      ]),
    );
    final posicoes = await (_banco.select(
      _banco.posicoes,
    )..where((t) => t.repertorioId.equals(id))).get();
    final idDaChave = {for (final p in posicoes) p.chave: p.id};
    await _banco.batch(
      (lote) => lote.insertAll(_banco.lances, [
        for (final l in lido.lances)
          LancesCompanion.insert(
            repertorioId: id,
            dePosicaoId: idDaChave[l.chaveDeOrigem]!,
            paraPosicaoId: idDaChave[l.chaveDeDestino]!,
            uci: l.uci,
            san: l.san,
            ordem: l.ordem,
            criadoEm: agora,
            comentario: Value(limparComentario(l.comentario)),
          ),
      ]),
    );
    return id;
  });
}
