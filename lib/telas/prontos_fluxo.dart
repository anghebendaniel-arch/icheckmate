// O caminho dos repertórios prontos (R05): a lista, o curso por cima dela e o
// estudo no lugar dos dois.
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dados/importacao_de_repertorio.dart';
import '../dados/repositorio_de_repertorios.dart';
import 'prontos_lista.dart';

/// Abre a lista dos cursos por cima de Meus treinos, que é a 1ª rota. Termina
/// uma vez só, quando a pessoa está de volta a Meus treinos: ao sair da lista
/// ou, se um curso abriu o estudo, ao sair do estudo.
///
/// O estudo entra por cima do curso, e a lista e o curso só saem depois de ele
/// cobrir a tela: nada pisca, e o ← dele cai em Meus treinos. Como elas não
/// saem por um pop, o fim é o da rota do estudo, não o da lista.
Future<void> abrirRepertoriosProntos(
  BuildContext context, {
  required RepositorioDeRepertorios repertorios,
  required ImportacaoDeRepertorio importacao,
  required Route<void> Function(int id) rotaDoEstudo,
}) {
  final navegador = Navigator.of(context);
  final fim = Completer<void>();
  var abriuEstudo = false;
  void abrirEstudo(int id) {
    if (abriuEstudo) return;
    // Antes de tirar a lista: o future da rota dela também pode terminar aí.
    abriuEstudo = true;
    unawaited(
      navegador
          .pushAndRemoveUntil(rotaDoEstudo(id), (rota) => rota.isFirst)
          .then((_) => fim.complete()),
    );
  }

  final lista = MaterialPageRoute<void>(
    builder: (_) => TelaDosProntos(
      repertorios: repertorios,
      importacao: importacao,
      aoAbrirEstudo: abrirEstudo,
    ),
  );
  unawaited(
    navegador.push(lista).then((_) {
      if (!abriuEstudo) fim.complete();
    }),
  );
  return fim.future;
}
