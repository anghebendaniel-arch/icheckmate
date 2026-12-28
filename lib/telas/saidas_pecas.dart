import 'package:material_ui/material_ui.dart';

import 'conferir_selos.dart' show letraPequena;

/// O ícone, o título e o texto de baixo; com [aoTocar], também a seta (C03).
class LinhaComIcone extends StatelessWidget {
  const LinhaComIcone({
    super.key,
    required this.icone,
    required this.titulo,
    required this.embaixo,
    this.aoTocar,
    this.respiro = const EdgeInsets.symmetric(vertical: 8),
  });

  final IconData icone;
  final String titulo;

  /// Nulo: só o título.
  final String? embaixo;
  final VoidCallback? aoTocar;
  final EdgeInsets respiro;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return InkWell(
      onTap: aoTocar,
      child: Padding(
        padding: respiro,
        child: Row(
          children: [
            Icon(icone, size: 22, color: cores.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: TextStyle(fontSize: 15, color: cores.onSurface),
                  ),
                  if (embaixo case final embaixo?)
                    Text(embaixo, style: letraPequena(context)),
                ],
              ),
            ),
            if (aoTocar != null)
              Icon(Icons.chevron_right, color: cores.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
