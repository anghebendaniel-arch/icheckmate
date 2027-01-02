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
import 'repertorio.dart';

/// Quantas perguntas uma montagem presa faz.
const perguntasPorVez = 8;

/// As posições sem lance que faltam para chegar às de [posicoes], com elas, sem
/// as [puladas]. Só contam as de [donas], depois dos [daPartida] primeiros lances.
Set<String> porMontarAte(
  Iterable<PosicaoDaMontagem> posicoes, {
  required ArvoreDoRepertorio arvore,
  required int daPartida,
  required Map<String, NomeDaVariante> donas,
  Set<String> puladas = const {},
}) {
  final faltam = <String>{};
  for (final p in posicoes) {
    for (
      PosicaoDaMontagem? q = p;
      q != null && q.caminho.length >= daPartida;
      q = q.anterior
    ) {
      if (donas.containsKey(q.chave) &&
          !puladas.contains(q.chave) &&
          arvore.guardadosEm(q.chave).isEmpty) {
        faltam.add(q.chave);
      }
    }
  }
  return faltam;
}

/// Quantas perguntas faltam para a [variante], com as do caminho até ela.
int porMontar(MapaDosNiveis mapa, VarianteDoNivel variante) => porMontarAte(
  variante.posicoes.where((p) => p.semLance).map((p) => p.posicao),
  arvore: mapa.arvore,
  daPartida: mapa.montagem.comeco.caminho.length,
  donas: mapa.donas,
).length;

/// A montagem presa a uma variante de Aprender, de um nível ([SessaoDaVariante]) ou
/// do Livro. A cada lance guardado, a conta é refeita ([refazer]), e o lance pode
/// mudar o nome do que vem depois. Continuam na sessão as posições da variante e as
/// que descendem do que foi guardado nela, menos as que eram de outra variante
/// quando ela abriu.
abstract class SessaoDeAprender {
  SessaoDeAprender({
    required ArvoreDoRepertorio arvore,
    required this.aoAbrir,
    required this.aberturas,
    required this.treinados,
  }) : _antes = {for (final l in arvore.lances) l.id};

  VarianteDeAprender get variante;
  final BaseDeAberturas aberturas;

  /// Os ids dos lances já treinados quando ela abriu.
  final Set<int> treinados;

  /// De quem era cada posição quando a sessão abriu.
  final Map<String, NomeDaVariante> aoAbrir;

  /// Os lances que a árvore já tinha.
  final Set<int> _antes;

  /// As posições sem lance que a sessão ainda pergunta. Só as que a montagem já
  /// alcança viram pergunta; as outras vêm depois delas.
  Set<String> get perguntas;

  /// As que podem vir agora, depois das [feitas].
  Set<String> aPerguntar(int feitas) => perguntas;

  /// O que o percurso da sessão segue abaixo do [corte].
  Set<LanceDeOnde> get lances;
  double get corte;

  void refazer(
    MontagemDoRepertorio montagem,
    ArvoreDoRepertorio arvore,
    Set<String> puladas,
  );

  /// Das [posicoes] da variante de nome [nome], as sem lance que são da sessão.
  Iterable<PosicaoDaMontagem> daSessao(
    NomeDaVariante nome,
    Iterable<PosicaoDaVariante> posicoes,
    ArvoreDoRepertorio arvore,
  ) => posicoes
      .where(
        (p) =>
            p.semLance && (nome == variante.nome || _entrou(p.posicao, arvore)),
      )
      .map((p) => p.posicao);

  /// Vem depois de um lance guardado nesta sessão, e não era de outra variante.
  bool _entrou(PosicaoDaMontagem posicao, ArvoreDoRepertorio arvore) {
    final dona = aoAbrir[posicao.chave];
    return (dona == null || dona == variante.nome) &&
        posicao.caminho.any((l) => _guardadoAqui(arvore, l));
  }

  bool _guardadoAqui(ArvoreDoRepertorio arvore, LanceDaMontagem lance) {
    final guardado = arvore.lanceGuardado(lance.origem, lance.uci);
    return guardado != null && _daqui(arvore, guardado);
  }

  bool _daqui(ArvoreDoRepertorio arvore, LanceDaArvore lance) =>
      !_antes.contains(lance.id) && arvore.ehDaCor(lance, variante.cor);

  /// Os lances da pessoa que a [arvore] ganhou nesta sessão.
  Iterable<LanceDaArvore> ganhosEm(ArvoreDoRepertorio arvore) =>
      arvore.lances.where((l) => _daqui(arvore, l));

  /// Quantos são (R14c).
  int guardadosEm(ArvoreDoRepertorio arvore) => ganhosEm(arvore).length;

  /// Quantas perguntas ainda vêm, depois das [feitas].
  int faltam(int feitas) =>
      min(perguntas.length, max(0, perguntasPorVez - feitas));
}

/// A de uma [variante] de um nível: sempre no mesmo nível.
class SessaoDaVariante extends SessaoDeAprender {
  SessaoDaVariante({
    required MapaDosNiveis mapa,
    required this.variante,
    required super.aberturas,
    required super.treinados,
  }) : super(arvore: mapa.arvore, aoAbrir: mapa.donas);

  @override
  final VarianteDoNivel variante;

  @override
  Set<String> get perguntas => _perguntas;
  Set<String> _perguntas = const {};

  /// Os lances até as posições do mapa, também os de antes de uma troca (R14b).
  /// Assim, o que a pessoa já respondeu continua no percurso, e dá para voltar.
  @override
  Set<LanceDeOnde> get lances => _lances;
  final Set<LanceDeOnde> _lances = {};

  @override
  double get corte => variante.nivel.corte;

  @override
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
    _perguntas = porMontarAte(
      [
        for (final v in mapa.variantes[variante.nivel]!)
          ...daSessao(v.nome, v.posicoes, arvore),
      ],
      arvore: arvore,
      daPartida: montagem.comeco.caminho.length,
      donas: mapa.donas,
      puladas: puladas,
    );
  }

  /// O que o treino de depois da montagem pede: o que falta treinar da variante,
  /// com o nome que ela tem agora em [mapa], e o que foi guardado aqui, mesmo que
  /// o nome tenha mudado; com o caminho até eles.
  Set<int> alvos(MapaDosNiveis mapa) {
    final arvore = mapa.arvore;
    final agora = mapa.variante(variante.nivel, variante.nome);
    return _noMapa(
      mapa,
      [
        ...?agora?.posicoes.expand((p) => p.guardados),
        ...ganhosEm(arvore),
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
  return _noMapa(
    mapa,
    variante.feita(treinados)
        ? [
            for (final v in [...variante.antes, variante]) ...lances(v),
          ]
        : lances(variante).where((l) => !treinados.contains(l.id)),
  );
}

Set<int> _noMapa(MapaDosNiveis mapa, Iterable<LanceDaArvore> lances) =>
    comOCaminho(
      lances,
      arvore: mapa.arvore,
      cor: mapa.montagem.cor,
      posicoes: mapa.todas.expand((v) => v.posicoes),
    );

/// Os ids dos [lances] e dos lances da pessoa que levam até eles: pelo caminho
/// da conta, o das [posicoes], ou, se ele não está inteiro na árvore, pelo mais
/// curto.
Set<int> comOCaminho(
  Iterable<LanceDaArvore> lances, {
  required ArvoreDoRepertorio arvore,
  required CorDoRepertorio cor,
  required Iterable<PosicaoDaVariante> posicoes,
}) {
  final caminhos = {
    for (final p in posicoes) p.posicao.chave: p.posicao.caminho,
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
