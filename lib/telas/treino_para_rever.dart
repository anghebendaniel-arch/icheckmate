import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/lances_para_rever.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../dominio/treino_feito.dart';
import 'avaliacoes_do_treino.dart';
import 'nome_da_abertura.dart' show nomeDaVariante;

/// O que se faz com um lance para rever (T22). Funções, para as telas não
/// conhecerem o banco. As que abrem outra tela terminam na volta dela.
class AcoesParaRever {
  const AcoesParaRever({
    required this.abrirEstudo,
    required this.guardar,
    required this.desfazer,
    required this.montar,
  });

  /// O estudo na posição da linha.
  final Future<void> Function(LinhaDoEstudo) abrirEstudo;

  /// Só acrescenta. O id do lance; nulo se nada foi gravado, porque ele já
  /// estava na árvore ou repete uma posição.
  final Future<int?> Function(LanceDaMontagem) guardar;

  /// Tira o lance desse id. [StateError] se não dá mais.
  final Future<void> Function(int id) desfazer;

  /// "Montar daqui com ajuda", da posição em que os lances acabam, por cima da
  /// tela desse contexto; nula onde não há montagem. Eles saem da posição
  /// inicial, e os que a árvore não tem são gravados com a 1ª resposta (C03).
  final Future<void> Function(
    BuildContext,
    ArvoreDoRepertorio,
    List<LanceDaMontagem>,
  )?
  montar;
}

/// A lista "Lances para rever" (T22), que ela e a tela da posição mostram: os
/// itens da árvore de agora, as avaliações e as ações, uma por vez. Quem a cria
/// é a tela do treino ou a do treino antigo; quem a acaba é a tela da lista.
class ListaParaRever extends ChangeNotifier {
  ListaParaRever({
    required this.repertorio,
    required this.treino,
    required this.arvore,
    required this.base,
    required this.avaliacoes,
    required this.acoes,
    required this.relerArvore,
  }) {
    _calcular();
    arvore.addListener(_aoMudar);
    base.addListener(_aoMudar);
    avaliacoes.pedir([for (final item in _itens) ?item.paraAvaliar]);
  }

  final Repertorio repertorio;
  final TreinoFeito treino;
  final ValueListenable<ArvoreDoRepertorio> arvore;
  final ValueListenable<BaseDeAberturas?> base;
  final AvaliacoesDoTreino avaliacoes;
  final AcoesParaRever acoes;

  /// Depois de cada ação: a [arvore] muda, e o treino segue nela.
  final Future<void> Function() relerArvore;

  List<LanceParaRever> get itens => _itens;
  List<LanceParaRever> _itens = const [];
  Map<int, String?> _nomes = const {};

  int get marcados => _itens.where((i) => i.marcado).length;

  /// A variante de [item]; sem ela, a família; sem nome (ou sem a base), nada.
  String? nomeDe(LanceParaRever item) => _nomes[item.id];

  bool _ocupada = false;

  void _calcular() {
    _itens = lancesParaRever(treino, arvore.value);
    _nomes = {
      for (final item in _itens)
        item.id: nomeDaVariante(base.value, item.chaves),
    };
  }

  void _aoMudar() {
    _calcular();
    notifyListeners();
  }

  /// Dois toques rápidos: uma tela, uma gravação. Nulo se outra ação está em
  /// curso.
  Future<T?> _sozinha<T>(Future<T?> Function() acao) async {
    if (_ocupada) return null;
    _ocupada = true;
    try {
      final saida = await acao();
      await relerArvore();
      return saida;
    } finally {
      _ocupada = false;
    }
  }

  Future<void> abrirNoEstudo(LanceParaRever item) => _sozinha(
    () => avaliacoes.cobertoPor(() => acoes.abrirEstudo(item.pergunta)),
  );

  Future<void> montar(BuildContext context, LanceParaRever item) => _sozinha(
    () => avaliacoes.cobertoPor(
      () => acoes.montar!(
        context,
        arvore.value,
        linhaDaArvore(arvore.value, item.paraMontar!.lances),
      ),
    ),
  );

  /// O id do lance guardado; nulo se nada foi gravado.
  Future<int?> guardar(LanceParaRever item) =>
      _sozinha(() => acoes.guardar(item.daPessoa!));

  Future<void> desfazer(int id) => _sozinha(() => acoes.desfazer(id));

  @override
  void dispose() {
    arvore.removeListener(_aoMudar);
    base.removeListener(_aoMudar);
    super.dispose();
  }
}
