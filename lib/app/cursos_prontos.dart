import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../dados/importacao_de_repertorio.dart';
import '../dominio/curso_pronto.dart';
import '../dominio/esperas_do_rei.dart';

/// A pasta dos repertórios prontos, declarada no pubspec.yaml.
const pastaDosCursos = 'assets/repertorios';

/// O `load` não guarda nada em cache (o `loadString` guardaria até a falha):
/// tentar de novo lê de novo. Só os bytes do arquivo: o buffer pode ser maior.
Future<Uint8List> _bytesDe(AssetBundle origem, String arquivo) async =>
    Uint8List.sublistView(await origem.load('$pastaDosCursos/$arquivo'));

/// Os cursos que vêm no app, na ordem do catálogo.
Future<List<CursoPronto>> carregarCatalogo(AssetBundle origem) async =>
    lerCatalogo(utf8.decode(await _bytesDe(origem, 'catalogo.json')));

/// Grava o [curso] como um repertório novo, com o nome e a cor do catálogo e os
/// planos no lugar das idas e voltas do rei, e devolve o id. Falha em qualquer
/// ponto, também se a troca pelos planos falhar: nada é gravado. [ler]: outra
/// leitura, para os testes; roda num isolate.
Future<int> adicionarCurso(
  CursoPronto curso, {
  required AssetBundle origem,
  required ImportacaoDeRepertorio importacao,
  required String descricao,
  ArquivoLido Function(Uint8List) ler = lerPgnComPlanos,
}) async {
  final bytes = await _bytesDe(origem, curso.arquivo);
  final (lido: _, :comPlanos, :falha) = await compute(ler, bytes);
  if (falha case (final erro, final pilha)) {
    Error.throwWithStackTrace(erro, pilha);
  }
  final planos = comPlanos[curso.cor];
  if (planos == null) {
    // O texto vai ao Diagnóstico (mensagemTecnica): o id não é da pessoa.
    throw StateError('curso ${curso.id} sem planos');
  }
  return importacao.importar(
    planos.lido,
    nome: curso.nome,
    descricao: descricao,
    cor: curso.cor,
  );
}
