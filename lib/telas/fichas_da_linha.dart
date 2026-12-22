import 'package:material_ui/material_ui.dart';

/// As fichas de uma linha ("1. e4", "e5", "2. Nf3"), com a ficha [atual]
/// destacada (A03: no estudo, a última; no Tabuleiro livre, a da posição
/// mostrada; -1 = nenhuma). Chaves `ficha-<i>`. Sem fichas, nada.
class FichasDaLinha extends StatelessWidget {
  const FichasDaLinha({
    super.key,
    required this.fichas,
    required this.atual,
    required this.aoTocar,
  });

  final List<String> fichas;
  final int atual;

  /// Nula: nada acontece ao tocar.
  final ValueChanged<int>? aoTocar;

  @override
  Widget build(BuildContext context) {
    if (fichas.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
      child: Wrap(
        spacing: 3,
        runSpacing: 3,
        children: [
          for (var i = 0; i < fichas.length; i++)
            _Ficha(
              key: Key('ficha-$i'),
              texto: fichas[i],
              atual: i == atual,
              aoTocar: aoTocar == null ? null : () => aoTocar!(i),
            ),
        ],
      ),
    );
  }
}

class _Ficha extends StatelessWidget {
  const _Ficha({
    super.key,
    required this.texto,
    required this.atual,
    required this.aoTocar,
  });

  final String texto;
  final bool atual;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return InkWell(
      onTap: aoTocar,
      borderRadius: const BorderRadius.all(Radius.circular(6)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: atual ? cores.secondaryContainer : null,
          borderRadius: const BorderRadius.all(Radius.circular(6)),
        ),
        child: Text(
          texto,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: atual ? FontWeight.w600 : null,
            color: atual ? cores.onSecondaryContainer : cores.onSurface,
          ),
        ),
      ),
    );
  }
}
