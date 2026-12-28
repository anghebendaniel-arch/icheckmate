import 'package:chessground/chessground.dart' show ChessboardController;
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/arvore.dart' show chaveInicial;
import '../dominio/grupos_das_saidas.dart';
import '../dominio/posicao_da_saida.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'avaliar_lance.dart';
import 'estudo_vista.dart' show corDasSetas;
import 'nome_da_abertura.dart';
import 'partidas_textos.dart' show diaPerto;
import 'posicao_pecas.dart';
import 'saidas_item.dart';
import 'saidas_pecas.dart';
import 'saidas_textos.dart';
import 'treino_selos.dart';

/// O que uma posição das partidas mostra (C03), entre a barra e os botões.
class CorpoDaSaida extends StatelessWidget {
  const CorpoDaSaida({
    super.key,
    required this.item,
    required this.cor,
    required this.base,
    required this.agora,
    required this.tabuleiro,
    required this.avaliacao,
    required this.aoVerPartidas,
  });

  final PosicaoDaSaida item;

  /// A do repertório.
  final CorDoRepertorio cor;
  final ValueListenable<BaseDeAberturas?> base;
  final DateTime agora;
  final ChessboardController tabuleiro;

  /// A do lance da pessoa; nula enquanto não chega.
  final LanceAvaliado? avaliacao;
  final VoidCallback aoVerPartidas;

  static const _respiro = EdgeInsets.symmetric(horizontal: 14, vertical: 8);

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final divisoria = Divider(
      height: 1,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
    final posicao = item.posicao;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ValueListenableBuilder(
            valueListenable: base,
            builder: (_, base, _) => NomeDaAbertura(
              abertura: base?.daLinhaDeChaves([
                chaveInicial,
                for (final l in item.linha) l.destino,
              ]),
              posicaoInicial: item.linha.isEmpty,
            ),
          ),
          TabuleiroDaPosicao(
            controle: tabuleiro,
            cor: cor,
            setas: setasDaSaida(item, avaliacao),
          ),
          LancesDaPosicao(item.linha.map((l) => l.san)),
          ...switch (posicao) {
            VoceSaiu() => _voceSaiu(textos, divisoria),
            AdversarioSaiu() => [_semResposta(textos)],
            Demorou() => _demorou(textos, posicao, divisoria),
          },
          divisoria,
          LinhaComIcone(
            key: const Key('ver-as-partidas'),
            icone: Icons.schedule,
            titulo: textos.verAsPartidas(posicao.partidas.length),
            embaixo: switch (posicao) {
              VoceSaiu() => textos.quandoFoiAUltima(
                posicao.partidas.length,
                diaPerto(posicao.ultima, agora),
              ),
              AdversarioSaiu(:final respostas) => respostasDaPessoa(
                textos,
                item,
                respostas,
              ),
              Demorou() => null,
            },
            respiro: _respiro,
            aoTocar: aoVerPartidas,
          ),
        ],
      ),
    );
  }

  List<Widget> _voceSaiu(AppLocalizations textos, Widget divisoria) {
    final lance = item.paraAvaliar!;
    final r = avaliacao;
    final guardado = item.jogadoGuardado != null;
    return [
      for (final l in item.doRepertorio) ...[
        LinhaDoLance(
          cor: corDasSetas,
          lance: item.numerado(l.san),
          oQueE: textos.oDoSeuRepertorio,
        ),
        divisoria,
      ],
      LinhaDoLance(
        key: const Key('o-que-voce-jogou'),
        cor: corDoLanceDaPessoa(lance, r, guardado: guardado),
        lance: item.numerado(item.jogado!.san),
        oQueE: guardado
            ? textos.agoraTambemNoSeuRepertorio
            : textos.oQueVoceJogou,
        selo: guardado
            ? SeloVerde(textos.jaGuardado)
            : r?.avaliacao != null
            ? SeloDoLance(lance, r!)
            : null,
      ),
      if (item.repete && ehBom(lance, r)) const AvisoDeQueRepete(),
    ];
  }

  /// O lance do adversário em negrito, no meio da frase.
  Widget _semResposta(AppLocalizations textos) {
    final lance = lanceDoAdversario(item);
    final frase = textos.ladoJogouSemResposta(ladoDoAdversario(cor), lance);
    final onde = frase.indexOf(lance);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(fontSize: 15),
          children: [
            TextSpan(text: frase.substring(0, onde)),
            TextSpan(
              text: lance,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: frase.substring(onde + lance.length)),
          ],
        ),
        key: const Key('sem-resposta'),
      ),
    );
  }

  List<Widget> _demorou(
    AppLocalizations textos,
    Demorou posicao,
    Widget divisoria,
  ) => [
    for (final l in item.guardados) ...[
      LinhaDoLance(
        cor: corDasSetas,
        lance: item.numerado(l.san),
        oQueE: posicao.jogados.contains(l.uci)
            ? textos.doRepertorioEVoceJogou
            : textos.oDoSeuRepertorio,
      ),
      divisoria,
    ],
    LinhaComIcone(
      key: const Key('quanto-demorou'),
      icone: Icons.hourglass_empty,
      titulo: textos.tempoEmGeral(segundosInteiros(textos, posicao.tempo)),
      embaixo: textos.oSeuNormalE(segundosInteiros(textos, posicao.normal)),
      respiro: _respiro,
    ),
  ];
}
