/// As aberturas que a pessoa joga (C02a): o grupo de cada partida, a variante, a
/// posição da abertura e até onde vai a teoria.
library;

import 'package:dartchess/dartchess.dart';

import 'aberturas.dart';
import 'base_de_lances.dart';
import 'consulta_da_base.dart';
import 'partida_online.dart';
import 'placar.dart';
import 'repertorio.dart';

/// A linha mais comprida da base de aberturas, em meios-lances.
const meiosLancesDaAbertura = 36;

/// Com menos partidas, a abertura não ganha linha própria.
const partidasParaALinha = 3;

/// Com menos partidas, a variante vai para "outras".
const partidasParaAVariante = 2;

/// As barras da teoria: os últimos meses com partidas o bastante.
const mesesDasBarras = 6;
const partidasParaABarra = 5;

typedef GrupoDaAbertura = ({String grupo, String variante});

const _london = 'London System';
final _separador = RegExp('[:,]');

/// O grupo e a variante de um [nome] da base; variante vazia sem uma. O grupo é
/// o começo do nome, com três ajustes: o London System, que a base divide em
/// três; os nomes sem ":" e com vírgula ("Queen's Indian Defense, with e3"); e
/// o Vienna Gambit, que a base também tem dentro de Vienna Game.
GrupoDaAbertura grupoDaAbertura(String nome) {
  final pedacos = nome.split(_separador).map((p) => p.trim()).toList();
  String depoisDe(int i) => i + 1 < pedacos.length ? pedacos[i + 1] : '';
  final london = pedacos.indexWhere((p) => p.contains(_london));
  if (london >= 0) return (grupo: _london, variante: depoisDe(london));
  if (pedacos.first == 'Vienna Gambit') {
    return (grupo: 'Vienna Game', variante: 'Vienna Gambit');
  }
  return (grupo: pedacos.first, variante: depoisDe(0));
}

/// Uma partida jogada de novo, com o que as aberturas precisam dela.
class PartidaJogada {
  PartidaJogada._(this.partida, this._posicoes, this.nome, this.mudouEm);

  factory PartidaJogada(PartidaOnline partida, BaseDeAberturas aberturas) {
    final posicoes = <Position>[Chess.initial];
    for (final san in partida.sans.take(meiosLancesDaAbertura)) {
      posicoes.add(_jogar(posicoes.last, san));
    }
    GrupoDaAbertura? nome;
    var mudouEm = 0;
    for (final (i, posicao) in posicoes.indexed) {
      final aqui = aberturas.daPosicao(posicao);
      if (aqui == null) continue;
      final novo = grupoDaAbertura(aqui.nome);
      if (novo.grupo != nome?.grupo) mudouEm = i;
      nome = novo;
    }
    return PartidaJogada._(partida, posicoes, nome, mudouEm);
  }

  static Position _jogar(Position de, String san) =>
      de.playUnchecked(de.parseSan(san)!);

  final PartidaOnline partida;
  final List<Position> _posicoes;

  /// Nulo: nenhuma posição com nome.
  final GrupoDaAbertura? nome;

  /// O meio-lance em que o grupo passou a ser o final.
  final int mudouEm;

  late final List<String> _chaves = [
    for (final p in _posicoes.take(mudouEm + 1)) chaveDaPosicao(p),
  ];

  /// A primeira posição desde a qual o grupo não muda mais.
  String get chaveDaAbertura => _chaves.last;

  /// Uma linha que repete posição não pode ser guardada num repertório.
  bool get repetePosicao => _chaves.toSet().length < _chaves.length;

  /// Os lances até a posição da abertura.
  List<LanceDaMontagem> get linha => [
    for (var i = 0; i < mudouEm; i++)
      lanceDaMontagem(
        _chaves[i],
        _posicoes[i].parseSan(partida.sans[i])!,
        _posicoes[i],
      )!,
  ];

  /// Quantos meios-lances são teoria, desde o começo.
  int teoria(BaseDeLances base) {
    final chaves = [for (final p in _posicoes) chaveDaPosicao(p)];
    final noComeco = base.lancesDeTeoria(chaves);
    if (noComeco < meiosLancesDaAbertura ||
        partida.sans.length == meiosLancesDaAbertura) {
      return noComeco;
    }
    // Rara: a teoria passa das posições já jogadas.
    var posicao = _posicoes.last;
    for (final san in partida.sans.skip(meiosLancesDaAbertura)) {
      posicao = _jogar(posicao, san);
      chaves.add(chaveDaPosicao(posicao));
    }
    return base.lancesDeTeoria(chaves);
  }
}

