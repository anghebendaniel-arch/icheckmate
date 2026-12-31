/// O que "Treinar" faz com uma variante de Aprender (R14): as perguntas da
/// montagem presa a ela e os lances que o treino pede.
library;

import 'dart:math';

import 'aberturas.dart';
import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'consulta_da_base.dart';
import 'conta_dos_niveis.dart';
import 'montagem_do_repertorio.dart';
import 'niveis_da_abertura.dart';
import 'nome_da_variante.dart';

/// Quantas perguntas uma montagem presa faz.
const perguntasPorVez = 8;

/// As posições sem lance que faltam para chegar às de [posicoes], com elas, sem
/// as [puladas].
Set<String> _porMontar(
  MapaDosNiveis mapa,
  Iterable<PosicaoDaMontagem> posicoes, {
  Set<String> puladas = const {},
}) {
  final faltam = <String>{};
  final daPartida = mapa.montagem.comeco.caminho.length;
  for (final p in posicoes) {
    for (
      PosicaoDaMontagem? q = p;
      q != null && q.caminho.length >= daPartida;
      q = q.anterior
    ) {
      if (mapa.donas.containsKey(q.chave) &&
          !puladas.contains(q.chave) &&
          mapa.arvore.guardadosEm(q.chave).isEmpty) {
        faltam.add(q.chave);
      }
    }
  }
  return faltam;
}

/// Quantas perguntas faltam para a [variante], com as do caminho até ela.
int porMontar(MapaDosNiveis mapa, VarianteDoNivel variante) => _porMontar(
  mapa,
  variante.posicoes.where((p) => p.semLance).map((p) => p.posicao),
).length;

/// A montagem presa a uma [variante]. A cada lance guardado, a conta é refeita
/// ([refazer]), e o lance pode mudar o nome do que vem depois. Continuam na
/// sessão, sempre no mesmo nível, as posições da variante e as que descendem do
/// que foi guardado nela, menos as que eram de outra variante quando ela abriu.
class SessaoDaVariante {
  SessaoDaVariante({
    required MapaDosNiveis mapa,
    required this.variante,
    required this.aberturas,
    required this.treinados,
  }) : _aoAbrir = mapa.donas,
       _antes = {for (final l in mapa.arvore.lances) l.id};

  final VarianteDoNivel variante;
  final BaseDeAberturas aberturas;

  /// Os ids dos lances já treinados quando ela abriu.
  final Set<int> treinados;

  /// De quem era cada posição quando a sessão abriu.
  final Map<String, NomeDaVariante> _aoAbrir;

  /// Os lances que a árvore já tinha.
  final Set<int> _antes;

  /// As posições sem lance que a sessão ainda pergunta. Só as que a montagem já
  /// alcança viram pergunta; as outras vêm depois delas.
  Set<String> get perguntas => _perguntas;
  Set<String> _perguntas = const {};

  /// O que o percurso da sessão segue abaixo do [corte] (R14b): os lances até as
  /// posições do mapa, também os de antes de uma troca. Assim, o que a pessoa já
  /// respondeu continua no percurso, e dá para voltar.
  Set<LanceDeOnde> get lances => _lances;
  final Set<LanceDeOnde> _lances = {};

  double get corte => variante.nivel.corte;

  void refazer(
    MontagemDoRepertorio montagem,
    ArvoreDoRepertorio arvore,
    Set<String> puladas,
  ) {
    final mapa = ContaDosNiveis(
      montagem,
      arvore,
      aberturas: aberturas,
      ate: variante.nivel,
      puladas: puladas,
    ).deUmaVez();
    _lances.addAll(mapa.lances);
    _perguntas = _porMontar(mapa, [
      for (final v in mapa.variantes[variante.nivel]!)
        for (final p in v.posicoes)
          if (p.semLance &&
              (v.nome == variante.nome || _entrou(p.posicao, arvore)))
            p.posicao,
    ], puladas: puladas);
  }

