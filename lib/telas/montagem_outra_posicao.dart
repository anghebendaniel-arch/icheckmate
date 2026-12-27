import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Move, Side;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/diagnostico.dart';
import '../dominio/linha_jogada.dart';
import '../dominio/montagem_do_repertorio.dart';
import '../dominio/rating_dos_adversarios.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'estudo_navegacao.dart';
import 'estudo_vista.dart';
import 'fichas_da_linha.dart';
import 'montagem_partes.dart';
import 'montagem_textos.dart';
import 'motor_bloco.dart' show comAFonte;
import 'nome_da_abertura.dart';

/// O tabuleiro diminui até aqui; daí em diante, a tela rola.
const _menorTabuleiro = 160.0;

/// Os dois botões do lado e os 5 de navegação.
const _alturaDosBotoes = 60.0 + 56.0;

/// As fichas e a contagem, que rolam no que sobra.
const _alturaDasFichas = 84.0;

/// O que a base tem da posição mostrada. [pergunta]: a 1ª etapa com alguma, e
/// quantos lances até o fim dela; nula se não dá para começar daqui.
typedef _Conta = ({
  int partidas,
  ({EtapaDaMontagem etapa, int lances})? pergunta,
});

/// "Começar de outra posição" (R09c): a pessoa joga os lances dos dois lados, da
/// posição inicial até onde a montagem começa. Nada é gravado aqui.
class TelaDeOutraPosicao extends StatefulWidget {
  const TelaDeOutraPosicao({
    super.key,
    required this.base,
    required this.faixa,
    required this.lado,
    required this.carregarAberturas,
    required this.aoComecar,
  });

  final BaseDeLances base;

  /// Nula: a pessoa ainda não escolheu.
  final FaixaDeRating? faixa;
  final CorDoRepertorio lado;
  final Future<BaseDeAberturas> Function() carregarAberturas;
  final ValueChanged<ComecoDaMontagem> aoComecar;

  @override
  State<TelaDeOutraPosicao> createState() => _TelaDeOutraPosicaoState();
}

class _TelaDeOutraPosicaoState extends State<TelaDeOutraPosicao> {
  /// A mesma a cada lance: o que ela já leu fica na memória.
  late final ConsultaDaBase _consulta = ConsultaDaBase(
    widget.base,
    widget.faixa ?? ratingDeFabrica,
  );
  final TextEditingController _nome = TextEditingController();

  /// A pessoa mexeu no nome: daí em diante, o texto é dela.
  bool _nomeDela = false;
  late CorDoRepertorio _lado = widget.lado;
  late bool _pretasEmbaixo = _lado == CorDoRepertorio.pretas;
  LinhaJogada _linha = LinhaJogada.inicial();
  BaseDeAberturas? _aberturas;

  /// Nula enquanto a conta da posição mostrada não chega.
  _Conta? _conta;
  late final ChessboardController _tabuleiro = ChessboardController(
    game: _dadosDoTabuleiro(),
  );

  @override
  void initState() {
    super.initState();
    widget.carregarAberturas().then(
      (base) {
        if (!mounted) return;
        setState(() {
          _aberturas = base;
          _sugerirNome();
        });
      },
      onError: (Object erro, StackTrace pilha) {
        // Sem a base, a sugestão é a linha numerada.
        relatarErro(erro, pilha, AcaoDoApp.carregarAberturas);
      },
    );
  }

  @override
  void dispose() {
    _tabuleiro.dispose();
    _nome.dispose();
    super.dispose();
  }

  GameData _dadosDoTabuleiro() => dadosDoTabuleiro(
    chaveDaPosicao(_linha.atual),
    _linha.ultimoLance,
    aceita: !_linha.terminou,
    lado: PlayerSide.both,
  );

  Abertura? get _abertura => _aberturas?.daLinha(_linha.ateAMostrada);

  void _sugerirNome() {
    if (_nomeDela) return;
    _nome.text = nomeSugerido(_abertura, _linha.sans.take(_linha.indice));
  }

