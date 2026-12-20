// Regras dos repertórios (R01): limites, espaços, nome válido, pesquisa sem
// diferença de maiúscula e acento, filtro por cor e ordem da lista.

import 'package:characters/characters.dart';

/// Cor do repertório. Gravada no banco pelo nome (`brancas`, `pretas`):
/// valor novo só no fim, e nunca renomear.
enum CorDoRepertorio { brancas, pretas }

/// Filtro de cor de Meus treinos.
enum FiltroDeCor { todos, brancas, pretas }

/// Nome: até 60 caracteres como a pessoa vê (emoji = 1), uma linha.
const limiteDoNome = 60;

/// Descrição: até 200 caracteres, aceita quebra de linha.
const limiteDaDescricao = 200;

/// Um repertório como o app o vê.
class Repertorio {
  const Repertorio({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.cor,
    required this.criadoEm,
    required this.atualizadoEm,
  });

  final int id;
  final String nome;

  /// '' quando não há descrição.
  final String descricao;
  final CorDoRepertorio cor;
  final DateTime criadoEm;
  final DateTime atualizadoEm;

  @override
  String toString() => 'Repertorio($id, $nome, ${cor.name})';
}

/// Nome como é gravado: sem espaços nas pontas.
String limparNome(String nome) => nome.trim();

/// Descrição como é gravada: sem espaços nas pontas; vazia vira ''.
String limparDescricao(String descricao) => descricao.trim();

/// O nome pode ser gravado: depois de limpo, tem de 1 a [limiteDoNome]
/// caracteres.
bool nomeValido(String nome) {
  final limpo = limparNome(nome);
  return limpo.isNotEmpty && limpo.characters.length <= limiteDoNome;
}

/// A descrição pode ser gravada: depois de limpa, até [limiteDaDescricao].
bool descricaoValida(String descricao) =>
    limparDescricao(descricao).characters.length <= limiteDaDescricao;

const _comAcento = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
const _semAcento = 'aaaaaeeeeiiiiooooouuuucn';

/// Texto para pesquisa e ordem: minúsculas e sem acento.
String normalizar(String texto) {
  final minusculas = texto.toLowerCase();
  final saida = StringBuffer();
  for (final letra in minusculas.split('')) {
    final i = _comAcento.indexOf(letra);
    saida.write(i < 0 ? letra : _semAcento[i]);
  }
  return saida.toString();
}

/// Ordem de Meus treinos: nome normalizado; nomes iguais, o mais antigo
/// primeiro (criado_em e depois id).
int compararRepertorios(Repertorio a, Repertorio b) {
  final porNome = normalizar(a.nome).compareTo(normalizar(b.nome));
  if (porNome != 0) return porNome;
  final porData = a.criadoEm.compareTo(b.criadoEm);
  if (porData != 0) return porData;
  return a.id.compareTo(b.id);
}

/// O repertório passa no filtro de cor.
bool passaNaCor(Repertorio r, FiltroDeCor filtro) => switch (filtro) {
  FiltroDeCor.todos => true,
  FiltroDeCor.brancas => r.cor == CorDoRepertorio.brancas,
  FiltroDeCor.pretas => r.cor == CorDoRepertorio.pretas,
};

/// O repertório tem [pesquisa] (sem espaços nas pontas, sem diferença de
/// maiúscula e acento) em qualquer parte do nome ou da descrição.
bool passaNaPesquisa(Repertorio r, String pesquisa) {
  final procurado = normalizar(pesquisa.trim());
  if (procurado.isEmpty) return true;
  return normalizar(r.nome).contains(procurado) ||
      normalizar(r.descricao).contains(procurado);
}

/// A lista de Meus treinos: filtra por cor e pesquisa, depois ordena.
List<Repertorio> filtrarEOrdenar(
  Iterable<Repertorio> repertorios, {
  FiltroDeCor cor = FiltroDeCor.todos,
  String pesquisa = '',
}) {
  return [
    for (final r in repertorios)
      if (passaNaCor(r, cor) && passaNaPesquisa(r, pesquisa)) r,
  ]..sort(compararRepertorios);
}
