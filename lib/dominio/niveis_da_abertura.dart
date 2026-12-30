/// Os cinco níveis de uma abertura em Aprender (R14): que variantes há em cada
/// um, da mais comum para a mais rara. Tudo sai da árvore gravada, da base, da
/// faixa e da posição de partida: nada disso é guardado.
library;

import 'dart:math' show max, min;

import 'package:dartchess/dartchess.dart' show Move, NormalMove, Role;

import 'aberturas.dart';
import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'consulta_da_base.dart';
import 'montagem_do_repertorio.dart';
import 'nome_da_variante.dart';
import 'plano.dart' show vezDaCor;
import 'repertorio.dart';
import 'sugestoes_da_montagem.dart';

/// Pela chance de a posição aparecer a partir da de partida: 1 em [umaEmCada].
enum NivelDaAbertura {
  latao(10),
  bronze(20),
  prata(50),
  ouro(100),
  platina(200);

  const NivelDaAbertura(this.umaEmCada);

  final int umaEmCada;
  double get corte => 1 / umaEmCada;

  /// O primeiro cujo corte a [chance] alcança; nulo se ela é mais rara que o
  /// último.
  static NivelDaAbertura? daChance(double chance) =>
      values.where((n) => chance >= n.corte).firstOrNull;
}

/// Uma posição em que a pessoa responde.
class PosicaoDaVariante {
  const PosicaoDaVariante(
    this.posicao, {
    required this.guardados,
    required this.sugerido,
    this.doTronco = false,
  });

  final PosicaoDaMontagem posicao;

  /// Os lances da pessoa que ela já tem.
  final List<LanceDaArvore> guardados;

  /// Sem nenhum guardado, a 1ª sugestão, por onde a conta seguiu.
  final LanceDaMontagem? sugerido;

  /// Não tem nome próprio: entrou por estar no caminho da variante.
  final bool doTronco;

  bool get semLance => guardados.isEmpty;

  /// Quantos lances há antes dela, dos dois lados.
  int get indice => posicao.caminho.length;

  /// O número do lance da pessoa nela.
  int get numero => indice ~/ 2 + 1;

  /// A peça do adversário que jogou o lance que chega aqui: o rei no roque, o
  /// peão na promoção. Nula na posição inicial.
  Role? get pecaQueChegou => switch (posicao.caminho.lastOrNull) {
    null => null,
    final l => posicaoDaChave(
      l.origem,
    ).board.roleAt((Move.parse(l.uci)! as NormalMove).from),
  };

  /// Tem lance, e todos os que ela tem estão entre os [treinados].
  bool treinada(Set<int> treinados) =>
      guardados.isNotEmpty && guardados.every((l) => treinados.contains(l.id));
}

/// Um lance da pessoa em [posicao].
typedef LanceDaVariante = ({
  PosicaoDaMontagem posicao,
  LanceDaMontagem lance,
  bool guardado,
});

/// Uma variante num nível: uma bolinha.
class VarianteDoNivel {
  VarianteDoNivel._(
    this.nivel,
    this.cor,
    this.nome,
    this.nomeNaTela,
    this.posicoes,
  );

  final NivelDaAbertura nivel;
  final CorDoRepertorio cor;
  final NomeDaVariante nome;

  /// Vazio em "Primeiro lance", que é texto da tela.
  final String nomeNaTela;

  /// Da maior chance para a menor.
  final List<PosicaoDaVariante> posicoes;

  /// A mesma nos níveis de antes.
  List<VarianteDoNivel> get antes => _antes;
  List<VarianteDoNivel> _antes = const [];
  bool get jaApareceu => antes.isNotEmpty;

  /// A de maior chance, sem as do tronco se houver outra.
  late final PosicaoDaVariante maisProvavel =
      posicoes.where((p) => !p.doTronco).firstOrNull ?? posicoes.first;
  double get chance => maisProvavel.posicao.chance;

  /// Do primeiro ao último lance da pessoa nela, neste nível.
  late final int primeiroLance = _numeros.reduce(min);
  late final int ultimoLance = _numeros.reduce(max);
  Iterable<int> get _numeros => posicoes.map((p) => p.numero);

  /// Quantas posições não têm lance.
  int get semLance => posicoes.where((p) => p.semLance).length;

  bool feita(Set<int> treinados) =>
      posicoes.every((p) => p.treinada(treinados));

  /// A pessoa a treinou nos níveis de antes.
  bool jaSabida(Set<int> treinados) =>
      jaApareceu && antes.every((v) => v.feita(treinados));

  /// Até que lance ela vai nos níveis de antes.
  int get ultimoDeAntes => antes.map((v) => v.ultimoLance).reduce(max);

