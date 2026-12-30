/// O que a análise completa diz da pessoa (C02b2): o rating dela na escala do
/// Lichess, cada medida ao lado do normal, e as frases do que foge dele.
library;

import 'base_de_lances.dart';
import 'medidas_da_partida.dart';
import 'partida_online.dart';
import 'repertorio.dart';
import 'tabela_de_niveis.dart';

/// Com menos partidas a análise não começa.
const minimoParaAnalisar = 20;

/// O tempo de uma partida antes de medir, e quantas ele vale na conta.
const _tempoPorPartida = Duration(seconds: 3);
const _pesoDoTempoPorPartida = 10;

/// O tempo para [faltam] partidas. [vistas], que levaram [gasto], sem as pausas
/// nem a espera pelas outras telas, ajustam a média aos poucos.
Duration tempoDaAnalise({
  required int faltam,
  int vistas = 0,
  Duration gasto = Duration.zero,
}) =>
    (_tempoPorPartida * _pesoDoTempoPorPartida + gasto) *
    (faltam / (_pesoDoTempoPorPartida + vistas));

/// As contagens somadas, por ritmo da tabela e por cor.
class SomaDaAnalise {
  final Map<(RitmoDaTabela, CorDoRepertorio), ContagemDasMedidas> _somas = {};

  /// Quantas partidas entraram.
  int get partidas => _partidas;
  int _partidas = 0;

  void somar(PartidaOnline partida, ContagemDasMedidas medidas) {
    final onde = (RitmoDaTabela.da(partida.ritmo), partida.cor);
    _somas[onde] = somarMedidas(_somas[onde] ?? nenhumaMedida, medidas);
    _partidas++;
  }

  /// Só os ritmos com algum caso. [cor] nula: as duas.
  CasosPorRitmo casos(MedidaDaPartida medida, {CorDoRepertorio? cor}) {
    final casos = <RitmoDaTabela, ContagemDaMedida>{};
    for (final MapEntry(key: (ritmo, daCor), value: soma) in _somas.entries) {
      final contagem = soma[medida]!;
      if (contagem.somaN == 0 || (cor != null && cor != daCor)) continue;
      casos[ritmo] = (casos[ritmo] ?? ContagemDaMedida.vazia) + contagem;
    }
    return casos;
  }
}

/// O rating da pessoa na escala do Lichess, a da tabela.
typedef RatingDaPessoa = ({int valor, bool estimado});

/// Com tantas partidas do Lichess, vale o de lá.
const minimoDoLichess = 10;

/// O da partida mais nova no ritmo com mais partidas (empate, blitz): do
/// Lichess ou, com poucas de lá, estimado pelas do Chess.com. Nulo sem partidas.
/// [partidas]: da mais nova para a mais velha.
RatingDaPessoa? ratingDaPessoa(List<PartidaOnline> partidas) =>
    switch (_aQueDiz(partidas)) {
      null => null,
      final p when p.site == SiteDePartidas.lichess => (
        valor: p.meuRating,
        estimado: false,
      ),
      final p => (valor: _noLichess(p), estimado: true),
    };

/// A faixa da pessoa em "Rating dos adversários" (R12), pela mesma partida de
/// [ratingDaPessoa] e na escala do site dela: a conversão erraria a faixa.
FaixaDeRating? faixaDaPessoa(List<PartidaOnline> partidas) =>
    switch (_aQueDiz(partidas)) {
      null => null,
      final p => FaixaDeRating.daEscala(p.meuRating, switch (p.site) {
        SiteDePartidas.lichess => FaixaDeRating.limites,
        SiteDePartidas.chessCom => FaixaDeRating.limitesNoChessCom,
      }),
    };

/// A partida que diz o rating da pessoa.
PartidaOnline? _aQueDiz(List<PartidaOnline> partidas) {
  List<PartidaOnline> de(SiteDePartidas site) =>
      partidas.where((p) => p.site == site).toList();
  final doLichess = de(SiteDePartidas.lichess);
  final doChessCom = de(SiteDePartidas.chessCom);
  return _noRitmoMaisJogado(
    doLichess.length >= minimoDoLichess || doChessCom.isEmpty
        ? doLichess
        : doChessCom,
  );
}

PartidaOnline? _noRitmoMaisJogado(List<PartidaOnline> partidas) {
  List<PartidaOnline> no(RitmoDaTabela ritmo) =>
      partidas.where((p) => RitmoDaTabela.da(p.ritmo) == ritmo).toList();
  final blitz = no(RitmoDaTabela.blitz);
  final rapida = no(RitmoDaTabela.rapida);
  return (rapida.length > blitz.length ? rapida : blitz).firstOrNull;
}

