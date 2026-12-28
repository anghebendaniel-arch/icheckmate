/// A tabela por rating (C02b1): quanto erra, em cada medida, gente de cada
/// rating, e o nível da pessoa nela. O texto vem de ferramentas/niveis/, pelo
/// workflow "Níveis por rating".
library;

import 'medidas_da_partida.dart';
import 'partida_online.dart';
import 'regua_da_perda.dart';

/// Os ritmos da tabela, pelos segundos da partida (base + 40 × acréscimo).
/// [texto] vai na tabela: nunca renomear.
enum RitmoDaTabela {
  blitz('blitz', 180, 479),
  rapida('rapida', 480, 1499);

  const RitmoDaTabela(this.texto, this.de, this.ate);

  final String texto;
  final int de;
  final int ate;

  /// Nulo fora da tabela (bala e clássica).
  static RitmoDaTabela? dosSegundos(int segundos) =>
      values.where((r) => segundos >= r.de && segundos <= r.ate).firstOrNull;

  /// O da partida no app: a clássica usa a coluna da rápida.
  static RitmoDaTabela da(RitmoDaPartida ritmo) => switch (ritmo) {
    RitmoDaPartida.blitz => blitz,
    RitmoDaPartida.rapida || RitmoDaPartida.classica => rapida,
  };
}

/// 8 faixas de 200 pontos: 800 a 999, …, 2200 a 2399.
const faixasDaTabela = 8;
const _menorRating = 800;
const _pontosDaFaixa = 200;

/// Onde a faixa começa.
int inicioDaFaixa(int faixa) => _menorRating + faixa * _pontosDaFaixa;

/// "800–999".
String textoDaFaixa(int faixa) =>
    '${inicioDaFaixa(faixa)}–${inicioDaFaixa(faixa + 1) - 1}';

/// Nula fora da tabela.
int? faixaDoRating(int rating) {
  final faixa = (rating - _menorRating) ~/ _pontosDaFaixa;
  return rating >= _menorRating && faixa < faixasDaTabela ? faixa : null;
}

/// O nível é procurado entre estes dois ratings.
const menorNivel = 1000.0;
const maiorNivel = 2200.0;

/// Com mais que isto de ponta a ponta, o nível não diz nada.
const larguraMaximaDoNivel = 600;

/// Muda quando o arquivo muda de forma.
const versaoDaTabela = 1;

const colunasDaTabela =
    'medida\tritmo\tfaixa\tpartidas\tsoma_x\tsoma_n\tmargem\talisada';

/// Uma medida, num ritmo e numa faixa. [margem] nula: nenhum caso, e a
/// [alisada] é a da faixa vizinha.
typedef LinhaDaTabela = ({
  int partidas,
  int somaX,
  int somaN,
  double? margem,
  double alisada,
});

/// O que a pessoa fez numa medida, por ritmo.
typedef CasosPorRitmo = Map<RitmoDaTabela, ContagemDaMedida>;

/// Os ratings de quem joga como a pessoa.
sealed class NivelPorRating {
  const NivelPorRating();
}

/// De [de] a [ate], sem arredondar: quem arredonda é a tela.
class FaixaDoNivel extends NivelPorRating {
  const FaixaDoNivel(this.de, this.ate);

  final double de;
  final double ate;
}

class NivelLargoDemais extends NivelPorRating {
  const NivelLargoDemais();
}

/// Casos de menos.
class PoucasParaONivel extends NivelPorRating {
  const PoucasParaONivel();
}

/// A medida só se compara com o normal (salvar).
class MedidaSemNivel extends NivelPorRating {
  const MedidaSemNivel();
}

enum ComparacaoComORating { melhor, igual, pior, poucas }

/// A taxa de quem tem o rating da pessoa, e a dela ao lado. [normal] nula: a
/// pessoa não tem nenhum caso.
typedef NormalDoRating = ({double? normal, ComparacaoComORating comparacao});

/// Folga das contas com vírgula: muito menor que a 6ª casa da tabela.
const _folga = 1e-9;

class TabelaDeNiveis {
  const TabelaDeNiveis._({
    required this.mes,
    required this.rede,
    required this.partidasPorCelula,
    required this.data,
    required this._linhas,
  });

