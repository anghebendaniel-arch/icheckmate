import 'uso_do_motor.dart';

/// Quanto o Stockfish calculou num dia do aparelho, por uso (TEC-10). O tempo de
/// uma busca entra no dia em que ela termina.
class UsoDoDia {
  UsoDoDia(DateTime agora, [Map<UsoDoMotor, Duration> tempos = const {}])
    : dia = _diaDe(agora),
      tempos = Map.unmodifiable(tempos);

  /// AAAA-MM-DD, do relógio do aparelho.
  final String dia;
  final Map<UsoDoMotor, Duration> tempos;

  static String _diaDe(DateTime d) => d.toIso8601String().substring(0, 10);

  /// Este, se ainda é o dia de [agora]; senão, um novo, do zero.
  UsoDoDia em(DateTime agora) => _diaDe(agora) == dia ? this : UsoDoDia(agora);

  /// Tempo negativo não conta.
  UsoDoDia somar(UsoDoMotor uso, Duration quanto, DateTime agora) {
    final hoje = em(agora);
    if (quanto <= Duration.zero) return hoje;
    return UsoDoDia(agora, {
      ...hoje.tempos,
      uso: (hoje.tempos[uso] ?? Duration.zero) + quanto,
    });
  }

  /// Os dois, se são do mesmo dia; senão, este.
  UsoDoDia com(UsoDoDia outro) => outro.dia != dia
      ? this
      : UsoDoDia(DateTime.parse(dia), {
          for (final uso in UsoDoMotor.values)
            if (tempos[uso] != null || outro.tempos[uso] != null)
              uso:
                  (tempos[uso] ?? Duration.zero) +
                  (outro.tempos[uso] ?? Duration.zero),
        });

  /// Em minutos, arredondados para cima, do maior para o menor.
  List<({UsoDoMotor uso, int minutos})> get minutos =>
      [
        for (final MapEntry(key: uso, value: tempo) in tempos.entries)
          (uso: uso, minutos: (tempo.inMilliseconds / 60000).ceil()),
      ]..sort((a, b) {
        final porTempo = b.minutos.compareTo(a.minutos);
        return porTempo != 0 ? porTempo : a.uso.index.compareTo(b.uso.index);
      });

  Map<String, Object> paraJson() => {
    'dia': dia,
    'milissegundos': {
      for (final MapEntry(key: uso, value: tempo) in tempos.entries)
        uso.name: tempo.inMilliseconds,
    },
  };

  /// Nulo se não for entendido; um uso desconhecido é ignorado.
  static UsoDoDia? deJson(Object? item) {
    if (item is! Map) return null;
    final dia = DateTime.tryParse('${item['dia']}');
    final tempos = item['milissegundos'];
    if (dia == null || tempos is! Map) return null;
    return UsoDoDia(dia, {
      for (final uso in UsoDoMotor.values)
        if (tempos[uso.name] case final int ms when ms > 0)
          uso: Duration(milliseconds: ms),
    });
  }
}
