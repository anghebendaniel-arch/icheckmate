import 'package:material_ui/material_ui.dart';

import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'cartao_de_repertorio.dart';

// Os estados de Meus treinos sem lista: vazio, sem resultado, banco que não
// abre e banco de versão mais nova (saíram de meus_treinos.dart na P01b).

/// O banco não abriu (repertórios ou resumos): o erro já foi ao
/// Diagnóstico. [bancoMaisNovo]: o arquivo é de uma versão mais nova do app.
class FalhaAoAbrirOBanco implements Exception {
  const FalhaAoAbrirOBanco({required this.bancoMaisNovo});

  final bool bancoMaisNovo;
}

/// Banco gravado por uma versão mais nova do app: "Atualize o iCheckmate".
class AvisoDeBancoMaisNovo extends StatelessWidget {
  const AvisoDeBancoMaisNovo({super.key});

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.system_update,
              size: 44,
              color: tema.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              textos.atualizeOICheckmate,
              key: const Key('banco-mais-novo'),
              style: const TextStyle(fontSize: 20),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              textos.bancoMaisNovo,
              style: TextStyle(
                fontSize: 15,
                color: tema.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class TextoNoCentro extends StatelessWidget {
  const TextoNoCentro(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        texto,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    ),
  );
}

/// Sem repertórios fora da lixeira. No centro da tela; se não couber (deitado,
/// fonte grande), rola.
class SemRepertorios extends StatelessWidget {
  const SemRepertorios({super.key, required this.aoVerProntos, this.emCima});

  /// "Ver repertórios prontos" (R05).
  final VoidCallback aoVerProntos;

  /// A faixa da Revisão do dia, com repertórios só em Aprender (R14).
  final Widget? emCima;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, medidas) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: medidas.maxHeight),
        child: Column(
          mainAxisAlignment: emCima == null
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            if (emCima case final emCima?)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                child: emCima,
              ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: _conteudo(context),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _conteudo(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Opacity(
          opacity: 0.55,
          child: MiniTabuleiro(lado: 120, cor: CorDoRepertorio.brancas),
        ),
        const SizedBox(height: 16),
        Text(
          textos.nenhumRepertorioAinda,
          style: tema.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          textos.toqueEmCriar,
          style: tema.textTheme.bodyMedium?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        FilledButton.tonalIcon(
          key: const Key('ver-prontos'),
          onPressed: aoVerProntos,
          icon: const Icon(Icons.auto_stories_outlined),
          label: Text(textos.verRepertoriosProntos),
        ),
      ],
    );
  }
}
