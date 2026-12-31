import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show NormalMove, Side;
import 'package:material_ui/material_ui.dart';

import '../dominio/repertorio.dart';
import '../dominio/treino.dart' show ResultadoDoLance;
import '../l10n/app_localizations.dart';
import 'aprender_pecas.dart' show corDoFeito;
import 'barra_de_pedacos.dart';
import 'efeito_do_resultado.dart';
import 'estudo_vista.dart' show corDasSetas;
import 'fichas_da_linha.dart';
import 'motor_bloco.dart' show comAFonte;
import 'prova_controle.dart';

const _acertou = Annotation(symbol: '✓', color: Color(0xFF2E7D32));
const _errou = Annotation(symbol: '✗', color: Color(0xFFB3261E));

/// As perguntas da prova (R12b), de cima para baixo: a barra com um pedaço por
/// pergunta, o placar, o tabuleiro, a linha e a frase, e "Não sei". Com pouca
/// altura, o tabuleiro diminui, e o que está embaixo dele rola.
class CorpoDaProva extends StatelessWidget {
  const CorpoDaProva({
    super.key,
    required this.controle,
    required this.tabuleiro,
    required this.cor,
  });

  final ControleDaProva controle;
  final ChessboardController tabuleiro;
  final CorDoRepertorio cor;

  @override
  Widget build(BuildContext context) {
    final marca = controle.marca;
    final corpo = SafeArea(
      top: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _andamento(context),
          Expanded(
            child: LayoutBuilder(
              builder: (context, espaco) {
                final lado = [
                  espaco.maxWidth,
                  math.max(
                    espaco.maxHeight * 0.45,
                    espaco.maxHeight - comAFonte(context, 150),
                  ),
                ].reduce(math.min);
                return Column(
                  children: [
                    Chessboard(
                      key: const Key('prova-tabuleiro'),
                      size: lado,
                      controller: tabuleiro,
                      settings: ChessboardSettings(
                        animationDuration: controle.velocidade.animacao,
                      ),
                      orientation: cor == CorDoRepertorio.brancas
                          ? Side.white
                          : Side.black,
                      shapes: _seta,
                      annotations: {
                        if (marca != null)
                          marca.casa: marca.certo ? _acertou : _errou,
                      },
                      onMove: (lance, {viaDragAndDrop}) =>
                          controle.jogar(lance),
                    ),
                    Expanded(child: _embaixo(context)),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
            child: Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                key: const Key('prova-nao-sei'),
                onPressed: controle.fase == FaseDaProva.pergunta
                    ? controle.naoSei
                    : null,
                child: Text(AppLocalizations.of(context).naoSei),
              ),
            ),
          ),
        ],
      ),
    );
    return Stack(
      children: [
        corpo,
        // Por cima só depois do erro e na parada: o toque que fez o lance errado
        // não pode já pular a espera dele. O que está embaixo ainda rola.
        if (controle.fase == FaseDaProva.errado ||
            controle.fase == FaseDaProva.parada)
          Positioned.fill(
            child: GestureDetector(
              key: const Key('prova-seguir'),
              behavior: HitTestBehavior.translucent,
              onTap: controle.tocar,
            ),
          ),
      ],
    );
  }

  Set<Shape> get _seta {
    final resposta = controle.resposta;
    if (resposta == null || controle.acertou) return const {};
    final NormalMove(:from, :to) = NormalMove.fromUci(resposta.lance.uci);
    return {Arrow(color: corDasSetas, orig: from, dest: to)};
  }

  Widget _andamento(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final vermelho = cores.brightness == Brightness.light
        ? const Color(0xFFC62828)
        : const Color(0xFFF2B8B5);
    final prova = controle.prova;
    final respostas = prova.respostas;
    final certas = textos.certasNaProva(prova.certos);
    const letra = TextStyle(fontSize: 12.3);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: Semantics(
        label: textos.perguntaFalada(controle.numero, prova.total, certas),
        excludeSemantics: true,
        child: Column(
          children: [
            BarraDePedacos([
              for (var i = 0; i < prova.total; i++)
                if (i < respostas.length)
                  respostas[i].resultado == ResultadoDoLance.certo
                      ? corDoFeito(context)
                      : vermelho
                else
                  i == respostas.length
                      ? cores.primary
                      : cores.secondaryContainer,
            ], altura: 7),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(
                  child: Text(
                    textos.perguntaNDeM(controle.numero, prova.total),
                    key: const Key('prova-numero'),
                    style: letra,
                  ),
                ),
                Text(certas, key: const Key('prova-certas'), style: letra),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _embaixo(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final fichas = controle.fichas;
    final ultimo = controle.ultimoNumerado;
    final adversario = cor == CorDoRepertorio.brancas
        ? CorDoRepertorio.pretas
        : CorDoRepertorio.brancas;
    const forte = TextStyle(fontWeight: FontWeight.w600);
    return ListView(
      // Outra pergunta começa do alto.
      key: ValueKey(controle.numero),
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      children: [
        if (controle.fase != FaseDaProva.parada)
          FichasDaLinha(
            fichas: fichas,
            atual: fichas.length - 1,
            aoTocar: null,
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: controle.fase == FaseDaProva.parada
              ? FraseDaParada(textos.provaCompleta, cor: corDoFeito(context))
              : Text.rich(
                  TextSpan(
                    children: controle.fase == FaseDaProva.adversario
                        ? [
                            TextSpan(
                              text: adversario == CorDoRepertorio.brancas
                                  ? textos.asBrancasJogam
                                  : textos.asPretasJogam,
                            ),
                          ]
                        : controle.fase == FaseDaProva.errado
                        ? [
                            TextSpan(
                              text: textos.eraOLance(controle.era),
                              style: forte,
                            ),
                          ]
                        : [
                            if (ultimo != null)
                              TextSpan(
                                text:
                                    '${textos.jogaramOLance(adversario.name, ultimo)} ',
                              ),
                            TextSpan(text: textos.qualEOSeuLance, style: forte),
                          ],
                  ),
                  key: const Key('prova-frase'),
                  style: TextStyle(fontSize: 15, color: cores.onSurface),
                ),
        ),
        if (controle.fase == FaseDaProva.pergunta)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
            child: Text(
              textos.valeOPrimeiroLance,
              style: TextStyle(fontSize: 12.8, color: cores.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}
