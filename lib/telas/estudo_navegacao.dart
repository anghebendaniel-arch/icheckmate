import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Os botões abaixo do tabuleiro do estudo e do Tabuleiro livre: ⇅ virar,
/// ⏮ posição inicial, ◀ lance anterior, ▶ próximo lance e ⏭ até o fim da
/// linha (50 × 36 dp). Com [comBifurcacoes] (só o estudo, R07), também «
/// e » das bifurcações, e os 7 botões têm 46 × 36 dp. Ação nula: botão
/// apagado.
class NavegacaoDoEstudo extends StatelessWidget {
  const NavegacaoDoEstudo({
    super.key,
    required this.aoVirar,
    required this.aoIrAoInicio,
    required this.aoVoltar,
    required this.aoAvancar,
    required this.aoIrAoFim,
    this.comBifurcacoes = false,
    this.aoIrABifurcacaoAnterior,
    this.aoIrAProximaBifurcacao,
  });

  final VoidCallback? aoVirar;
  final VoidCallback? aoIrAoInicio;
  final VoidCallback? aoVoltar;
  final VoidCallback? aoAvancar;
  final VoidCallback? aoIrAoFim;
  final bool comBifurcacoes;
  final VoidCallback? aoIrABifurcacaoAnterior;
  final VoidCallback? aoIrAProximaBifurcacao;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final largura = comBifurcacoes ? 46.0 : 50.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _Botao(
            largura: largura,
            'estudo-virar',
            Icons.swap_vert,
            textos.virarOTabuleiro,
            aoVirar,
          ),
          _Botao(
            largura: largura,
            'estudo-inicio',
            Icons.first_page,
            textos.posicaoInicial,
            aoIrAoInicio,
          ),
          if (comBifurcacoes)
            _Botao(
              largura: largura,
              'estudo-bifurcacao-anterior',
              Icons.keyboard_double_arrow_left,
              textos.bifurcacaoAnterior,
              aoIrABifurcacaoAnterior,
            ),
          _Botao(
            largura: largura,
            'estudo-voltar',
            Icons.chevron_left,
            textos.lanceAnterior,
            aoVoltar,
          ),
          _Botao(
            largura: largura,
            'estudo-avancar',
            Icons.chevron_right,
            textos.proximoLance,
            aoAvancar,
          ),
          if (comBifurcacoes)
            _Botao(
              largura: largura,
              'estudo-bifurcacao-proxima',
              Icons.keyboard_double_arrow_right,
              textos.proximaBifurcacao,
              aoIrAProximaBifurcacao,
            ),
          _Botao(
            largura: largura,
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
  const _Botao(
    this.chave,
    this.icone,
    this.dica,
    this.aoTocar, {
    required this.largura,
  });

  final double largura;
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
        fixedSize: Size(largura, 36),
        minimumSize: Size(largura, 36),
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
