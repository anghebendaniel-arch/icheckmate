import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app/arquivos_do_aparelho.dart';
import '../app/conferencias.dart';
import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../dados/repositorio_da_arvore.dart';
import '../dados/repositorio_de_repertorios.dart';
import '../dados/repositorio_de_treinos.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/etapas_da_sessao.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../dominio/revisao_do_dia.dart';
import '../dominio/rodada_do_treino.dart';
import '../dominio/tipo_de_treino.dart';
import '../dominio/treino.dart';
import '../dominio/treino_antigo.dart';
import 'conferir_lances.dart';
import 'estudo.dart';
import 'montagem_fluxo.dart' show MontarDaqui;
import 'montagem_tipos.dart' show OrigemDaMontagem;
import 'treino.dart';
import 'treino_antigo.dart';
import 'treino_guardar.dart';
import 'treino_para_rever.dart';
import 'treinos_anteriores.dart';

/// Abre as telas de treino de um [repertorio] e a conferência com o Stockfish
/// (E06), e as liga ao banco (T06, T18):
/// serve ao estudo e ao "⋮" do cartão. Cada uma vai por cima da que estiver
/// na tela, e o Future termina na volta dela.
class FluxoDosTreinos {
  FluxoDosTreinos(
    BuildContext context, {
    required this.repertorio,
    required this.repertorios,
    required this.arvores,
    required this.treinos,
    required this.salvarArquivo,
    required this.preferencias,
    required this.motor,
    required this.conferencias,
    required this.carregarAberturas,
    required this.montarDaqui,
  }) : _navegador = Navigator.of(context);

  /// O mesmo caminho, para [repertorio].
  FluxoDosTreinos._do(this.repertorio, FluxoDosTreinos outro)
    : _navegador = outro._navegador,
      repertorios = outro.repertorios,
      arvores = outro.arvores,
      treinos = outro.treinos,
      salvarArquivo = outro.salvarArquivo,
      preferencias = outro.preferencias,
      motor = outro.motor,
      conferencias = outro.conferencias,
      carregarAberturas = outro.carregarAberturas,
      montarDaqui = outro.montarDaqui;

  final NavigatorState _navegador;
  final Repertorio repertorio;
  final RepositorioDeRepertorios repertorios;
  final RepositorioDaArvore arvores;
  final RepositorioDeTreinos treinos;
  final SalvarArquivo salvarArquivo;
  final Preferencias preferencias;
  final MotorDeAnalise motor;
  final Conferencias conferencias;
  final Future<BaseDeAberturas> Function() carregarAberturas;

  /// Do lance guardado na lista do treino (T22); nulo: sem o botão.
  final MontarDaqui? montarDaqui;

  Future<void> _abrir(Widget tela) =>
      _navegador.push(MaterialPageRoute<void>(builder: (_) => tela));

  Future<ArvoreDoRepertorio> _lerArvore() =>
      arvores.observarArvore(repertorio.id).first;

  /// Termina quando a pessoa volta para onde o treino foi aberto: se a revisão
  /// de outro repertório entrou no lugar dele (T07), na volta da última.
  /// [noLugar]: o treino toma o lugar da tela de cima, a montagem de uma
  /// variante (R14). [deAprender]: vai em cada chamada, e não no fluxo, que a
  /// revisão de outro repertório copia (R14c).
  Future<void> abrirTreino(
    RodadaDoTreino rodada, {
    bool noLugar = false,
    TreinoDeAprender? deAprender,
  }) {
    final volta = Completer<void>();
    _porTreino(
      rodada,
      volta,
      noLugar ? _navegador.pushReplacement<void, void> : _navegador.push,
      deAprender: deAprender,
    );
    return volta.future;
  }

  /// O Future de uma rota trocada termina na hora da troca: quem termina a
  /// [volta] é só a rota que não foi trocada.
  void _porTreino(
    RodadaDoTreino rodada,
    Completer<void> volta,
    Future<void> Function(Route<void>) abrir, {
    TreinoDeAprender? deAprender,
  }) {
    var trocado = false;
    late final Route<void> rota;

    Future<bool> abrirProxima(Repertorio outro) async {
      final fluxo = FluxoDosTreinos._do(outro, this);
      final proxima = await fluxo.montarRevisao();
      // A pessoa pode ter saído do fim durante a leitura.
      if (proxima == null || !rota.isCurrent) return false;
      trocado = true;
      fluxo._porTreino(proxima, volta, _navegador.pushReplacement<void, void>);
      return true;
    }

    rota = MaterialPageRoute<void>(
      builder: (_) => TelaDoTreino(
        repertorio: repertorio,
        rodada: rodada,
        deAprender: deAprender,
        treinos: TreinosDaTela(
          agora: treinos.agora,
          comecar: (rodada) => treinos.comecar(
            repertorio.id,
            tipo: rodada.tipo,
            comeco: rodada.comeco,
            rotulo: rodada.rotulo,
          ),
          lerHistorico: () => treinos.lerHistorico(repertorio.id),
          abrirAntigo: abrirAntigo,
          lerSituacao: () => treinos.lerSituacao(repertorio.id),
          lerProxima: _lerProxima,
          abrirProxima: abrirProxima,
        ),
        preferencias: preferencias,
        motor: motor,
        carregarAberturas: carregarAberturas,
        lerArvore: _lerArvore,
        acoes: _acoes,
      ),
    );
    unawaited(
      abrir(rota).then((_) {
        if (!trocado) volta.complete();
      }),
    );
  }