  /// Vem depois de um lance guardado nesta sessão, e não era de outra variante.
  bool _entrou(PosicaoDaMontagem posicao, ArvoreDoRepertorio arvore) {
    final dona = _aoAbrir[posicao.chave];
    return (dona == null || dona == variante.nome) &&
        posicao.caminho.any((l) => _guardadoAqui(arvore, l));
  }

  bool _guardadoAqui(ArvoreDoRepertorio arvore, LanceDaMontagem lance) {
    final guardado = arvore.lanceGuardado(lance.origem, lance.uci);
    return guardado != null &&
        arvore.ehDaCor(guardado, variante.cor) &&
        !_antes.contains(guardado.id);
  }

  /// Quantos lances da pessoa a [arvore] ganhou nesta sessão (R14c).
  int guardadosEm(ArvoreDoRepertorio arvore) => arvore.lances
      .where((l) => !_antes.contains(l.id) && arvore.ehDaCor(l, variante.cor))
      .length;

  /// Quantas perguntas ainda vêm, depois das [feitas].
  int faltam(int feitas) =>
      min(_perguntas.length, max(0, perguntasPorVez - feitas));

  /// O que o treino de depois da montagem pede: o que falta treinar da variante,
  /// com o nome que ela tem agora em [mapa], e o que foi guardado aqui, mesmo que
  /// o nome tenha mudado; com o caminho até eles.
  Set<int> alvos(MapaDosNiveis mapa) {
    final arvore = mapa.arvore;
    final agora = mapa.variante(variante.nivel, variante.nome);
    return _comOCaminho(
      mapa,
      [
        ...?agora?.posicoes.expand((p) => p.guardados),
        for (final l in arvore.lances)
          if (!_antes.contains(l.id) && arvore.ehDaCor(l, variante.cor)) l,
      ].where((l) => !treinados.contains(l.id)),
    );
  }
}

/// O que "Treinar" pede quando não há nada a montar: por fazer, os lances da
/// [variante] que faltam treinar; feita, todos os dela até este nível. Com o
/// caminho da posição inicial até eles, e só até eles.
Set<int> alvosDoTreino(
  MapaDosNiveis mapa,
  VarianteDoNivel variante,
  Set<int> treinados,
) {
  Iterable<LanceDaArvore> lances(VarianteDoNivel v) =>
      v.posicoes.expand((p) => p.guardados);
  return _comOCaminho(
    mapa,
    variante.feita(treinados)
        ? [
            for (final v in [...variante.antes, variante]) ...lances(v),
          ]
        : lances(variante).where((l) => !treinados.contains(l.id)),
  );
}

/// Os ids dos [lances] e dos lances da pessoa que levam até eles: pelo caminho
/// da conta ou, se ele não está inteiro na árvore, pelo mais curto.
Set<int> _comOCaminho(MapaDosNiveis mapa, Iterable<LanceDaArvore> lances) {
  final arvore = mapa.arvore;
  final cor = mapa.montagem.cor;
  final caminhos = <String, List<LanceDaMontagem>>{
    for (final v in mapa.todas)
      for (final p in v.posicoes) p.posicao.chave: p.posicao.caminho,
  };
  final alvos = <int>{};
  for (final lance in lances) {
    final de = arvore.posicaoPorId(lance.dePosicaoId)!;
    final daConta = [
      for (final l in caminhos[de.chave] ?? const <LanceDaMontagem>[])
        arvore.lanceGuardado(l.origem, l.uci),
    ];
    final caminho = caminhos.containsKey(de.chave) && !daConta.contains(null)
        ? daConta.nonNulls
        : arvore.caminhoMaisCurto(de);
    if (caminho == null) continue;
    alvos.add(lance.id);
    alvos.addAll(caminho.where((l) => arvore.ehDaCor(l, cor)).map((l) => l.id));
  }
  return alvos;
}
