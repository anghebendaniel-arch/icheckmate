/// As partidas juntas por posição (C03): onde a pessoa saiu do repertório, onde
/// o adversário saiu e onde ela acertou, mas demorou.
library;

import 'consulta_da_base.dart';
import 'linha_do_estudo.dart';
import 'partida_online.dart';
import 'saidas_do_repertorio.dart';

/// Com menos partidas, a posição só aparece em "de uma partida só", e a demora
/// não aparece.
const partidasParaRepetir = 2;

/// Uma posição de um repertório e as partidas que passaram por ela.
sealed class PosicaoDasPartidas {
  const PosicaoDasPartidas({
    required this.repertorioId,
    required this.linha,
    required this.partidas,
  });

  final int repertorioId;

  /// Da posição inicial até a posição; na do adversário, com o lance dele no
  /// fim.
  final List<LanceDaMontagem> linha;

  /// Da mais nova à mais velha.
  final List<PartidaOnline> partidas;

  /// O mesmo depois de refazer a comparação: é por ele que se acha a posição.
  String get id;

  DateTime get ultima => partidas.first.data;
}

/// A pessoa jogou [jogado] no lugar do lance do repertório.
class VoceSaiu extends PosicaoDasPartidas {
  const VoceSaiu({
    required super.repertorioId,
    required super.linha,
    required super.partidas,
    required this.jogado,
  });

  final LanceDaMontagem jogado;

  @override
  String get id => 'voce|$repertorioId|${jogado.origem}|${jogado.uci}';
}

/// Um lance da pessoa e em quantas partidas ela o jogou.
typedef RespostaJogada = ({String san, int vezes});

/// O repertório não tem resposta ao último lance da linha.
class AdversarioSaiu extends PosicaoDasPartidas {
  const AdversarioSaiu({
    required super.repertorioId,
    required super.linha,
    required super.partidas,
    required this.respostas,
  });

  /// O que a pessoa jogou depois, do mais jogado ao menos; vazia se nenhuma
  /// partida seguiu.
  final List<RespostaJogada> respostas;

  LanceDaMontagem get lance => linha.last;

  @override
  String get id => 'adversario|$repertorioId|${lance.destino}';
}

/// A pessoa jogou o lance do repertório, mas pensou muito mais que o normal.
class Demorou extends PosicaoDasPartidas {
  const Demorou({
    required super.repertorioId,
    required super.linha,
    required super.partidas,
    required this.chave,
    required this.jogados,
    required this.tempos,
    required this.tempo,
    required this.ritmo,
    required this.normal,
  });

  final String chave;

  /// Os lances guardados que ela jogou ali, em UCI.
  final Set<String> jogados;

  /// O tempo dela em cada partida, na ordem das partidas, em centésimos.
  final List<int> tempos;

  /// A mediana dos [tempos] e o normal da pessoa no [ritmo] com mais partidas
  /// daqui, em centésimos.
  final double tempo;
  final RitmoDaPartida ritmo;
  final double normal;

  @override
  String get id => 'demorou|$repertorioId|$chave';
}

/// Centésimos como a tela mostra: segundos inteiros.
int emSegundos(num centesimos) => (centesimos / 100).round();

/// "3… c5": o lance [san] depois da [linha].
String numeradoDepoisDe(List<LanceDaMontagem> linha, String san) =>
    lanceNumerado(linha.length, san);

/// Mais partidas primeiro; empate, a última mais nova; depois, o id.
int maisPartidas(PosicaoDasPartidas a, PosicaoDasPartidas b) {
  final porPartidas = b.partidas.length.compareTo(a.partidas.length);
  if (porPartidas != 0) return porPartidas;
  final porData = b.ultima.compareTo(a.ultima);
  return porData != 0 ? porData : a.id.compareTo(b.id);
}

