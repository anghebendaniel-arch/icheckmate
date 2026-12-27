import '../dominio/arvore.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/repertorio.dart';
import 'banco.dart';
import 'repositorio_da_arvore.dart';
import 'repositorio_de_repertorios.dart';

/// O repertório em montagem depois de uma gravação.
typedef RepertorioEmMontagem = ({int id, ArvoreDoRepertorio arvore});

/// As gravações de "Montar com ajuda" (R09b), cada uma numa transação só: tudo
/// ou nada. As regras são as do estudo: só se chama criar, gravarLance e
/// apagarRamo.
class GravacaoDaMontagem {
  GravacaoDaMontagem(this._banco, {DateTime Function()? agora})
    : _arvores = RepositorioDaArvore(_banco, agora: agora),
      _repertorios = RepositorioDeRepertorios(_banco, agora: agora);

  final BancoDoApp _banco;
  final RepositorioDaArvore _arvores;
  final RepositorioDeRepertorios _repertorios;

  /// O 1º lance guardado: o repertório nasce com ele.
  Future<RepertorioEmMontagem> comecar({
    required String nome,
    required CorDoRepertorio cor,
    required List<LanceDaMontagem> lances,
  }) => _banco.transaction(() async {
    final id = await _repertorios.criar(nome: nome, descricao: '', cor: cor);
    return _gravar(id, lances);
  });

  Future<RepertorioEmMontagem> guardar(
    int repertorioId,
    List<LanceDaMontagem> lances,
  ) => _banco.transaction(() => _gravar(repertorioId, lances));

  /// Grava os [lances] e só depois apaga o ramo de [antigo]: a continuação que
  /// serve aos dois se alcança pelo novo e fica.
  Future<RepertorioEmMontagem> trocar(
    int repertorioId,
    List<LanceDaMontagem> lances, {
    required int antigo,
  }) => _banco.transaction(() async {
    await _gravar(repertorioId, lances);
    await _arvores.apagarRamo(antigo);
    return (id: repertorioId, arvore: await _arvores.lerArvore(repertorioId));
  });

  Future<RepertorioEmMontagem> _gravar(
    int repertorioId,
    List<LanceDaMontagem> lances,
  ) async {
    for (final l in lances) {
      final tipo = (await _arvores.gravarLance(
        repertorioId,
        l.origem,
        l.uci,
      )).tipo;
      // O gravarLance não lança nestes dois: aqui, desfaz tudo.
      if (tipo == TipoDeJogada.repete || tipo == TipoDeJogada.ilegal) {
        throw StateError('${l.san} não entra no repertório: ${tipo.name}');
      }
    }
    return (id: repertorioId, arvore: await _arvores.lerArvore(repertorioId));
  }
}
