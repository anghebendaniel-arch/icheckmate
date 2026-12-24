import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/gravador_do_treino.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../dominio/rodada_do_treino.dart';
import '../dominio/tipo_de_treino.dart';
import '../dominio/treino.dart';
import '../dominio/treino_antigo.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'cartao_de_repertorio.dart';
import 'treino_controle.dart';
import 'treino_corpo.dart';
import 'treino_datas.dart';
import 'treino_fim.dart';
import 'treino_grafico.dart';
import 'treino_lista.dart';

/// O que a tela do treino usa dos treinos guardados (T06, T17). Funções, para
/// a tela não conhecer o banco.
class TreinosDaTela {
  const TreinosDaTela({
    required this.agora,
    required this.comecar,
    required this.lerHistorico,
    required this.abrirAntigo,
  });

  /// O relógio da gravação.
  final DateTime Function() agora;

  /// Quem guarda as respostas de uma rodada.
  final GravadorDoTreino Function(TipoDeTreino, RodadaDoTreino) comecar;

  /// Os dias seguidos e o gráfico do fim.
  final Future<HistoricoDoFim> Function() lerHistorico;

  /// Abre um treino do gráfico por cima e termina na volta.
  final Future<void> Function(TreinoGuardado) abrirAntigo;
}

/// O treino (T01b, T03, T04, T12, T14, T15), em tela cheia por cima do estudo
/// ou do treino antigo que se repete. O treino e o fim dele são a mesma rota;
/// a lista de lances para rever, o estudo aberto por ela e um treino do
/// gráfico vão por cima. Cada resposta é gravada na hora (T06), sem a tela
/// esperar.
class TelaDoTreino extends StatefulWidget {
  const TelaDoTreino({
    super.key,
    required this.repertorio,
    required this.sessao,
    required this.tipo,
    required this.treinos,
    required this.preferencias,
    required this.carregarAberturas,
    required this.lerArvore,
    required this.abrirEstudo,
  });

  final Repertorio repertorio;

  /// Pronta, a escolhida na folha "Treinar".
  final SessaoDeTreino sessao;
  final TipoDeTreino tipo;
  final TreinosDaTela treinos;
  final Preferencias preferencias;
  final Future<BaseDeAberturas> Function() carregarAberturas;

  /// A árvore de agora: a pessoa pode mudar o repertório no estudo aberto
  /// pela lista.
  final Future<ArvoreDoRepertorio> Function() lerArvore;

  /// Abre o estudo na posição da linha e termina na volta. Vem de quem abriu
  /// o treino, para este arquivo não importar o estudo.
  final Future<void> Function(LinhaDoEstudo) abrirEstudo;

  @override
  State<TelaDoTreino> createState() => _TelaDoTreinoState();
}

class _TelaDoTreinoState extends State<TelaDoTreino> {
  late final _controle = ControleDoTreino(
    RodadaDoTreino(widget.sessao),
    widget.preferencias,
    aoResponder: _gravar,
    aoAbrirOFim: () => unawaited(_lerHistorico()),
  );
  late final _arvore = ValueNotifier<ArvoreDoRepertorio>(widget.sessao.arvore);
  final _base = ValueNotifier<BaseDeAberturas?>(null);
  bool _virado = false;

  /// Cada rodada é um treino no banco: "Continuar" e a volta ao fim anterior
  /// seguem no dela.
  final _gravadores = <RodadaDoTreino, GravadorDoTreino>{};

  /// O que o fim mostra do banco; nulo até chegar, ou se a leitura falhou.
  HistoricoDoFim? _historico;
  bool _naoGuardado = false;

  /// Muda a cada fim aberto: a leitura de um fim anterior não vale.
  int _fimAberto = 0;

  /// A lista está aberta, ou a árvore é relida para repetir.
  bool _ocupado = false;
  bool _saiu = false;

  @override
  void initState() {
    super.initState();
    widget.carregarAberturas().then(
      (base) {
        if (!mounted) return;
        _base.value = base;
        _controle.base = base;
      },
      onError: (Object erro, StackTrace pilha) {
        // Sem a base, o nome fica "Posição inicial", como no estudo.
        relatarErro(erro, pilha, AcaoDoApp.carregarAberturas);
      },
    );
  }

  @override
  void dispose() {
    _controle.dispose();
    _arvore.dispose();
    _base.dispose();
    super.dispose();
  }

  /// Do treino, sai direto só quem ainda não respondeu nada; numa repetição,
  /// volta ao fim de onde ela saiu.
  bool get _saiDireto =>
      _controle.noFim ||
      (_controle.sessao.respostas.isEmpty && _controle.rodada.anterior == null);

  /// O ✕ e o voltar do Android durante o treino.
  void _sairDoTreino() {
    if (_controle.noFim) return;
    if (_saiDireto) return fecharRota<void>(context);
    if (_controle.sessao.respostas.isEmpty) {
      _controle.voltarAoFimAnterior();
    } else {
      _controle.abrirOFim();
    }
  }

  void _sairDoFim() {
    if (!_controle.fimRecente) fecharRota<void>(context);
  }

