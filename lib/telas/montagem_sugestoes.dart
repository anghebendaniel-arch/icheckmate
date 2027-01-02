import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/repertorio.dart';
import '../dominio/sugestoes_da_montagem.dart';
import '../l10n/app_localizations.dart';
import 'montagem_controle.dart';
import 'montagem_etiquetas.dart';
import 'montagem_lance_novo.dart';
import 'montagem_linha.dart';
import 'montagem_textos.dart';
import 'motor_bloco.dart';
import 'relevo_do_botao.dart';

/// Da frase da pergunta, com a letra comum.
const _alturaDaPergunta = 28.0;

/// Embaixo do tabuleiro: o lance do adversário com o "Mais N" ao lado, e as
/// sugestões. Rola. Na espera (R09d), a frase do passo no lugar da pergunta e,
/// enquanto o lance da pessoa anda, as linhas de antes, com a dele marcada.
class SugestoesDaMontagem extends StatelessWidget {
  const SugestoesDaMontagem({
    super.key,
    required this.controle,
    required this.base,
  });

  final ControleDaMontagem controle;

  /// Nula: sem o nome das variantes.
  final BaseDeAberturas? base;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final espera = controle.espera;
    if (espera != null && espera.passo != PassoDaEspera.guardado) {
      return ListView(children: [_emCima(context, _fraseDaEspera(context))]);
    }
    final respondida = espera?.respondida;
    final LinhasNaTela(:aVista, :reserva, :mais) =
        respondida?.linhas ?? controle.sugestoes;
    final comTodas = respondida?.comTodas ?? controle.comTodas;
    LinhaDaSugestao linha(Sugestao s) => respondida == null
        ? LinhaDaSugestao.daPergunta(s, controle: controle, base: base)
        : LinhaDaSugestao.respondida(
            s,
            respondida: respondida,
            base: base,
            deMestres: controle.deMestres,
          );
    return ListView(
      // A mesma na espera: a lista fica onde a pessoa a rolou.
      key: ValueKey((respondida?.aqui ?? controle.aqui).chave),
      padding: const EdgeInsets.only(bottom: 4),
      children: [
        if (respondida != null)
          _emCima(context, _fraseDaEspera(context))
        else
          _emCima(
            context,
            controle.presa == null
                ? Text.rich(
                    _frase(context, controle),
                    key: const Key('montagem-pergunta'),
                  )
                : FaixaDoLanceNovo(_faixa(context, controle)),
            maisN: mais.isEmpty || comTodas
                ? null
                : TextButton(
                    key: const Key('montagem-mais'),
                    style: TextButton.styleFrom(
                      minimumSize: Size(0, comAFonte(context, 28)),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.standard,
                    ),
                    onPressed: controle.verMais,
                    child: Text(textos.maisSugestoes(mais.length)),
                  ),
          ),
        if (respondida?.semStockfish ?? controle.semStockfish)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              margemDaLinha,
              0,
              margemDaLinha,
              4,
            ),
            child: Text.rich(
              _semStockfish(context),
              key: const Key('montagem-sem-stockfish'),
            ),
          ),
        for (final (i, s) in aVista.indexed) ...[
          if (i == reserva) LinhaReservada(apagada: respondida != null),
          linha(s),
        ],
        if (reserva == aVista.length)
          LinhaReservada(apagada: respondida != null),
        if (comTodas)
          for (final s in mais) linha(s),
      ],
    );
  }

  /// A linha de cima. Com a letra grande, o "Mais N" desce.
  Widget _emCima(BuildContext context, Widget frase, {Widget? maisN}) =>
      ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: comAFonte(context, _alturaDaPergunta),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: margemDaLinha, right: 6),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [frase, ?maisN],
          ),
        ),
      );

  Widget _fraseDaEspera(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final MomentoDaEspera(:passo, :respondida) = controle.espera!;
    final brancas = controle.comeco.cor == CorDoRepertorio.pretas;
    final numerado = respondida.numerado;
    final (frase, negrito) = switch (passo) {
      PassoDaEspera.guardado => (textos.lanceFoiGuardado(numerado), numerado),
      PassoDaEspera.outraLinha => (textos.agoraOutraLinha, textos.outraLinha),
      PassoDaEspera.maisAdiante => (textos.maisAdianteNestaLinha, ''),
      PassoDaEspera.adversario => (
        brancas ? textos.asBrancasJogam : textos.asPretasJogam,
        '',
      ),
    };
    return Text.rich(
      comNegrito(frase, negrito, _letraDaFrase(context)),
      key: const Key('montagem-espera'),
    );
  }
}

