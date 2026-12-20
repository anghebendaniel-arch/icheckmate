import 'package:drift/drift.dart';

import '../dominio/repertorio.dart';
import 'banco.dart';

/// Leitura e gravação dos repertórios. Filtro e ordem ficam no domínio
/// ([filtrarEOrdenar]): a lista é pequena.
class RepositorioDeRepertorios {
  RepositorioDeRepertorios(this._banco, {DateTime Function()? agora})
    : _agora = agora ?? DateTime.now;

  final BancoDoApp _banco;
  final DateTime Function() _agora;

  /// Repertórios fora da lixeira, a cada mudança.
  Stream<List<Repertorio>> observarAtivos() {
    final consulta = _banco.select(_banco.repertorios)
      ..where((t) => t.apagadoEm.isNull());
    return consulta.watch().map((linhas) => linhas.map(_paraDominio).toList());
  }

  /// Cria um repertório; devolve o id. Nome e descrição são limpos aqui.
  Future<int> criar({
    required String nome,
    required String descricao,
    required CorDoRepertorio cor,
  }) {
    final agora = _agora();
    return _banco
        .into(_banco.repertorios)
        .insert(
          RepertoriosCompanion.insert(
            nome: _nomeConferido(nome),
            descricao: Value(_descricaoConferida(descricao)),
            cor: cor,
            criadoEm: agora,
            atualizadoEm: agora,
          ),
        );
  }

  /// Muda nome e descrição; a cor e o criado_em ficam.
  Future<void> editar(
    int id, {
    required String nome,
    required String descricao,
  }) {
    return _atualizar(
      id,
      RepertoriosCompanion(
        nome: Value(_nomeConferido(nome)),
        descricao: Value(_descricaoConferida(descricao)),
        atualizadoEm: Value(_agora()),
      ),
    );
  }

  /// Põe na lixeira, sem mudar o atualizado_em.
  /// Só move o que está ativo: na lixeira, dá erro e o apagado_em fica.
  Future<void> moverParaALixeira(int id) => _atualizar(
    id,
    RepertoriosCompanion(apagadoEm: Value(_agora())),
    soAtivo: true,
  );

  /// Tira da lixeira: o repertório volta como estava.
  Future<void> desfazerLixeira(int id) =>
      _atualizar(id, const RepertoriosCompanion(apagadoEm: Value(null)));

  Future<void> _atualizar(
    int id,
    RepertoriosCompanion mudanca, {
    bool soAtivo = false,
  }) async {
    final consulta = _banco.update(_banco.repertorios)
      ..where(
        (t) =>
            soAtivo ? t.id.equals(id) & t.apagadoEm.isNull() : t.id.equals(id),
      );
    final mudados = await consulta.write(mudanca);
    if (mudados != 1) {
      throw StateError('repertório $id não encontrado');
    }
  }

  String _nomeConferido(String nome) {
    if (!nomeValido(nome)) {
      throw ArgumentError.value(nome, 'nome', 'vazio ou maior que o limite');
    }
    return limparNome(nome);
  }

  String _descricaoConferida(String descricao) {
    if (!descricaoValida(descricao)) {
      throw ArgumentError.value(descricao, 'descricao', 'maior que o limite');
    }
    return limparDescricao(descricao);
  }

  static Repertorio _paraDominio(LinhaDeRepertorio l) => Repertorio(
    id: l.id,
    nome: l.nome,
    descricao: l.descricao,
    cor: l.cor,
    criadoEm: l.criadoEm,
    atualizadoEm: l.atualizadoEm,
  );
}