  /// Tabela cortada, de outra versão, com célula faltando ou feita com outro
  /// número de nós lança [FormatException].
  factory TabelaDeNiveis.ler(String texto) {
    if (!texto.endsWith('\n')) throw const FormatException('Tabela cortada');
    final linhas = texto.substring(0, texto.length - 1).split('\n');
    final cabecalho = {
      for (final linha in linhas.where((l) => l.startsWith('#')))
        if (linha.split('\t') case [final chave, final valor])
          chave.substring(1): valor,
    };
    String campo(String nome) =>
        cabecalho[nome] ?? (throw FormatException('Tabela sem "$nome"'));
    if (campo('formato') != '$versaoDaTabela') {
      throw FormatException('Tabela na versão ${campo('formato')}');
    }
    if (campo('nos') != '$nosPorPosicao') {
      throw FormatException(
        'Tabela feita com ${campo('nos')} nós por posição; o app usa '
        '$nosPorPosicao: gere de novo',
      );
    }
    final corpo = linhas.where((l) => !l.startsWith('#')).toList();
    final esperadas = [
      for (final medida in MedidaDaPartida.values)
        for (final ritmo in RitmoDaTabela.values)
          for (var faixa = 0; faixa < faixasDaTabela; faixa++)
            (medida, ritmo, faixa),
    ];
    if (corpo.firstOrNull != colunasDaTabela ||
        corpo.length != esperadas.length + 1) {
      throw const FormatException('Tabela com célula faltando ou sobrando');
    }
    final lidas = <(MedidaDaPartida, RitmoDaTabela), List<LinhaDaTabela>>{};
    for (final (i, (medida, ritmo, faixa)) in esperadas.indexed) {
      final comeco =
          '${medida.texto}\t${ritmo.texto}\t${inicioDaFaixa(faixa)}\t';
      if (!corpo[i + 1].startsWith(comeco)) {
        throw FormatException('Tabela sem ${comeco.trim()}');
      }
      lidas
          .putIfAbsent((medida, ritmo), () => [])
          .add(_linha(corpo[i + 1].substring(comeco.length)));
    }
    return TabelaDeNiveis._(
      mes: campo('mes'),
      rede: campo('rede'),
      partidasPorCelula: _inteiro(campo('partidas_por_celula')),
      data: campo('data'),
      linhas: lidas,
    );
  }

  /// O mês das partidas: "2026-11".
  final String mes;
  final String rede;

  /// Quantas foram pedidas.
  final int partidasPorCelula;

  /// "2026-12-28".
  final String data;
  final Map<(MedidaDaPartida, RitmoDaTabela), List<LinhaDaTabela>> _linhas;

  LinhaDaTabela linha(MedidaDaPartida medida, RitmoDaTabela ritmo, int faixa) =>
      _linhas[(medida, ritmo)]![faixa];

  /// A taxa de quem tem [rating], com os ritmos misturados pelos casos que
  /// [pesos] dá a cada um. Reta entre os centros das faixas (900, 1100, …,
  /// 2300); fora deles, a da ponta.
  double taxaEsperada(
    MedidaDaPartida medida,
    double rating, {
    required Map<RitmoDaTabela, int> pesos,
  }) {
    final lugar = ((rating - inicioDaFaixa(0)) / _pontosDaFaixa - 0.5).clamp(
      0.0,
      faixasDaTabela - 1.0,
    );
    final abaixo = lugar.floor();
    final acima = lugar.ceil();
    var soma = 0.0;
    var total = 0;
    for (final MapEntry(key: ritmo, value: peso) in pesos.entries) {
      final a = linha(medida, ritmo, abaixo).alisada;
      final b = linha(medida, ritmo, acima).alisada;
      soma += peso * (a + (b - a) * (lugar - abaixo));
      total += peso;
    }
    return soma / total;
  }

