/// As duas listas de aberturas: a do Scid (scid.eco) e a do Lichess (TSV).
/// Estar na lista é ser qualquer posição do caminho de uma linha dela.
library;

import 'package:icheckmate/dominio/aberturas.dart';

/// Quantas posições as listas têm nas versões fixadas (a do Scid pelo
/// SHA-256, a do Lichess pelo commit em assets/aberturas/ORIGEM.md).
const posicoesDoScid = 12324;
const posicoesDoLichess = 7983;
const posicoesDasDuasListas = 15123;

final _entrada = RegExp(r'^\S+\s+"(?:[^"\\]|\\.)*"([^*]*)$');
final _numeroDoLance = RegExp(r'\d+\.+');

/// Os lances de cada entrada do scid.eco: `CÓDIGO "nome" lances *`, em uma
/// linha ou mais. Linha que começa com # é comentário.
List<String> linhasDoScid(String texto) {
  final semComentarios = texto
      .split('\n')
      .map((l) => l.trimRight())
      .where((l) => !l.startsWith('#'))
      .join(' ');
  final pedacos = semComentarios.split('*');
  if (pedacos.removeLast().trim().isNotEmpty) {
    throw const FormatException('Lista do Scid: a última entrada não tem "*"');
  }
  return [
    for (final pedaco in pedacos)
      if (_entrada.firstMatch(pedaco.trim()) case final m?)
        m[1]!.replaceAll(_numeroDoLance, ' ').trim()
      else
        throw FormatException('Lista do Scid: entrada estranha', pedaco),
  ];
}

/// Os lances de cada linha de um TSV da base do Lichess (eco, name, pgn).
List<String> linhasDoLichess(String tsv) => [
  for (final linha in tsv.split('\n').map((l) => l.trimRight()))
    if (linha.isNotEmpty && !linha.startsWith('eco\t')) linha.split('\t')[2],
];

/// As chaves de todas as posições das [linhas], da inicial à última de cada
/// uma. Lance ilegal lança [FormatException].
Set<String> chavesDasLinhas(Iterable<String> linhas) => {
  for (final linha in linhas)
    for (final posicao in posicoesDaLinha(linha)) chaveDaPosicao(posicao),
};
