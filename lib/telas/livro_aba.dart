import 'package:material_ui/material_ui.dart';

import '../dominio/andamento_da_abertura.dart';
import '../dominio/livro_da_abertura.dart';
import '../dominio/nome_da_variante.dart';
import '../l10n/app_localizations.dart';
import 'aprender_busca.dart';
import 'aprender_legenda.dart';
import 'livro_cartao.dart';
import 'livro_fechado.dart';
import 'livro_linha.dart';
import 'meus_treinos_estados.dart' show TextoNoCentro;
import 'relevo.dart';

/// A que a pessoa tocou na lista do Livro. [daVolta]: a da sessão de que ela
/// acabou de voltar, que só continua escolhida se ainda falta algo nela.
typedef TocadaNoLivro = ({NomeDaVariante nome, bool daVolta});

/// A aba Livro de uma abertura de Aprender (R17): a teoria inteira, uma linha por
/// variante, da mais comum entre mestres à mais rara. Antes da 1ª medalha, o que
/// falta para ele abrir.
class AbaDoLivro extends StatelessWidget {
  const AbaDoLivro({
    super.key,
    required this.livro,
    required this.falha,
    required this.andamento,
    required this.aberto,
    required this.tocada,
    required this.busca,
    required this.aoTocar,
    required this.aoAprender,
    required this.aoAbrirMesmoAssim,
    required this.aoContinuar,
  });

  /// Nulo até a conta acabar.
  final LivroDaAbertura? livro;

  /// O que dizer se a conta falhou.
  final String? falha;
  final AndamentoDaAbertura andamento;
  final bool aberto;
  final TocadaNoLivro? tocada;
  final BuscaDaEscolhida busca;
  final ValueChanged<VarianteDoLivro> aoTocar;
  final ValueChanged<VarianteDoLivro> aoAprender;
  final VoidCallback aoAbrirMesmoAssim;
  final VoidCallback aoContinuar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final livro = this.livro;
    if (livro == null) return _aviso(falha ?? textos.contandoATeoria);
    if (livro.total == 0) {
      return _aviso(livroQueSai(textos, livro) ?? textos.teoriaNaoPassaDaqui);
    }
    if (!aberto) {
      return LivroFechado(
        livro,
        andamento: andamento,
        aoAbrirMesmoAssim: aoAbrirMesmoAssim,
        aoContinuar: aoContinuar,
      );
    }
    final treinados = andamento.treinados;
    final escolhida = _escolhida(livro);
    busca.levar(
      escolhida.nome,
      // Só o que falta para ela aparecer: o cartão do alto fica à vista.
      regras: const [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ],
    );
    return LayoutBuilder(
      builder: (context, espaco) => Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              key: const Key('livro-lista'),
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AltoDoLivro(livro, treinados: treinados),
                  const SizedBox(height: 10),
                  LinhaDaLegenda(
                    const LivrinhoDaLegenda(),
                    textos.legendaDosMestres,
                  ),
                  const SizedBox(height: 8),
                  ListaDoLivro(
                    livro.variantes,
                    treinados: treinados,
                    escolhida: escolhida,
                    chaveDaEscolhida: busca.chave,
                    aoTocar: aoTocar,
                  ),
                ],
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: espaco.maxHeight / 2),
            child: CartaoDoLivro(
              escolhida,
              livro: livro,
              treinados: treinados,
              aoAprender: () => aoAprender(escolhida),
            ),
          ),
        ],
      ),
    );
  }

  VarianteDoLivro _escolhida(LivroDaAbertura livro) {
    final treinados = andamento.treinados;
    final daTocada = switch (tocada) {
      null => null,
      (:final nome, :final daVolta) => switch (livro.variante(nome)) {
        final v? when !daVolta || !v.feita(treinados) => v,
        _ => null,
      },
    };
    return daTocada ?? livro.aVez(treinados)!;
  }

  /// Com a letra grande ou deitado, rola.
  static Widget _aviso(String texto) => Center(
    child: SingleChildScrollView(
      key: const Key('livro-aviso'),
      child: TextoNoCentro(texto),
    ),
  );
}

/// As linhas do Livro, num cartão só.
class ListaDoLivro extends StatelessWidget {
  const ListaDoLivro(
    this.variantes, {
    super.key,
    required this.treinados,
    this.escolhida,
    this.chaveDaEscolhida,
    this.aoTocar,
  });

  final List<VarianteDoLivro> variantes;
  final Set<int> treinados;
  final VarianteDoLivro? escolhida;
  final GlobalKey? chaveDaEscolhida;

  /// Nulo: só para ver.
  final ValueChanged<VarianteDoLivro>? aoTocar;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: relevoDoCartao(context),
    child: Material(
      type: MaterialType.transparency,
      borderRadius: cantosDoCartao,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, v) in variantes.indexed) ...[
            if (i > 0)
              Divider(
                height: 1,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            KeyedSubtree(
              key: identical(v, escolhida) ? chaveDaEscolhida : null,
              child: LinhaDoLivro(
                v,
                treinados: treinados,
                escolhida: identical(v, escolhida),
                aoTocar: switch (aoTocar) {
                  null => null,
                  final aoTocar => () => aoTocar(v),
                },
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