  /// O que a lista de lances para rever faz com cada um (T22).
  AcoesParaRever get _acoes => acoesPara(OrigemDaMontagem.treino);

  /// O mesmo, com a montagem voltando para a [origem].
  AcoesParaRever acoesPara(OrigemDaMontagem origem) => AcoesParaRever(
    abrirEstudo: _abrirEstudo,
    guardar: (lance) async => (await arvores.gravarLance(
      repertorio.id,
      lance.origem,
      lance.uci,
    )).lanceId,
    desfazer: arvores.apagarRamo,
    montar: switch (montarDaqui) {
      null => null,
      final montar => (context, arvore, lances) => montar(
        context,
        ComecoDaMontagem(
          nome: repertorio.nome,
          cor: repertorio.cor,
          lances: lances,
          existente: (id: repertorio.id, arvore: arvore),
        ),
        origem: origem,
      ),
    },
  );

  /// O treino de "Treinar daqui" (C03): da posição da [linha] em diante, com o
  /// tamanho guardado; nulo sem lance a pedir.
  RodadaDoTreino? daquiEmDiante(
    ArvoreDoRepertorio arvore,
    LinhaDoEstudo linha,
  ) {
    final sessao = SessaoDeTreino(
      arvore,
      repertorio.cor,
      comeco: linha,
      tamanho: preferencias.tamanho.lances,
      sorteio: Random(),
    );
    return sessao.total == 0
        ? null
        : RodadaDoTreino(sessao, tipo: TipoDeTreino.daquiParaAFrente);
  }

  /// A Revisão do dia do [repertorio], da posição inicial e com o tamanho
  /// guardado, com a árvore e as respostas de agora; nula sem lance a pedir.
  Future<RodadaDoTreino?> montarRevisao() async {
    final situacao = await treinos.lerSituacao(repertorio.id);
    final sessao = SessaoDeTreino(
      await _lerArvore(),
      repertorio.cor,
      alvos: situacao.naRevisao(treinos.agora()),
      tamanho: preferencias.tamanho.lances,
      sorteio: Random(),
    );
    return sessao.total == 0
        ? null
        : RodadaDoTreino(sessao, tipo: TipoDeTreino.revisaoDoDia);
  }

  Future<ParaRevisar?> _lerProxima() async {
    final resumos = await treinos.lerResumos();
    final agora = treinos.agora();
    return maisParaRevisar(
      await repertorios.observarAtivos().first,
      (id) => RevisaoDoDia.de([?resumos[id]?.prazos], agora).lances,
      menosO: repertorio.id,
    );
  }

  Future<void> abrirAnteriores() => _abrir(
    TelaDeTreinosAnteriores(
      repertorio: repertorio,
      agora: treinos.agora,
      ler: () => treinos.lerTreinos(repertorio.id),
      abrir: abrirAntigo,
    ),
  );

  Future<void> abrirAntigo(TreinoGuardado treino) => _abrir(
    TelaDoTreinoAntigo(
      repertorio: repertorio,
      treino: treino,
      agora: treinos.agora,
      lerRespostas: () => treinos.lerRespostas(treino.id),
      lerArvore: _lerArvore,
      carregarAberturas: carregarAberturas,
      acoes: _acoes,
      preferencias: preferencias,
      motor: motor,
      treinar: abrirTreino,
    ),
  );

  /// "Conferir lances" (E06). O estudo dela abre com o motor ligado.
  Future<void> abrirConferencia() => _abrir(
    TelaDeConferirLances(
      repertorio: repertorio,
      motor: motor,
      preferencias: preferencias,
      conferencias: conferencias,
      agora: treinos.agora,
      lerArvore: _lerArvore,
      carregarAberturas: carregarAberturas,
      abrirEstudo: (linha) => _abrirEstudo(linha, comOMotorLigado: true),
    ),
  );

  /// O estudo na posição de [linha], sem "Treinar", "Treinos anteriores" nem
  /// "Conferir com o Stockfish".
  Future<void> _abrirEstudo(
    LinhaDoEstudo linha, {
    bool comOMotorLigado = false,
  }) => _abrir(
    TelaDoEstudo(
      repertorioId: repertorio.id,
      repertorios: repertorios,
      arvores: arvores,
      treinos: treinos,
      salvarArquivo: salvarArquivo,
      preferencias: preferencias,
      motor: motor,
      conferencias: conferencias,
      carregarAberturas: carregarAberturas,
      linhaInicial: linha,
      comOMotorLigado: comOMotorLigado,
    ),
  );
}
