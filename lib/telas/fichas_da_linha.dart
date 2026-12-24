import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';

/// As fichas de uma linha ("1. e4", "e5", "2. Nf3"), com a ficha [atual]
/// destacada (A03: no estudo, a última; no Tabuleiro livre, a da posição
/// mostrada; -1 = nenhuma). Chaves `ficha-<i>`. Sem fichas, nada. Com
/// [seguirAtual] (o "Rever a linha" do treino), a rolagem em volta anda até a
/// ficha destacada. As de [esperas] levam a bandeira depois do texto (R08a).
class FichasDaLinha extends StatelessWidget {
  const FichasDaLinha({
    super.key,
    required this.fichas,
    required this.atual,
    required this.aoTocar,
    this.seguirAtual = false,
    this.esperas = const {},
  });

  final List<String> fichas;
  final int atual;

  /// Nula: nada acontece ao tocar.
  final ValueChanged<int>? aoTocar;
  final bool seguirAtual;
  final Set<int> esperas;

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
            if (seguirAtual && i == atual)
              _TrazerParaATela(key: ValueKey(i), child: _ficha(i))
            else
              _ficha(i),
        ],
      ),
    );
  }

  Widget _ficha(int i) => _Ficha(
    key: Key('ficha-$i'),
    texto: fichas[i],
    // A linha sai da posição inicial: índice par, vez das brancas.
    espera: !esperas.contains(i)
        ? null
        : i.isEven
        ? CorDoRepertorio.brancas
        : CorDoRepertorio.pretas,
    atual: i == atual,
    aoTocar: aoTocar == null ? null : () => aoTocar!(i),
  );
}

/// Ao aparecer, rola a lista em volta até [child] ficar na tela.
class _TrazerParaATela extends StatefulWidget {
  const _TrazerParaATela({super.key, required this.child});

  final Widget child;

  @override
  State<_TrazerParaATela> createState() => _TrazerParaATelaState();
}

class _TrazerParaATelaState extends State<_TrazerParaATela> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(Scrollable.ensureVisible(context, alignment: 0.5));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Ficha extends StatelessWidget {
  const _Ficha({
    super.key,
    required this.texto,
    required this.espera,
    required this.atual,
    required this.aoTocar,
  });

  final String texto;

  /// Quem espera; nula se a ficha é de um lance.
  final CorDoRepertorio? espera;
  final bool atual;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final escrito = Text(
      texto,
      style: TextStyle(
        fontSize: 13.5,
        fontWeight: atual ? FontWeight.w600 : null,
        color: atual ? cores.onSecondaryContainer : cores.onSurface,
      ),
    );
    return InkWell(
      onTap: aoTocar,
      borderRadius: const BorderRadius.all(Radius.circular(6)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: atual ? cores.secondaryContainer : null,
          borderRadius: const BorderRadius.all(Radius.circular(6)),
        ),
        child: switch (espera) {
          null => escrito,
          final cor => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              escrito,
              if (texto.isNotEmpty) const SizedBox(width: 3),
              Icon(
                Icons.flag_outlined,
                size: 12,
                color: cores.primary,
                semanticLabel: AppLocalizations.of(context).esperam(cor.name),
              ),
            ],
          ),
        },
      ),
    );
  }
}
