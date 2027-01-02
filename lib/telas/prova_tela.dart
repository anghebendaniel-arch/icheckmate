import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Move;
import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/andamento_da_abertura.dart';
import '../dominio/arvore.dart' show chaveInicial;
import '../dominio/diagnostico.dart';
import '../dominio/gravador_do_treino.dart';
import '../dominio/niveis_da_abertura.dart';
import '../dominio/prova.dart';
import '../dominio/repertorio.dart';
import '../dominio/treino.dart' show LanceTreinado;
import '../dominio/velocidade_do_treino.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart' show fecharRota;
import 'efeito_do_resultado.dart';
import 'estudo_vista.dart' show dadosDoTabuleiro;
import 'medalha.dart';
import 'prova_controle.dart';
import 'prova_corpo.dart';
import 'prova_resultado.dart';
import 'titulo_da_barra.dart';

/// A prova de um nível de Aprender (R12b), das perguntas ao resultado. Cada
/// resposta é gravada na hora, como num treino.
class TelaDaProva extends StatefulWidget {
  const TelaDaProva({
    super.key,
    required this.repertorio,
    required this.andamento,
    required this.nivel,
    required this.velocidade,
    required this.comecar,
    required this.repetir,
    this.oLivroAbriu,
    this.sortear = sortearProva,
  });

  final Repertorio repertorio;

  /// O de quando ela abriu.
  final AndamentoDaAbertura andamento;
  final NivelDaAbertura nivel;
  final VelocidadeDoTreino velocidade;

  /// Quem guarda as respostas de uma prova nova.
  final GravadorDoTreino Function() comecar;

  /// Põe no lugar desta tela o treino só dos lances com estes ids.
  final void Function(Set<int>) repetir;

  /// O cartão "O Livro abriu" (R17), se passar nesta prova o abre.
  final WidgetBuilder? oLivroAbriu;

  final List<PosicaoDaVariante> Function(AndamentoDaAbertura, NivelDaAbertura)
  sortear;

  @override
  State<TelaDaProva> createState() => _TelaDaProvaState();
}

class _TelaDaProvaState extends State<TelaDaProva> {
  late ControleDaProva _controle = _nova();
  late GravadorDoTreino _gravador = widget.comecar();
  late final ChessboardController _tabuleiro = ChessboardController(
    game: _dados(),
  );
  bool _naoGuardado = false;

  /// "Repetir" ou o ✕ já tocado: um toque só.
  bool _saiu = false;

  ControleDaProva _nova() {
    final nova = ControleDaProva(
      Prova(widget.nivel, widget.sortear(widget.andamento, widget.nivel)),
      velocidade: widget.velocidade,
      aoResponder: _gravar,
      aoAcabar: () => unawaited(_acabar(_gravador)),
    )..addListener(_aoMudar);
    _antes = nova.fase;
    return nova;
  }

