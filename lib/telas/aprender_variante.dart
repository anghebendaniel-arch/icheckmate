import 'package:dartchess/dartchess.dart' show Move;
import 'package:material_ui/material_ui.dart';

import '../dominio/andamento_da_abertura.dart';
import '../dominio/linha_do_estudo.dart' show lanceNumerado;
import '../dominio/niveis_da_abertura.dart';
import '../dominio/sessao_da_variante.dart';
import '../dominio/sugestoes_da_montagem.dart';
import '../l10n/app_localizations.dart';
import 'aprender_moldura.dart';
import 'cartao_de_repertorio.dart' show MiniTabuleiro;
import 'montagem_etiquetas.dart';
import 'montagem_textos.dart';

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
/// treina.
class CartaoDaVariante extends StatelessWidget {
  const CartaoDaVariante(
    this.variante, {
    super.key,
    required this.andamento,
    required this.aoTreinar,
    this.noLivro = 0,
  });

  final VarianteDoNivel variante;
  final AndamentoDaAbertura andamento;
  final VoidCallback aoTreinar;

  /// Quantos lances dela faltam aprender no Livro (R17); 0: nada a dizer.
  final int noLivro;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final feita = andamento.feita(variante);
    final botao = feita ? FilledButton.tonal : FilledButton.new;
    return MolduraDeBaixo(
      chave: (variante.nivel, variante.nome),
      corpo: _corpo(context, textos, feita: feita),
      botao: botao(
        key: const Key('aprender-treinar'),
        onPressed: aoTreinar,
        child: Text(feita ? textos.treinarDeNovo : textos.treinar),
      ),
    );
  }

  Widget _corpo(
    BuildContext context,
    AppLocalizations textos, {
    required bool feita,
  }) {
    return CorpoDaVariante(
      variante,
      children: [
        if (feita)
          Text(textos.jaTreinouAVariante)
        else if (variante.jaSabida(andamento.treinados))
          ..._volta(context, textos)
        else
          ..._nova(context, textos),
        if (!feita) ?_quantos(textos),
        if (noLivro > 0) _NoLivro(noLivro),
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

  List<Widget> _nova(BuildContext context, AppLocalizations textos) {
    final mapa = andamento.mapa;
    final consulta = mapa.montagem.consulta;
    final lances = variante.primeirosLances(consulta);
    return [
      Text(textoDaChance(textos, variante.chance)),
      Text(
        textos.profundidadeDaVariante(
          mapa.profundidade(variante),
          variante.ultimoLance,
        ),
      ),
      const SizedBox(height: 6),
      // Na montagem, a seta pode ir para outro lance (R14c).
      if (lances.any((l) => !l.guardado))
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            textos.lancesMaisComuns,
            style: TextStyle(
              fontSize: 12.6,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      Wrap(
        spacing: 10,
        runSpacing: 6,
        children: [
          for (final l in lances)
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

/// O corpo do cartão de baixo de uma variante: a posição dela, o nome e os
/// [children].
class CorpoDaVariante extends StatelessWidget {
  const CorpoDaVariante(this.variante, {super.key, required this.children});

  final VarianteDeAprender variante;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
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
            style: textoNoCartaoDeBaixo,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nomeDaVariante(textos, variante),
                  key: const Key('aprender-nome'),
                  style: nomeNoCartaoDeBaixo,
                ),
                if (variante.nomeDoApp != null)
                  Text(
                    textos.nomeEDoApp(variante.nomeNaTela),
                    key: const Key('aprender-sem-nome'),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                const SizedBox(height: 4),
                ...children,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// "No livro: 107 lances a aprender".
class _NoLivro extends StatelessWidget {
  const _NoLivro(this.quantos);

  final int quantos;

  @override
  Widget build(BuildContext context) {
    final cor = corDeTeoria(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(IconeDaSugestao.teoria.icone, size: 16, color: cor),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              AppLocalizations.of(context).noLivroAAprender(quantos),
              key: const Key('aprender-no-livro'),
              style: TextStyle(fontWeight: FontWeight.w600, color: cor),
            ),
          ),
        ],
      ),
    );
  }
}