/// A média de um mês, em lances (não em meios-lances).
typedef TeoriaDoMes = ({int ano, int mes, double lances});

class TeoriaDaAbertura {
  const TeoriaDaAbertura({
    required this.lances,
    required this.meses,
    required this.eu,
    required this.ele,
  });

  factory TeoriaDaAbertura.de(List<PartidaJogada> jogadas, BaseDeLances base) {
    var soma = 0;
    var eu = 0;
    var ele = 0;
    final porMes = <(int, int), List<int>>{};
    for (final j in jogadas) {
      final teoria = j.teoria(base);
      soma += teoria;
      final data = j.partida.data.toLocal();
      porMes.putIfAbsent((data.year, data.month), () => []).add(teoria);
      if (teoria == j.partida.sans.length) continue; // acabou dentro dela
      final foramAsBrancas = teoria.isEven;
      if (foramAsBrancas == (j.partida.cor == CorDoRepertorio.brancas)) {
        eu++;
      } else {
        ele++;
      }
    }
    final meses = [
      for (final MapEntry(key: (ano, mes), value: teorias) in porMes.entries)
        if (teorias.length >= partidasParaABarra)
          (
            ano: ano,
            mes: mes,
            lances: teorias.reduce((a, b) => a + b) / teorias.length / 2,
          ),
    ]..sort((a, b) => (a.ano * 12 + a.mes).compareTo(b.ano * 12 + b.mes));
    final ultimos = meses.length > mesesDasBarras
        ? meses.sublist(meses.length - mesesDasBarras)
        : meses;
    return TeoriaDaAbertura(
      lances: soma / jogadas.length / 2,
      meses: ultimos.length < 2 ? const [] : ultimos,
      eu: eu,
      ele: ele,
    );
  }

  /// Lances de teoria por partida, em média.
  final double lances;

  /// Do mais velho ao mais novo; vazia com menos de dois.
  final List<TeoriaDoMes> meses;

  /// Em quantas partidas cada um jogou o 1º meio-lance fora da teoria.
  final int eu;
  final int ele;
}

class VarianteJogada {
  const VarianteJogada(this.nome, this.placar, this.veredito);

  final String nome;
  final Placar placar;
  final Veredito veredito;
}

class AberturaJogada {
  const AberturaJogada({
    required this.nome,
    required this.cor,
    required this.placar,
    required this.veredito,
    required this.adversarios,
    required this.chave,
    required this.linha,
    required this.nomeDaPosicao,
    required this.variantes,
    required this.emOutrasVariantes,
    required this.teoria,
    required this.enderecos,
  });

  final String nome;
  final CorDoRepertorio cor;
  final Placar placar;
  final Veredito veredito;

  /// O rating médio dos adversários em cada site: as escalas são diferentes.
  final Map<SiteDePartidas, double> adversarios;

  /// A posição da abertura.
  final String chave;

  /// Os lances até ela; nula se toda linha que chega lá repete posição.
  final List<LanceDaMontagem>? linha;

  /// O nome dela na base.
  final Abertura? nomeDaPosicao;

  /// Da mais jogada à menos, com [partidasParaAVariante] ou mais.
  final List<VarianteJogada> variantes;
  final int emOutrasVariantes;

  /// Nula sem a base de lances.
  final TeoriaDaAbertura? teoria;

  /// Os das partidas dela.
  final Set<String> enderecos;
}

/// As aberturas com linha própria de uma cor, da mais jogada à menos.
class AberturasDaCor {
  const AberturasDaCor(this.aberturas, this.emOutras);

  factory AberturasDaCor.de(
    CorDoRepertorio cor,
    Iterable<PartidaOnline> daCor,
    BaseDeAberturas base,
    BaseDeLances? lances,
  ) {
    final media = Placar.de(daCor).pontos;
    if (media == null) return const AberturasDaCor([], 0);
    final grupos = <String, List<PartidaJogada>>{};
    var emOutras = 0;
    for (final p in daCor) {
      final jogada = PartidaJogada(p, base);
      if (jogada.nome case final nome?) {
        grupos.putIfAbsent(nome.grupo, () => []).add(jogada);
      } else {
        emOutras++;
      }
    }
    final aberturas = <AberturaJogada>[];
    for (final MapEntry(key: nome, value: jogadas) in grupos.entries) {
      if (jogadas.length < partidasParaALinha) {
        emOutras += jogadas.length;
      } else {
        aberturas.add(_abertura(nome, cor, jogadas, media, base, lances));
      }
    }
    return AberturasDaCor(
      aberturas
        ..sort((a, b) => _maisJogada(a.placar, a.nome, b.placar, b.nome)),
      emOutras,
    );
  }