  void _aoMover(Move lance) {
    final proxima = _linha.jogar(lance);
    if (proxima == null) return;
    if (!proxima.repete) return _irPara(proxima);
    // A peça volta: a gravação de uma linha que repete posição falharia.
    _tabuleiro.updatePosition(_dadosDoTabuleiro(), resetPremove: true);
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).lanceRepetePosicao),
        ),
      );
  }

  void _irPara(LinhaJogada linha) {
    setState(() {
      _linha = linha;
      _sugerirNome();
    });
    _tabuleiro.updatePosition(_dadosDoTabuleiro(), resetPremove: true);
    _recontar();
  }

  void _escolherLado(CorDoRepertorio lado) {
    setState(() {
      _lado = lado;
      _pretasEmbaixo = lado == CorDoRepertorio.pretas;
    });
    _recontar();
  }

  /// Com o lance já desenhado: a conta lê a base.
  void _recontar() {
    setState(() => _conta = null);
    if (_linha.noInicio) return;
    final (linha, lado) = (_linha, _lado);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !identical(linha, _linha) || lado != _lado) return;
      setState(() => _conta = _contar());
    });
  }

  _Conta _contar() {
    final montagem = MontagemDoRepertorio(
      consulta: _consulta,
      linha: linhaAteAMostrada(_linha),
      cor: _lado,
    );
    final etapa = montagem.semPartidas
        ? null
        : montagem.primeiraEtapa(ArvoreDoRepertorio.vazia);
    return (
      partidas: _consulta.lugar(montagem.comeco.chave).partidas,
      pergunta: etapa == null
          ? null
          : (
              etapa: etapa,
              lances: montagem.faltam(ArvoreDoRepertorio.vazia, etapa),
            ),
    );
  }

  void _comecar() {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    widget.aoComecar(
      ComecoDaMontagem(
        nome: limparNome(_nome.text),
        cor: _lado,
        lances: linhaAteAMostrada(_linha),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => fecharRota<void>(context)),
        titleSpacing: 0,
        title: Text(textos.comecarDeOutraPosicao),
      ),
      // Os avisos ficam por cima dele, e ele, por cima do teclado.
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(top: false, child: _embaixo(textos)),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, espaco) {
            final resto =
                _alturaDosBotoes + 50 + comAFonte(context, _alturaDasFichas);
            final altura = math.max(espaco.maxHeight, resto + _menorTabuleiro);
            return SingleChildScrollView(
              child: SizedBox(
                height: altura,
                child: _meio(math.min(espaco.maxWidth, altura - resto)),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _meio(double lado) => Column(
    children: [
      EscolhaDoLado(lado: _lado, aoEscolher: _escolherLado),
      NomeDaAbertura(
        abertura: _abertura,
        posicaoInicial: _linha.noInicio || _aberturas == null,
      ),
      Chessboard(
        key: const Key('outra-tabuleiro'),
        size: lado,
        controller: _tabuleiro,
        orientation: _pretasEmbaixo ? Side.black : Side.white,
        onMove: (lance, {viaDragAndDrop}) => _aoMover(lance),
      ),
      NavegacaoDoEstudo(
        aoVirar: () => setState(() => _pretasEmbaixo = !_pretasEmbaixo),
        aoIrAoInicio: _ir(_linha.irAoInicio()),
        aoVoltar: _ir(_linha.voltar()),
        aoAvancar: _ir(_linha.avancar()),
        aoIrAoFim: _ir(_linha.irAoFim()),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 8),
          children: [
            FichasDaLinha(
              fichas: _linha.fichas,
              atual: _linha.indice - 1,
              aoTocar: (i) => _irPara(_linha.irPara(i + 1)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text.rich(
                _oQueTemDaqui(),
                key: const Key('outra-partidas'),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  /// Ir para [destino]; se não muda nada, botão apagado.
  VoidCallback? _ir(LinhaJogada destino) =>
      identical(destino, _linha) ? null : () => _irPara(destino);

  /// "27 mil partidas na sua faixa · etapa 1, uns 11 lances".
  TextSpan _oQueTemDaqui() {
    final textos = AppLocalizations.of(context);
    final estilo = TextStyle(
      fontSize: 13.5,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    if (_linha.noInicio) {
      return TextSpan(text: textos.jogueAteOndeComecar, style: estilo);
    }
    final conta = _conta;
    if (conta == null) return const TextSpan();
    final pergunta = conta.pergunta;
    if (pergunta == null) {
      return TextSpan(text: textos.poucasPartidasVolte, style: estilo);
    }
    final quantas = quantasPartidas(textos, conta.partidas);
    return comNegrito(
      textos.partidasDaPosicao(
        quantas,
        conta.partidas < 999500 ? 'mil' : 'milhao',
        widget.faixa == null
            ? textos.naFaixaDe(nomeDaFaixa(textos, ratingDeFabrica))
            : textos.naSuaFaixa,
        pergunta.etapa.numero,
        pergunta.lances,
      ),
      quantas,
      estilo,
    );
  }

  Widget _embaixo(AppLocalizations textos) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            key: const Key('outra-nome'),
            controller: _nome,
            maxLength: limiteDoNome,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: textos.nomeDoRepertorio,
              border: const OutlineInputBorder(),
              isDense: true,
              counterText: '',
            ),
            onChanged: (_) => setState(() => _nomeDela = true),
          ),
        ),
        const SizedBox(width: 10),
        FilledButton(
          key: const Key('outra-comecar'),
          onPressed: _conta?.pergunta != null && nomeValido(_nome.text)
              ? _comecar
              : null,
          child: Text(textos.conferirComecar),
        ),
      ],
    ),
  );
}
