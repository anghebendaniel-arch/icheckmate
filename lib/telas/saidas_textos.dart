// Textos e cores do repertório nas partidas (C03).
import 'package:material_ui/material_ui.dart';

import '../dominio/grupos_das_saidas.dart';
import '../dominio/partida_online.dart';
import '../dominio/posicao_da_saida.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'partidas_textos.dart';

/// "14 s, em geral": iguais nos dois temas.
const coresDaDemora = (texto: Color(0xFF4A3C78), fundo: Color(0xFFE8DEF8));

/// A da bolinha de uma partida: iguais nos dois temas.
Color corDoResultado(ResultadoDaPartida resultado) => switch (resultado) {
  ResultadoDaPartida.vitoria => const Color(0xFF2E7D32),
  ResultadoDaPartida.derrota => const Color(0xFFC62828),
  ResultadoDaPartida.empate => const Color(0xFF6F6A78),
};

/// "3… c5", "3… c5 ou Nf6" ou "3… c5 e outros": os guardados, sem o que a pessoa
/// jogou.
String lancesGuardados(AppLocalizations textos, PosicaoDaSaida item) {
  final lances = item.doRepertorio.isEmpty ? item.guardados : item.doRepertorio;
  return _juntos(textos, item, [for (final l in lances) l.san]);
}

String _juntos(
  AppLocalizations textos,
  PosicaoDaSaida item,
  List<String> sans,
) {
  final um = item.numerado(sans.first);
  return switch (sans.length) {
    1 => um,
    2 => textos.umOuOutro(um, sans.last),
    _ => textos.umEOutros(um),
  };
}

/// "4. dxc5": o lance do adversário.
String lanceDoAdversario(PosicaoDaSaida item) {
  final antes = item.linha.sublist(0, item.linha.length - 1);
  return numeradoDepoisDe(antes, item.linha.last.san);
}

/// "brancas" ou "pretas": o lado do adversário de quem joga de [cor].
String ladoDoAdversario(CorDoRepertorio cor) =>
    CorDoRepertorio.values.firstWhere((c) => c != cor).name;

/// "você jogou 4… Nc6 em 4 e 4… e6 em 2"; nulo sem resposta.
String? respostasDaPessoa(
  AppLocalizations textos,
  PosicaoDaSaida item,
  List<RespostaJogada> respostas,
) {
  String em(RespostaJogada r) =>
      textos.lanceEmTantas(item.numerado(r.san), r.vezes);
  return switch (respostas) {
    [] => null,
    [final uma] => textos.voceJogou(item.numerado(uma.san)),
    [final uma, final outra] => textos.voceJogouOsDois(em(uma), em(outra)),
    [final uma, final outra, ...final mais] => textos.voceJogouEOutrosEm(
      em(uma),
      em(outra),
      mais.fold(0, (soma, r) => soma + r.vezes),
    ),
  };
}

/// A frase do alto da lista das partidas.
String fraseDaPosicao(
  AppLocalizations textos,
  PosicaoDaSaida item,
  CorDoRepertorio cor,
) => switch (item.posicao) {
  VoceSaiu(:final jogado) => textos.voceJogouEORepertorioTem(
    item.numerado(jogado.san),
    lancesGuardados(textos, item),
  ),
  AdversarioSaiu() => textos.ladoJogou(
    ladoDoAdversario(cor),
    lanceDoAdversario(item),
  ),
  Demorou(:final jogados) => textos.voceJogouOLance(
    _juntos(textos, item, [
      for (final l in item.guardados)
        if (jogados.contains(l.uci)) l.san,
    ]),
  ),
};

/// "14 s"; "menos de 1 s".
String segundosInteiros(AppLocalizations textos, num centesimos) =>
    textos.tantosSegundos(emSegundos(centesimos));

/// "14/12, 21:40", na hora do aparelho.
String quandoFoi(AppLocalizations textos, DateTime data, DateTime agora) {
  String dois(int n) => '$n'.padLeft(2, '0');
  final d = data.toLocal();
  return textos.diaEHora(
    diaPerto(data, agora),
    '${dois(d.hour)}:${dois(d.minute)}',
  );
}

/// "Blitz 5 min", "Blitz 3+2" ou "Blitz 1:30".
String ritmoETempo(AppLocalizations textos, PartidaOnline p) {
  final minutos = p.segundosIniciais ~/ 60;
  final sobra = p.segundosIniciais % 60;
  final inicial = sobra == 0
      ? '$minutos'
      : '$minutos:${'$sobra'.padLeft(2, '0')}';
  return textos.ritmoETempo(p.ritmo.name, switch ((p.acrescimo, sobra)) {
    (0, 0) => textos.tempoEmMinutos(minutos),
    (0, _) => inicial,
    _ => textos.tempoComAcrescimo(inicial, p.acrescimo),
  });
}