  /// Os primeiros lances da pessoa numa linha dela, até [quantos]: a posição
  /// mais rasa e, dali em diante, a seguinte de maior chance.
  List<LanceDaVariante> primeirosLances(
    ConsultaDaBase consulta, {
    int quantos = 2,
  }) {
    final lances = <LanceDaVariante>[];
    // O sort do Dart não mantém a ordem no empate.
    final emOrdem = posicoes.indexed.toList()
      ..sort((a, b) {
        final indice = a.$2.indice.compareTo(b.$2.indice);
        return indice != 0 ? indice : a.$1.compareTo(b.$1);
      });
    PosicaoDaMontagem? ultima;
    for (final (_, p) in emOrdem) {
      if (lances.length == quantos) break;
      if (ultima != null && !p.posicao.passouPor(ultima.chave)) continue;
      final guardado = p.guardados.firstOrNull;
      final lance = guardado == null
          ? p.sugerido
          : consulta.lugar(p.posicao.chave).lance(guardado.uci);
      if (lance == null) continue;
      ultima = p.posicao;
      lances.add((
        posicao: p.posicao,
        lance: lance,
        guardado: guardado != null,
      ));
    }
    return lances;
  }
}

/// As variantes de uma abertura numa árvore e numa faixa.
class MapaDosNiveis {
  MapaDosNiveis._(this.montagem, this.arvore, this.variantes);

  final MontagemDoRepertorio montagem;
  final ArvoreDoRepertorio arvore;

  /// Por nível, na ordem da tela. Nível sem nenhuma fica com a lista vazia.
  final Map<NivelDaAbertura, List<VarianteDoNivel>> variantes;

  Iterable<VarianteDoNivel> get todas => variantes.values.expand((v) => v);

  /// Os que têm alguma variante.
  List<NivelDaAbertura> get niveis => [
    for (final MapEntry(key: nivel, value: v) in variantes.entries)
      if (v.isNotEmpty) nivel,
  ];

  /// Quantos lances a pessoa joga da posição de partida até o mais fundo da
  /// [variante] no nível dela.
  int profundidade(VarianteDoNivel variante) =>
      (variante.posicoes.map((p) => p.indice).reduce(max) -
              montagem.comeco.caminho.length) ~/
          2 +
      1;

  VarianteDoNivel? variante(NivelDaAbertura nivel, NomeDaVariante nome) =>
      variantes[nivel]!.where((v) => v.nome == nome).firstOrNull;

  /// De que variante é cada posição, em qualquer nível.
  late final Map<String, NomeDaVariante> donas = {
    for (final v in todas)
      for (final p in v.posicoes) p.posicao.chave: v.nome,
  };
}

/// O [mapa] com o que a pessoa já treinou.
class AndamentoDaAbertura {
  AndamentoDaAbertura(this.mapa, this.treinados);

  final MapaDosNiveis mapa;

  /// Os ids dos lances treinados.
  final Set<int> treinados;

  bool feita(VarianteDoNivel v) => v.feita(treinados);

  late final int total = mapa.todas.length;
  late final int feitas = mapa.todas.where(feita).length;

  /// Arredondada para baixo.
  int get porCento => total == 0 ? 0 : feitas * 100 ~/ total;

  int feitasEm(NivelDaAbertura nivel) =>
      mapa.variantes[nivel]!.where(feita).length;

  /// Um nível sem nenhuma variante conta como completo.
  bool completo(NivelDaAbertura nivel) =>
      feitasEm(nivel) == mapa.variantes[nivel]!.length;

  /// O primeiro por completar; nulo com tudo feito.
  late final NivelDaAbertura? atual = NivelDaAbertura.values
      .where((n) => !completo(n))
      .firstOrNull;

  /// A primeira variante por fazer.
  VarianteDoNivel? get porFazer =>
      mapa.todas.where((v) => !feita(v)).firstOrNull;
}

/// A conta do [mapa], uma posição por [passo]: a tela para no meio dela para não
/// travar. [ate]: o último nível que interessa. Nas [puladas], a conta não segue.
class ContaDosNiveis {
  ContaDosNiveis(
    this.montagem,
    this.arvore, {
    required this.aberturas,
    this.ate = NivelDaAbertura.platina,
    Set<String> puladas = const {},
  }) {
    _andar = montagem.andar(
      arvore,
      corte: ate.corte,
      responder: (pergunta) {
        if (puladas.contains(pergunta.chave)) return null;
        final lance = primeiraSugestao(
          montagem.consulta,
          pergunta,
          arvore,
        )?.lance;
        if (lance != null) _sugeridos[pergunta.chave] = lance;
        return lance;
      },
    );
  }

