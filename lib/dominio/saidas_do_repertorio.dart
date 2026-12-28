/// Onde cada partida online saiu do repertório (C03). Só dados: atravessa de um
/// isolate para outro.
library;

import 'package:dartchess/dartchess.dart';

import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'caminhos_sem_espera.dart';
import 'consulta_da_base.dart';
import 'demoras_no_repertorio.dart';
import 'grupos_das_saidas.dart';
import 'partida_online.dart';
import 'plano.dart' show vezDaCor;
import 'repertorio.dart';

/// Até onde a comparação olha cada partida.
const meiosLancesComparados = 60;

typedef RepertorioComArvore = ({
  Repertorio repertorio,
  ArvoreDoRepertorio arvore,
});

/// As [partidas], da mais nova para a mais velha, e os [repertorios] fora da
/// lixeira.
typedef PedidoDaComparacao = ({
  List<PartidaOnline> partidas,
  List<RepertorioComArvore> repertorios,
});

enum QuemSaiu {
  voce,

  /// O repertório não tem resposta ao lance dele.
  adversario,

  /// A linha acabou num lance da pessoa, ou a partida acabou dentro dela.
  ninguem,
}

/// Uma partida que passou por um repertório, comparada com ele.
class SaidaDaPartida {
  const SaidaDaPartida({
    required this.partida,
    required this.repertorioId,
    required this.quem,
    this.lance,
    this.linha = const [],
    this.linhaJogada = false,
    this.resposta,
  });

  final PartidaOnline partida;
  final int repertorioId;
  final QuemSaiu quem;

  /// O que saiu do repertório: o da pessoa ou o do adversário, também se ele
  /// está guardado sem resposta. Nulo com [QuemSaiu.ninguem].
  final LanceDaMontagem? lance;

  /// Da posição inicial até a da saída; na do adversário, com o lance dele.
  final List<LanceDaMontagem> linha;

  /// A [linha] é a da partida. Falso: ela chegou ali por lances que não estão no
  /// repertório, e a linha é a mais curta dele.
  final bool linhaJogada;

  /// O que a pessoa jogou depois do lance do adversário, em SAN.
  final String? resposta;
}

class ComparacaoDasPartidas {
  const ComparacaoDasPartidas({required this.saidas, required this.demoras});

  /// Uma por partida que passou por um repertório, da mais nova à mais velha.
  final List<SaidaDaPartida> saidas;

  /// Onde a pessoa acertou, mas demorou.
  final List<Demorou> demoras;

  int quantas(QuemSaiu quem) => saidas.where((s) => s.quem == quem).length;
}

/// Roda fora da linha da tela.
ComparacaoDasPartidas compararPartidas(PedidoDaComparacao pedido) {
  final repertorios = [
    for (final r in pedido.repertorios)
      if (r.arvore.raiz != null) _Candidato(r.repertorio, r.arvore),
  ];
  final saidas = <SaidaDaPartida>[];
  final acertos = <LanceNoRepertorio>[];
  for (final p in pedido.partidas) {
    final daCor = repertorios.where((r) => r.repertorio.cor == p.cor);
    if (daCor.isEmpty) continue;
    final jogada = _PartidaNaArvore(p);
    _Passagem? melhor;
    for (final r in daCor) {
      final esta = _Passagem.de(jogada, r);
      if (esta != null && (melhor == null || esta.antesDe(melhor))) {
        melhor = esta;
      }
    }
    if (melhor == null) continue;
    saidas.add(melhor.saida());
    acertos.addAll(melhor.acertos());
  }
  return ComparacaoDasPartidas(saidas: saidas, demoras: demorasDe(acertos));
}

class _Candidato {
  _Candidato(this.repertorio, this.arvore)
    : caminhos = CaminhosSemEspera(arvore),
      posicoes = arvore.totalDePosicoes;

  final Repertorio repertorio;
  final ArvoreDoRepertorio arvore;
  final CaminhosSemEspera caminhos;
  final int posicoes;
}

/// Os lances da partida na forma da árvore: um a mais que os comparados, para a
/// resposta da pessoa.
class _PartidaNaArvore {
  _PartidaNaArvore(this.partida) {
    Position posicao = Chess.initial;
    var chave = chaveInicial;
    for (final san in partida.sans.take(meiosLancesComparados + 1)) {
      final jogado = normalizarLance(posicao, posicao.parseSan(san)!)!;
      lances.add((
        origem: chave,
        uci: jogado.uci,
        san: jogado.san,
        destino: jogado.chaveDeDestino,
      ));
      posicao = jogado.destino;
      chave = jogado.chaveDeDestino;
    }
  }

  final PartidaOnline partida;
  final List<LanceDaMontagem> lances = [];

