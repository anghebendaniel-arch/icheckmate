/// A Revisão do dia (T07), a repetição espaçada: em que dia cada lance volta,
/// pelas respostas já guardadas. Os dias são números do calendário do aparelho
/// ([numeroDoDia]).
library;

import 'dart:math';

import 'datas_do_treino.dart';
import 'repertorio.dart';

/// Quantos dias um lance demora a voltar, a cada acerto no dia certo.
const degrausDaRevisao = [1, 3, 7, 14, 30, 60, 120];

/// Quando um lance já respondido volta à revisão.
class PrazoDoLance {
  /// [degrau]: a posição em [degrausDaRevisao]; [volta]: o [numeroDoDia].
  const PrazoDoLance(int this.degrau, int this.volta);

  /// A última resposta não foi certa: fica na revisão até ser acertado.
  const PrazoDoLance.semDegrau() : degrau = null, volta = null;

  /// O prazo depois de mais uma resposta, dada no [dia]. [antes]: nulo na 1ª.
  factory PrazoDoLance.depoisDe(
    PrazoDoLance? antes, {
    required bool certo,
    required int dia,
  }) {
    if (!certo) return const PrazoDoLance.semDegrau();
    final (degrau, volta) = (antes?.degrau, antes?.volta);
    if (degrau == null || volta == null) return PrazoDoLance._no(0, dia);
    if (dia >= volta) {
      return PrazoDoLance._no(
        min(degrau + 1, degrausDaRevisao.length - 1),
        dia,
      );
    }
    // Antes do dia, nada muda. Só não passa do dia desta resposta mais o
    // degrau: a de antes foi com o relógio adiantado, e o lance ficaria na
    // revisão, mesmo acertado, até aquela data chegar.
    return PrazoDoLance(degrau, min(volta, dia + degrausDaRevisao[degrau]));
  }

  PrazoDoLance._no(int degrau, int dia)
    : this(degrau, dia + degrausDaRevisao[degrau]);

  final int? degrau;
  final int? volta;

  /// Quantos dias faltam, vistos de [hoje]; 0: está na revisão. Também está
  /// quem voltaria mais longe do que o próprio degrau: o relógio do aparelho
  /// estava adiantado.
  int diasAte(int hoje) {
    final (degrau, volta) = (this.degrau, this.volta);
    if (degrau == null || volta == null) return 0;
    final dias = volta - hoje;
    return dias <= 0 || dias > degrausDaRevisao[degrau] ? 0 : dias;
  }

  @override
  bool operator ==(Object other) =>
      other is PrazoDoLance && other.degrau == degrau && other.volta == volta;

  @override
  int get hashCode => Object.hash(degrau, volta);
}

/// Quantos lances há em cada prazo. Com o degrau e o dia, e não o número
/// pronto, a conta muda no dia seguinte sem ler o banco de novo.
typedef PrazosJuntos = Map<PrazoDoLance, int>;

/// A revisão de um ou mais repertórios, vista de um dia.
class RevisaoDoDia {
  const RevisaoDoDia({this.lances = 0, this.voltam = 0, this.emDias = 0});

  factory RevisaoDoDia.de(Iterable<PrazosJuntos> prazos, DateTime agora) {
    final hoje = numeroDoDia(agora);
    final porDia = <int, int>{};
    for (final juntos in prazos) {
      for (final MapEntry(key: prazo, value: quantos) in juntos.entries) {
        final dias = prazo.diasAte(hoje);
        porDia[dias] = (porDia[dias] ?? 0) + quantos;
      }
    }
    final lances = porDia.remove(0) ?? 0;
    if (porDia.isEmpty) return RevisaoDoDia(lances: lances);
    final emDias = porDia.keys.reduce(min);
    return RevisaoDoDia(
      lances: lances,
      voltam: porDia[emDias]!,
      emDias: emDias,
    );
  }

  /// Quantos lances estão na revisão hoje.
  final int lances;

  /// Dos outros, quantos voltam no dia mais próximo e em quantos dias; os dois
  /// 0 se não há outros.
  final int voltam;
  final int emDias;

  /// Nenhum lance já respondido.
  bool get semRespostas => lances == 0 && voltam == 0;
}

/// Uma coluna de "Quando estes lances voltam": 0 [dias] é hoje; [ouMais]: junta
/// os de depois também.
typedef ColunaDaVolta = ({int dias, int quantos, bool ouMais});

/// Só os dias com algum lance, do mais perto ao mais longe. Com mais dias do
/// que [maximo], a última junta o resto.
List<ColunaDaVolta> colunasDasVoltas(
  Iterable<PrazoDoLance> prazos,
  DateTime agora, {
  int maximo = 5,
}) {
  final hoje = numeroDoDia(agora);
  final porDia = <int, int>{};
  for (final prazo in prazos) {
    final dias = prazo.diasAte(hoje);
    porDia[dias] = (porDia[dias] ?? 0) + 1;
  }
  final dias = porDia.keys.toList()..sort();
  final junta = dias.length > maximo;
  return [
    for (final (i, d) in dias.take(maximo).indexed)
      if (junta && i == maximo - 1)
        (
          dias: d,
          quantos: dias.skip(i).fold(0, (soma, x) => soma + porDia[x]!),
          ouMais: true,
        )
      else
        (dias: d, quantos: porDia[d]!, ouMais: false),
  ];
}

/// Um repertório com lances na revisão de hoje, e quantos.
typedef ParaRevisar = ({Repertorio repertorio, int lances});

/// Dos [ativos], o que tem mais lances na revisão ([lancesDe], pelo id); no
/// empate, o 1º da lista de Meus treinos. Nulo se nenhum tem. [menosO]: o id do
/// que fica de fora.
ParaRevisar? maisParaRevisar(
  Iterable<Repertorio> ativos,
  int Function(int id) lancesDe, {
  int? menosO,
}) {
  ParaRevisar? melhor;
  for (final r in filtrarEOrdenar(ativos)) {
    if (r.id == menosO) continue;
    final lances = lancesDe(r.id);
    if (lances > (melhor?.lances ?? 0)) {
      melhor = (repertorio: r, lances: lances);
    }
  }
  return melhor;
}
