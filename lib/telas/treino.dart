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
import 'efeito_do_resultado.dart';
import 'motor_controle.dart';
import 'motor_na_tela.dart';
import 'titulo_da_barra.dart';
import 'treino_controle.dart';
import 'treino_corpo.dart';
import 'treino_datas.dart';
import 'treino_fim.dart';
import 'treino_grafico.dart';
import 'treino_guardar.dart';
import 'treino_lista.dart';
import 'treino_para_rever.dart';
import 'treino_revisao.dart';
import 'treino_tipo.dart';

/// O treino (T01b, T03, T04, T12, T14, T15), em tela cheia por cima do estudo
/// ou do treino antigo que se repete. O treino e o fim dele são a mesma rota;
/// a lista de lances para rever, o estudo aberto por ela e um treino do
/// gráfico vão por cima; a revisão de outro repertório (T07) entra no lugar. Cada resposta é gravada na hora (T06), sem a tela
/// esperar.
class TelaDoTreino extends StatefulWidget {
  const TelaDoTreino({
    super.key,
    required this.repertorio,
    required this.rodada,
    required this.treinos,
    required this.preferencias,
    required this.motor,
    required this.carregarAberturas,
    required this.lerArvore,
    required this.acoes,
  });

  final Repertorio repertorio;

  /// A escolhida na folha "Treinar", ou a que sai de um treino antigo.
  final RodadaDoTreino rodada;
  final TreinosDaTela treinos;
  final Preferencias preferencias;
  final MotorDeAnalise motor;
  final Future<BaseDeAberturas> Function() carregarAberturas;

  /// A árvore de agora: a pessoa pode mudar o repertório no estudo aberto
  /// pela lista.
  final Future<ArvoreDoRepertorio> Function() lerArvore;

  /// Vêm de quem abriu o treino, para este arquivo não importar o estudo.
  final AcoesParaRever acoes;

  @override
  State<TelaDoTreino> createState() => _TelaDoTreinoState();
}