  /// O resultado não pode piscar: a medalha dele já fica lida.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final altura in [medalhaQuePassou, medalhaQueNaoPassou]) {
      unawaited(
        precacheImage(Medalha.imagem(context, widget.nivel, altura), context),
      );
    }
  }

  @override
  void dispose() {
    _controle
      ..removeListener(_aoMudar)
      ..dispose();
    _tabuleiro.dispose();
    super.dispose();
  }

  /// A fase que o tabuleiro mostra.
  FaseDaProva? _antes;

  void _aoMudar() {
    final antes = _antes;
    final fase = _antes = _controle.fase;
    if (!_controle.noFim) {
      _tabuleiro.updatePosition(
        _dados(),
        // Cada pergunta é de outro lugar, e a peça do erro só volta à casa. A do
        // adversário anda antes de a pergunta valer (R14c).
        animate:
            fase == FaseDaProva.certo ||
            antes == FaseDaProva.adversario && fase == FaseDaProva.pergunta,
      );
    }
    setState(() {});
  }

  /// A posição da pergunta, a de antes do lance do adversário ou, com o lance
  /// certo, a de depois dele.
  GameData _dados() {
    final ultimo = _controle.ultimo;
    final resposta = _controle.resposta;
    final jogado = resposta == null || !_controle.acertou
        ? null
        : resposta.lance;
    return dadosDoTabuleiro(
      jogado == null
          ? ultimo?.destino ?? chaveInicial
          : widget.andamento.mapa.arvore
                .posicaoPorId(jogado.paraPosicaoId)!
                .chave,
      switch (jogado?.uci ?? ultimo?.uci) {
        null => null,
        final uci => Move.parse(uci),
      },
      aceita: _controle.fase == FaseDaProva.pergunta,
      lado: widget.repertorio.cor == CorDoRepertorio.brancas
          ? PlayerSide.white
          : PlayerSide.black,
    );
  }

  void _gravar(LanceTreinado resposta) {
    final total = _controle.prova.total;
    unawaited(
      _esperar(_gravador.responder(resposta, linhas: total, pedidos: total)),
    );
  }

  /// Com falha, a prova segue, e a resposta espera a próxima gravação.
  Future<void> _esperar(Future<void> gravacao) async {
    try {
      await gravacao;
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.gravarTreino);
    }
  }

  Future<void> _acabar(GravadorDoTreino gravador) async {
    await _esperar(gravador.gravarOQueFalta());
    if (!mounted || gravador != _gravador) return;
    setState(() => _naoGuardado = gravador.faltaGravar);
  }

  void _deNovo() {
    if (_saiu) return;
    final antes = _controle..removeListener(_aoMudar);
    _gravador = widget.comecar();
    _naoGuardado = false;
    _controle = _nova();
    antes.dispose();
    _aoMudar();
  }

  void _repetir() {
    if (_saiu) return;
    _saiu = true;
    widget.repetir(_controle.prova.errados);
  }

  void _concluir() => _saiu ? null : fecharRota<void>(context);

  /// O ✕ e o voltar do Android.
  Future<void> _fechar() async {
    if (_controle.fase == FaseDaProva.parada) return _controle.tocar();
    if (_controle.noFim) {
      if (!_controle.fimRecente) _concluir();
      return;
    }
    if (_controle.prova.respostas.isEmpty) return _concluir();
    final textos = AppLocalizations.of(context);
    final sai = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(textos.sairDaProva),
        content: Text(textos.sairDaProvaTexto),
        actions: [
          TextButton(
            key: const Key('prova-sair'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(textos.sair),
          ),
          TextButton(
            key: const Key('prova-continuar'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(textos.continuarAProva),
          ),
        ],
      ),
    );
    if ((sai ?? false) && mounted) _concluir();
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final direto = _controle.noFim
        ? !_controle.fimRecente
        : _controle.fase != FaseDaProva.parada &&
              _controle.prova.respostas.isEmpty;
    return PopScope(
      canPop: direto,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) unawaited(_fechar());
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            key: const Key('prova-fechar'),
            tooltip: textos.fecharAProva,
            onPressed: () => unawaited(_fechar()),
            icon: const Icon(Icons.close),
          ),
          titleSpacing: 0,
          title: TituloDaBarra(
            textos.provaDoNivel(textos.nomeDoNivel(widget.nivel.name)),
            embaixo: widget.repertorio.nome,
            chaveDeBaixo: const Key('prova-repertorio'),
          ),
        ),
        body: _controle.noFim
            ? EfeitoDoResultado(
                key: ValueKey(_controle),
                child: ResultadoDaProva(
                  prova: _controle.prova,
                  andamento: widget.andamento,
                  nomeDoRepertorio: widget.repertorio.nome,
                  naoGuardado: _naoGuardado,
                  oLivroAbriu: widget.oLivroAbriu,
                  aoConcluir: _concluir,
                  aoRepetir: _repetir,
                  aoFazerDeNovo: _deNovo,
                ),
              )
            : CorpoDaProva(
                controle: _controle,
                tabuleiro: _tabuleiro,
                cor: widget.repertorio.cor,
              ),
      ),
    );
  }
}
