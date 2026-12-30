import 'package:dartchess/dartchess.dart' show Move;
import 'package:material_ui/material_ui.dart';

import '../dominio/linha_do_estudo.dart' show lanceNumerado;
import '../dominio/niveis_da_abertura.dart';
import '../dominio/repertorio.dart';
import '../dominio/sessao_da_variante.dart';
import '../dominio/sugestoes_da_montagem.dart';
import '../l10n/app_localizations.dart';
import 'cartao_de_repertorio.dart' show MiniTabuleiro;
import 'montagem_etiquetas.dart';
import 'montagem_textos.dart';
import 'relevo.dart';

/// "Aparece em 19 de cada 100 partidas desta abertura."; abaixo de 2%, "em 1 de
/// cada 120".
String textoDaChance(AppLocalizations textos, double chance) {
  if (chance < 0.02) {
    return textos.apareceEmUmaDeCada((1 / chance / 10).round() * 10);
  }
  final deCem = (chance * 100).round();
  return deCem == 100 ? textos.apareceEmTodas : textos.apareceEmCadaCem(deCem);
}

/// O cartão de baixo de uma abertura (R14): a variante escolhida e o botão que a
/// treina. Com pouca altura, o que está em cima do botão rola.
class CartaoDaVariante extends StatelessWidget {
  const CartaoDaVariante(
    this.variante, {
    super.key,
    required this.andamento,
    required this.aoTreinar,
  });

  final VarianteDoNivel variante;
  final AndamentoDaAbertura andamento;
  final VoidCallback aoTreinar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final feita = andamento.feita(variante);
    final botao = feita ? FilledButton.tonal : FilledButton.new;
    final relevo = relevoDoCartao(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: relevo.color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          for (final s in relevo.boxShadow!)
            BoxShadow(
              color: s.color,
              blurRadius: s.blurRadius,
              offset: -s.offset,
            ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  // Outra variante começa do alto.
                  key: ValueKey((variante.nivel, variante.nome)),
                  child: _corpo(context, textos, feita: feita),
                ),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: 46,
                  minWidth: double.infinity,
                ),
                child: botao(
                  key: const Key('aprender-treinar'),
                  onPressed: aoTreinar,
                  child: Text(feita ? textos.treinarDeNovo : textos.treinar),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _corpo(
    BuildContext context,
    AppLocalizations textos, {
    required bool feita,
  }) {
    final onde = variante.maisProvavel.posicao;
    final ultimo = onde.lance;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MiniTabuleiro(
          lado: 92,
          cor: variante.cor,
          fen: onde.chave,
          ultimoLance: ultimo == null ? null : Move.parse(ultimo.uci),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DefaultTextStyle.merge(
            style: const TextStyle(fontSize: 12.4, height: 1.3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nomeDaVariante(textos, variante),
                  key: const Key('aprender-nome'),
                  style: const TextStyle(
                    fontSize: 16.5,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (variante.semNomeProprio)
                  Text(
                    textos.semNomeProprio(
                      variante.cor == CorDoRepertorio.brancas
                          ? CorDoRepertorio.pretas.name
                          : CorDoRepertorio.brancas.name,
                    ),
                    key: const Key('aprender-sem-nome'),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                const SizedBox(height: 4),
                if (feita)
                  Text(textos.jaTreinouAVariante)
                else if (variante.jaSabida(andamento.treinados))
                  ..._volta(context, textos)
                else
                  ..._nova(textos),
                if (!feita) ?_quantos(textos),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _volta(BuildContext context, AppLocalizations textos) {
    final antes = variante.ultimoDeAntes;
    return [
      Text(textos.jaSabeAteOLance(antes)),
      Text(
        variante.ultimoLance > antes
            ? textos.agoraVaiAteO(variante.ultimoLance)
            : textos.agoraMaisRespostas(variante.posicoes.length),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 4),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.schedule,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 5),
          Expanded(child: Text(textos.comecaDoLanceUm)),
        ],
      ),
    ];
  }

  List<Widget> _nova(AppLocalizations textos) {
    final mapa = andamento.mapa;
    final consulta = mapa.montagem.consulta;
    return [
      Text(textoDaChance(textos, variante.chance)),
      Text(
        textos.profundidadeDaVariante(
          mapa.profundidade(variante),
          variante.ultimoLance,
        ),
      ),
      const SizedBox(height: 6),
      Wrap(
        spacing: 10,
        runSpacing: 6,
        children: [
          for (final l in variante.primeirosLances(consulta))
            _Lance(
              l,
              sugestao: sugestaoDoLance(
                consulta,
                l.posicao,
                mapa.arvore,
                l.lance,
              ),
            ),
        ],
      ),
    ];
  }

  /// Nulo se os que faltam escolher cabem numa vez.
  Widget? _quantos(AppLocalizations textos) {
    final faltam = porMontar(andamento.mapa, variante);
    if (faltam <= perguntasPorVez) return null;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(textos.faltamEAgora(faltam, perguntasPorVez)),
    );
  }
}

/// Um lance da variante, com o porquê: cheio, se já está no repertório.
class _Lance extends StatelessWidget {
  const _Lance(this.lance, {required this.sugestao});

  final LanceDaVariante lance;
  final Sugestao sugestao;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: lance.guardado ? cores.secondaryContainer : null,
            border: Border.all(
              color: lance.guardado
                  ? cores.secondaryContainer
                  : cores.outlineVariant,
            ),
            borderRadius: const BorderRadius.all(Radius.circular(8)),
          ),
          child: Text(
            lanceNumerado(lance.posicao.caminho.length, lance.lance.san),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: lance.guardado ? cores.onSecondaryContainer : null,
            ),
          ),
        ),
        for (final icone in [
          if (sugestao.ehTeoria) IconeDaSugestao.teoria,
          if (sugestao.ehMaisJogado) IconeDaSugestao.maisJogado,
        ])
          Container(
            margin: const EdgeInsets.only(left: 4),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: icone.fundo,
              borderRadius: const BorderRadius.all(Radius.circular(6)),
            ),
            child: Icon(
              icone.icone,
              size: 14,
              color: icone.cor,
              semanticLabel: icone.nome(textos),
            ),
          ),
      ],
    );
  }
}
