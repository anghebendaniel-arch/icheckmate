import 'package:material_ui/material_ui.dart';

import '../dominio/niveis_da_abertura.dart';
import '../dominio/prova.dart' show perguntasDaProva, porCentoDaProva;
import '../l10n/app_localizations.dart';
import 'folha_de_ajuda.dart';
import 'medalha.dart';

/// "Como funcionam as medalhas", do "?" da tela da abertura (R12c). Os números
/// são os do enum e os da prova.
class AjudaDasMedalhas extends StatelessWidget {
  const AjudaDasMedalhas({super.key});

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return FolhaDeAjuda(
      titulo: textos.comoFuncionamAsMedalhas,
      texto: textos.medalhasTexto(perguntasDaProva, porCentoDaProva),
      chaveDoEntendi: const Key('medalhas-entendi'),
      children: [
        for (final nivel in NivelDaAbertura.values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Medalha(nivel, altura: 48, ganha: true),
                const SizedBox(width: 12),
                Expanded(child: _doNivel(context, textos, nivel)),
              ],
            ),
          ),
        const SizedBox(height: 8),
        const _ParaSempre(),
        const SizedBox(height: 10),
        Text(
          textos.ajudaDoLivro,
          key: const Key('ajuda-do-livro'),
          style: estiloDaAjuda(context),
        ),
      ],
    );
  }

  Widget _doNivel(
    BuildContext context,
    AppLocalizations textos,
    NivelDaAbertura nivel,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        textos.nomeDoNivel(nivel.name),
        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
      ),
      Text(
        nivel == NivelDaAbertura.values.first
            ? textos.medalhaPrimeira(nivel.umaEmCada, nivel.ateOLance)
            : textos.medalhaSeguinte(nivel.umaEmCada, nivel.ateOLance),
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}

/// O quadro verde do fim.
class _ParaSempre extends StatelessWidget {
  const _ParaSempre();

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final claro = Theme.of(context).brightness == Brightness.light;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: claro ? const Color(0xFFE8F3E8) : const Color(0xFF1F3A21),
        borderRadius: const BorderRadius.all(Radius.circular(13)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              Icons.verified,
              size: 22,
              color: claro ? const Color(0xFF2E7D32) : const Color(0xFF81C784),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: textos.medalhaParaSempre,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(text: ' ${textos.medalhaRevisao}'),
                  ],
                ),
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.35,
                  color: claro
                      ? const Color(0xFF1B3D1D)
                      : const Color(0xFFCFE8CF),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
