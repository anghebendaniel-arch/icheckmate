/// Planos na importação (R08b): nos arquivos do Chess Prep, a pessoa mostra um
/// plano com o rei do adversário indo e voltando (Kh1, Kg1, Kh1…). Aqui, essas
/// idas e voltas viram esperas (espera.dart), sobre a árvore já juntada pelo
/// leitor. A volta, na exportação: planos_para_o_pgn.dart.
///
/// O que nunca pode sair daqui: espera sem lance depois, espera da cor do
/// repertório ou na posição inicial, círculo e posição que não se alcança. Por
/// isso, cada espera só entra junto com o passo dela, no lugar dos dois lances
/// do arquivo; as posições refeitas são novas e diferentes entre si; e as que
/// saem só tinham a chegada que saiu.
library;

import 'package:dartchess/dartchess.dart';

import 'arvore.dart';
import 'espera.dart';
import 'leitor_de_pgn.dart';
import 'repertorio.dart';

/// O repertório lido com os planos no lugar das idas e voltas do rei.
class PgnComPlanos {
  const PgnComPlanos(
    this.lido, {
    required this.lancesDoRei,
    required this.planos,
  });

  final PgnLido lido;

  /// Quantos lances do rei saíram; nunca menos de 2.
  final int lancesDoRei;
  final int planos;
}

/// O que a leitura de um arquivo devolve: o repertório como está nele e, para
/// cada cor em que há o que trocar, ele com os planos. [falha]: a conversão não
/// deu certo; o arquivo continua importável, sem planos.
typedef ArquivoLido = ({
  PgnLido lido,
  Map<CorDoRepertorio, PgnComPlanos> comPlanos,
  (Object, StackTrace)? falha,
});

/// Lê [bytes] ([lerPgnDosBytes]) e já converte para as duas cores, num isolate
/// só. [trocar]: outra conversão, para os testes.
ArquivoLido lerPgnComPlanos(
  List<int> bytes, {
  PgnComPlanos? Function(PgnLido, CorDoRepertorio) trocar =
      trocarEsperasPorPlanos,
}) {
  final lido = lerPgnDosBytes(bytes);
  try {
    return (
      lido: lido,
      comPlanos: {
        for (final cor in CorDoRepertorio.values) cor: ?trocar(lido, cor),
      },
      falha: null,
    );
  } catch (erro, pilha) {
    // Quem chamou grava no Diagnóstico: o registro não vive no isolate.
    return (lido: lido, comPlanos: const {}, falha: (erro, pilha));
  }
}

/// [lido] com os planos de um repertório da [cor]; nulo se não há nada a
/// trocar.
PgnComPlanos? trocarEsperasPorPlanos(PgnLido lido, CorDoRepertorio cor) =>
    _Troca(lido, cor).resultado();

/// Um lance do rei e a resposta da pessoa, pelos índices em [_Troca._lances];
/// [passo] nulo: a linha acaba no lance do rei.
typedef _Par = ({int rei, int? passo});

/// A maior sequência que vira plano: do 1º par até [fim], com as posições
/// refeitas de cada passo.
typedef _Plano = ({int fim, List<_Refeito> passos});

typedef _Refeito = ({String chaveDaEspera, LanceNormalizado lance});

class _Troca {
  _Troca(this._lido, CorDoRepertorio cor)
    : _lances = [..._lido.lances],
      _adversario = cor == CorDoRepertorio.brancas ? Side.black : Side.white {
    for (final (i, l) in _lido.lances.indexed) {
      _por(i, l);
    }
  }

  final PgnLido _lido;
  final Side _adversario;

  /// Os lances do arquivo, na ordem dele; nulo onde um saiu.
  final List<LanceLido?> _lances;

  /// Os índices dos lances que saem de cada posição e quantos chegam a ela.
  final _saem = <String, List<int>>{};
  final _chegam = <String, int>{};

  void _por(int i, LanceLido lance) {
    _lances[i] = lance;
    _saem.putIfAbsent(lance.chaveDeOrigem, () => []).add(i);
    _chegam.update(lance.chaveDeDestino, (n) => n + 1, ifAbsent: () => 1);
  }

  void _tirar(int i) {
    final lance = _lances[i]!;
    _lances[i] = null;
    _saem[lance.chaveDeOrigem]!.remove(i);
    final chegam = _chegam[lance.chaveDeDestino]! - 1;
    if (chegam == 0) {
      _chegam.remove(lance.chaveDeDestino);
    } else {
      _chegam[lance.chaveDeDestino] = chegam;
    }
  }

  List<int> _saemDe(String chave) => _saem[chave] ?? const [];
  bool _existe(String chave) =>
      chave == chaveInicial || _chegam.containsKey(chave);

  PgnComPlanos? resultado() {
    var lancesDoRei = 0;
    var planos = 0;
    final vistos = <int>{};
    for (var i = 0; i < _lances.length; i++) {
      // Dentro de uma sequência só se entra por ela: o 1º lance dela no texto é
      // sempre o 1º da sequência.
      if (vistos.contains(i) || !_quieto(i)) continue;
      final pares = _sequencia(i);
      vistos.addAll([for (final p in pares) p.rei]);
      var de = 0;
      while (de < pares.length) {
        final plano = _maiorPlano(pares, de);
        if (plano == null) {
          de++;
          continue;
        }
        _trocar(pares.sublist(de, plano.fim + 1), plano.passos);
        lancesDoRei += plano.fim + 1 - de;
        planos++;
        de = plano.fim + 1;
      }
    }
    if (planos == 0) return null;
    return PgnComPlanos(
      PgnLido(
        nome: _lido.nome,
        lances: List.unmodifiable(_lances.nonNulls),
        totalDePosicoes: _chegam.length,
        // Uma posição que bifurca nunca está no meio de uma sequência.
        corSugerida: _lido.corSugerida,
        bifurcacoesDasBrancas: _lido.bifurcacoesDasBrancas,
        bifurcacoesDasPretas: _lido.bifurcacoesDasPretas,
        posicoesComMaisDeUmCaminho: _chegam.values.where((n) => n >= 2).length,
        avisos: _lido.avisos,
      ),
      lancesDoRei: lancesDoRei,
      planos: planos,
    );
  }

