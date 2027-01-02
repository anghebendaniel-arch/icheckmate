import 'package:dartchess/dartchess.dart' show Role, Side;
import 'package:material_ui/material_ui.dart';

import '../dominio/livro_da_abertura.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'aprender_bolinha.dart' show MarcaDaBolinha;
import 'aprender_pecas.dart';
import 'montagem_etiquetas.dart';
import 'montagem_textos.dart';
import 'relevo.dart';
import 'treino_anel.dart' show TracoDoAnel;

/// Uma variante na lista do Livro (R17): quanto dela já foi, com a peça do lance
/// do adversário, o nome, os lances e em quantas partidas de mestres ela aparece.
class LinhaDoLivro extends StatelessWidget {
  const LinhaDoLivro(
    this.variante, {
    super.key,
    required this.treinados,
    required this.escolhida,
    required this.aoTocar,
  });

  final VarianteDoLivro variante;
  final Set<int> treinados;
  final bool escolhida;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final total = variante.posicoes.length;
    final feita = variante.feita(treinados);
    final nome = nomeDaVariante(textos, variante);
    final parte = textoDaParte(textos, variante.chance);
    final lances = feita
        ? textos.livroVarianteCompleta(total)
        : textos.livroDaVariante(
            variante.treinadas(treinados),
            total,
            variante.ultimoLance,
          );
    final daTeoria = corDeTeoria(context);
    return Semantics(
      button: aoTocar != null,
      selected: escolhida,
      label: textos.livroVarianteFalada(nome, lances, parte),
      excludeSemantics: true,
      onTap: aoTocar,
      child: Ink(
        color: escolhida
            ? cores.secondaryContainer.withValues(alpha: 0.6)
            : null,
        child: InkWell(
          key: Key('livro-${variante.nomeNaTela}'),
          onTap: aoTocar,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                child: Row(
                  children: [
                    _Anel(variante, treinados: treinados),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nome,
                            style: const TextStyle(
                              fontSize: 14.5,
                              height: 1.25,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            lances,
                            style: TextStyle(
                              fontSize: 12.2,
                              height: 1.3,
                              fontWeight: feita ? FontWeight.w600 : null,
                              color: feita
                                  ? corDoFeito(context)
                                  : cores.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      IconeDaSugestao.teoria.icone,
                      size: 15,
                      color: daTeoria,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      parte,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: daTeoria,
                      ),
                    ),
                  ],
                ),
              ),
              if (escolhida)
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: 4,
                  child: ColoredBox(color: cores.primary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// O anel enche com os lances treinados; completa, fica verde, com um ✓.
class _Anel extends StatelessWidget {
  const _Anel(this.variante, {required this.treinados});

  final VarianteDoLivro variante;
  final Set<int> treinados;

  static const _lado = 46.0;
  static const _traco = 4.0;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final feita = variante.feita(treinados);
    final daPessoa = variante.cor == CorDoRepertorio.brancas
        ? Side.white
        : Side.black;
    final peca = variante.maisProvavel.pecaQueChegou;
    final verde = corDoFeito(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: feita ? fundoDoFeito(context) : fundoPorFazer(context),
          ),
          child: CustomPaint(
            foregroundPainter: TracoDoAnel(
              variante.treinadas(treinados) / variante.posicoes.length,
              largura: _traco,
              fundo: cores.outlineVariant,
              cor: feita ? verde : cores.primary,
            ),
            child: SizedBox.square(
              dimension: _lado,
              child: Center(
                child: PecaPequena(
                  peca ?? Role.pawn,
                  cor: peca == null ? daPessoa : daPessoa.opposite,
                  lado: 29,
                ),
              ),
            ),
          ),
        ),
        if (feita)
          Positioned(
            right: -3,
            bottom: -3,
            child: MarcaDaBolinha(
              Icons.check,
              fundo: verde,
              contorno: corDoCartao(context),
              cor: corDoCartao(context),
            ),
          ),
      ],
    );
  }
}