  Future<void> _relerArvore() async {
    try {
      final arvore = await widget.lerArvore();
      if (mounted) _arvore.value = arvore;
    } catch (erro, pilha) {
      // Segue com a árvore que tinha.
      relatarErro(erro, pilha, AcaoDoApp.abrirRepertorio);
    }
  }

  GravadorDoTreino get _gravador =>
      _gravadores[_controle.rodada] ??= widget.treinos.comecar(
        _controle.rodada.anterior == null
            ? widget.tipo
            : TipoDeTreino.repeticao,
        _controle.rodada,
      );

  void _gravar(LanceTreinado resposta) => unawaited(
    _esperarGravacao(
      _gravador.responder(resposta, linhas: _controle.sessao.totalDeLinhas),
    ),
  );

  /// Com falha, o treino segue, e a resposta espera a próxima gravação.
  Future<void> _esperarGravacao(Future<void> gravacao) async {
    try {
      await gravacao;
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.gravarTreino);
    }
  }

  /// O fim abriu: a última tentativa de gravar e, depois, os dias e o gráfico.
  Future<void> _lerHistorico() async {
    final este = ++_fimAberto;
    _historico = null;
    _naoGuardado = false;
    final gravador = _gravador;
    await _esperarGravacao(gravador.gravarOQueFalta());
    if (!mounted || este != _fimAberto) return;
    setState(() => _naoGuardado = gravador.faltaGravar);
    try {
      final historico = await widget.treinos.lerHistorico();
      if (!mounted || este != _fimAberto) return;
      setState(() => _historico = historico);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirTreinos);
    }
  }

  /// Uma coluna do gráfico; a do treino que está na tela não faz nada.
  Future<void> _abrirAntigo(TreinoGuardado treino) async {
    if (_ocupado || treino.id == _gravador.treinoId) return;
    _ocupado = true;
    await widget.treinos.abrirAntigo(treino);
    // O estudo aberto por lá pode ter mudado o repertório.
    if (mounted) await _relerArvore();
    _ocupado = false;
  }

  Future<void> _verLista() async {
    if (_ocupado) return;
    _ocupado = true;
    final em = _gravador.primeiraRespostaEm;
    final textos = AppLocalizations.of(context);
    final repetir = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TelaDeRever(
          repertorio: widget.repertorio,
          treino: _controle.rodada,
          data: em == null
              ? null
              : dataDoTreino(textos, em, widget.treinos.agora(), noMeio: true),
          arvore: _arvore,
          base: _base,
          abrirNoEstudo: (linha) async {
            await widget.abrirEstudo(linha);
            await _relerArvore();
          },
        ),
      ),
    );
    _ocupado = false;
    if (mounted && (repetir ?? false)) await _repetir();
  }

  Future<void> _repetir() async {
    if (_ocupado) return;
    _ocupado = true;
    await _relerArvore();
    _ocupado = false;
    if (!mounted || _saiu) return;
    // Nula se os lances saíram do repertório: o fim já mostra sem eles.
    final nova = _controle.rodada.repetir(_arvore.value, sorteio: Random());
    if (nova != null) _controle.repetir(nova);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_controle, _arvore]),
    builder: (context, _) => PopScope(
      canPop: _saiDireto,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) return _sairDoTreino();
        _saiu = true;
        _controle.parar();
      },
      child: Scaffold(appBar: _barra(context), body: _corpo()),
    ),
  );

  AppBar _barra(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final noFim = _controle.noFim;
    return AppBar(
      leading: IconButton(
        key: const Key('treino-fechar'),
        tooltip: textos.fecharOTreino,
        onPressed: noFim ? _sairDoFim : _sairDoTreino,
        icon: const Icon(Icons.close),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          BolinhaDaCor(cor: widget.repertorio.cor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              widget.repertorio.nome,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ],
      ),
      actions: [
        if (!noFim)
          IconButton(
            key: const Key('treino-rever-linha'),
            tooltip: textos.reverALinha,
            onPressed: _controle.podeRever ? _controle.reverOuParar : null,
            icon: const Icon(Icons.replay),
          ),
      ],
    );
  }

  Widget _corpo() => _controle.noFim
      ? _fim()
      : CorpoDoTreino(
          controle: _controle,
          virado: _virado,
          aoVirar: () => setState(() => _virado = !_virado),
        );

  Widget _fim() {
    final historico = _historico;
    return CorpoDoFim(
      numeros: _controle.rodada.numeros,
      paraRever: _controle.rodada.paraRever(_arvore.value).length,
      embaixoDoResumo: [
        if (_naoGuardado) const AvisoDeNaoGuardado(),
        if (historico != null && historico.diasSeguidos >= 2)
          EtiquetaDosDias(dias: historico.diasSeguidos),
      ],
      grafico: historico == null || historico.treinos.length < 2
          ? null
          : GraficoDosTreinos(
              treinos: historico.treinos,
              aoTocar: (treino) => unawaited(_abrirAntigo(treino)),
            ),
      aoContinuar: () {
        if (!_ocupado) _controle.continuar();
      },
      aoVerLista: () => unawaited(_verLista()),
      aoRepetir: () => unawaited(_repetir()),
      aoConcluir: () => fecharRota<void>(context),
    );
  }
}
