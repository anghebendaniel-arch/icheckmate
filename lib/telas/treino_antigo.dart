import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/ramo_mais_fraco.dart';
import '../dominio/repertorio.dart';
import '../dominio/rodada_do_treino.dart';
import '../dominio/tipo_de_treino.dart';
import '../dominio/treino_antigo.dart';
import '../l10n/app_localizations.dart';
import 'avaliacoes_do_treino.dart';
import 'campos_do_repertorio.dart';
import 'cartao_de_repertorio.dart';
import 'meus_treinos_estados.dart';
import 'treino_datas.dart';
import 'treino_fim.dart';
import 'treino_lista.dart';
import 'treino_para_rever.dart';

/// O fim de um treino guardado (T18): os números dele, a lista para rever e
/// "Repetir os N" e o ramo mais fraco (T19), com a árvore de agora. Abre na hora; o corpo espera a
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
    required this.acoes,
    required this.preferencias,
    required this.motor,
    required this.treinar,
  });

  final Repertorio repertorio;
  final TreinoGuardado treino;
  final DateTime Function() agora;
  final Future<List<RespostaGuardada>> Function() lerRespostas;
  final Future<ArvoreDoRepertorio> Function() lerArvore;
  final Future<BaseDeAberturas> Function() carregarAberturas;

  final Preferencias preferencias;

  /// Avalia os lances da lista (T22).
  final MotorDeAnalise motor;
  final AcoesParaRever acoes;

  /// Termina na volta.
  final Future<void> Function(RodadaDoTreino) treinar;

  @override
  State<TelaDoTreinoAntigo> createState() => _TelaDoTreinoAntigoState();
}

class _TelaDoTreinoAntigoState extends State<TelaDoTreinoAntigo> {
  final _base = ValueNotifier<BaseDeAberturas?>(null);
  late final AvaliacoesDoTreino _avaliacoes;

  /// Os dois nulos até a leitura chegar.
  TreinoAntigo? _treino;
  ValueNotifier<ArvoreDoRepertorio>? _arvore;
  bool _falhou = false;

  /// A lista ou outro treino está aberto, ou a árvore é relida.
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    _avaliacoes = AvaliacoesDoTreino(
      widget.motor,
      widget.preferencias,
      uso: UsoDoMotor.treinar,
    );
    unawaited(_ler());
    widget.carregarAberturas().then(
      (base) {
        if (mounted) setState(() => _base.value = base);
      },
      onError: (Object erro, StackTrace pilha) {
        // Sem a base, a lista fica sem os nomes, e o fim, sem o ramo.
        relatarErro(erro, pilha, AcaoDoApp.carregarAberturas);
      },
    );
  }

  @override
  void dispose() {
    _avaliacoes.dispose();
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
    final repetir = await mostrarLancesParaRever(
      context,
      ListaParaRever(
        repertorio: widget.repertorio,
        treino: treino,
        arvore: _arvore!,
        base: _base,
        avaliacoes: _avaliacoes,
        acoes: widget.acoes,
        relerArvore: _relerArvore,
      ),
      data: data,
    );
    _ocupado = false;
    if (mounted && repetir) await _repetir(treino);
  }

  Future<void> _repetir(TreinoAntigo treino) => _treinar(
    (arvore) => switch (treino.sessaoParaRepetir(arvore, sorteio: Random())) {
      final sessao? => RodadaDoTreino(sessao, tipo: TipoDeTreino.repeticao),
      null => null,
    },
  );

  Future<void> _treinarORamo(
    TreinoAntigo treino,
    RamoMaisFraco ramo,
    BaseDeAberturas base,
  ) => _treinar(
    (arvore) => ramo.treinar(
      arvore,
      treino,
      base,
      tamanho: widget.preferencias.tamanho.lances,
      sorteio: Random(),
    ),
  );

  /// O treino por cima; na volta, este continua com os mesmos números.
  Future<void> _treinar(
    RodadaDoTreino? Function(ArvoreDoRepertorio) criar,
  ) async {
    if (_ocupado) return;
    _ocupado = true;
    await _relerArvore();
    // Saiu da tela enquanto a árvore era relida.
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) {
      _ocupado = false;
      return;
    }
    // Nula se os lances saíram do repertório: o fim já mostra sem eles.
    final rodada = criar(_arvore!.value);
    if (rodada != null) {
      await widget.treinar(rodada);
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
    final base = _base.value;
    final paraRever = treino.paraRever(arvore.value);
    final ramo =
        base == null ||
            widget.treino.tipo == TipoDeTreino.ramoMaisFraco ||
            widget.treino.tipo == TipoDeTreino.variante ||
            widget.treino.tipo == TipoDeTreino.prova
        ? null
        : RamoMaisFraco.de(paraRever, base);
    return CorpoDoFim(
      numeros: treino.numeros,
      paraRever: paraRever.length,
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
      continuar: null,
      ramo: ramo == null
          ? null
          : (
              nome: ramo.nome,
              quantos: ramo.quantos,
              aoTocar: () => unawaited(_treinarORamo(treino, ramo, base!)),
            ),
      aoVerLista: () => unawaited(_verLista(treino)),
      aoRepetir: () => unawaited(_repetir(treino)),
      aoConcluir: () => fecharRota<void>(context),
    );
  }
}
