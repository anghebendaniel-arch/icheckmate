import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../dominio/rodada_do_treino.dart';
import '../dominio/treino.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'cartao_de_repertorio.dart';
import 'treino_controle.dart';
import 'treino_corpo.dart';
import 'treino_fim.dart';
import 'treino_lista.dart';

/// O treino (T01b, T03, T04, T12, T14, T15), em tela cheia por cima do estudo.
/// O treino e o fim dele são a mesma rota; a lista de lances para rever e o
/// estudo aberto por ela vão por cima. Nada é gravado, só a velocidade.
class TelaDoTreino extends StatefulWidget {
  const TelaDoTreino({
    super.key,
    required this.repertorio,
    required this.sessao,
    required this.preferencias,
    required this.carregarAberturas,
    required this.lerArvore,
    required this.abrirEstudo,
  });

  final Repertorio repertorio;

  /// Pronta, a escolhida na folha "Treinar".
  final SessaoDeTreino sessao;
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
  );
  late final _arvore = ValueNotifier<ArvoreDoRepertorio>(widget.sessao.arvore);
  final _base = ValueNotifier<BaseDeAberturas?>(null);
  bool _virado = false;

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

  Future<void> _verLista() async {
    if (_ocupado) return;
    _ocupado = true;
    final repetir = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TelaDeRever(
          repertorio: widget.repertorio,
          rodada: _controle.rodada,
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
      ? CorpoDoFim(
          numeros: _controle.rodada.numeros,
          paraRever: _controle.rodada.paraRever(_arvore.value).length,
          aoContinuar: () {
            if (!_ocupado) _controle.continuar();
          },
          aoVerLista: () => unawaited(_verLista()),
          aoRepetir: () => unawaited(_repetir()),
          aoConcluir: () => fecharRota<void>(context),
        )
      : CorpoDoTreino(
          controle: _controle,
          virado: _virado,
          aoVirar: () => setState(() => _virado = !_virado),
        );
}
