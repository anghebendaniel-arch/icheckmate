/// Os lances que a montagem sugere numa posição (R09b): os de teoria e os mais
/// jogados na faixa, e o que o Stockfish muda na lista.
library;

import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'consulta_da_base.dart';
import 'montagem_do_repertorio.dart';
import 'ordem_das_sugestoes.dart';
import 'regua_da_perda.dart';
import 'saida_do_motor.dart';

/// Fora da teoria, o lance entra com esta parte das partidas ou mais.
const parteDoCandidato = 0.05;

/// Teoria jogada menos que isto fica só no "Mais N".
const parteDaTeoriaAVista = 0.01;

/// As linhas da base à vista (a 4ª é a do Stockfish, ver [linhasNaTela]) e as
/// sugestões ao todo.
const linhasDaBase = 3;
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

  /// O mais jogado na faixa da pessoa: a etiqueta.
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

/// As primeiras linhas da base e as outras.
typedef SugestoesDaPosicao = ({List<Sugestao> aVista, List<Sugestao> mais});

/// As linhas da tela e as que abrem com o "Mais N". [sugeridas]: quantas das
/// linhas entram na ordem (R14c); as outras são guardadas que não estão entre
/// elas. [reserva]: antes de qual
/// das linhas fica o lugar da 4ª, enquanto o melhor do Stockfish não se sabe.
typedef LinhasNaTela = ({
  List<Sugestao> aVista,
  int sugeridas,
  int? reserva,
  List<Sugestao> mais,
});

/// O melhor do Stockfish. Sem [sabido], ainda não chegou; sabido e com [lance]
/// nulo, não há: o motor falhou, ou o lance dele não serve.
typedef MelhorDoStockfish = ({bool sabido, Sugestao? lance});

const MelhorDoStockfish melhorPorSaber = (sabido: false, lance: null);
const MelhorDoStockfish semMelhor = (sabido: true, lance: null);

