import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dados/repositorio_de_treinos.dart';
import '../dominio/arvore.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import '../dominio/revisao_do_dia.dart';
import '../dominio/rodada_do_treino.dart';
import '../l10n/app_localizations.dart';
import 'meus_treinos.dart';
import 'montagem_fluxo.dart';
import 'partidas_fluxo.dart';
import 'revisao_faixa.dart';
import 'tela_bloqueada.dart';
import 'treinos_fluxo.dart';

/// Os treinos nos cartões (T13) e o que abre por cima deles.
mixin TreinosDosCartoes on State<TelaMeusTreinos> {
  /// Os treinos de cada repertório, lidos uma vez depois da 1ª lista e na
  /// volta do estudo e de "Treinos anteriores": um Stream remontaria todas as
  /// árvores a cada resposta. Nulo até chegar, ou se a leitura falhou.
  Map<int, ResumoDosTreinos>? treinosDosCartoes;
  bool _chegouALista = false;

  /// Só a última leitura pedida vale.
  int _leituraDosTreinos = 0;

  /// Na volta ao app em outro dia, o "último hoje" vira "ontem" (T06b), e a
  /// revisão é a do dia (T07): basta redesenhar, o banco não mudou.
  late final AppLifecycleListener _volta;

  @override
  void initState() {
    super.initState();
    _volta = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _volta.dispose();
    super.dispose();
  }

  /// Espera a 1ª lista: se o banco não abre, o erro que vale é o dela.
  void aoChegarLista() {
    if (_chegouALista) return;
    _chegouALista = true;
    unawaited(_lerTreinos());
  }

  Future<void> _lerTreinos() async {
    final esta = ++_leituraDosTreinos;
    Map<int, ResumoDosTreinos>? treinos;
    try {
      treinos = await widget.treinos.lerResumos();
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirTreinos);
    }
    if (!mounted || esta != _leituraDosTreinos) return;
    setState(() => treinosDosCartoes = treinos);
  }

  /// Uma tela aberta por vez (dois toques rápidos no cartão abrem uma só).
  bool _telaAberta = false;

  /// Abre o estudo, "Treinos anteriores" ou a conferência (E06): sai o DESFAZER
  /// da lixeira, que valeria por cima, e na volta os treinos são relidos.
  /// [antes]: o que se lê antes de abrir; falso, nenhuma tela abre.
  Future<void> abrirPorCima(
    Future<void> Function() abrir, {
    Future<bool> Function()? antes,
  }) async {
    if (_telaAberta) return;
    _telaAberta = true;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    try {
      if (antes != null && !await antes()) return;
      await abrir();
    } finally {
      _telaAberta = false;
    }
    if (mounted) await _lerTreinos();
  }

  Route<void> rotaDoEstudo(int id, {bool treinar = false});

  /// "Montar com ajuda" (R09b): lembra o lado da última vez.
  late final FluxoDaMontagem _montagem = FluxoDaMontagem(
    carregarBaseDeLances: widget.carregarBaseDeLances,
    carregarAberturas: widget.carregarAberturas,
    gravacao: widget.gravacaoDaMontagem,
    motor: widget.motor,
    preferencias: widget.preferencias,
    rotaDoEstudo: rotaDoEstudo,
  );

  /// Os caminhos de "Minhas partidas" abertos: o toque numa notificação põe mais
  /// um por cima de outra tela (C02b3).
  final List<FluxoDasPartidas> _partidasAbertas = [];

  /// As partidas online (C02a).
  Future<void> verPartidas() =>
      _abrirPartidas((fluxo) => abrirPorCima(() => fluxo.abrir(context)));

  /// A análise completa, por cima do que estiver aberto (C02b3). Com "Minhas
  /// partidas" na frente, só ela.
  Future<void> verAnalise() async {
    for (final fluxo in _partidasAbertas) {
      if (!fluxo.naFrente) continue;
      fluxo.analisePedida.value = true;
      return;
    }
    await _abrirPartidas((fluxo) async {
      fluxo.analisePedida.value = true;
      Future<void> abrir() => fluxo.abrir(context, porCima: true);
      if (!_telaAberta) return abrirPorCima(abrir);
      await abrir();
      // A de baixo relê os treinos quando sair.
      if (mounted && !_telaAberta) await _lerTreinos();
    });
  }

  Future<void> _abrirPartidas(
    Future<void> Function(FluxoDasPartidas) abrir,
  ) async {
    final fluxo = FluxoDasPartidas(
      partidas: widget.partidas,
      analise: widget.analise,
      repertorios: widget.repertorios,
      arvores: widget.arvores,
      preferencias: widget.preferencias,
      montagem: _montagem,
      carregarBaseDeLances: widget.carregarBaseDeLances,
      carregarAberturas: widget.carregarAberturas,
      motor: widget.motor,
      rotaDoEstudo: rotaDoEstudo,
      fluxoDosTreinos: _fluxo,
      abrirPagina: widget.abrirPagina,
    );
    _partidasAbertas.add(fluxo);
    try {
      await abrir(fluxo);
    } finally {
      _partidasAbertas.remove(fluxo);
    }
  }

  Future<void> montarComAjuda() => abrirPorCima(() => _montagem.abrir(context));

  /// Pelo estudo, que já é a tela aberta por cima dos cartões.
  MontarDaqui get montarDaqui => _montagem.daqui;

  /// "Montar com ajuda" de um cartão (R09c): a árvore é lida antes, porque a 1ª
  /// tela já mostra de onde se parte.
  Future<void> continuarMontagem(Repertorio r) {
    late final ArvoreDoRepertorio arvore;
    return abrirPorCima(
      () => _montagem.continuar(
        context,
        ComecoDaMontagem(
          nome: r.nome,
          cor: r.cor,
          lances: deOndeContinuar(
            arvore,
            r.cor,
            guardada: widget.preferencias.comecoDaMontagem(r.id),
          ),
          existente: (id: r.id, arvore: arvore),
        ),
      ),
      antes: () async {
        try {
          arvore = await comTelaBloqueada(
            context,
            (_) => widget.arvores.observarArvore(r.id).first,
          );
          return mounted;
        } catch (erro, pilha) {
          relatarErro(erro, pilha, AcaoDoApp.abrirRepertorio);
          if (!mounted) return false;
          final falhou = AppLocalizations.of(context)
              .naoFoiPossivelAbrirORepertorio;
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(falhou)));
          return false;
        }
      },
    );
  }

  Future<void> verTreinos(Repertorio r) =>
      abrirPorCima(_fluxo(r).abrirAnteriores);

  Future<void> conferir(Repertorio r) =>
      abrirPorCima(_fluxo(r).abrirConferencia);

  FluxoDosTreinos _fluxo(Repertorio r) => FluxoDosTreinos(
    context,
    repertorio: r,
    repertorios: widget.repertorios,
    arvores: widget.arvores,
    treinos: widget.treinos,
    salvarArquivo: widget.salvarArquivo,
    preferencias: widget.preferencias,
    motor: widget.motor,
    conferencias: widget.conferencias,
    carregarAberturas: widget.carregarAberturas,
    montarDaqui: montarDaqui,
  );

  /// A faixa "Revisão do dia" (T07), que soma os repertórios [ativos]: os
  /// resumos trazem também os da lixeira. Nula sem nenhum lance já respondido
  /// ou sem a leitura.
  Widget? faixaDaRevisao(List<Repertorio> ativos) {
    final resumos = treinosDosCartoes;
    if (resumos == null) return null;
    final agora = widget.treinos.agora();
    RevisaoDoDia de(Iterable<int> ids) =>
        RevisaoDoDia.de([for (final id in ids) ?resumos[id]?.prazos], agora);
    int lancesDe(int id) => de([id]).lances;
    final revisao = de(ativos.map((r) => r.id));
    if (revisao.semRespostas) return null;
    return FaixaDaRevisao(
      revisao: revisao,
      repertorios: ativos.where((r) => lancesDe(r.id) > 0).length,
      aoTreinar: () {
        if (maisParaRevisar(ativos, lancesDe) case final mais?) {
          unawaited(_treinarRevisao(mais.repertorio));
        }
      },
    );
  }

  /// Sem lance a pedir, porque o repertório mudou, nada abre. Nos dois casos os
  /// cartões são relidos.
  Future<void> _treinarRevisao(Repertorio r) => abrirPorCima(() async {
    final fluxo = _fluxo(r);
    final RodadaDoTreino? rodada;
    try {
      rodada = await fluxo.montarRevisao();
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirTreinos);
      if (!mounted) return;
      final falhou = AppLocalizations.of(context).naoFoiPossivelAbrirOsTreinos;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(falhou)));
      return;
    }
    // Um menu ou a explicação pode ter aberto durante a leitura.
    if (rodada == null || !mounted) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    await fluxo.abrirTreino(rodada);
  });
}
