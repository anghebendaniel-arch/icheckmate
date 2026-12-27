/// O que a montagem com ajuda pergunta, em que ordem e quanto falta (R09b).
/// Tudo sai da árvore gravada, da base, da faixa e da etapa: nada da montagem
/// é guardado.
library;

import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'consulta_da_base.dart';
import 'linha_do_estudo.dart' show lanceNumerado, textoDaFicha;
import 'plano.dart' show vezDaCor;
import 'repertorio.dart';
import 'sugestoes_da_montagem.dart';

/// Do mais comum ao mais raro: entram as respostas do adversário que aparecem
/// em 1 de cada [umaEmCada] partidas ou mais.
enum EtapaDaMontagem {
  primeira(20),
  segunda(50),
  terceira(100);

  const EtapaDaMontagem(this.umaEmCada);

  final int umaEmCada;
  double get corte => 1 / umaEmCada;

  /// 1, 2 ou 3, como a tela diz.
  int get numero => index + 1;
  EtapaDaMontagem? get proxima => values.elementAtOrNull(index + 1);
}

/// Com menos partidas que isto na faixa, a posição encerra o ramo.
const partidasParaSeguir = 20;

/// Uma posição a que a montagem chega, pelo caminho de maior chance.
class PosicaoDaMontagem {
  PosicaoDaMontagem._(this.chave, this.chance, this.anterior, this.lance);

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

/// O que guardar um lance grava, na ordem, e a árvore de depois.
typedef PlanoDeGuardar = ({
  List<LanceDaMontagem> lances,
  ArvoreDoRepertorio depois,
});

/// O que falta responder num repertório (R09c). [perguntas]: as da [etapa], a
/// primeira que tem alguma, da maior chance para a menor, até [perguntasAVista].
/// [lances]: quantos a pessoa ainda guarda até o fim dela. Há [outras] na etapa
/// ou nas [seguintes], só as que trazem algo.
typedef OQueFalta = ({
  EtapaDaMontagem etapa,
  int lances,
  List<PosicaoDaMontagem> perguntas,
  bool outras,
  List<EtapaDaMontagem> seguintes,
});

const perguntasAVista = 5;

/// O caminho da montagem por uma árvore, numa etapa.
class PercursoDaMontagem {
  PercursoDaMontagem._();

  final Map<String, PosicaoDaMontagem> _posicoes = {};
  final Map<String, List<String>> _seguintes = {};

  /// As posições da pessoa sem lance, da maior chance para a menor.
  final List<PosicaoDaMontagem> perguntas = [];

  /// Respostas do adversário ainda não guardadas, que saem de uma posição
  /// guardada e caem numa que já tem lance da pessoa: nunca virariam pergunta.
  final List<LanceDaMontagem> transposicoes = [];

  /// A posição, se o percurso passa por ela.
  PosicaoDaMontagem? posicao(String chave) => _posicoes[chave];