/// A altura da pergunta e das 4 linhas inteiras em [largura] (R09c), com a
/// letra de [context]: é o que o tabuleiro deixa livre. A frase é uma comum, e
/// não a de agora, para o tabuleiro não mudar de tamanho de uma pergunta para a
/// outra, na espera nem nos avisos (R09d): com uma mais comprida, as linhas
/// rolam. Só a falha do Stockfish muda a altura.
double alturaDasSugestoes(
  BuildContext context,
  ControleDaMontagem controle, {
  required double largura,
}) {
  final textos = AppLocalizations.of(context);
  Size medir(InlineSpan texto, double maximo) {
    final pintor = TextPainter(
      text: TextSpan(
        style: DefaultTextStyle.of(context).style,
        children: [texto],
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: maximo);
    final tamanho = pintor.size;
    pintor.dispose();
    return tamanho;
  }

  final cabe = largura - margemDaLinha - 6;
  const parte = 0.45;
  final frase = controle.presa == null
      ? medir(
          comNegrito(
            textos.asBrancasJogaram(_lanceComum, textoDaParte(textos, parte)),
            _lanceComum,
            _letraDaFrase(context),
          ),
          cabe,
        )
      : FaixaDoLanceNovo.tamanho(
          cabe,
          (cabe) => medir(
            FaixaDoLanceNovo.textoDe(
              context,
              adversario: CorDoRepertorio.brancas,
              lance: (numerado: _lanceComum, parte: parte),
              deMestres: controle.deMestres,
            ),
            cabe,
          ),
        );
  // O botão conta mesmo quando não aparece: os lances reprovados mudam o N, e o
  // tabuleiro não pode dançar.
  final botao = medir(
    TextSpan(
      text: textos.maisSugestoes(maximoDeSugestoes),
      style: letraDoBotao(context),
    ),
    cabe,
  );
  final linha = comAFonte(context, _alturaDaPergunta);
  final pergunta = frase.width + botao.width + 16 <= cabe
      ? math.max(linha, frase.height)
      : frase.height + linha;
  final aviso =
      controle.espera?.respondida.semStockfish ?? controle.semStockfish
      ? medir(_semStockfish(context), largura - 2 * margemDaLinha).height + 4
      : 0;
  // Um lance pode ter as três etiquetas; se não cabem, uma linha fica maior.
  final etiquetas = IconeDaSugestao.values.fold(
    8.0,
    (soma, tipo) => soma + EtiquetaDaSugestao.largura(context, tipo),
  );
  final daLinha =
      largura -
      margemDaLinha -
      comAFonte(context, 42) -
      entreACaixaEOLance -
      aDireitaDaLinha;
  final quebra = etiquetas <= daLinha
      ? 0
      : comAFonte(context, EtiquetaDaSugestao.altura) + 2;
  return pergunta +
      aviso +
      (linhasDaBase + 1) * comAFonte(context, alturaDaLinha) +
      quebra +
      4;
}

/// "As brancas jogaram 2. Bf4 (21%). Sua vez.", com o lance em negrito.
TextSpan _frase(BuildContext context, ControleDaMontagem controle) {
  final textos = AppLocalizations.of(context);
  final brancas = controle.comeco.cor == CorDoRepertorio.pretas;
  final lance = controle.lanceDoAdversario;
  final frase = switch (lance) {
    null => textos.suaVezSo,
    (:final numerado, parte: null) =>
      brancas
          ? textos.asBrancasJogaramSo(numerado)
          : textos.asPretasJogaramSo(numerado),
    (:final numerado, :final parte?) =>
      brancas
          ? textos.asBrancasJogaram(numerado, textoDaParte(textos, parte))
          : textos.asPretasJogaram(numerado, textoDaParte(textos, parte)),
  };
  return comNegrito(frase, lance?.numerado ?? '', _letraDaFrase(context));
}

TextSpan _faixa(BuildContext context, ControleDaMontagem controle) =>
    FaixaDoLanceNovo.textoDe(
      context,
      adversario: controle.comeco.cor == CorDoRepertorio.brancas
          ? CorDoRepertorio.pretas
          : CorDoRepertorio.brancas,
      lance: controle.lanceDoAdversario,
      deMestres: controle.deMestres,
    );

TextStyle _letraDaFrase(BuildContext context) =>
    TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface);

/// O da frase que reserva a altura.
const _lanceComum = '5. Nxd5';

TextSpan _semStockfish(BuildContext context) => TextSpan(
  text: AppLocalizations.of(context).semOStockfishAgora,
  style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.error),
);
