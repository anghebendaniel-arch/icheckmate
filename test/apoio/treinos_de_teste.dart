// Grava treinos prontos pelo RepositorioDeTreinos, como a tela do treino:
// para os testes e para os cenários do emulador (sem toques).
import 'package:dartchess/dartchess.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/gravador_do_treino.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/rodada_do_treino.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino.dart';
import 'package:icheckmate/dominio/treino_antigo.dart';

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
    rotulo: desdeDoComeco(comeco),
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
      pedidos: pedidos ?? lista.length,
    );
  }
  return gravador;
}

/// Joga e grava um treino de verdade, sem sorteio, da posição inicial: para
/// repertórios em que o SAN se repete. Responde sempre o 1º que falta; os
/// lances vêm numerados ("3… cxd4"): certos, menos os de [errados] (o que se
/// jogou no lugar, em UCI) e [comDica].
Future<RodadaDoTreino> jogarEGravar(
  RepositorioDeTreinos treinos,
  int repertorioId,
  ArvoreDoRepertorio arvore,
  CorDoRepertorio cor, {
  int? tamanho,
  Map<String, String> errados = const {},
  Set<String> comDica = const {},
}) async {
  final rodada = RodadaDoTreino(
    SessaoDeTreino(arvore, cor, tamanho: tamanho),
    tipo: TipoDeTreino.repertorioInteiro,
  );
  final sessao = rodada.sessao;
  final gravador = treinos.comecar(
    repertorioId,
    tipo: rodada.tipo,
    comeco: rodada.comeco,
    rotulo: rodada.rotulo,
  );
  while (true) {
    switch (sessao.vez) {
      case FimDoTreino():
        return rodada;
      case FimDaLinha():
        sessao.proximaLinha();
      case VezDoApp():
        sessao.jogarDoApp();
      case SuaVez():
        final lance = sessao.linha
            .lancesDaPosicao(arvore)
            .firstWhere(
              (l) => rodada.sessao.respostas.every((r) => r.lance.id != l.id),
            );
        final numerado = lanceNumerado(sessao.linha.lances.length, lance.san);
        if (errados[numerado] case final uci?) {
          rodada.responder(Move.parse(uci)!);
        }
        if (comDica.contains(numerado)) sessao.dica();
        final dada = rodada.responder(Move.parse(lance.uci)!);
        await gravador.responder(
          (dada as LanceRespondido).resposta,
          linhas: sessao.totalDeLinhas,
          pedidos: sessao.total,
        );
    }
  }
}

/// O histórico das "Defesas contra e4" (26 lances) nos cenários da T07, visto
/// de [hoje]: há 4 dias, 2 linhas certas (14 lances); ontem às 21:10, 3 linhas
/// (21 lances), com 2 erros e 1 dica. Dá 8 na revisão, 3 delas a rever, e 5
/// novos.
Future<void> gravarHistoricoDasDefesas(
  BancoDoApp banco,
  int repertorioId,
  ArvoreDoRepertorio arvore,
  DateTime hoje,
) async {
  RepositorioDeTreinos ha(int dias) => RepositorioDeTreinos(
    banco,
    agora: () => DateTime(hoje.year, hoje.month, hoje.day - dias, 21, 10),
  );
  const cor = CorDoRepertorio.pretas;
  await jogarEGravar(ha(4), repertorioId, arvore, cor, tamanho: 14);
  await jogarEGravar(
    ha(1),
    repertorioId,
    arvore,
    cor,
    tamanho: 20,
    errados: {'3… cxd4': 'g8f6', '3… Bf5': 'c6c5'},
    comDica: {'5… Nd7'},
  );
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