  /// Lance do rei do adversário sem captura, roque nem comentário, com o rei
  /// fora de xeque.
  bool _quieto(int i) {
    final lance = _lances[i];
    if (lance == null || lance.comentario != null) return false;
    if (!lance.san.startsWith('K') || lance.san.contains('x')) return false;
    final posicao = posicaoDaChave(lance.chaveDeOrigem);
    return posicao.turn == _adversario && !posicao.isCheck;
  }

  /// Os pares seguidos a partir do lance do rei [i], até onde uma posição tem
  /// outra chegada ou outro lance.
  List<_Par> _sequencia(int i) {
    final pares = <_Par>[];
    int? rei = i;
    while (rei != null) {
      final depoisDoRei = _lances[rei]!.chaveDeDestino;
      final saem = _saemDe(depoisDoRei);
      if (_chegam[depoisDoRei] != 1 || saem.length > 1) break;
      final passo = saem.firstOrNull;
      pares.add((rei: rei, passo: passo));
      if (passo == null) break;
      final depoisDoPasso = _lances[passo]!.chaveDeDestino;
      final seguintes = _saemDe(depoisDoPasso);
      rei =
          _chegam[depoisDoPasso] == 1 &&
              seguintes.length == 1 &&
              _quieto(seguintes.single)
          ? seguintes.single
          : null;
    }
    return pares;
  }

  /// O maior plano que começa no par [de]; nulo se nenhum serve.
  _Plano? _maiorPlano(List<_Par> pares, int de) {
    final inicio = _lances[pares[de].rei]!;
    // Até que par a sequência tem de ir para a posição do arquivo sair dele.
    final saiCom = <String, int>{};
    for (var j = de; j < pares.length; j++) {
      saiCom[_lances[pares[j].rei]!.chaveDeDestino] = j;
      if (pares[j].passo case final passo?) {
        final chave = _lances[passo]!.chaveDeDestino;
        final soDaqui = _saemDe(chave).isEmpty && _chegam[chave] == 1;
        saiCom[chave] = soDaqui ? j : j + 1;
      }
    }
    Square casaDe(String uci, int i) =>
        Square.fromName(uci.substring(i, i + 2));
    final casas = {casaDe(inicio.uci, 0)};
    var voltou = false;
    final passos = <_Refeito>[];
    final refeitas = {inicio.chaveDeOrigem};
    var chave = inicio.chaveDeOrigem;
    var minimo = de;
    _Plano? maior;

    /// A posição refeita pode entrar na árvore, com a sequência indo pelo menos
    /// até o novo [minimo].
    bool entra(String refeita) {
      if (!refeitas.add(refeita)) return false;
      if (!_existe(refeita)) return true;
      final sai = saiCom[refeita];
      if (sai == null) return false;
      if (sai > minimo) minimo = sai;
      return true;
    }

    for (var j = de; j < pares.length; j++) {
      final (:rei, :passo) = pares[j];
      if (!casas.add(casaDe(_lances[rei]!.uci, 2))) voltou = true;
      if (passo == null) {
        if (voltou && minimo <= j) maior = (fim: j, passos: [...passos]);
        break;
      }
      final espera = chaveDepoisDaEspera(chave);
      if (espera == null || !entra(espera)) break;
      final doArquivo = _lances[passo]!;
      final lance = normalizarLance(
        posicaoDaChave(espera),
        Move.parse(doArquivo.uci)!,
      );
      if (lance == null) break;
      passos.add((chaveDaEspera: espera, lance: lance));
      chave = lance.chaveDeDestino;
      final minimoAntes = minimo;
      if (!entra(chave)) break;
      final serveNoFim = chave == doArquivo.chaveDeDestino
          ? minimoAntes <= j
          : _saemDe(doArquivo.chaveDeDestino).isEmpty && minimo <= j;
      if (voltou && serveNoFim) maior = (fim: j, passos: [...passos]);
    }
    return maior;
  }

  /// Troca os lances de [pares] pelas esperas e os [passos] refeitos. O último
  /// lance do rei, sem resposta, some.
  void _trocar(List<_Par> pares, List<_Refeito> passos) {
    final antes = [
      for (final p in pares)
        (
          rei: _lances[p.rei]!,
          passo: switch (p.passo) {
            final i? => _lances[i],
            null => null,
          },
        ),
    ];
    for (final p in pares) {
      _tirar(p.rei);
      if (p.passo case final i?) _tirar(i);
    }
    var chave = antes.first.rei.chaveDeOrigem;
    for (final (j, (:chaveDaEspera, :lance)) in passos.indexed) {
      final doArquivo = antes[j].passo!;
      _por(
        pares[j].rei,
        LanceLido(
          chaveDeOrigem: chave,
          chaveDeDestino: chaveDaEspera,
          uci: uciDaEspera,
          san: sanDaEspera,
          ordem: antes[j].rei.ordem,
        ),
      );
      _por(
        pares[j].passo!,
        LanceLido(
          chaveDeOrigem: chaveDaEspera,
          chaveDeDestino: lance.chaveDeDestino,
          uci: lance.uci,
          san: lance.san,
          ordem: doArquivo.ordem,
          comentario: doArquivo.comentario,
        ),
      );
      chave = lance.chaveDeDestino;
    }
  }
}
