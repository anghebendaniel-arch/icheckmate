import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Os 5 botões abaixo do tabuleiro do estudo: ⇅ virar, ⏮ posição inicial,
/// ◀ lance anterior, ▶ próximo lance e ⏭ até o fim da linha. Ação nula:
/// botão apagado.
class NavegacaoDoEstudo extends StatelessWidget {
  const NavegacaoDoEstudo({
    super.key,
    required this.aoVirar,
    required this.aoIrAoInicio,
    required this.aoVoltar,
    required this.aoAvancar,
    required this.aoIrAoFim,
  });

  final VoidCallback? aoVirar;
  final VoidCallback? aoIrAoInicio;
  final VoidCallback? aoVoltar;
  final VoidCallback? aoAvancar;
  final VoidCallback? aoIrAoFim;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _Botao(
            'estudo-virar',
            Icons.swap_vert,
            textos.virarOTabuleiro,
            aoVirar,
          ),
          _Botao(
            'estudo-inicio',
            Icons.first_page,
            textos.posicaoInicial,
            aoIrAoInicio,
          ),
          _Botao(
            'estudo-voltar',
            Icons.chevron_left,
            textos.lanceAnterior,
            aoVoltar,
          ),
          _Botao(
            'estudo-avancar',
            Icons.chevron_right,
            textos.proximoLance,
            aoAvancar,
          ),
          _Botao(
            'estudo-fim',
            Icons.last_page,
            textos.ateOFimDaLinha,
            aoIrAoFim,
          ),
        ],
      ),
    );
  }
}

class _Botao extends StatelessWidget {
  const _Botao(this.chave, this.icone, this.dica, this.aoTocar);

  final String chave;
  final IconData icone;
  final String dica;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return IconButton(
      key: Key(chave),
      tooltip: dica,
      onPressed: aoTocar,
      icon: Icon(icone),
      style: IconButton.styleFrom(
        fixedSize: const Size(50, 36),
        minimumSize: const Size(50, 36),
        padding: EdgeInsets.zero,
        backgroundColor: cores.surfaceContainer,
        foregroundColor: cores.onSurfaceVariant,
        disabledBackgroundColor: cores.surfaceContainer,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