/// As sugestões da base em [aqui], na ordem: teoria, da que dura mais para a que
/// dura menos e, no empate ou sem [duracao], da mais jogada para a menos; depois
/// os outros. O mais jogado aparece sempre: fora das primeiras linhas, toma o
/// lugar da última delas. No Livro (R17), esse é o dos mestres, e a etiqueta
/// continua a da faixa. Sem [comEtiqueta], ninguém a leva: só a ordem interessa.
SugestoesDaPosicao sugestoesDaBase(
  ConsultaDaBase consulta,
  PosicaoDaMontagem aqui,
  ArvoreDoRepertorio arvore, {
  DuracaoDoLance? duracao,
  bool comEtiqueta = true,
}) {
  final lugar = consulta.lugar(aqui.chave);
  final partes = {for (final r in lugar.respostas) r.uci: r.parte};
  final maisJogado = _jogaveis(lugar, aqui, arvore).firstOrNull;
  final etiqueta = comEtiqueta ? _etiqueta(consulta, aqui, arvore) : null;
  Sugestao sugestao(LanceDaMontagem l, {required bool teoria}) => Sugestao(
    l,
    parte: partes[l.uci] ?? 0,
    ehTeoria: teoria,
    ehMaisJogado: l.uci == etiqueta,
  );
  bool ehOMaisJogado(Sugestao s) => s.lance.uci == maisJogado?.uci;

  // Todos os lances legais: a base não guarda os muito raros.
  final teoria = [
    if (naTeoria(consulta, aqui))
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
  bool rara(Sugestao s) => s.parte < parteDaTeoriaAVista && !ehOMaisJogado(s);
  final comum = teoria.where((s) => !rara(s)).toList();
  if (duracao != null) {
    final dura = {
      for (final s in comum) s.lance.uci: emMeiosLances(duracao(s.lance)),
    };
    comum.sort((a, b) {
      final ordem = dura[b.lance.uci]!.compareTo(dura[a.lance.uci]!);
      return ordem != 0 ? ordem : _porParte(a, b);
    });
  }
  final emOrdem = [...comum, ...outros];
  final aVista = emOrdem.take(linhasDaBase).toList();
  final mais = emOrdem.skip(linhasDaBase).toList();
  final escondido = mais.indexWhere(ehOMaisJogado);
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

/// O lance que a conta dos níveis e a das que faltam seguem: o de teoria à vista
/// mais jogado; sem nenhum, o mais jogado. Pode não ser a 1ª da tela, que olha a
/// duração (R14c). Só lê os lances que estão na base: um de teoria à vista está
/// sempre nela.
Sugestao? primeiraSugestao(
  ConsultaDaBase consulta,
  PosicaoDaMontagem aqui,
  ArvoreDoRepertorio arvore,
) {
  final lugar = consulta.lugar(aqui.chave);
  final jogaveis = _jogaveis(lugar, aqui, arvore);
  if (jogaveis.isEmpty) return null;
  final partes = {for (final r in lugar.respostas) r.uci: r.parte};
  final teoria = !naTeoria(consulta, aqui)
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

/// O lance que leva a etiqueta "Mais jogado" em [aqui]: no Livro, só com
/// partidas bastantes na faixa.
String? _etiqueta(
  ConsultaDaBase consulta,
  PosicaoDaMontagem aqui,
  ArvoreDoRepertorio arvore,
) {
  final daFaixa = consulta.daEtiqueta;
  final lugar = daFaixa.lugar(aqui.chave);
  if (!identical(daFaixa, consulta) && lugar.partidas < partidasParaSeguir) {
    return null;
  }
  return _jogaveis(lugar, aqui, arvore).firstOrNull?.uci;
}

int _porParte(Sugestao a, Sugestao b) {
  final parte = b.parte.compareTo(a.parte);
  return parte != 0 ? parte : a.lance.uci.compareTo(b.lance.uci);
}

/// A linha até aqui é toda de teoria. Depois que alguém sai dela, nenhum lance
/// leva o livrinho.
bool naTeoria(ConsultaDaBase consulta, PosicaoDaMontagem aqui) =>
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
        naTeoria(consulta, aqui) && consulta.lugar(lance.destino).ehTeoria,
    ehMaisJogado: _etiqueta(consulta, aqui, arvore) == lance.uci,
  );
}

/// O que o Stockfish disse de um lance: a [avaliacao] de depois dele, nula se a
/// posição não vai ao motor, e a gravidade da perda, nula se ela é pequena.
typedef LanceConferido = ({Avaliacao? avaliacao, Gravidade? gravidade});

/// As linhas da tela, com o que já foi [conferidos] (pelo UCI): quem perde 5
/// pontos ou mais sai, se não está entre os [guardados], e a próxima sobe para o
/// fim das 3 da base. A 4ª é a do [melhor] do Stockfish; se ele já está entre as
/// 3, leva a etiqueta ali, e a 4ª é a próxima. Os guardados ficam sempre à
/// vista, depois da 4ª.
LinhasNaTela linhasNaTela(
  SugestoesDaPosicao daBase,
  Map<String, LanceConferido> conferidos, {
  required MelhorDoStockfish melhor,
  List<Sugestao> guardados = const [],
}) {
  final daMaquina = melhor.lance?.daMaquina;
  bool tem(Iterable<Sugestao> lista, Sugestao s) =>
      lista.any((l) => l.lance.uci == s.lance.uci);
  final ficam = [
    for (final s in [...daBase.aVista, ...daBase.mais])
      if (s.lance.uci == daMaquina?.lance.uci)
        daMaquina!
      else if (conferidos[s.lance.uci]?.gravidade == null || tem(guardados, s))
        s,
  ];
  final aVista = ficam.take(linhasDaBase).toList();
  final reserva = melhor.sabido ? null : aVista.length;
  final quarta = daMaquina == null || tem(aVista, daMaquina)
      ? ficam.skip(linhasDaBase).firstOrNull
      : daMaquina;
  if (melhor.sabido && quarta != null) aVista.add(quarta);
  final sugeridas = aVista.length;
  for (final s in guardados) {
    if (!tem(aVista, s)) {
      aVista.add(s.lance.uci == daMaquina?.lance.uci ? daMaquina! : s);
    }
  }
  // A reservada conta como uma linha.
  final cabem = maximoDeSugestoes - aVista.length - (reserva == null ? 0 : 1);
  return (
    aVista: List.unmodifiable(aVista),
    sugeridas: sugeridas,
    reserva: reserva,
    mais: List.unmodifiable(
      ficam.where((s) => !tem(aVista, s)).take(cabem < 0 ? 0 : cabem),
    ),
  );
}
