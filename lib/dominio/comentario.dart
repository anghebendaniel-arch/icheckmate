/// O texto do comentário de um lance (P03): a limpeza antes de gravar e a
/// versão de uma linha para a lista de lances guardados.
library;

/// O comentário como fica gravado: quebras de linha em LF, sem espaços nem
/// linhas vazias nas pontas, e as chaves viram parênteses (no PGN, elas
/// delimitam o comentário). Nulo se não sobra nada: sem comentário.
String? limparComentario(String? texto) {
  if (texto == null) return null;
  final limpo = texto
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .replaceAll('{', '(')
      .replaceAll('}', ')')
      .trim();
  return limpo.isEmpty ? null : limpo;
}

final _espacos = RegExp(r'\s+');

/// O comentário numa linha só: cada sequência de espaços, tabulações e
/// quebras vira um espaço.
String comentarioNumaLinha(String comentario) =>
    comentario.replaceAll(_espacos, ' ').trim();