/// A linha que mais se repete; empate, a mais curta e, depois, a que vem antes.
/// Nula sem nenhuma.
List<LanceDaMontagem>? linhaMaisRepetida(
  Iterable<List<LanceDaMontagem>> linhas,
) {
  final vezes = <String, (List<LanceDaMontagem>, int)>{};
  for (final linha in linhas) {
    final chave = linha.map((l) => l.uci).join(' ');
    vezes[chave] = (linha, (vezes[chave]?.$2 ?? 0) + 1);
  }
  (List<LanceDaMontagem>, int)? melhor;
  for (final esta in vezes.values) {
    if (melhor == null ||
        esta.$2 > melhor.$2 ||
        esta.$2 == melhor.$2 && esta.$1.length < melhor.$1.length) {
      melhor = esta;
    }
  }
  return melhor?.$1;
}

/// As posições de uma aba da lista.
class AbaDasSaidas {
  const AbaDasSaidas._(this.repetidas, this.deUmaSo);

  /// As de [quem] entre as [saidas], da mais nova à mais velha; com [enderecos],
  /// só as dessas partidas.
  factory AbaDasSaidas.de(
    Iterable<SaidaDaPartida> saidas,
    QuemSaiu quem, {
    Set<String>? enderecos,
  }) {
    final grupos = <String, List<SaidaDaPartida>>{};
    for (final s in saidas) {
      if (s.quem != quem) continue;
      if (enderecos != null && !enderecos.contains(s.partida.endereco)) {
        continue;
      }
      final lance = s.lance!;
      final chave = quem == QuemSaiu.voce
          ? '${lance.origem}|${lance.uci}'
          : lance.destino;
      grupos.putIfAbsent('${s.repertorioId}|$chave', () => []).add(s);
    }
    final posicoes = [
      for (final grupo in grupos.values)
        quem == QuemSaiu.voce ? _voce(grupo) : _adversario(grupo),
    ]..sort(maisPartidas);
    return AbaDasSaidas._(
      [
        for (final p in posicoes)
          if (p.partidas.length >= partidasParaRepetir) p,
      ],
      [
        for (final p in posicoes)
          if (p.partidas.length < partidasParaRepetir) p,
      ],
    );
  }

  final List<PosicaoDasPartidas> repetidas;
  final List<PosicaoDasPartidas> deUmaSo;

  bool get vazia => repetidas.isEmpty && deUmaSo.isEmpty;

  /// O número da aba: o das repetidas; sem nenhuma, o das de uma partida só,
  /// que então aparecem direto.
  int get numero => repetidas.isEmpty ? deUmaSo.length : repetidas.length;

  /// Quantas o botão "Mostrar as de uma partida só" acrescenta.
  int get escondidas => repetidas.isEmpty ? 0 : deUmaSo.length;

  /// As da lista. [todas]: também as de uma partida só.
  List<PosicaoDasPartidas> aMostra({required bool todas}) => [
    ...repetidas,
    if (todas || repetidas.isEmpty) ...deUmaSo,
  ];

  static List<LanceDaMontagem> _linha(List<SaidaDaPartida> grupo) =>
      linhaMaisRepetida([
        for (final s in grupo)
          if (s.linhaJogada) s.linha,
      ]) ??
      grupo.first.linha;

  static VoceSaiu _voce(List<SaidaDaPartida> grupo) => VoceSaiu(
    repertorioId: grupo.first.repertorioId,
    linha: _linha(grupo),
    partidas: [for (final s in grupo) s.partida],
    jogado: grupo.first.lance!,
  );

  static AdversarioSaiu _adversario(List<SaidaDaPartida> grupo) {
    final vezes = <String, int>{};
    for (final s in grupo) {
      if (s.resposta case final san?) vezes[san] = (vezes[san] ?? 0) + 1;
    }
    return AdversarioSaiu(
      repertorioId: grupo.first.repertorioId,
      linha: _linha(grupo),
      partidas: [for (final s in grupo) s.partida],
      respostas:
          [
            for (final MapEntry(key: san, value: n) in vezes.entries)
              (san: san, vezes: n),
          ]..sort((a, b) {
            final porVezes = b.vezes.compareTo(a.vezes);
            return porVezes != 0 ? porVezes : a.san.compareTo(b.san);
          }),
    );
  }
}
