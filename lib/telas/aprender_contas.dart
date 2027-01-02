import 'dart:async';

import 'package:dartchess/dartchess.dart' show Move;
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dados/repositorio_da_arvore.dart';
import '../dados/repositorio_de_repertorios.dart';
import '../dados/repositorio_de_treinos.dart';
import '../dados/treinados_do_repertorio.dart';
import '../dominio/aberturas.dart';
import '../dominio/andamento_da_abertura.dart';
import '../dominio/arvore.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/conta_dos_niveis.dart';
import '../dominio/diagnostico.dart';
import '../dominio/montagem_do_repertorio.dart';
import '../dominio/niveis_da_abertura.dart';
import '../dominio/rating_dos_adversarios.dart';
import '../dominio/repertorio.dart';
import 'livro_contas.dart';

/// O que não deu para ler.
enum FalhaDeAprender { base, repertorio, treinos }

/// A base de lances, na faixa, e a de nomes.
typedef BasesDeAprender = ({
  BaseDeLances lances,
  BaseDeAberturas aberturas,
  ConsultaDaBase consulta,
});

/// Uma abertura da aba Aprender. [andamento] nulo: a conta não chegou.
typedef AberturaEmAprender = ({
  Repertorio repertorio,
  List<LanceDaMontagem> partida,
  AndamentoDaAbertura? andamento,
  bool temTreinos,
});

/// As aberturas da aba Aprender (R14) e a conta dos níveis delas. A conta lê a
/// base centenas de vezes por abertura: vai uma abertura por vez, depois do 1º
/// quadro e em fatias, e o que mudar no meio (a árvore, a faixa, a lista) a faz
/// recomeçar. O mapa de cada uma fica em memória até a árvore, a posição de
/// partida ou a faixa mudar.
///
/// O que muda sozinho (o banco, as preferências) só é contado com uma tela de
/// Aprender à vista (TEC-10): atrás da montagem ou do estudo, cada lance guardado
/// refazia tudo. A lista muda na hora; a conta espera a tela aparecer.
class ContasDeAprender extends ChangeNotifier {
  ContasDeAprender({
    required this.repertorios,
    required this.arvores,
    required this.treinos,
    required this.preferencias,
    required this.carregarBaseDeLances,
    required this.carregarAberturas,
  });

  final RepositorioDeRepertorios repertorios;
  final RepositorioDaArvore arvores;
  final RepositorioDeTreinos treinos;
  final Preferencias preferencias;
  final Future<BaseDeLances> Function() carregarBaseDeLances;
  final Future<BaseDeAberturas> Function() carregarAberturas;

  /// A conta do Livro (R17).
  final ContasDoLivro livro = ContasDoLivro();

  StreamSubscription<List<Repertorio>>? _escuta;
  List<Repertorio>? _ativos;
  final Map<int, MapaDosNiveis> _mapas = {};
  Map<int, TreinadosDoRepertorio>? _treinados;

  /// Nula até a 1ª conta.
  BasesDeAprender? get bases => _bases;
  BasesDeAprender? _bases;

  FalhaDeAprender? get falha => _falha;
  FalhaDeAprender? _falha;

  /// A lista de repertórios não abriu.
  bool get semLista => _semLista;
  bool _semLista = false;

  /// A abertura que está na tela por cima da lista: só ela é contada.
  int? emFoco;

  /// Muda a cada pedido: a conta de um pedido velho para.
  int _pedido = 0;

  bool get _parada => _escuta == null;

  FaixaDeRating get _faixa =>
      preferencias.ratingDosAdversarios ?? ratingDeFabrica;

  /// Na 1ª vez que a aba é escolhida.
  void comecar() {
    if (!_parada) return;
    preferencias.aprendendo.addListener(_aoMudar);
    preferencias.aoMudarORating.addListener(_aoMudar);
    _escuta = repertorios.observarAtivos().listen(
      (ativos) {
        _ativos = ativos;
        _semLista = false;
        _aoMudar();
      },
      onError: (Object erro, StackTrace pilha) {
        relatarErro(erro, pilha, AcaoDoApp.abrirRepertorios);
        _semLista = true;
        _avisar();
      },
    );
  }

  void parar() {
    if (_parada) return;
    unawaited(_escuta!.cancel());
    _escuta = null;
    _pedido++;
    preferencias.aprendendo.removeListener(_aoMudar);
    preferencias.aoMudarORating.removeListener(_aoMudar);
  }

  void _aoMudar() {
    atualizarAVista();
    _avisar();
  }

  /// As telas de Aprender que a pessoa vê: a lista e a de uma abertura.
  final Set<Object> _aVista = {};

  /// Algo mudou com nenhuma delas à vista.
  bool _porContar = false;

  void mudarAVista(Object tela, {required bool aVista}) {
    if (!aVista) {
      _aVista.remove(tela);
    } else if (_aVista.add(tela) && _porContar) {
      unawaited(atualizar());
    }
  }

  /// [atualizar], ou só quando uma tela de Aprender aparecer.
  void atualizarAVista() {
    if (_aVista.isEmpty) {
      _porContar = true;
    } else {
      unawaited(atualizar());
    }
  }

  void _avisar() {
    if (!_parada) notifyListeners();
  }

  /// Nula até a lista chegar. Na ordem em que chegam, os mais novos em cima.
  List<AberturaEmAprender>? get aberturas {
    final ativos = _ativos;
    if (ativos == null) return null;
    return [
      for (final r in ativos)
        if (preferencias.aprendendo.value[r.id] case final partida?)
          _abertura(r, partida),
    ];
  }

