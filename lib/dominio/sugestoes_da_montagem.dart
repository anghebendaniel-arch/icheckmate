/// Os lances que a montagem sugere numa posição (R09b): os de teoria e os mais
/// jogados na faixa, e o que o Stockfish muda na lista.
library;

import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'consulta_da_base.dart';
import 'montagem_do_repertorio.dart';
import 'regua_da_perda.dart';
import 'saida_do_motor.dart';

/// Fora da teoria, o lance entra com esta parte das partidas ou mais.
const parteDoCandidato = 0.05;

/// Teoria jogada menos que isto fica só no "Mais N".
const parteDaTeoriaAVista = 0.01;

/// Linhas à vista antes do "Mais N" e sugestões ao todo.
const linhasAVista = 4;
const maximoDeSugestoes = 8;

class Sugestao {
  const Sugestao(
    this.lance, {
    required this.parte,
    this.ehTeoria = false,
    this.ehMaisJogado = false,
    this.ehDaMaquina = false,
  });

  final LanceDaMontagem lance;

  /// De 0 a 1; 0 se a base não tem o lance aqui.
  final double parte;
  final bool ehTeoria;
  final bool ehMaisJogado;

  /// O melhor do Stockfish.
  final bool ehDaMaquina;

  Sugestao get daMaquina => Sugestao(
    lance,
    parte: parte,
    ehTeoria: ehTeoria,
    ehMaisJogado: ehMaisJogado,
    ehDaMaquina: true,
  );
}

/// As linhas da tela e as que abrem com o "Mais N".
typedef SugestoesDaPosicao = ({List<Sugestao> aVista, List<Sugestao> mais});

/// As sugestões da base em [aqui], na ordem: teoria, do mais jogado para o
/// menos; depois os outros. O mais jogado aparece sempre: fora das primeiras
/// linhas, toma o lugar da última delas.
SugestoesDaPosicao sugestoesDaBase(
  ConsultaDaBase consulta,
  PosicaoDaMontagem aqui,
  ArvoreDoRepertorio arvore,
) {
  final lugar = consulta.lugar(aqui.chave);
  final partes = {for (final r in lugar.respostas) r.uci: r.parte};
  final maisJogado = _jogaveis(lugar, aqui, arvore).firstOrNull;
  Sugestao sugestao(LanceDaMontagem l, {required bool teoria}) => Sugestao(
    l,
    parte: partes[l.uci] ?? 0,
    ehTeoria: teoria,
    ehMaisJogado: l.uci == maisJogado?.uci,
  );

  // Todos os lances legais: a base não guarda os muito raros.
  final teoria = [
    if (_naTeoria(consulta, aqui))
      for (final l in lugar.legais)
        if (_vale(l, aqui, arvore) && consulta.lugar(l.destino).ehTeoria)
          sugestao(l, teoria: true),
  ]..sort(_porParte);
  final deTeoria = {for (final s in teoria) s.lance.uci};
  final outros = [
    for (final l in _jogaveis(lugar, aqui, arvore))
      if (!deTeoria.contains(l.uci) &&
          (partes[l.uci]! >= parteDoCandidato || l.uci == maisJogado?.uci))
        sugestao(l, teoria: false),
  ];
  bool rara(Sugestao s) => s.parte < parteDaTeoriaAVista && !s.ehMaisJogado;
  final emOrdem = [...teoria.where((s) => !rara(s)), ...outros];
  final aVista = emOrdem.take(linhasAVista).toList();
  final mais = emOrdem.skip(linhasAVista).toList();
  final escondido = mais.indexWhere((s) => s.ehMaisJogado);
  if (escondido >= 0) {
    final maisJogado = mais.removeAt(escondido);
    mais.insert(0, aVista.removeLast());
    aVista.add(maisJogado);
  }
  mais.addAll(teoria.where(rara));
  return (
    aVista: List.unmodifiable(aVista),
    mais: List.unmodifiable(mais.take(maximoDeSugestoes - aVista.length)),
  );
}

/// A 1ª de [sugestoesDaBase], sem olhar os lances que não estão na base: um de
/// teoria à vista está sempre nela.
Sugestao? primeiraSugestao(
  ConsultaDaBase consulta,
  PosicaoDaMontagem aqui,
  ArvoreDoRepertorio arvore,
) {
  final lugar = consulta.lugar(aqui.chave);
  final jogaveis = _jogaveis(lugar, aqui, arvore);
  if (jogaveis.isEmpty) return null;
  final partes = {for (final r in lugar.respostas) r.uci: r.parte};
  final teoria = !_naTeoria(consulta, aqui)
      ? null
      : jogaveis
            .takeWhile(
              (l) =>
                  partes[l.uci]! >= parteDaTeoriaAVista ||
                  l.uci == jogaveis.first.uci,
            )
            .where((l) => consulta.lugar(l.destino).ehTeoria)
            .firstOrNull;
  final lance = teoria ?? jogaveis.first;
  return Sugestao(
    lance,
    parte: partes[lance.uci]!,
    ehTeoria: teoria != null,
    ehMaisJogado: lance.uci == jogaveis.first.uci,
  );
}

