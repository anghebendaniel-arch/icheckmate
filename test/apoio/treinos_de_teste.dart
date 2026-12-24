// Grava treinos prontos pelo RepositorioDeTreinos, como a tela do treino:
// para os testes e para os cenários do emulador (sem toques).
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/gravador_do_treino.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino.dart';

/// Responde os lances [sans] ("c6 d5", cada um só uma vez na [arvore]), na
/// ordem: certos, menos os de [errados] (o que se jogou no lugar), [comDica] e
/// [viuAResposta]. [pedidos]: se passa dos [sans], o treino parou no meio.
Future<GravadorDoTreino> gravarTreino(
  RepositorioDeTreinos treinos,
  int repertorioId,
  ArvoreDoRepertorio arvore,
  String sans, {
  Map<String, String> errados = const {},
  Set<String> comDica = const {},
  Set<String> viuAResposta = const {},
  LinhaDoEstudo comeco = LinhaDoEstudo.inicial,
  bool repeticao = false,
  int? pedidos,
  int linhas = 2,
}) async {
  final lista = sans.split(' ');
  final gravador = treinos.comecar(
    repertorioId,
    tipo: switch (comeco) {
      _ when repeticao => TipoDeTreino.repeticao,
      _ when comeco.naInicial => TipoDeTreino.repertorioInteiro,
      _ => TipoDeTreino.daquiParaAFrente,
    },
    comeco: comeco,
    pedidos: pedidos ?? lista.length,
  );
  for (final san in lista) {
    await gravador.responder(
      resposta(arvore, san, switch (san) {
        _ when errados.containsKey(san) => ResultadoDoLance.errado,
        _ when comDica.contains(san) => ResultadoDoLance.comDica,
        _ when viuAResposta.contains(san) => ResultadoDoLance.resposta,
        _ => ResultadoDoLance.certo,
      }, errados[san]),
      linhas: linhas,
    );
  }
  return gravador;
}

LanceTreinado resposta(
  ArvoreDoRepertorio arvore,
  String san, [
  ResultadoDoLance resultado = ResultadoDoLance.certo,
  String? jogadoNoLugar,
]) => LanceTreinado(
  lance: arvore.lances.singleWhere((l) => l.san == san),
  indice: 0, // não é gravado
  resultado: resultado,
  jogadoNoLugar: jogadoNoLugar,
);

/// A linha da posição inicial até o lance [san], pelo caminho mais curto.
LinhaDoEstudo linhaAte(ArvoreDoRepertorio arvore, String san) {
  final lance = arvore.lances.singleWhere((l) => l.san == san);
  final de = arvore.posicaoPorId(lance.dePosicaoId)!;
  return LinhaDoEstudo([...arvore.caminhoMaisCurto(de)!, lance]);
}
