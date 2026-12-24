import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../dominio/treino.dart';
import '../dominio/treino_antigo.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'cartao_de_repertorio.dart';
import 'meus_treinos_estados.dart';
import 'treino_datas.dart';
import 'treino_fim.dart';
import 'treino_lista.dart';

/// O fim de um treino guardado (T18): os números dele, a lista para rever e
/// "Repetir os N", com a árvore de agora. Abre na hora; o corpo espera a
/// leitura.
class TelaDoTreinoAntigo extends StatefulWidget {
  const TelaDoTreinoAntigo({
    super.key,
    required this.repertorio,
    required this.treino,
    required this.agora,
    required this.lerRespostas,
    required this.lerArvore,
    required this.carregarAberturas,
    required this.abrirEstudo,
    required this.repetir,
  });

  final Repertorio repertorio;
  final TreinoGuardado treino;
  final DateTime Function() agora;
  final Future<List<RespostaGuardada>> Function() lerRespostas;
  final Future<ArvoreDoRepertorio> Function() lerArvore;
  final Future<BaseDeAberturas> Function() carregarAberturas;

  /// Os dois terminam na volta.
  final Future<void> Function(LinhaDoEstudo) abrirEstudo;
  final Future<void> Function(SessaoDeTreino) repetir;

  @override
  State<TelaDoTreinoAntigo> createState() => _TelaDoTreinoAntigoState();
}

class _TelaDoTreinoAntigoState extends State<TelaDoTreinoAntigo> {
  final _base = ValueNotifier<BaseDeAberturas?>(null);

  /// Os dois nulos até a leitura chegar.
  TreinoAntigo? _treino;
  ValueNotifier<ArvoreDoRepertorio>? _arvore;
  bool _falhou = false;

  /// A lista ou a repetição está aberta, ou a árvore é relida.
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    unawaited(_ler());
    widget.carregarAberturas().then(
      (base) {
        if (mounted) _base.value = base;
      },
      onError: (Object erro, StackTrace pilha) {
        // Sem a base, a lista fica sem os nomes.
        relatarErro(erro, pilha, AcaoDoApp.carregarAberturas);
      },
    );
  }

  @override
  void dispose() {
    _arvore?.dispose();
    _base.dispose();
    super.dispose();
  }

  Future<void> _ler() async {
    try {
      final respostas = await widget.lerRespostas();
      final arvore = await widget.lerArvore();
      if (!mounted) return;
      setState(() {
        _treino = TreinoAntigo(widget.treino, widget.repertorio.cor, respostas);
        _arvore = ValueNotifier(arvore);
      });
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirTreinos);
      if (mounted) setState(() => _falhou = true);
    }
  }

  Future<void> _relerArvore() async {
    try {
      final arvore = await widget.lerArvore();
      if (mounted) setState(() => _arvore!.value = arvore);
    } catch (erro, pilha) {
      // Segue com a árvore que tinha.
      relatarErro(erro, pilha, AcaoDoApp.abrirRepertorio);
    }
  }

  Future<void> _verLista(TreinoAntigo treino) async {
    if (_ocupado) return;
    _ocupado = true;
    final data = dataDoTreino(
      AppLocalizations.of(context),
      widget.treino.primeiraRespostaEm,
      widget.agora(),
      noMeio: true,
    );
    final repetir = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TelaDeRever(
          repertorio: widget.repertorio,
          treino: treino,
          data: data,
          arvore: _arvore!,
          base: _base,
          abrirNoEstudo: (linha) async {
            await widget.abrirEstudo(linha);
            await _relerArvore();
          },
        ),
      ),
    );
    _ocupado = false;
    if (mounted && (repetir ?? false)) await _repetir(treino);
  }

  /// O treino por cima; na volta, este continua com os mesmos números.
  Future<void> _repetir(TreinoAntigo treino) async {
    if (_ocupado) return;
    _ocupado = true;
    await _relerArvore();
    // Saiu da tela enquanto a árvore era relida.
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) {
      _ocupado = false;
      return;
    }
    // Nula se os lances saíram do repertório: o fim já mostra sem eles.
    final sessao = treino.sessaoParaRepetir(_arvore!.value, sorteio: Random());
    if (sessao != null) {
      await widget.repetir(sessao);
      if (mounted) await _relerArvore();
    }
    _ocupado = false;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: BackButton(
        key: const Key('treino-antigo-voltar'),
        onPressed: () => fecharRota<void>(context),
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
          const SizedBox(width: 16),
        ],
      ),
    ),
    body: _corpo(context),
  );

  Widget _corpo(BuildContext context) {
    final textos = AppLocalizations.of(context);
    if (_falhou) return TextoNoCentro(textos.naoFoiPossivelAbrirOsTreinos);
    final treino = _treino;
    final arvore = _arvore;
    if (treino == null || arvore == null) return const SizedBox.shrink();
    return CorpoDoFim(
      numeros: treino.numeros,
      paraRever: treino.paraRever(arvore.value).length,
      embaixoDoResumo: [
        Text(
          dataDoTreino(
            textos,
            widget.treino.primeiraRespostaEm,
            widget.agora(),
          ),
          key: const Key('fim-data'),
          style: TextStyle(
            fontSize: 12.5,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
      aoContinuar: null,
      aoVerLista: () => unawaited(_verLista(treino)),
      aoRepetir: () => unawaited(_repetir(treino)),
      aoConcluir: () => fecharRota<void>(context),
    );
  }
}
