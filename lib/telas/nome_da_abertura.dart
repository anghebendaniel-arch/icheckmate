import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/linha_do_estudo.dart';
import '../l10n/app_localizations.dart';

/// O nome da abertura em 2 linhas (A01), num bloco de 50 dp que não muda de
/// altura: 1ª linha "`<ECO> <abertura>`" (ECO num selo), 2ª a ramificação.
/// [posicaoInicial]: "Posição inicial" na 1ª linha (na inicial ou enquanto a
/// base carrega). Sem [abertura]: o [semNome] ("Posição colada" ou "Posição
/// montada", no Tabuleiro livre) ou as 2 linhas vazias. Nome comprido diminui
/// até caber. O A03 reusa no Tabuleiro livre.
class NomeDaAbertura extends StatelessWidget {
  const NomeDaAbertura({
    super.key,
    required this.abertura,
    required this.posicaoInicial,
    this.semNome,
  });

  final Abertura? abertura;
  final bool posicaoInicial;
  final String? semNome;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final principal = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: cores.onSurface,
    );
    final a = posicaoInicial ? null : abertura;
    final Widget primeira;
    if (posicaoInicial) {
      primeira = Text(textos.posicaoInicial, style: principal);
    } else if (a == null) {
      primeira = switch (semNome) {
        final nome? => Text(nome, style: principal),
        null => const SizedBox.shrink(),
      };
    } else {
      primeira = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: cores.secondaryContainer,
              borderRadius: const BorderRadius.all(Radius.circular(6)),
            ),
            child: Text(
              a.eco,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: cores.onSecondaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(a.familia, style: principal),
        ],
      );
    }
    return SizedBox(
      height: 50,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _UmaLinha(key: const Key('estudo-nome-1'), child: primeira),
            _UmaLinha(
              key: const Key('estudo-nome-2'),
              child: Text(
                a?.ramificacao ?? '',
                style: TextStyle(fontSize: 14, color: cores.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Uma linha que diminui até caber, sem reticências.
class _UmaLinha extends StatelessWidget {
  const _UmaLinha({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 22,
    child: FittedBox(fit: BoxFit.scaleDown, child: child),
  );
}

/// A variante; sem ela, a família; sem nome ou sem a base, nada.
String? nomeDaVariante(BaseDeAberturas? base, List<String> chaves) =>
    switch (base?.daLinhaDeChaves(chaves)) {
      null => null,
      final a => a.ramificacao.isEmpty ? a.familia : a.ramificacao,
    };