  AberturaEmAprender? abertura(int id) =>
      aberturas?.where((a) => a.repertorio.id == id).firstOrNull;

  AberturaEmAprender _abertura(Repertorio r, List<String> partida) {
    final mapa = _mapas[r.id];
    final treinados = _treinados;
    return (
      repertorio: r,
      partida: mapa?.montagem.comeco.caminho ?? _linhaDe(partida),
      andamento: mapa == null || treinados == null
          ? null
          : AndamentoDaAbertura(
              mapa,
              treinados[r.id]?.lances ?? const {},
              medalhas: treinados[r.id]?.medalhas ?? const {},
            ),
      temTreinos: treinados?[r.id]?.temTreinos ?? false,
    );
  }

  /// Os [ucis] como lances, até o último que é legal.
  static List<LanceDaMontagem> _linhaDe(List<String> ucis) {
    final linha = <LanceDaMontagem>[];
    for (final uci in ucis) {
      final chave = linha.lastOrNull?.destino ?? chaveInicial;
      final lance = Move.parse(uci);
      final daLinha = lance == null ? null : lanceDaMontagem(chave, lance);
      if (daLinha == null) break;
      linha.add(daLinha);
    }
    return linha;
  }

  /// A última conta pedida.
  Future<void>? _conta;

  /// Relê o que pode ter mudado e refaz as contas que mudaram, também sem
  /// nenhuma tela à vista. Termina com os números de agora: se outro pedido
  /// entra no meio, espera por ele.
  Future<void> atualizar() async {
    _porContar = false;
    var esta = _conta = _contar();
    while (true) {
      await esta;
      final ultima = _conta!;
      if (identical(esta, ultima)) return;
      esta = ultima;
    }
  }

  Future<void> _contar() async {
    if (_parada) return;
    final pedido = ++_pedido;
    bool velho() => _parada || pedido != _pedido;
    final faixa = _faixa;
    if (_bases?.consulta.faixa != faixa) {
      _mapas.clear();
      if (_bases case final antes?) {
        _bases = (
          lances: antes.lances,
          aberturas: antes.aberturas,
          consulta: ConsultaDaBase(antes.lances, faixa),
        );
        _avisar();
      }
    }
    var acao = AcaoDoApp.abrirTreinos;
    var falha = FalhaDeAprender.treinos;
    try {
      final treinados = await treinos.lerTreinados();
      if (velho()) return;
      _treinados = treinados;
      acao = AcaoDoApp.abrirBaseDeLances;
      falha = FalhaDeAprender.base;
      // Sem abertura, abrir o app não lê as bases por esta aba (R14e): a 1ª que
      // entrar chama de novo.
      if (_bases == null && (aberturas?.isNotEmpty ?? false)) {
        final lances = await carregarBaseDeLances();
        acao = AcaoDoApp.carregarAberturas;
        final nomes = await carregarAberturas();
        if (velho()) return;
        _bases = (
          lances: lances,
          aberturas: nomes,
          consulta: ConsultaDaBase(lances, faixa),
        );
      }
      acao = AcaoDoApp.abrirRepertorio;
      falha = FalhaDeAprender.repertorio;
      _avisar();
      final quais = [
        for (final a in aberturas ?? const <AberturaEmAprender>[])
          if (emFoco == null || a.repertorio.id == emFoco) a.repertorio,
      ];
      for (final r in quais) {
        final arvore = await arvores.lerArvore(r.id);
        if (velho()) return;
        final mapa = await _mapaDe(r, arvore, velho);
        if (mapa == null) return;
        _mapas[r.id] = mapa;
        _avisar();
      }
      _falha = null;
    } catch (erro, pilha) {
      relatarErro(erro, pilha, acao);
      if (velho()) return;
      _falha = falha;
    }
    _avisar();
  }

  /// O [mapa] que a montagem presa deixou, para a volta à tela não refazer a
  /// conta.
  void guardar(int id, MapaDosNiveis mapa) => _mapas[id] = mapa;

  /// O da memória, se nada mudou. Nulo: o pedido ficou velho no meio da conta.
  Future<MapaDosNiveis?> _mapaDe(
    Repertorio r,
    ArvoreDoRepertorio arvore,
    bool Function() velho,
  ) async {
    final partida = deOndeContinuar(
      arvore,
      r.cor,
      guardada: preferencias.aprendendo.value[r.id],
    );
    final antes = _mapas[r.id];
    if (antes != null &&
        listEquals(antes.montagem.comeco.caminho, partida) &&
        antes.arvore.igualA(arvore)) {
      return antes;
    }
    final conta = ContaDosNiveis(
      MontagemDoRepertorio(
        consulta: _bases!.consulta,
        linha: partida,
        cor: r.cor,
        antes: arvore,
      ),
      arvore,
      aberturas: _bases!.aberturas,
    );
    // O fim do quadro pede um quadro: a conta anda também com a tela parada.
    await SchedulerBinding.instance.endOfFrame;
    if (velho()) return null;
    final relogio = Stopwatch()..start();
    while (conta.passo()) {
      if (relogio.elapsed < fatiaDaConta) continue;
      await SchedulerBinding.instance.endOfFrame;
      if (velho()) return null;
      relogio.reset();
    }
    return conta.mapa;
  }
}
