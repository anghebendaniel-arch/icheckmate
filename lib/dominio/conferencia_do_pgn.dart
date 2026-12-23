/// Conferência do texto de lances de um PGN (P01a), antes do leitor do
/// dartchess, que pula sem avisar o que não tem forma de lance ("3. Cf3",
/// em notação portuguesa, viraria o lance f3). Confere só o texto de
/// lances: fora do cabeçalho, das chaves {…} e das linhas que começam com
/// ";" ou "%". Sem Flutter.
library;

import 'linha_do_estudo.dart';

/// Por que o arquivo não pôde ser lido.
enum TipoDeErroDePgn {
  /// Lance ilegal, nulo (`--`) ou que não se entende.
  lanceIlegal,

  /// Nenhum lance (arquivo vazio, só cabeçalho ou só jogos fora da posição
  /// inicial).
  semLances,

  /// Passa de [limiteDeBytesDoPgn].
  arquivoGrande,

  /// Passa de [limiteDeLancesDoPgn].
  muitosLances,
}

/// Maior arquivo que o app importa: 2 MB (P01b).
const limiteDeBytesDoPgn = 2 * 1024 * 1024;

/// Mais lances guardados que o app importa de um arquivo (P01b).
const limiteDeLancesDoPgn = 10000;

/// Erro no arquivo. [jogo] começa em 1; [lance] numerado como no estudo
/// ("3. Cf3", "12… Kg8").
class ErroDePgn implements Exception {
  const ErroDePgn(this.tipo, {this.jogo, this.lance});

  final TipoDeErroDePgn tipo;
  final int? jogo;
  final String? lance;

  @override
  String toString() => 'ErroDePgn(${tipo.name}, jogo $jogo, $lance)';
}

final _resultado = RegExp(r'^(?:1-0|0-1|1/2-1/2|\*)$');
final _numeroDoLance = RegExp(r'^\d+(?:\.+|…)');
final _soNumero = RegExp(r'^\d+$');
final _lance = RegExp(
  r'^(?:[NBKRQ]?[a-h]?[1-8]?[-x]?[a-h][1-8](?:=?[nbrqkNBRQK])?'
  r'|[pnbrqkPNBRQK]?@[a-h][1-8]|O-O-O|0-0-0|O-O|0-0|--|Z0|0000|@@@@)'
  r'[+#]?(?:[?!]{1,2})?(?:\$\d{1,4})?$',
);
final _anotacao = RegExp(r'^(?:[?!]{1,2}|\$\d{1,4})$');

/// Avaliação de outros programas e "e.p.", soltos no texto (P01b): aceitos e
/// ignorados, como os NAG. O dartchess também pula essas palavras.
const _simbolos = {
  '+-', '-+', '=', '+=', '=+', '+/-', '-/+', '±', '∓', '∞', 'e.p.', //
};
const _separadores = ' \t\r\f\v(){};';

/// Lança [ErroDePgn] ([TipoDeErroDePgn.lanceIlegal]) na 1ª palavra do texto
/// de lances que não é número de lance, lance (com sinais grudados), NAG,
/// símbolo de avaliação, resultado ou parêntese. [texto] já vem com LF e sem BOM.
void conferirTextoDosLances(String texto) {
  var jogo = 0;
  var noTextoDeLances = false;
  var dentroDoComentario = false;
  var meioLance = 0;
  final antesDaVariante = <int>[];
  for (final linhaInteira in texto.split('\n')) {
    var linha = linhaInteira;
    if (dentroDoComentario) {
      final fim = linha.indexOf('}');
      if (fim < 0) continue;
      dentroDoComentario = false;
      linha = linha.substring(fim + 1);
    } else {
      if (linha.startsWith('%') || linha.trimLeft().startsWith(';')) continue;
      if (linha.trimLeft().startsWith('[')) {
        if (jogo == 0 || noTextoDeLances) {
          jogo++;
          noTextoDeLances = false;
          meioLance = 0;
          antesDaVariante.clear();
        }
        continue;
      }
    }
    var i = 0;
    while (i < linha.length) {
      final c = linha[i];
      if (c == '{') {
        final fim = linha.indexOf('}', i + 1);
        if (fim < 0) {
          dentroDoComentario = true;
          break;
        }
        i = fim + 1;
        continue;
      }
      if (c == ';') break;
      if (_separadores.contains(c)) {
        if (c == '(') {
          antesDaVariante.add(meioLance);
          if (meioLance > 0) meioLance--;
        } else if (c == ')' && antesDaVariante.isNotEmpty) {
          meioLance = antesDaVariante.removeLast();
        }
        i++;
        continue;
      }
      var j = i;
      while (j < linha.length && !_separadores.contains(linha[j])) {
        j++;
      }
      final palavra = linha.substring(i, j);
      i = j;
      if (jogo == 0) jogo = 1;
      noTextoDeLances = true;
      if (_resultado.hasMatch(palavra) ||
          _soNumero.hasMatch(palavra) ||
          _anotacao.hasMatch(palavra) ||
          _simbolos.contains(palavra)) {
        continue;
      }
      final semNumero = palavra.replaceFirst(_numeroDoLance, '');
      if (semNumero.isEmpty) continue;
      if (!_lance.hasMatch(semNumero)) {
        throw ErroDePgn(
          TipoDeErroDePgn.lanceIlegal,
          jogo: jogo,
          lance: lanceNumerado(meioLance, semNumero),
        );
      }
      meioLance++;
    }
  }
}
