/// Por onde "Montar com ajuda" (R09b) e os níveis de Aprender (R14) andam: a
/// árvore gravada, com as respostas do adversário que a base tem na faixa.
library;

import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'consulta_da_base.dart';
import 'plano.dart' show vezDaCor;
import 'repertorio.dart';

/// Um lance e a posição de onde ele sai.
typedef LanceDeOnde = ({String origem, String uci});

/// Uma posição a que a montagem chega, pelo caminho de maior chance.
class PosicaoDaMontagem {
  PosicaoDaMontagem(this.chave, this.chance, this.anterior, this.lance);

  final String chave;

  /// De 0 a 1, contada da posição de partida.
  final double chance;
  final PosicaoDaMontagem? anterior;

  /// O lance que trouxe até aqui; nulo na inicial.
  final LanceDaMontagem? lance;

  /// Os lances da inicial até aqui.
  late final List<LanceDaMontagem> caminho = List.unmodifiable([
    ...?anterior?.caminho,
    ?lance,
  ]);

  /// As posições da inicial até aqui, ela mesma no fim.
  late final List<String> chaves = List.unmodifiable([
    ...?anterior?.chaves,
    chave,
  ]);

  bool passouPor(String chave) {
    for (PosicaoDaMontagem? p = this; p != null; p = p.anterior) {
      if (p.chave == chave) return true;
    }
    return false;
  }
}

/// O caminho da montagem por uma árvore, até um corte.
class PercursoDaMontagem {
  PercursoDaMontagem._();

  final Map<String, PosicaoDaMontagem> _posicoes = {};
  final Map<String, List<String>> _seguintes = {};

  /// As posições da pessoa sem lance, da maior chance para a menor.
  final List<PosicaoDaMontagem> perguntas = [];

  /// Respostas do adversário ainda não guardadas, que saem de uma posição
  /// guardada e caem numa que já tem lance da pessoa: nunca virariam pergunta.
  final List<LanceDaMontagem> transposicoes = [];

  /// Todas, da maior chance para a menor.
  Iterable<PosicaoDaMontagem> get posicoes => _posicoes.values;

  /// A posição, se o percurso passa por ela.
  PosicaoDaMontagem? posicao(String chave) => _posicoes[chave];

  /// A de maior chance entre as que vêm depois da posição [depoisDe]; sem
  /// nenhuma ali, a de maior chance entre todas. Sem as [puladas] e, com [so],
  /// só entre essas.
  PosicaoDaMontagem? proxima({
    String? depoisDe,
    Set<String> puladas = const {},
    Set<String>? so,
  }) {
    final faltam = perguntas.where(
      (p) => !puladas.contains(p.chave) && (so?.contains(p.chave) ?? true),
    );
    if (depoisDe != null) {
      final depois = <String>{};
      final fila = [depoisDe];
      while (fila.isNotEmpty) {
        final chave = fila.removeLast();
        if (depois.add(chave)) fila.addAll(_seguintes[chave] ?? const []);
      }
      if (faltam.where((p) => depois.contains(p.chave)).firstOrNull
          case final perto?) {
        return perto;
      }
    }
    return faltam.firstOrNull;
  }
}

/// O lance por onde seguir numa pergunta; nulo para ali.
typedef ResponderPergunta = LanceDaMontagem? Function(PosicaoDaMontagem);

/// Da maior chance para a menor, cada posição uma vez, pelo primeiro caminho que
/// chega, enquanto a chance alcança o [corte]. Na vez da pessoa, segue por todos
/// os lances guardados; sem nenhum, a posição é uma pergunta, e [responder] pode
/// seguir por um lance. Os lances de [tambem] valem mesmo abaixo do corte (R14b).
/// Uma posição por [passo]: quem não pode travar a tela para
/// no meio e continua depois (R14).
class AndarDaMontagem {
  AndarDaMontagem({
    required this.consulta,
    required this.cor,
    required PosicaoDaMontagem comeco,
    required this.arvore,
    required this.corte,
    this.responder,
    this.tambem = const {},
  }) : _fila = [comeco];

  final ConsultaDaBase consulta;
  final CorDoRepertorio cor;
  final ArvoreDoRepertorio arvore;
  final double corte;
  final ResponderPergunta? responder;
  final Set<LanceDeOnde> tambem;
  final List<PosicaoDaMontagem> _fila;

  final PercursoDaMontagem percurso = PercursoDaMontagem._();

  PercursoDaMontagem ateOFim() {
    while (passo()) {}
    return percurso;
  }

  /// Falso: acabou.
  bool passo() {
    if (_fila.isEmpty) return false;
    final atual = _fila.removeAt(_aMaisProvavel);
    if (!percurso._posicoes.containsKey(atual.chave)) _passarPor(atual);
    return true;
  }

  /// A pergunta em que o próximo passo chama [responder]; nula se não é o caso.
  PosicaoDaMontagem? get perguntaSeguinte {
    if (_fila.isEmpty) return null;
    final seguinte = _fila[_aMaisProvavel];
    return !percurso._posicoes.containsKey(seguinte.chave) &&
            vezDaCor(seguinte.chave, cor) &&
            arvore.guardadosEm(seguinte.chave).isEmpty &&
            consulta.segue(seguinte.chave)
        ? seguinte
        : null;
  }

  void _passarPor(PosicaoDaMontagem atual) {
    percurso._posicoes[atual.chave] = atual;
    final lugar = consulta.lugar(atual.chave);
    if (!consulta.segue(atual.chave)) return;

    void seguir(LanceDaMontagem lance, double chance) {
      (percurso._seguintes[atual.chave] ??= []).add(lance.destino);
      _fila.add(PosicaoDaMontagem(lance.destino, chance, atual, lance));
    }

    if (vezDaCor(atual.chave, cor)) {
      final guardados = arvore.guardadosEm(atual.chave);
      if (guardados.isEmpty) {
        percurso.perguntas.add(atual);
        if (responder?.call(atual) case final lance?) {
          seguir(lance, atual.chance);
        }
      }
      for (final l in guardados) {
        final lance = lugar.lance(l.uci);
        if (lance != null &&
            consulta.andaPor(lance) &&
            !atual.passouPor(lance.destino)) {
          seguir(lance, atual.chance);
        }
      }
      return;
    }
    final guardada = arvore.posicaoDaChaveGuardada(atual.chave) != null;
    for (final resposta in lugar.respostas) {
      final chance = atual.chance * resposta.parte;
      if (chance < corte &&
          !tambem.contains((origem: atual.chave, uci: resposta.uci))) {
        if (tambem.isEmpty) break;
        continue;
      }
      final lance = lugar.lance(resposta.uci);
      if (lance == null || atual.passouPor(lance.destino)) continue;
      if (arvore.lanceGuardado(atual.chave, lance.uci) == null) {
        // Também por uma posição do caminho que ainda não está gravada.
        if (arvore.levaAAlguma(lance.destino, atual.chaves)) continue;
        if (guardada && arvore.guardadosEm(lance.destino).isNotEmpty) {
          percurso.transposicoes.add(lance);
        }
      }
      seguir(lance, chance);
    }
  }

  /// Empate na chance: a ordem do UCI e, depois, a de chegada.
  int get _aMaisProvavel {
    var melhor = 0;
    for (var i = 1; i < _fila.length; i++) {
      final porChance = _fila[i].chance.compareTo(_fila[melhor].chance);
      if (porChance > 0 ||
          porChance == 0 &&
              _fila[i].lance!.uci.compareTo(_fila[melhor].lance!.uci) < 0) {
        melhor = i;
      }
    }
    return melhor;
  }
}