  /// Quantos meios-lances se comparam.
  late final int comparados = lances.length > meiosLancesComparados
      ? meiosLancesComparados
      : lances.length;

  /// A posição depois de [i] meios-lances.
  String chave(int i) => i == 0 ? chaveInicial : lances[i - 1].destino;
}

/// Uma partida que passou por um repertório.
class _Passagem {
  _Passagem._(this._partida, this._candidato, this._acertos, this._ultima);

  /// Nula se nenhum lance da pessoa está guardado na posição em que ela o jogou.
  static _Passagem? de(_PartidaNaArvore partida, _Candidato candidato) {
    final cor = candidato.repertorio.cor;
    final acertos = <int>[];
    var ultima = 0;
    for (var i = 0; i <= partida.comparados; i++) {
      final chave = partida.chave(i);
      if (!candidato.caminhos.alcanca(chave)) continue;
      ultima = i;
      if (i < partida.comparados &&
          vezDaCor(chave, cor) &&
          candidato.arvore.lanceGuardado(chave, partida.lances[i].uci) !=
              null) {
        acertos.add(i);
      }
    }
    return acertos.isEmpty
        ? null
        : _Passagem._(partida, candidato, acertos, ultima);
  }

  final _PartidaNaArvore _partida;
  final _Candidato _candidato;

  /// Os índices dos lances da pessoa que estavam guardados.
  final List<int> _acertos;

  /// Quantos meios-lances até a última posição da partida que está na árvore.
  final int _ultima;

  /// Quantos lances do começo da partida estão na árvore, um depois do outro.
  late final int _inteiros = guardadosDaLinha(
    _candidato.arvore,
    _partida.lances,
  ).length;

  /// Vai mais longe; empate, tem mais posições; depois, é mais antigo.
  bool antesDe(_Passagem outra) {
    final (a, b) = (_candidato, outra._candidato);
    if (_ultima != outra._ultima) return _ultima > outra._ultima;
    if (a.posicoes != b.posicoes) return a.posicoes > b.posicoes;
    final porData = a.repertorio.criadoEm.compareTo(b.repertorio.criadoEm);
    return porData != 0 ? porData < 0 : a.repertorio.id < b.repertorio.id;
  }

  SaidaDaPartida saida() {
    final chave = _partida.chave(_ultima);
    final guardados = _candidato.arvore.guardadosEm(chave);
    final daPessoa = vezDaCor(chave, _candidato.repertorio.cor);
    if (_ultima == _partida.comparados || !daPessoa && guardados.isEmpty) {
      return SaidaDaPartida(
        partida: _partida.partida,
        repertorioId: _candidato.repertorio.id,
        quem: QuemSaiu.ninguem,
      );
    }
    if (daPessoa && guardados.isNotEmpty) {
      return SaidaDaPartida(
        partida: _partida.partida,
        repertorioId: _candidato.repertorio.id,
        quem: QuemSaiu.voce,
        lance: _partida.lances[_ultima],
        linha: _linhaAte(_ultima),
        linhaJogada: _inteiros >= _ultima,
      );
    }
    // O lance dele não está guardado, ou está e é o fim da linha.
    final dele = daPessoa ? _ultima - 1 : _ultima;
    final antesDele = _candidato.caminhos.alcanca(_partida.chave(dele));
    return SaidaDaPartida(
      partida: _partida.partida,
      repertorioId: _candidato.repertorio.id,
      quem: QuemSaiu.adversario,
      lance: _partida.lances[dele],
      // Sem a posição de antes na árvore, a de depois se alcança por outro
      // lance: só acontece no fim da linha.
      linha: antesDele
          ? [..._linhaAte(dele), _partida.lances[dele]]
          : _linhaAte(dele + 1),
      linhaJogada: _inteiros >= dele,
      resposta: _partida.lances.elementAtOrNull(dele + 1)?.san,
    );
  }

  /// Até a posição depois de [n] meios-lances, que está na árvore: a da partida,
  /// se está inteira nela; senão, a mais curta.
  List<LanceDaMontagem> _linhaAte(int n) => _inteiros >= n
      ? _partida.lances.sublist(0, n)
      : _candidato.caminhos.ate(_partida.chave(n))!;

  Iterable<LanceNoRepertorio> acertos() sync* {
    final vistas = <String>{};
    for (final i in _acertos) {
      final lance = _partida.lances[i];
      if (!vistas.add(lance.origem)) continue;
      yield LanceNoRepertorio(
        partida: _partida.partida,
        repertorioId: _candidato.repertorio.id,
        indice: i,
        lance: lance,
        linha: _linhaAte(i),
        linhaJogada: _inteiros >= i,
      );
    }
  }
}