  /// Os ratings em que a taxa esperada está a até [margem] de [taxa]. Toda
  /// acima ou toda abaixo da escala: encosta na ponta.
  ({double de, double ate}) ratingsComATaxa(
    MedidaDaPartida medida, {
    required double taxa,
    required double margem,
    required Map<RitmoDaTabela, int> pesos,
  }) {
    // Virada, se a taxa desce com o rating, para só tratar a que sobe.
    final sinal = medida.sobeComORating ? 1 : -1;
    final pontos = [
      menorNivel,
      for (var centro = menorNivel + 100; centro < maiorNivel; centro += 200)
        centro,
      maiorNivel,
    ];
    final taxas = [
      for (final r in pontos) sinal * taxaEsperada(medida, r, pesos: pesos),
    ];
    // Onde a reta passa por [valor], entre o ponto i - 1 e o i.
    double onde(int i, double valor) =>
        pontos[i - 1] +
        (pontos[i] - pontos[i - 1]) *
            (valor - taxas[i - 1]) /
            (taxas[i] - taxas[i - 1]);
    final menor = sinal * taxa - margem - _folga;
    final maior = sinal * taxa + margem + _folga;
    final primeiro = taxas.indexWhere((t) => t >= menor);
    final ultimo = taxas.lastIndexWhere((t) => t <= maior);
    return (
      de: switch (primeiro) {
        -1 => maiorNivel,
        0 => menorNivel,
        final i => onde(i, menor),
      },
      ate: ultimo < 0
          ? menorNivel
          : ultimo == pontos.length - 1
          ? maiorNivel
          : onde(ultimo + 1, maior),
    );
  }

  /// O nível de quem tem estes [casos] em [medida].
  NivelPorRating nivel(MedidaDaPartida medida, CasosPorRitmo casos) {
    if (!medida.temNivel) return const MedidaSemNivel();
    final total = _total(casos);
    if (total.somaN < medida.minimoDeCasos) return const PoucasParaONivel();
    final (:de, :ate) = ratingsComATaxa(
      medida,
      taxa: total.taxa!,
      margem: total.margem!,
      pesos: _pesos(casos),
    );
    return ate - de > larguraMaximaDoNivel
        ? const NivelLargoDemais()
        : FaixaDoNivel(de, ate);
  }

  /// O normal de quem tem [rating], e como a pessoa está perto dele.
  NormalDoRating normal(
    MedidaDaPartida medida,
    CasosPorRitmo casos, {
    required int rating,
  }) {
    final total = _total(casos);
    if (total.somaN == 0) {
      return (normal: null, comparacao: ComparacaoComORating.poucas);
    }
    final normal = taxaEsperada(
      medida,
      rating.toDouble(),
      pesos: _pesos(casos),
    );
    final aMais = total.taxa! - normal;
    return (
      normal: normal,
      comparacao: total.somaN < medida.minimoDeCasos
          ? ComparacaoComORating.poucas
          : aMais.abs() <= total.margem! + _folga
          ? ComparacaoComORating.igual
          : (aMais > 0) == medida.maisEMelhor
          ? ComparacaoComORating.melhor
          : ComparacaoComORating.pior,
    );
  }
}

ContagemDaMedida _total(CasosPorRitmo casos) =>
    casos.values.fold(ContagemDaMedida.vazia, (a, b) => a + b);

Map<RitmoDaTabela, int> _pesos(CasosPorRitmo casos) =>
    casos.map((ritmo, contagem) => MapEntry(ritmo, contagem.somaN));

int _inteiro(String texto) => RegExp(r'^\d+$').hasMatch(texto)
    ? int.parse(texto)
    : throw FormatException('Tabela com um número errado: $texto');

/// Sempre 6 casas: um número cortado no meio não passa por outro.
double _comSeisCasas(String texto) => RegExp(r'^\d+\.\d{6}$').hasMatch(texto)
    ? double.parse(texto)
    : throw FormatException('Tabela com um número errado: $texto');

/// O que vem depois de medida, ritmo e faixa.
LinhaDaTabela _linha(String texto) {
  if (texto.split('\t') case [
    final partidas,
    final x,
    final n,
    final margem,
    final alisada,
  ]) {
    return (
      partidas: _inteiro(partidas),
      somaX: _inteiro(x),
      somaN: _inteiro(n),
      margem: margem == '-' ? null : _comSeisCasas(margem),
      alisada: _comSeisCasas(alisada),
    );
  }
  throw const FormatException('Tabela com uma linha errada');
}
