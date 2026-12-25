import 'package:material_ui/material_ui.dart';

import '../dominio/esperas_do_rei.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';

/// O cartão "Trocar esperas por planos" da tela de importar (R08b): quantas
/// idas e voltas do rei viram planos num repertório da [cor], e a chave. O
/// cartão inteiro muda a chave; [aoMudar] nulo: apagado.
class CartaoDosPlanos extends StatelessWidget {
  const CartaoDosPlanos({
    super.key,
    required this.planos,
    required this.cor,
    required this.ligado,
    required this.aoMudar,
  });

  final PgnComPlanos planos;
  final CorDoRepertorio cor;
  final bool ligado;
  final ValueChanged<bool>? aoMudar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final aoMudar = this.aoMudar;
    final adversario = cor == CorDoRepertorio.brancas
        ? CorDoRepertorio.pretas
        : CorDoRepertorio.brancas;
    // Um elemento só para a acessibilidade, com o estado da chave.
    return MergeSemantics(
      child: Material(
        key: const Key('trocar-planos'),
        color: cores.surfaceContainerLow,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoMudar == null ? null : () => aoMudar(!ligado),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Opacity(
                    opacity: aoMudar == null ? 0.38 : 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.flag_outlined,
                              size: 16,
                              color: cores.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                textos.trocarEsperasPorPlanos,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: cores.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          textos.idasEVoltasViramPlanos(
                            planos.lancesDoRei,
                            adversario.name,
                            planos.planos,
                          ),
                          style: TextStyle(
                            fontSize: 13,
                            color: cores.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Switch(value: ligado, onChanged: aoMudar),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