  final List<AberturaJogada> aberturas;

  /// Partidas sem linha própria.
  final int emOutras;
}

/// Da mais jogada à menos; empate, em ordem alfabética.
int _maisJogada(Placar a, String nomeA, Placar b, String nomeB) {
  final porPartidas = b.partidas.compareTo(a.partidas);
  return porPartidas != 0 ? porPartidas : nomeA.compareTo(nomeB);
}

AberturaJogada _abertura(
  String nome,
  CorDoRepertorio cor,
  List<PartidaJogada> jogadas,
  double media,
  BaseDeAberturas base,
  BaseDeLances? lances,
) {
  final placar = Placar.de(jogadas.map((j) => j.partida));
  final daPosicao = _maisRepetida(jogadas, (j) => j.chaveDaAbertura);
  final semRepetir = daPosicao.where((j) => !j.repetePosicao).toList();
  final linha = semRepetir.isEmpty
      ? null
      : _maisRepetida(
          semRepetir,
          (j) => j.partida.sans.take(j.mudouEm).join(' '),
        ).first.linha;
  final chave = daPosicao.first.chaveDaAbertura;
  final (:variantes, :outras) = _variantes(jogadas, media);
  return AberturaJogada(
    nome: nome,
    cor: cor,
    placar: placar,
    veredito: vereditoDe(placar, media),
    adversarios: _adversarios(jogadas.map((j) => j.partida)),
    chave: chave,
    linha: linha,
    nomeDaPosicao: base.daLinhaDeChaves([chave]),
    variantes: variantes,
    emOutrasVariantes: outras,
    teoria: lances == null ? null : TeoriaDaAbertura.de(jogadas, lances),
    enderecos: {for (final j in jogadas) j.partida.endereco},
  );
}

/// As partidas com o valor de [de] que mais se repete; empate, o de menos
/// lances e, ainda empatado, em ordem alfabética.
List<PartidaJogada> _maisRepetida(
  List<PartidaJogada> jogadas,
  String Function(PartidaJogada) de,
) {
  final grupos = <String, List<PartidaJogada>>{};
  for (final j in jogadas) {
    grupos.putIfAbsent(de(j), () => []).add(j);
  }
  int lances(List<PartidaJogada> g) =>
      g.map((j) => j.mudouEm).reduce((a, b) => a < b ? a : b);
  final ordem = grupos.entries.toList()
    ..sort((a, b) {
      final porVezes = b.value.length.compareTo(a.value.length);
      if (porVezes != 0) return porVezes;
      final porLances = lances(a.value).compareTo(lances(b.value));
      return porLances != 0 ? porLances : a.key.compareTo(b.key);
    });
  return ordem.first.value;
}

({List<VarianteJogada> variantes, int outras}) _variantes(
  List<PartidaJogada> jogadas,
  double media,
) {
  final porNome = <String, List<PartidaOnline>>{};
  for (final j in jogadas) {
    porNome.putIfAbsent(j.nome!.variante, () => []).add(j.partida);
  }
  var outras = 0;
  final variantes = <VarianteJogada>[];
  for (final MapEntry(key: nome, value: partidas) in porNome.entries) {
    if (nome.isEmpty || partidas.length < partidasParaAVariante) {
      outras += partidas.length;
      continue;
    }
    final placar = Placar.de(partidas);
    variantes.add(VarianteJogada(nome, placar, vereditoDe(placar, media)));
  }
  variantes.sort((a, b) => _maisJogada(a.placar, a.nome, b.placar, b.nome));
  return (variantes: variantes, outras: outras);
}

Map<SiteDePartidas, double> _adversarios(Iterable<PartidaOnline> partidas) => {
  for (final site in SiteDePartidas.values)
    if (partidas.where((p) => p.site == site).map((p) => p.ratingDele).toList()
        case final ratings when ratings.isNotEmpty)
      site: ratings.reduce((a, b) => a + b) / ratings.length,
};
