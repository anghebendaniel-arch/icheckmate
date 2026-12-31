/// Quanto o painel do treino precisa de altura (E01b), para o tabuleiro ter um
/// tamanho só na pergunta, no comentário e no fim da linha. Sem a barra de
/// gestos do Android.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'etapas_pecas.dart';
import 'medida_do_texto.dart';
import 'motor_bloco.dart';
import 'motor_painel.dart';
import 'relevo_do_botao.dart';
import 'treino_aviso.dart';

/// O texto das mensagens do treino.
const tamanhoDaMensagem = 14.5;

/// Em volta da mensagem, em cima e embaixo; com o botão que muda de onde sai a
/// próxima linha, menos embaixo dela.
const respiroDaMensagem = (cima: 6.0, baixo: 10.0, baixoComBotao: 4.0);

/// Em cima e embaixo da faixa da etapa (R14c).
const respiroDaFaixa = 8.0;

/// Dos lados da mensagem e entre ela e o botão.
const ladosDaMensagem = 14.0;
const antesDoBotaoDaMensagem = 12.0;

/// O botão que muda de onde sai a próxima linha, com o espaço embaixo.
const alturaDoBotaoDeMudar = 36.0;
const embaixoDoBotaoDeMudar = 6.0;

/// Embaixo da avaliação do lance errado (T22).
const embaixoDaAvaliacao = 6.0;

/// O lance mais comprido que se espera no fim de uma linha.
const _lanceComprido = '10… Nbxd7+';

/// O do adversário, numa pergunta.
const _lanceDaPergunta = '10. Nxf6+';

/// O motor aberto: o que a pergunta precisa (o ícone, o bloco inteiro e 2
/// linhas de mensagem). No comentário e no fim da linha, o bloco pode rolar.
double alturaDoPainelComMotor(
  BuildContext context,
  int linhas,
  double largura, {
  bool comFaixa = false,
}) =>
    fimDoIconeDoPainel(context) +
    alturaDoBlocoDoMotor(context, linhas) +
    math.max(
      2 * _linhaDaMensagem(context) +
          respiroDaMensagem.cima +
          respiroDaMensagem.baixo,
      comFaixa ? _alturaDaFaixa(context, largura) : 0,
    ) +
    _folga;

/// O motor fechado: o ícone e a mensagem maior, a do fim da linha com "Mudar
/// para o começo" ou a do lance errado com a avaliação (T22).
double alturaDoPainelSemMotor(
  BuildContext context,
  double largura, {
  bool comFaixa = false,
}) {
  final textos = AppLocalizations.of(context);
  final botao = medirTexto(
    context,
    TextSpan(text: textos.proximaLinha, style: letraDoBotao(context)),
  ).width;
  // Os lados do FilledButton: 24, menos com a fonte grande.
  final ladosDoBotao = ButtonStyleButton.scaledPadding(
    const EdgeInsets.symmetric(horizontal: 24),
    const EdgeInsets.symmetric(horizontal: 12),
    const EdgeInsets.symmetric(horizontal: 6),
    MediaQuery.textScalerOf(context).scale(14) / 14,
  ).horizontal;
  final doTexto =
      largura -
      2 * ladosDaMensagem -
      antesDoBotaoDaMensagem -
      botao -
      ladosDoBotao;
  final texto =
      [textos.aProximaSaiDe(_lanceComprido), textos.aProximaSaiDoComeco]
          .map(
            (saiDe) => medirTexto(
              context,
              TextSpan(
                style: const TextStyle(fontSize: tamanhoDaMensagem),
                children: [
                  TextSpan(
                    text: textos.linhaCompleta,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: ' $saiDe'),
                ],
              ),
              largura: math.max(0, doTexto),
            ).height,
          )
          .reduce(math.max);
  final doFimDaLinha =
      respiroDaMensagem.cima +
      math.max(kMinInteractiveDimension, texto) +
      respiroDaMensagem.baixoComBotao +
      alturaDoBotaoDeMudar +
      embaixoDoBotaoDeMudar;
  return fimDoIconeDoPainel(context) +
      [
        doFimDaLinha,
        _alturaDoAviso(context, largura),
        if (comFaixa) _alturaDaFaixa(context, largura),
      ].reduce(math.max) +
      _folga;
}

/// A pergunta na faixa da etapa (R14c).
double _alturaDaFaixa(BuildContext context, double largura) {
  final textos = AppLocalizations.of(context);
  return 2 * respiroDaFaixa +
      FaixaDaEtapa.altura(
        context,
        largura,
        comeco: textos.deMemoria,
        resto: [
          textos.jogaramOLance('brancas', _lanceDaPergunta),
          textos.qualEOSeuLance,
        ],
      );
}

/// O lance errado, com a avaliação embaixo.
double _alturaDoAviso(BuildContext context, double largura) {
  final textos = AppLocalizations.of(context);
  final dentro = math.max(0.0, largura - 2 * ladosDaMensagem);
  final texto = medirTexto(
    context,
    TextSpan(
      style: const TextStyle(fontSize: tamanhoDaMensagem),
      children: [
        TextSpan(
          text: textos.naoEstaNesteRepertorio(_lanceComprido),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        TextSpan(text: ' ${textos.tenteDeNovo}'),
      ],
    ),
    largura: dentro,
  ).height;
  return respiroDaMensagem.cima +
      texto +
      respiroDaMensagem.baixo +
      alturaDaLinhaDoAviso(context, dentro) +
      embaixoDaAvaliacao;
}

/// Para o arredondamento das linhas de texto.
const _folga = 2.0;

double _linhaDaMensagem(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(tamanhoDaMensagem) *
    (DefaultTextStyle.of(context).style.height ?? 1.43);
