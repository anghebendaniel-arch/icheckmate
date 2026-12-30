import 'dart:async';

import 'package:flutter/foundation.dart';

import '../dados/repositorio_da_arvore.dart';
import '../dados/repositorio_de_repertorios.dart';
import '../dominio/diagnostico.dart';
import '../dominio/grupos_das_saidas.dart';
import '../dominio/partida_online.dart';
import '../dominio/saidas_do_repertorio.dart';
import 'minhas_partidas.dart';
import 'relatar_erro.dart';

/// Uma comparação e os repertórios com que ela foi feita. Não muda.
class RetratoDaComparacao {
  const RetratoDaComparacao(this.comparacao, this.repertorios);

  final ComparacaoDasPartidas comparacao;

  /// Pelo id.
  final Map<int, RepertorioComArvore> repertorios;

  AbaDasSaidas aba(QuemSaiu quem, {Set<String>? enderecos}) =>
      AbaDasSaidas.de(comparacao.saidas, quem, enderecos: enderecos);

  /// O "Fora do repertório (N)" de uma abertura: os números das duas abas.
  int posicoesDe(Set<String> enderecos) =>
      aba(QuemSaiu.voce, enderecos: enderecos).numero +
      aba(QuemSaiu.adversario, enderecos: enderecos).numero;
}

/// O dono da comparação das partidas com os repertórios (C03): trabalha de
/// [comecar] a [parar], com a aba Análise escolhida ou com a análise aberta por
/// uma notificação. Refaz sozinho quando as partidas mudam; quando a árvore pode
/// ter mudado, quem pede é a tela, por [refazer]. As telas seguem com o [retrato]
/// anterior até o novo chegar, também entre um [parar] e o [comecar] seguinte.
class ComparacaoDasPartidasAberta extends ChangeNotifier {
  ComparacaoDasPartidasAberta({
    required this.partidas,
    required this.repertorios,
    required this.arvores,
  });

  final MinhasPartidas partidas;
  final RepositorioDeRepertorios repertorios;
  final RepositorioDaArvore arvores;

  /// O último que deu certo; nulo até o primeiro.
  RetratoDaComparacao? get retrato => _retrato;
  RetratoDaComparacao? _retrato;

  /// A última tentativa não deu certo: o resumo fica sem o cartão.
  bool get falhou => _falhou;
  bool _falhou = false;

  /// O [retrato] ainda é o de antes.
  bool get refazendo => _refazendo;
  bool _refazendo = false;

  /// As partidas da última tentativa.
  List<PartidaOnline>? _de;

  /// As partidas do [retrato].
  List<PartidaOnline>? _doRetrato;

  /// Quantas telas pediram [comecar]: a aba e a análise de uma notificação podem
  /// estar abertas juntas.
  int _donos = 0;

  /// Só a última tentativa vale.
  int _vez = 0;

  /// Sempre refaz: a árvore pode ter mudado. O retrato de outras partidas não
  /// fica à espera do novo.
  void comecar() {
    if (_donos++ == 0) {
      partidas.addListener(_aoMudar);
      _falhou = false;
      if (!identical(partidas.partidas, _doRetrato)) _retrato = null;
    }
    unawaited(refazer());
  }

  void parar() {
    if (_donos == 0 || --_donos > 0) return;
    partidas.removeListener(_aoMudar);
    _vez++;
    _refazendo = false;
  }

  void _aoMudar() {
    if (identical(partidas.partidas, _de)) return;
    unawaited(refazer());
  }

  /// Parada, nada.
  Future<void> refazer() async {
    if (_donos == 0) return;
    final esta = ++_vez;
    final lista = _de = partidas.partidas;
    _refazendo = lista.isNotEmpty;
    if (lista.isEmpty) {
      _retrato = null;
      return;
    }
    final novo = await _comparar(lista);
    if (esta != _vez) return;
    _refazendo = false;
    _falhou = novo == null;
    if (novo != null) {
      _retrato = novo;
      _doRetrato = lista;
    }
    notifyListeners();
  }

  /// Nula se um repertório não abriu ou a conta falhou.
  Future<RetratoDaComparacao?> _comparar(List<PartidaOnline> lista) async {
    var acao = AcaoDoApp.abrirRepertorio;
    try {
      final lidos = [
        for (final r in await repertorios.observarAtivos().first)
          (repertorio: r, arvore: await arvores.observarArvore(r.id).first),
      ];
      acao = AcaoDoApp.compararComRepertorio;
      return RetratoDaComparacao(
        await partidas.foraDaTela(compararPartidas, (
          partidas: lista,
          repertorios: lidos,
        )),
        {for (final r in lidos) r.repertorio.id: r},
      );
    } catch (erro, pilha) {
      relatarErro(erro, pilha, acao);
      return null;
    }
  }
}