  /// A de maior chance entre as que vêm depois da posição [depoisDe]; sem
  /// nenhuma ali, a de maior chance entre todas. Sem as [puladas].
  PosicaoDaMontagem? proxima({
    String? depoisDe,
    Set<String> puladas = const {},
  }) {
    final faltam = perguntas.where((p) => !puladas.contains(p.chave));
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

class MontagemDoRepertorio {
  MontagemDoRepertorio({
    required this.consulta,
    required Iterable<LanceDaMontagem> linha,
    required this.cor,
    ArvoreDoRepertorio? antes,
  }) : _antigos = {...?antes?.lances.map((l) => l.id)},
       comeco = linha.fold(
         PosicaoDaMontagem._(chaveInicial, 1, null, null),
         (antes, l) => PosicaoDaMontagem._(l.destino, 1, antes, l),
       );

  final ConsultaDaBase consulta;
  final CorDoRepertorio cor;

  /// Os lances que o repertório já tinha ao abrir (R09c): não são da montagem.
  final Set<int> _antigos;

  /// A posição de onde a montagem parte.
  final PosicaoDaMontagem comeco;

  /// A base não tem o que sugerir a partir daqui.
  bool get semPartidas {
    final lugar = consulta.lugar(comeco.chave);
    return lugar.partidas < partidasParaSeguir || lugar.acabou;
  }

  /// A 1ª etapa com alguma pergunta; nula se nenhuma das três tem.
  EtapaDaMontagem? primeiraEtapa(ArvoreDoRepertorio arvore) => EtapaDaMontagem
      .values
      .where((e) => percorrer(arvore, e).perguntas.isNotEmpty)
      .firstOrNull;

  /// O lance que leva à pergunta: "2. Bf4" ou, depois de outro lance da pessoa,
  /// "2… g6 3. Nc3". Nulo na própria posição de partida.
  String? rotuloDa(PosicaoDaMontagem pergunta) {
    final caminho = pergunta.caminho;
    final partida = comeco.caminho.length;
    final fim = caminho.length - 1;
    if (fim < partida) return null;
    if (fim == partida) return lanceNumerado(fim, caminho[fim].san);
    return '${lanceNumerado(fim - 1, caminho[fim - 1].san)} '
        '${textoDaFicha(fim, caminho[fim].san)}';
  }

  /// Nulo se as três etapas estão completas.
  OQueFalta? oQueFalta(ArvoreDoRepertorio arvore) {
    final etapa = primeiraEtapa(arvore);
    if (etapa == null) return null;
    final perguntas = percorrer(arvore, etapa).perguntas;
    final lances = faltam(arvore, etapa);
    final seguintes = <EtapaDaMontagem>[];
    var antes = lances;
    for (var e = etapa.proxima; e != null; e = e.proxima) {
      final ate = faltam(arvore, e);
      if (ate > antes) seguintes.add(e);
      antes = ate;
    }
    return (
      etapa: etapa,
      lances: lances,
      perguntas: List.unmodifiable(perguntas.take(perguntasAVista)),
      outras: perguntas.length > perguntasAVista || seguintes.isNotEmpty,
      seguintes: List.unmodifiable(seguintes),
    );
  }

  PercursoDaMontagem percorrer(
    ArvoreDoRepertorio arvore,
    EtapaDaMontagem etapa,
  ) => _andar(arvore, etapa);

  /// Quantos lances a pessoa ainda guarda até o fim da [etapa], se aceitar
  /// sempre a 1ª sugestão. As [puladas] não contam.
  int faltam(
    ArvoreDoRepertorio arvore,
    EtapaDaMontagem etapa, {
    Set<String> puladas = const {},
  }) {
    var quantas = 0;
    _andar(
      arvore,
      etapa,
      responder: (pergunta) {
        if (puladas.contains(pergunta.chave)) return null;
        quantas++;
        return primeiraSugestao(consulta, pergunta, arvore)?.lance;
      },
    );
    return quantas;
  }

  /// Quantos lances da pessoa a montagem guardou: sem os que o repertório já
  /// tinha nem os da linha de partida.
  int guardados(ArvoreDoRepertorio arvore) => arvore.lances
      .where(
        (l) =>
            !_antigos.contains(l.id) &&
            _daPessoa(arvore, l) &&
            !_daPartida(arvore, l),
      )
      .length;

  bool _daPessoa(ArvoreDoRepertorio arvore, LanceDaArvore l) =>
      arvore.ehDaCor(l, cor);

  bool _daPartida(ArvoreDoRepertorio arvore, LanceDaArvore l) {
    final origem = arvore.posicaoPorId(l.dePosicaoId)!.chave;
    return comeco.caminho.any((a) => a.origem == origem && a.uci == l.uci);
  }

  /// Guardar [novo] em [pergunta]: os lances que faltam no caminho, ele e as
  /// transposições que ele fecha.
  PlanoDeGuardar planejar(
    ArvoreDoRepertorio arvore,
    EtapaDaMontagem etapa,
    PosicaoDaMontagem pergunta,
    LanceDaMontagem novo,
  ) {
    final lances = [
      for (final l in [...pergunta.caminho, novo])
        if (arvore.lanceGuardado(l.origem, l.uci) == null) l,
    ];
    var depois = arvore.comLances(lances);
    for (final l in percorrer(depois, etapa).transposicoes) {
      // Uma transposição guardada pode fechar o círculo de outra.
      if (depois.fechaCirculo(l.origem, l.destino)) continue;
      depois = depois.comLances([l]);
      lances.add(l);
    }
    return (lances: List.unmodifiable(lances), depois: depois);
  }

  /// Quantos lances da pessoa saem junto com [antigo] numa troca, sem contar
  /// ele: [depois] já tem o lance novo, e o que serve aos dois fica.
  int seusDepoisDe(ArvoreDoRepertorio depois, LanceDaArvore antigo) => depois
      .planoDeApagar(antigo)
      .lanceIds
      .where(
        (id) => id != antigo.id && _daPessoa(depois, depois.lancePorId(id)!),
      )
      .length;

  /// Da maior chance para a menor, cada posição uma vez, pelo primeiro caminho
  /// que chega. Na vez da pessoa, segue por todos os lances guardados; sem
  /// nenhum, a posição é uma pergunta, e [responder] pode seguir por um lance.
  PercursoDaMontagem _andar(
    ArvoreDoRepertorio arvore,
    EtapaDaMontagem etapa, {
    LanceDaMontagem? Function(PosicaoDaMontagem)? responder,
  }) {
    final percurso = PercursoDaMontagem._();
    final fila = [comeco];
    while (fila.isNotEmpty) {
      final atual = _tirarAMaisProvavel(fila);
      if (percurso._posicoes.containsKey(atual.chave)) continue;
      percurso._posicoes[atual.chave] = atual;
      final lugar = consulta.lugar(atual.chave);
      if (lugar.partidas < partidasParaSeguir || lugar.acabou) continue;

      void seguir(LanceDaMontagem lance, double chance) {
        (percurso._seguintes[atual.chave] ??= []).add(lance.destino);
        fila.add(PosicaoDaMontagem._(lance.destino, chance, atual, lance));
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
          if (lance != null && !atual.passouPor(lance.destino)) {
            seguir(lance, atual.chance);
          }
        }
        continue;
      }
      final guardada = arvore.posicaoDaChaveGuardada(atual.chave) != null;
      for (final resposta in lugar.respostas) {
        final chance = atual.chance * resposta.parte;
        if (chance < etapa.corte) break;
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
    return percurso;
  }

  /// Empate na chance: a ordem do UCI e, depois, a de chegada.
  static PosicaoDaMontagem _tirarAMaisProvavel(List<PosicaoDaMontagem> fila) {
    var melhor = 0;
    for (var i = 1; i < fila.length; i++) {
      final porChance = fila[i].chance.compareTo(fila[melhor].chance);
      if (porChance > 0 ||
          porChance == 0 &&
              fila[i].lance!.uci.compareTo(fila[melhor].lance!.uci) < 0) {
        melhor = i;
      }
    }
    return fila.removeAt(melhor);
  }
}
