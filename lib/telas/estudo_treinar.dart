import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/arvore.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/diagnostico.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../dominio/revisao_do_dia.dart';
import '../dominio/rodada_do_treino.dart';
import '../dominio/situacao_dos_lances.dart';
import '../dominio/tipo_de_treino.dart';
import '../dominio/treino.dart';
import 'estudo.dart';
import 'treino_folha.dart';
import 'treinos_fluxo.dart';

/// O "Treinar" do estudo (T01b, T02, T08): a folha com as opções e o treino. E
/// "Treinos anteriores" (T18), "Montar daqui com ajuda" (R09c) e a conferência
/// (E06), no "⋮".
mixin TreinarDoEstudo on State<TelaDoEstudo> {
  /// A árvore na tela; nula enquanto não chega.
  ArvoreDoRepertorio? get arvore;
  Repertorio? get repertorio;
  LinhaDoEstudo get linha;

  /// Um lance grava, ou um apagar ou desfazer está em curso.
  bool get ocupado;

  /// O modo plano está aberto (R08a).
  bool get anotando;
  void tirarAviso();

  /// Uma folha, um treino ou uma lista de treinos por vez (dois toques
  /// rápidos).
  bool _treinando = false;

  /// O repertório tem treinos: liga o "Treinos anteriores". Falso até a
  /// leitura chegar, ou se ela falhou.
  bool temTreinos = false;

  /// Ao abrir o estudo, com a 1ª árvore (se o banco não abre, o erro que vale
  /// é o do repertório), e na volta do treino.
  Future<void> lerSeHaTreinos() async {
    if (widget.linhaInicial != null) return;
    var tem = false;
    try {
      tem = await widget.treinos.temTreinos(widget.repertorioId);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirTreinos);
    }
    if (mounted) setState(() => temTreinos = tem);
  }

  FluxoDosTreinos _fluxo(Repertorio repertorio) => FluxoDosTreinos(
    context,
    repertorio: repertorio,
    repertorios: widget.repertorios,
    arvores: widget.arvores,
    treinos: widget.treinos,
    salvarArquivo: widget.salvarArquivo,
    preferencias: widget.preferencias,
    motor: widget.motor,
    conferencias: widget.conferencias,
    carregarAberturas: widget.carregarAberturas,
    montarDaqui: widget.montarDaqui,
  );

  Future<void> verTreinosAnteriores() =>
      _abrirDoMenu((fluxo) => fluxo.abrirAnteriores());

  /// "Conferir com o Stockfish" (E06).
  Future<void> conferir() => _abrirDoMenu((fluxo) => fluxo.abrirConferencia());

  /// "Montar daqui com ajuda" (R09c): da posição da tela, pela linha dela. O
  /// "Treinar agora" abre a folha só depois de a montagem sair.
  Future<void> montarDaqui() async {
    final arvore = this.arvore;
    final montar = widget.montarDaqui;
    if (arvore == null || montar == null) return;
    final lances = linhaDaArvore(arvore, linha.lances);
    var comTreino = false;
    await _abrirDoMenu((fluxo) async {
      comTreino = await montar(
        context,
        ComecoDaMontagem(
          nome: fluxo.repertorio.nome,
          cor: fluxo.repertorio.cor,
          lances: lances,
          existente: (id: widget.repertorioId, arvore: arvore),
        ),
      );
    });
    if (comTreino && mounted) await treinar();
  }

  Future<void> _abrirDoMenu(
    Future<void> Function(FluxoDosTreinos) abrir,
  ) async {
    final repertorio = this.repertorio;
    if (ocupado || _treinando || repertorio == null) return;
    _treinando = true;
    try {
      // O DESFAZER do aviso valeria por cima da outra tela.
      tirarAviso();
      await abrir(_fluxo(repertorio));
    } finally {
      _treinando = false;
    }
  }

  /// Nula se a leitura falhou: a folha abre sem a revisão e "Novos".
  Future<SituacaoDosLances?> _lerSituacao() async {
    try {
      return await widget.treinos.lerSituacao(widget.repertorioId);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirTreinos);
      return null;
    }
  }

  bool _jaPediu = false;

  /// [TelaDoEstudo.treinarAoAbrir]: uma vez só, com a árvore e o repertório. Se
  /// outra tela já está por cima, a pessoa abre a folha no botão.
  void treinarSePedido() {
    if (!widget.treinarAoAbrir || _jaPediu) return;
    if (arvore == null || repertorio == null) return;
    _jaPediu = true;
    unawaited(treinar());
  }

  Future<void> treinar() async {
    if (ocupado || _treinando || arvore == null || repertorio == null) return;
    _treinando = true;
    try {
      final situacao = await _lerSituacao();
      // O estudo continuou livre durante a leitura: vale o que está na tela
      // agora, e a folha não abre por cima de um menu ou de um diálogo.
      if (!mounted || ocupado || anotando) return;
      if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
      final arvore = this.arvore;
      final repertorio = this.repertorio;
      final linha = this.linha;
      if (arvore == null || repertorio == null) return;
      // O DESFAZER do aviso valeria por cima do treino.
      tirarAviso();
      // O mesmo sorteio nas duas sessões de uma opção: as linhas do treino são
      // as que a folha contou.
      final sorteio = Random().nextInt(1 << 32);
      final agora = widget.treinos.agora();
      SessaoDeTreino sessaoDe(TipoDeTreino tipo, {int? tamanho}) =>
          SessaoDeTreino(
            arvore,
            repertorio.cor,
            comeco: tipo == TipoDeTreino.daquiParaAFrente
                ? linha
                : LinhaDoEstudo.inicial,
            alvos: switch (tipo) {
              TipoDeTreino.revisaoDoDia => situacao?.naRevisao(agora),
              TipoDeTreino.novos => situacao?.novos(arvore),
              _ => null,
            },
            tamanho: tamanho,
            sorteio: Random(sorteio),
          );
      OpcaoDaRevisao revisaoDe(SituacaoDosLances situacao) {
        final sessao = sessaoDe(TipoDeTreino.revisaoDoDia);
        return (
          sessao: sessao,
          comErro: situacao.aRever.intersection(sessao.idsPendentes).length,
          quando: RevisaoDoDia.de([situacao.prazosJuntos], agora),
        );
      }

      final tipo = await mostrarFolhaDeTreinar(
        context,
        opcoes: (
          tudo: sessaoDe(TipoDeTreino.repertorioInteiro),
          daqui: linha.naInicial
              ? null
              : sessaoDe(TipoDeTreino.daquiParaAFrente),
          revisao: situacao == null ? null : revisaoDe(situacao),
          novos: situacao == null ? null : sessaoDe(TipoDeTreino.novos),
        ),
        preferencias: widget.preferencias,
      );
      if (tipo == null || !mounted) return;
      await _fluxo(repertorio).abrirTreino(
        RodadaDoTreino(
          sessaoDe(tipo, tamanho: widget.preferencias.tamanho.lances),
          tipo: tipo,
        ),
      );
      unawaited(lerSeHaTreinos());
    } finally {
      _treinando = false;
    }
  }
}