/// Do Chess.com para o Lichess: uma reta nossa, ajustada em 28/12/2026 à
/// comparação pública do ChessGoals, com margem de uns 135 pontos. Na dezena.
int _noLichess(PartidaOnline partida) {
  final rating = partida.meuRating;
  final noLichess = switch (RitmoDaTabela.da(partida.ritmo)) {
    RitmoDaTabela.blitz => 760 + 0.66 * rating,
    RitmoDaTabela.rapida => 670 + 0.76 * rating,
  };
  return (noLichess / 10).round() * 10;
}

/// A faixa como a tela a diz, em centenas. [de] nula: "1400 ou menos"; [ate]
/// nula: "1900 ou mais".
typedef FaixaEmCentenas = ({int? de, int? ate});

/// Cada ponta vai para a centena mais próxima, sem passar para o outro lado do
/// [rating] da pessoa; as duas na mesma abrem 100 para cada lado. Encosta na
/// ponta da escala quem, sem arredondar, chega a ela: fica aberta, a não ser
/// que assim incluísse o rating da pessoa.
FaixaEmCentenas emCentenas(FaixaDoNivel faixa, int rating) {
  final FaixaDoNivel(:de, :ate) = faixa;
  if (de <= menorNivel && rating > ate) {
    return (de: null, ate: _centena(ate, rating));
  }
  if (ate >= maiorNivel && rating < de) {
    return (de: _centena(de, rating), ate: null);
  }
  final a = _centena(de, rating);
  final b = _centena(ate, rating);
  if (a != b) return (de: a, ate: b);
  final abaixo = a - 100;
  final acima = b + 100;
  return (
    de: (de > rating && abaixo < rating) || abaixo < menorNivel ? a : abaixo,
    ate: (ate < rating && acima > rating) || acima > maiorNivel ? b : acima,
  );
}

int _centena(double ponta, int rating) {
  final centena = (ponta / 100).round() * 100;
  if (ponta > rating && centena < rating) return centena + 100;
  if (ponta < rating && centena > rating) return centena - 100;
  return centena;
}

/// Uma medida da pessoa, pronta para a tela.
class MedidaLida {
  const MedidaLida._({
    required this.medida,
    required this.total,
    required this.porCor,
    required this.pesos,
    required this.normal,
    required this.comparacao,
    required this.faixa,
  });

  final MedidaDaPartida medida;
  final ContagemDaMedida total;
  final Map<CorDoRepertorio, ContagemDaMedida> porCor;

  /// Quanto cada ritmo pesa nas taxas esperadas.
  final Map<RitmoDaTabela, int> pesos;

  /// A taxa de gente do rating da pessoa; nula sem a tabela ou sem casos.
  final double? normal;

  /// A cor, a etiqueta e a frase; nula sem a tabela.
  final ComparacaoComORating? comparacao;

  /// O nível, só nas medidas que têm um; nula também se contradiz a
  /// [comparacao] ([_queConcorda]).
  final FaixaDoNivel? faixa;

  bool get poucas => comparacao == ComparacaoComORating.poucas;
  bool get foge =>
      comparacao == ComparacaoComORating.melhor ||
      comparacao == ComparacaoComORating.pior;

  /// Quantas margens a taxa está longe do normal.
  double get fuga => (total.taxa! - normal!).abs() / total.margem!;

  /// Onde a bolinha fica na régua, de 0 (pior) a 1 (melhor): cada terço dela
  /// vale duas margens, e o do meio é o normal. Nulo sem o que comparar.
  double? get lugarNaRegua {
    if (comparacao == null || poucas) return null;
    final aMais = total.taxa! - normal!;
    // Sem margem, a fuga não é um número: o meio.
    final parada = total.margem == 0 && !foge;
    // A folga do arredondamento não leva a bolinha para a parte de outra cor.
    final longe = parada
        ? 0.0
        : foge
        ? fuga.clamp(1.0, 3.0)
        : fuga.clamp(0.0, 1.0);
    return (3 + ((aMais > 0) == medida.maisEMelhor ? longe : -longe)) / 6;
  }
}

/// A [faixa], se não contradiz a [comparacao]: fora da escala da tabela, a conta
/// do nível encosta na ponta e pode cair do lado errado do [rating] da pessoa.
FaixaDoNivel? _queConcorda(
  FaixaDoNivel faixa,
  ComparacaoComORating? comparacao,
  int rating,
) => switch (comparacao) {
  ComparacaoComORating.melhor when faixa.ate <= rating => null,
  ComparacaoComORating.pior when faixa.de >= rating => null,
  ComparacaoComORating.igual when rating < menorNivel || rating > maiorNivel =>
    null,
  _ => faixa,
};