int _porParte(Sugestao a, Sugestao b) {
  final parte = b.parte.compareTo(a.parte);
  return parte != 0 ? parte : a.lance.uci.compareTo(b.lance.uci);
}

/// A linha até aqui é toda de teoria. Depois que alguém sai dela, nenhum lance
/// leva o livrinho.
bool _naTeoria(ConsultaDaBase consulta, PosicaoDaMontagem aqui) =>
    aqui.chaves.every((c) => consulta.lugar(c).ehTeoria);

/// Não volta a uma posição do caminho nem repete uma da árvore.
bool _vale(
  LanceDaMontagem l,
  PosicaoDaMontagem aqui,
  ArvoreDoRepertorio arvore,
) =>
    !aqui.passouPor(l.destino) &&
    (arvore.lanceGuardado(l.origem, l.uci) != null ||
        !arvore.fechaCirculo(l.origem, l.destino));

List<LanceDaMontagem> _jogaveis(
  LugarNaBase lugar,
  PosicaoDaMontagem aqui,
  ArvoreDoRepertorio arvore,
) => [
  for (final r in lugar.respostas)
    if (lugar.lance(r.uci) case final l? when _vale(l, aqui, arvore)) l,
];

/// Um lance que está na tela sem ser sugestão da base: o jogado no tabuleiro ou
/// o melhor do Stockfish.
Sugestao sugestaoDoLance(
  ConsultaDaBase consulta,
  PosicaoDaMontagem aqui,
  ArvoreDoRepertorio arvore,
  LanceDaMontagem lance,
) {
  final lugar = consulta.lugar(aqui.chave);
  return Sugestao(
    lance,
    parte:
        lugar.respostas
            .where((r) => r.uci == lance.uci)
            .map((r) => r.parte)
            .firstOrNull ??
        0,
    ehTeoria:
        _naTeoria(consulta, aqui) && consulta.lugar(lance.destino).ehTeoria,
    ehMaisJogado: _jogaveis(lugar, aqui, arvore).firstOrNull?.uci == lance.uci,
  );
}

/// Com os lances já [guardados] na posição entre as linhas à vista, no fim, se
/// ainda não estão ali.
SugestoesDaPosicao comOsGuardados(
  SugestoesDaPosicao daBase,
  List<Sugestao> guardados,
) {
  bool tem(List<Sugestao> lista, Sugestao s) =>
      lista.any((l) => l.lance.uci == s.lance.uci);
  return (
    aVista: List.unmodifiable([
      ...daBase.aVista,
      for (final s in guardados)
        if (!tem(daBase.aVista, s)) s,
    ]),
    mais: List.unmodifiable([
      for (final s in daBase.mais)
        if (!tem(guardados, s)) s,
    ]),
  );
}

/// O que o Stockfish disse de um lance: a [avaliacao] de depois dele, nula se a
/// posição não vai ao motor, e a gravidade da perda, nula se ela é pequena.
typedef LanceConferido = ({Avaliacao? avaliacao, Gravidade? gravidade});

/// A lista com o que já foi [conferidos]: quem perde 5 pontos ou mais sai, se
/// não está entre os [guardados] (os UCI). O
/// [melhor] do Stockfish leva o chip; se não está à vista, entra por último. As
/// linhas não mudam de lugar.
SugestoesDaPosicao comOStockfish(
  SugestoesDaPosicao daBase,
  Map<String, LanceConferido> conferidos, {
  required Sugestao? melhor,
  Set<String> guardados = const {},
}) {
  final uci = melhor?.lance.uci;
  List<Sugestao> ficam(List<Sugestao> lista) => [
    for (final s in lista)
      if (s.lance.uci == uci)
        s.daMaquina
      else if (conferidos[s.lance.uci]?.gravidade == null ||
          guardados.contains(s.lance.uci))
        s,
  ];
  final aVista = ficam(daBase.aVista);
  final mais = ficam(daBase.mais)..removeWhere((s) => s.lance.uci == uci);
  if (melhor != null && !aVista.any((s) => s.ehDaMaquina)) {
    aVista.add(melhor.daMaquina);
  }
  return (aVista: List.unmodifiable(aVista), mais: List.unmodifiable(mais));
}
