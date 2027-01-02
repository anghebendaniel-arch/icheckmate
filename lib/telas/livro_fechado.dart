import 'package:material_ui/material_ui.dart';

import '../dominio/andamento_da_abertura.dart';
import '../dominio/livro_da_abertura.dart';
import '../l10n/app_localizations.dart';
import 'livro_aba.dart' show ListaDoLivro;
import 'medalha.dart';
import 'relevo.dart';

/// A aba Livro antes da 1ª medalha (R17): o que ele é, o que falta para abrir, o
/// começo da lista, apagado, e os dois caminhos.
class LivroFechado extends StatelessWidget {
  const LivroFechado(
    this.livro, {
    super.key,
    required this.andamento,
    required this.aoAbrirMesmoAssim,
    required this.aoContinuar,
  });

  final LivroDaAbertura livro;
  final AndamentoDaAbertura andamento;
  final VoidCallback aoAbrirMesmoAssim;
  final VoidCallback aoContinuar;

  /// Quantas linhas da lista aparecem.
  static const _linhas = 2;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    // O 1º que a abertura tem: numa com poucas partidas, não é o Bronze.
    final nivel = andamento.mapa.niveis.first;
    final faltam =
        andamento.mapa.variantes[nivel]!.length - andamento.feitasEm(nivel);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            key: const Key('livro-fechado'),
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DecoratedBox(
                  decoration: relevoDoCartao(context),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    child: Column(
                      children: [
                        Medalha(nivel, altura: 92, ganha: false),
                        const SizedBox(height: 8),
                        Text(
                          textos.livroAbreComONivel(nivel.name),
                          key: const Key('livro-abre-com'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          textos.livroTeoriaInteira(
                            livro.total,
                            livro.treinadas(andamento.treinados),
                          ),
                          key: const Key('livro-teoria-inteira'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.4,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          textos.livroFaltaParaAbrir(faltam),
                          key: const Key('livro-falta'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Só para dar uma ideia do que vem.
                ExcludeSemantics(
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.45,
                      child: ListaDoLivro(
                        livro.variantes.take(_linhas).toList(),
                        treinados: andamento.treinados,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(
                  key: const Key('livro-continuar'),
                  onPressed: aoContinuar,
                  child: Text(textos.continuarONivel(nivel.name)),
                ),
                TextButton(
                  key: const Key('livro-abrir'),
                  onPressed: aoAbrirMesmoAssim,
                  child: Text(textos.abrirMesmoAssim),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
