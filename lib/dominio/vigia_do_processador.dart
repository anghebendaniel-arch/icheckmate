import 'dart:convert';

import 'uso_do_dia.dart';

/// Uma leitura do processador do app (TEC-10): quanto ele já usou, somando os
/// núcleos, e o relógio do aparelho desde que ligou, da mesma hora.
typedef LeituraDoProcessador = ({Duration usado, Duration relogio});

/// A porcentagem de um núcleo entre duas leituras; nula sem tempo entre elas.
double? porcentoEntre(LeituraDoProcessador antes, LeituraDoProcessador depois) {
  final passou = (depois.relogio - antes.relogio).inMicroseconds;
  if (passou <= 0) return null;
  final usou = (depois.usado - antes.usado).inMicroseconds;
  return usou < 0 ? null : usou * 100 / passou;
}

/// Procura trabalho sem motivo: 2 minutos seguidos sem toque, sem busca do
/// Stockfish e sem busca de partidas, com o app usando, na média, mais da metade
/// de um núcleo.
class VigiaDoProcessador {
  static const janela = Duration(minutes: 2);
  static const limite = 50.0;

  /// Mais que isso entre duas leituras: o celular dormiu ou o app foi congelado.
  static const maiorIntervalo = Duration(seconds: 90);
  static const entreAvisos = Duration(minutes: 10);

  /// Os 2 minutos vêm de um Timer: 4 voltas dele podem somar um pouco menos.
  static const _tolerancia = Duration(seconds: 5);

  final List<LeituraDoProcessador> _leituras = [];
  Duration? _avisouEm;

  /// [comMotivo]: desde a leitura anterior, alguém pediu trabalho. Devolve a
  /// porcentagem, arredondada, se houve trabalho sem motivo; senão, nulo.
  int? receber(LeituraDoProcessador leitura, {required bool comMotivo}) {
    final antes = _leituras.lastOrNull;
    if (antes != null) {
      final passou = leitura.relogio - antes.relogio;
      if (comMotivo || passou <= Duration.zero || passou > maiorIntervalo) {
        _leituras.clear();
      }
    }
    _leituras.add(leitura);
    bool chega(int i) =>
        leitura.relogio - _leituras[i].relogio >= janela - _tolerancia;
    while (_leituras.length > 2 && chega(1)) {
      _leituras.removeAt(0);
    }
    if (!chega(0)) return null;
    final porcento = porcentoEntre(_leituras.first, leitura);
    if (porcento == null || porcento <= limite) return null;
    if (_avisouEm case final ultimo?
        when leitura.relogio - ultimo < entreAvisos) {
      return null;
    }
    _avisouEm = leitura.relogio;
    return porcento.round();
  }
}

/// Como estava o Stockfish num trabalho sem motivo. Gravado pelo nome: nunca
/// renomear.
enum StockfishNoTrabalho { parado, fechadoAgora, naoFechou }

/// A última vez em que o app trabalhou sem ninguém pedir.
class TrabalhoSemMotivo {
  const TrabalhoSemMotivo({
    required this.quando,
    required this.porcento,
    required this.aba,
    required this.stockfish,
  });

  final DateTime quando;
  final int porcento;

  /// O nome da aba aberta; nulo com o app fora da tela.
  final String? aba;
  final StockfishNoTrabalho stockfish;

  Map<String, Object> paraJson() => {
    'quando': quando.toIso8601String(),
    'porcento': porcento,
    'aba': ?aba,
    'stockfish': stockfish.name,
  };

  /// Nulo se não for entendido.
  static TrabalhoSemMotivo? deJson(Object? item) {
    if (item is! Map) return null;
    final quando = DateTime.tryParse('${item['quando']}');
    final stockfish = StockfishNoTrabalho.values.asNameMap()[item['stockfish']];
    if ((item['porcento'], item['aba'])
        case (final int porcento, final String? aba)
        when quando != null && stockfish != null) {
      return TrabalhoSemMotivo(
        quando: quando,
        porcento: porcento,
        aba: aba,
        stockfish: stockfish,
      );
    }
    return null;
  }
}

/// O que o medidor guarda no aparelho.
typedef MedidaGuardada = ({UsoDoDia? hoje, TrabalhoSemMotivo? semMotivo});

/// Estragado: do zero.
MedidaGuardada medidaDoJson(String texto) {
  final Object? dados;
  try {
    dados = jsonDecode(texto);
  } on FormatException {
    return (hoje: null, semMotivo: null);
  }
  if (dados is! Map) return (hoje: null, semMotivo: null);
  return (
    hoje: UsoDoDia.deJson(dados['stockfish_do_dia']),
    semMotivo: TrabalhoSemMotivo.deJson(dados['trabalho_sem_motivo']),
  );
}

String jsonDaMedida(MedidaGuardada medida) => jsonEncode({
  'stockfish_do_dia': ?medida.hoje?.paraJson(),
  'trabalho_sem_motivo': ?medida.semMotivo?.paraJson(),
});
