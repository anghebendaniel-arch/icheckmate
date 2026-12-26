/// As datas dos treinos (T13, T17, T18): o dia como a tela o diz e os dias
/// seguidos. Tudo no fuso do aparelho, com o "agora" recebido; os textos ficam
/// em lib/telas/treino_datas.dart.
library;

/// Como dizer o dia de um treino.
enum DiaDoTreino { hoje, ontem, data }

/// O dia de [quando] visto de [agora], e a data e a hora por extenso: "16/12"
/// (de outro ano, "16/12/2025") e "14:32". No futuro (o relógio do aparelho
/// atrasou), é uma data comum.
({DiaDoTreino dia, String data, String hora}) diaDoTreino(
  DateTime quando,
  DateTime agora,
) {
  final q = quando.toLocal();
  final dia = _dia(q);
  final hoje = _dia(agora);
  String doisDigitos(int n) => n.toString().padLeft(2, '0');
  final data = '${doisDigitos(q.day)}/${doisDigitos(q.month)}';
  return (
    dia: switch (dia) {
      _ when dia == hoje => DiaDoTreino.hoje,
      _ when dia == _diaAnterior(hoje) => DiaDoTreino.ontem,
      _ => DiaDoTreino.data,
    },
    data: q.year == hoje.year ? data : '$data/${q.year}',
    hora: '${doisDigitos(q.hour)}:${doisDigitos(q.minute)}',
  );
}

/// Quantos dias seguidos têm algum dos [momentos] (a 1ª e a última resposta
/// de cada treino), andando para trás a partir de hoje ou, sem treino hoje, a
/// partir de ontem.
int diasSeguidos(Iterable<DateTime> momentos, DateTime agora) {
  final dias = {for (final m in momentos) _dia(m)};
  var dia = _dia(agora);
  if (!dias.contains(dia)) dia = _diaAnterior(dia);
  var seguidos = 0;
  while (dias.contains(dia)) {
    seguidos++;
    dia = _diaAnterior(dia);
  }
  return seguidos;
}

/// O dia de [quando] no calendário do aparelho, como um número: a diferença de
/// dois é quantos dias há entre eles, também com o horário de verão no meio
/// (T07). Em UTC, todo dia tem 24 horas.
int numeroDoDia(DateTime quando) {
  final q = quando.toLocal();
  return DateTime.utc(q.year, q.month, q.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}

DateTime _dia(DateTime quando) {
  final q = quando.toLocal();
  return DateTime(q.year, q.month, q.day);
}

/// Pelo calendário, não 24 horas: com o horário de verão, o dia muda de
/// tamanho.
DateTime _diaAnterior(DateTime dia) =>
    DateTime(dia.year, dia.month, dia.day - 1);
