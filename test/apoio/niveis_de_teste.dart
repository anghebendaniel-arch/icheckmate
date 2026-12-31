// Os níveis de Aprender (R14) numa base pequena ou na do app, sem tela.
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/andamento_da_abertura.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/conta_dos_niveis.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/repertorio.dart';

/// Os [sans] da posição inicial em diante: "e4 c6 d4".
List<LanceDaMontagem> linhaDe(String sans) {
  final linha = <LanceDaMontagem>[];
  for (final san in sans.split(' ').where((s) => s.isNotEmpty)) {
    final chave = linha.lastOrNull?.destino ?? chaveInicial;
    linha.add(lanceDaMontagem(chave, posicaoDaChave(chave).parseSan(san)!)!);
  }
  return linha;
}

/// Uma árvore sem banco, com as [linhas].
ArvoreDoRepertorio arvoreCom(List<String> linhas) => linhas.fold(
  ArvoreDoRepertorio.vazia,
  (arvore, linha) => arvore.comLances(linhaDe(linha)),
);

/// O id do último lance de [sans].
int idDe(ArvoreDoRepertorio arvore, String sans) {
  final lance = linhaDe(sans).last;
  return arvore.lanceGuardado(lance.origem, lance.uci)!.id;
}

MapaDosNiveis mapaDe(
  BaseDeLances base,
  BaseDeAberturas aberturas, {
  required String partida,
  CorDoRepertorio cor = CorDoRepertorio.pretas,
  ArvoreDoRepertorio? arvore,
  FaixaDeRating faixa = FaixaDeRating.de1400a1599,
  ConsultaDaBase? consulta,
  NivelDaAbertura ate = NivelDaAbertura.diamante,
  Set<String> puladas = const {},
}) => ContaDosNiveis(
  MontagemDoRepertorio(
    consulta: consulta ?? ConsultaDaBase(base, faixa),
    linha: linhaDe(partida),
    cor: cor,
  ),
  arvore ?? arvoreCom([partida]),
  aberturas: aberturas,
  ate: ate,
  puladas: puladas,
).deUmaVez();

/// "Advance Variation 18% 2-3", na ordem da tela.
List<String> resumoDoNivel(MapaDosNiveis mapa, NivelDaAbertura nivel) => [
  for (final v in mapa.variantes[nivel]!)
    '${v.nomeNaTela} ${(v.chance * 100).round()}% '
        '${v.primeiroLance}-${v.ultimoLance}',
];

/// Com a 1ª sugestão guardada em todas as posições até [ate], e todas treinadas.
AndamentoDaAbertura andamentoCompleto(
  BaseDeLances base,
  BaseDeAberturas aberturas, {
  required String partida,
  CorDoRepertorio cor = CorDoRepertorio.pretas,
  NivelDaAbertura ate = NivelDaAbertura.bronze,
  Set<NivelDaAbertura> medalhas = const {},
}) {
  final consulta = ConsultaDaBase(base, FaixaDeRating.de1400a1599);
  MapaDosNiveis mapa(ArvoreDoRepertorio arvore) => mapaDe(
    base,
    aberturas,
    partida: partida,
    cor: cor,
    arvore: arvore,
    consulta: consulta,
  );
  final arvore = mapa(arvoreCom([partida])).todas
      .where((v) => v.nivel.index <= ate.index)
      .expand((v) => v.posicoes)
      .fold(
        arvoreCom([partida]),
        (arvore, p) => arvore.comLances([...p.posicao.caminho, ?p.sugerido]),
      );
  return AndamentoDaAbertura(mapa(arvore), {
    for (final l in arvore.lances)
      if (arvore.ehDaCor(l, cor)) l.id,
  }, medalhas: medalhas);
}
