import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'meus_treinos.dart';
import 'meus_treinos_treinos.dart';
import 'tela_bloqueada.dart';

/// O toque numa notificação da análise completa (C02b3). Meus treinos fica
/// sempre montada, e é quem sabe abrir a análise: atende também com outra aba ou
/// outra tela na frente.
mixin ToqueNaAnalise on State<TelaMeusTreinos>, TreinosDosCartoes {
  bool _marcado = false;

  @override
  void initState() {
    super.initState();
    widget.analise.addListener(_conferirToque);
    widget.partidas.addListener(_conferirToque);
    telasOcupadas.addListener(_conferirToque);
    _conferirToque();
  }

  @override
  void dispose() {
    widget.analise.removeListener(_conferirToque);
    widget.partidas.removeListener(_conferirToque);
    telasOcupadas.removeListener(_conferirToque);
    super.dispose();
  }

  bool get _podeAtender =>
      widget.analise.toquePorAtender &&
      widget.partidas.carregado &&
      telasOcupadas.value == 0;

  /// Atende no fim do quadro: a tela que gravava já se fechou, e a que ela abre
  /// já está por baixo.
  void _conferirToque() {
    if (_marcado || !_podeAtender) return;
    _marcado = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _marcado = false;
        if (mounted && _podeAtender) _atender();
      })
      ..ensureVisualUpdate();
  }

  /// Uma vez por toque. Com a análise ou uma medida dela na frente, nada. Sem
  /// nada por cima da barra, a aba Análise fica escolhida; sem partidas, a
  /// análise não abre.
  void _atender() {
    widget.analise.atenderToque();
    if (widget.analise.naFrente) return;
    final naAba = ModalRoute.of(context)?.isCurrent ?? false;
    if (naAba) widget.aoEscolherAnalise();
    if (widget.partidas.partidas.isEmpty) return;
    unawaited(verAnalise(naAba: naAba));
  }
}