  final MontagemDoRepertorio montagem;
  final ArvoreDoRepertorio arvore;
  final BaseDeAberturas aberturas;
  final NivelDaAbertura ate;
  late final AndarDaMontagem _andar;
  final Map<String, LanceDaMontagem> _sugeridos = {};

  /// Falso: acabou, e o [mapa] está pronto.
  bool passo() => _andar.passo();

  MapaDosNiveis deUmaVez() {
    while (passo()) {}
    return mapa;
  }

  late final MapaDosNiveis mapa = _montar();

  MapaDosNiveis _montar() {
    final minhas = [
      for (final p in _andar.percurso.posicoes)
        if (vezDaCor(p.chave, montagem.cor) && _continua(p.chave)) p,
    ];
    final proprios = _nomesProprios(minhas);
    final doTronco = _donosDoTronco(minhas, proprios);
    final daPartida = montagem.comeco.caminho.length;
    final porNivel = {
      for (final n in NivelDaAbertura.values)
        n: <NomeDaVariante, List<PosicaoDaVariante>>{},
    };
    for (final p in minhas) {
      final nivel = NivelDaAbertura.daChance(p.chance)!;
      final proprio = proprios[p.chave];
      final dono = proprio == null ? doTronco[p.chave] : null;
      final nome =
          proprio ?? dono ?? nomePeloLance(p.caminho, daPartida, montagem.cor);
      (porNivel[nivel]![nome] ??= []).add(
        PosicaoDaVariante(
          p,
          guardados: arvore.guardadosEm(p.chave),
          sugerido: _sugeridos[p.chave],
          doTronco: dono != null,
        ),
      );
    }
    final repetidos = curtosRepetidos(porNivel.values.expand((v) => v.keys));
    final variantes = <NivelDaAbertura, List<VarianteDoNivel>>{};
    for (final MapEntry(key: nivel, value: nomes) in porNivel.entries) {
      variantes[nivel] = List.unmodifiable(
        <VarianteDoNivel>[
          for (final MapEntry(key: nome, value: posicoes) in nomes.entries)
            VarianteDoNivel._(
                nivel,
                montagem.cor,
                nome,
                nomeNaTela(nome, repetidos),
                List.unmodifiable(posicoes),
              )
              .._antes = List.unmodifiable([
                for (final outras in variantes.values)
                  ...outras.where((v) => v.nome == nome),
              ]),
        ]..sort(_naOrdem),
      );
    }
    return MapaDosNiveis._(montagem, arvore, Map.unmodifiable(variantes));
  }

  bool _continua(String chave) {
    final lugar = montagem.consulta.lugar(chave);
    return lugar.partidas >= partidasParaSeguir && !lugar.acabou;
  }

  Map<String, NomeDaVariante> _nomesProprios(List<PosicaoDaMontagem> minhas) {
    final partida = aberturas.daLinhaDeChaves(montagem.comeco.chaves);
    final daLista = nomeNaListaDeAberturas(
      montagem.comeco.caminho,
      montagem.cor,
    );
    return {
      for (final p in minhas)
        p.chave: ?nomeProprio(
          aberturas.daLinhaDeChaves(p.chaves),
          partida,
          daLista: daLista,
        ),
    };
  }

  /// Para cada posição sem nome, a variante mais provável que passa por ela, do
  /// mesmo nível ou de um anterior.
  Map<String, NomeDaVariante> _donosDoTronco(
    List<PosicaoDaMontagem> minhas,
    Map<String, NomeDaVariante> proprios,
  ) {
    final donos = <String, NomeDaVariante>{};
    for (final p in minhas) {
      final nome = proprios[p.chave];
      if (nome == null) continue;
      final nivel = NivelDaAbertura.daChance(p.chance)!;
      for (var antes = p.anterior; antes != null; antes = antes.anterior) {
        if (proprios.containsKey(antes.chave)) continue;
        // A conta anda para trás: dali em diante, só níveis de antes do dela.
        if (NivelDaAbertura.daChance(antes.chance)! != nivel) break;
        donos.putIfAbsent(antes.chave, () => nome);
      }
    }
    return donos;
  }

  /// Primeiro as que já apareceram; em cada parte, da maior chance para a menor;
  /// no empate, pelo nome.
  static int _naOrdem(VarianteDoNivel a, VarianteDoNivel b) {
    if (a.jaApareceu != b.jaApareceu) return a.jaApareceu ? -1 : 1;
    final chance = b.chance.compareTo(a.chance);
    return chance != 0 ? chance : a.nomeNaTela.compareTo(b.nomeNaTela);
  }
}