class _TelaDoTreinoState extends State<TelaDoTreino>
    with GuardarOTreino, RevisaoNoFim, MotorNaTela {
  @override
  MotorDeAnalise get motorDaTela => widget.motor;
  @override
  Preferencias get preferenciasDoMotor => widget.preferencias;
  @override
  ControleDoMotor criarControleDoMotor() =>
      ControleDoMotor.doTreino(motorDaTela, preferenciasDoMotor);

  late final AvaliacoesDoTreino _avaliacoes = AvaliacoesDoTreino(
    widget.motor,
    widget.preferencias,
  );

  @override
  late final ControleDoTreino controle = ControleDoTreino(
    widget.rodada,
    widget.preferencias,
    motor,
    _avaliacoes,
    aoResponder: gravar,
    aoAcabar: () => unawaited(lerHistorico()),
  );
  late final _arvore = ValueNotifier<ArvoreDoRepertorio>(
    widget.rodada.sessao.arvore,
  );
  final _base = ValueNotifier<BaseDeAberturas?>(null);
  bool _virado = false;

  bool _saiu = false;

  @override
  void initState() {
    super.initState();
    widget.carregarAberturas().then(
      (base) {
        if (!mounted) return;
        _base.value = base;
        controle.base = base;
      },
      onError: (Object erro, StackTrace pilha) {
        // Sem a base, o nome fica "Posição inicial", como no estudo.
        relatarErro(erro, pilha, AcaoDoApp.carregarAberturas);
      },
    );
  }

  @override
  void dispose() {
    controle.dispose();
    _avaliacoes.dispose();
    _arvore.dispose();
    _base.dispose();
    super.dispose();
  }

  /// Do treino, sai direto só quem ainda não respondeu nada; do que saiu de um
  /// fim ("Repetir", "Continuar" ou o ramo), volta a esse fim.
  bool get _saiDireto =>
      controle.noFim ||
      (controle.sessao.respostas.isEmpty && controle.rodada.anterior == null);

  /// O ✕ e o voltar do Android durante o treino.
  void _sairDoTreino() {
    if (controle.noFim) return;
    if (controle.naParada) return controle.pularAParada();
    if (_saiDireto) return fecharRota<void>(context);
    if (controle.sessao.respostas.isEmpty) {
      controle.voltarAoFimAnterior();
    } else {
      controle.sairNoMeio();
    }
  }

  void _sairDoFim() {
    if (!controle.fimRecente) fecharRota<void>(context);
  }

  Future<void> _relerArvore() async {
    try {
      final arvore = await widget.lerArvore();
      if (!mounted) return;
      // Antes de a tela saber da árvore: o fim já mostra a conta nova.
      controle.rodada.seguirEm(arvore, sorteio: Random());
      _arvore.value = arvore;
    } catch (erro, pilha) {
      // Segue com a árvore que tinha.
      relatarErro(erro, pilha, AcaoDoApp.abrirRepertorio);
    }
  }

  /// Uma coluna do gráfico; a do treino que está na tela não faz nada.
  Future<void> _abrirAntigo(TreinoGuardado treino) async {
    if (ocupado || treino.id == gravador.treinoId) return;
    ocupado = true;
    await widget.treinos.abrirAntigo(treino);
    // O estudo aberto por lá pode ter mudado o repertório.
    if (mounted) await _relerArvore();
    ocupado = false;
    if (mounted) await relerHistorico();
  }

  Future<void> _verLista() async {
    if (ocupado) return;
    ocupado = true;
    final em = gravador.primeiraRespostaEm;
    final textos = AppLocalizations.of(context);
    final repetir = await mostrarLancesParaRever(
      context,
      ListaParaRever(
        repertorio: widget.repertorio,
        treino: controle.rodada,
        arvore: _arvore,
        base: _base,
        avaliacoes: _avaliacoes,
        acoes: widget.acoes,
        relerArvore: _relerArvore,
      ),
      data: em == null
          ? null
          : dataDoTreino(textos, em, widget.treinos.agora(), noMeio: true),
    );
    ocupado = false;
    if (mounted && repetir) await _repetir();
  }

  /// "Repetir os N".
  Future<void> _repetir() {
    final rodada = controle.rodada;
    return _comecarOutra((arvore) => rodada.repetir(arvore, sorteio: Random()));
  }

  /// O treino em pausa volta à mesma pergunta; o que acabou pelo tamanho segue
  /// em outro treino.
  Future<void> _continuar() {
    final rodada = controle.rodada;
    return _comecarOutra(
      (arvore) => rodada.continuar(
        arvore,
        tamanho: widget.preferencias.tamanho.lances,
        sorteio: Random(),
      ),
    );
  }

  Future<void> _treinarORamo(RamoMaisFraco ramo, BaseDeAberturas base) {
    final rodada = controle.rodada;
    return _comecarOutra(
      (arvore) => ramo.treinar(
        arvore,
        rodada,
        base,
        anterior: rodada,
        tamanho: widget.preferencias.tamanho.lances,
        sorteio: Random(),
      ),
    );
  }

  /// Sai deste fim para a rodada que [criar] monta com a árvore de agora. Nula
  /// se os lances saíram do repertório: o fim já mostra sem eles.
  Future<void> _comecarOutra(
    RodadaDoTreino? Function(ArvoreDoRepertorio) criar,
  ) async {
    if (ocupado) return;
    ocupado = true;
    await _relerArvore();
    ocupado = false;
    if (!mounted || _saiu) return;
    final nova = criar(_arvore.value);
    if (nova != null) controle.comecar(nova);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([controle, _arvore]),
    builder: (context, _) => PopScope(
      canPop: _saiDireto,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) return _sairDoTreino();
        _saiu = true;
        controle.parar();
      },
      child: Scaffold(appBar: _barra(context), body: _corpo()),
    ),
  );

  AppBar _barra(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final noFim = controle.noFim;
    return AppBar(
      // No treino, o que rola é o painel, longe da barra: ela não muda de cor.
      notificationPredicate: (rolagem) =>
          noFim && defaultScrollNotificationPredicate(rolagem),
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
            child: TituloDaBarra(
              widget.repertorio.nome,
              embaixo: textos.treinoETipo(
                textoDoTipoDeTreino(
                  textos,
                  controle.rodada.tipo,
                  controle.rodada.rotulo,
                ),
              ),
              chaveDeBaixo: const Key('treino-tipo'),
            ),
          ),
        ],
      ),
      actions: [
        if (!noFim)
          IconButton(
            key: const Key('treino-rever-linha'),
            tooltip: textos.reverALinha,
            onPressed: controle.podeRever ? controle.reverOuParar : null,
            icon: const Icon(Icons.replay),
          ),
      ],
    );
  }

  Widget _corpo() {
    if (controle.noFim) {
      return EfeitoDoResultado(
        // Outro fim: um de cada vez que ele abre.
        key: ValueKey(controle.fimAberto),
        efeito: controle.efeito,
        child: _fim(),
      );
    }
    final corpo = CorpoDoTreino(
      controle: controle,
      virado: _virado,
      aoVirar: () => setState(() => _virado = !_virado),
    );
    // Um toque em qualquer lugar pula a parada.
    return Stack(
      children: [
        corpo,
        if (controle.naParada)
          Positioned.fill(
            child: GestureDetector(
              key: const Key('treino-parada'),
              behavior: HitTestBehavior.opaque,
              onTap: controle.pularAParada,
            ),
          ),
      ],
    );
  }

  Widget _fim() {
    final historico = this.historico;
    final rodada = controle.rodada;
    final arvore = _arvore.value;
    final base = _base.value;
    final paraRever = rodada.paraRever(arvore);
    final paraContinuar = rodada.paraContinuar(arvore);
    final ramo =
        base == null ||
            rodada.tipo == TipoDeTreino.repeticao ||
            rodada.tipo == TipoDeTreino.ramoMaisFraco ||
            rodada.tipo == TipoDeTreino.variante ||
            rodada.tipo == TipoDeTreino.prova
        ? null
        : RamoMaisFraco.de(paraRever, base);
    return CorpoDoFim(
      numeros: rodada.numeros,
      paraRever: paraRever.length,
      marcados: paraRever
          .where((r) => rodada.marcaDe(r.resposta.lance.id) != null)
          .length,
      embaixoDoResumo: [
        if (naoGuardado) const AvisoDeNaoGuardado(),
        if (historico != null && historico.diasSeguidos >= 2)
          EtiquetaDosDias(dias: historico.diasSeguidos),
      ],
      grafico: historico == null || historico.treinos.length < 2
          ? null
          : GraficoDosTreinos(
              treinos: historico.treinos,
              aoTocar: (treino) => unawaited(_abrirAntigo(treino)),
            ),
      continuar: paraContinuar == null
          ? null
          : (
              faltam: paraContinuar.faltam,
              doRepertorio:
                  paraContinuar.outroTreino &&
                  paraContinuar.treino.tipo == TipoDeTreino.repertorioInteiro,
              aoTocar: () => unawaited(_continuar()),
            ),
      ramo: ramo == null
          ? null
          : (
              nome: ramo.nome,
              quantos: ramo.quantos,
              aoTocar: () => unawaited(_treinarORamo(ramo, base!)),
            ),
      voltas: voltas(arvore),
      proxima: opcaoDaProxima,
      aoVerLista: () => unawaited(_verLista()),
      aoRepetir: () => unawaited(_repetir()),
      aoConcluir: () => fecharRota<void>(context),
    );
  }
}
