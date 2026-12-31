/// A ordem das linhas de "Montar com ajuda" e de Aprender (R14c): a teoria que
/// dura mais, a maior vantagem, a máquina e, no fim, o mais jogado.
library;

import 'consulta_da_base.dart';
import 'repertorio.dart';
import 'saida_do_motor.dart';
import 'sugestoes_da_montagem.dart';

/// A duração de um lance de teoria, contando ele (`DuracaoDaTeoria.doLance`).
typedef DuracaoDoLance = double Function(LanceDaMontagem);

/// De meio em meio lance: é só na comparação que a conta arredonda.
int emMeiosLances(double duracao) => (duracao * 2).round();

/// Os lances de [linhas], pelo UCI, na ordem final. As guardadas que não estão
/// entre as sugestões ficam depois. [duracao] nula: ainda não se sabe, e a
/// teoria se decide pela vantagem.
List<String> ordemDasSugestoes(
  LinhasNaTela linhas, {
  required CorDoRepertorio cor,
  required Avaliacao? Function(LanceDaMontagem) avaliacaoDe,
  required DuracaoDoLance? duracao,
}) {
  final sugestoes = [
    for (final s in linhas.aVista.take(linhas.sugeridas))
      (
        s,
        dura: s.ehTeoria && duracao != null
            ? emMeiosLances(duracao(s.lance))
            : 0,
        vantagem: vantagemDe(avaliacaoDe(s.lance), cor),
      ),
  ];
  int nao(bool a, bool b) => (b ? 1 : 0) - (a ? 1 : 0);
  sugestoes.sort((x, y) {
    final (a, dura: _, vantagem: _) = x;
    final (b, dura: _, vantagem: _) = y;
    for (final ordem in [
      nao(a.ehTeoria, b.ehTeoria),
      y.dura.compareTo(x.dura),
      y.vantagem.compareTo(x.vantagem),
      nao(a.ehDaMaquina, b.ehDaMaquina),
      b.parte.compareTo(a.parte),
    ]) {
      if (ordem != 0) return ordem;
    }
    return a.lance.uci.compareTo(b.lance.uci);
  });
  return [
    for (final (s, dura: _, vantagem: _) in sugestoes) s.lance.uci,
    for (final s in linhas.aVista.skip(linhas.sugeridas)) s.lance.uci,
  ];
}

/// Quanto [a] é boa para quem joga de [cor], pelo número que a caixa mostra, em
/// décimos. Mate a favor é o melhor de todos, o mais curto primeiro; contra, o
/// pior, e o mais longo primeiro. Sem avaliação, abaixo de tudo.
int vantagemDe(Avaliacao? a, CorDoRepertorio cor) {
  if (a == null) return -2 * _mate;
  final sinal = cor == CorDoRepertorio.brancas ? 1 : -1;
  if (a.mateEm case final n?) {
    return n * sinal > 0 ? _mate - n.abs() : n.abs() - _mate;
  }
  final decimos = double.parse(a.texto.replaceFirst('−', '-')) * 10;
  return decimos.round() * sinal;
}

const _mate = 1000000;

/// [linhas] na [ordem] já decidida: as que estão nela não mudam de lugar, também
/// se a lista por baixo mudou; as outras, no fim.
LinhasNaTela naOrdem(LinhasNaTela linhas, List<String> ordem) {
  final todas = {
    for (final s in [...linhas.aVista, ...linhas.mais]) s.lance.uci: s,
  };
  final aVista = [
    for (final uci in ordem) ?todas[uci],
    for (final s in linhas.aVista)
      if (!ordem.contains(s.lance.uci)) s,
  ];
  final deFora = {for (final s in aVista) s.lance.uci};
  return (
    aVista: List.unmodifiable(aVista),
    sugeridas: linhas.sugeridas,
    reserva: linhas.reserva == null ? null : aVista.length,
    mais: List.unmodifiable(
      linhas.mais.where((s) => !deFora.contains(s.lance.uci)),
    ),
  );
}