/// Tudo o que as telas mostram, das partidas vistas até agora.
class LeituraDaAnalise {
  /// Sem [tabela], só os números.
  LeituraDaAnalise(SomaDaAnalise soma, this.rating, this.tabela)
    : medidas = {
        for (final medida in MedidaDaPartida.values)
          medida: _ler(medida, soma, rating, tabela),
      };

  final RatingDaPessoa rating;
  final TabelaDeNiveis? tabela;
  final Map<MedidaDaPartida, MedidaLida> medidas;

  static MedidaLida _ler(
    MedidaDaPartida medida,
    SomaDaAnalise soma,
    RatingDaPessoa rating,
    TabelaDeNiveis? tabela,
  ) {
    final casos = soma.casos(medida);
    ContagemDaMedida total(CasosPorRitmo casos) =>
        casos.values.fold(ContagemDaMedida.vazia, (a, b) => a + b);
    final nivel = medida.temNivel ? tabela?.nivel(medida, casos) : null;
    final normal = tabela?.normal(medida, casos, rating: rating.valor);
    return MedidaLida._(
      medida: medida,
      total: total(casos),
      porCor: {
        for (final cor in CorDoRepertorio.values)
          cor: total(soma.casos(medida, cor: cor)),
      },
      pesos: casos.map((ritmo, c) => MapEntry(ritmo, c.somaN)),
      normal: normal?.normal,
      comparacao: normal?.comparacao,
      faixa: nivel is FaixaDoNivel
          ? _queConcorda(nivel, normal?.comparacao, rating.valor)
          : null,
    );
  }

  /// As medidas que fogem do normal, da que mais foge à que menos foge, até 3;
  /// empate, a ordem do enum.
  late final List<MedidaLida> asQueFogem = () {
    final fogem = medidas.values.where((m) => m.foge).toList()
      ..sort((a, b) {
        final porFuga = b.fuga.compareTo(a.fuga);
        return porFuga != 0
            ? porFuga
            : a.medida.index.compareTo(b.medida.index);
      });
    return fogem.take(3).toList();
  }();

  /// Nenhuma tem casos que bastem.
  bool get soPoucas =>
      medidas.values.every((m) => m.comparacao == null || m.poucas);

  /// A taxa esperada de quem tem [de], nos ritmos da pessoa.
  double taxaDeQuemTem(MedidaLida medida, int de) =>
      tabela!.taxaEsperada(medida.medida, de.toDouble(), pesos: medida.pesos);
}

/// Os ratings das barras do detalhe.
const ratingsDoDetalhe = [1100, 1300, 1500, 1700, 1900, 2100];

/// Onde a linha "você" entra entre [taxas], as dos [ratingsDoDetalhe]: antes da
/// primeira de quem erra menos ou o mesmo.
int lugarDeVoce(List<double> taxas, double minha) {
  final lugar = taxas.indexWhere((t) => t <= minha);
  return lugar < 0 ? taxas.length : lugar;
}

/// Punir, converter e salvar são "de 100", sempre inteiras.
bool sempreInteira(MedidaDaPartida medida) => switch (medida) {
  MedidaDaPartida.punir ||
  MedidaDaPartida.converter ||
  MedidaDaPartida.salvar => true,
  _ => false,
};

/// [taxa], de 0 a 1, em 100: "3,9" abaixo de 10, "15" daí em diante.
String numeroEm100(MedidaDaPartida medida, double taxa) {
  final umaCasa = (taxa * 1000).round();
  return sempreInteira(medida) || umaCasa >= 100
      ? '${(taxa * 100).round()}'
      : '${umaCasa ~/ 10},${umaCasa % 10}';
}

/// A margem e a diferença do detalhe, com a casa da medida.
typedef DiferencaNaTela = ({
  String margem,

  /// Nula se daria 0: menor que [menorQue].
  String? diferenca,
  String menorQue,
  bool podeSerSorte,
});

DiferencaNaTela diferencaNaTela(MedidaLida lida) {
  final medida = lida.medida;
  final diferenca = (lida.total.taxa! - lida.normal!).abs();
  final texto = numeroEm100(medida, diferenca);
  final inteira = sempreInteira(medida);
  return (
    margem: numeroEm100(medida, lida.total.margem!),
    diferenca: texto == (inteira ? '0' : '0,0') ? null : texto,
    menorQue: inteira ? '1' : '0,1',
    podeSerSorte: !lida.foge,
  );
}
