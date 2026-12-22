import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Avisos do estudo (saiu de estudo.dart na TEC-03): um por vez, embaixo.
extension AvisoDoEstudo on ScaffoldMessengerState {
  /// Troca o aviso atual por [texto]: some em 4 s; com [desfazer], mostra
  /// DESFAZER e some em 5 s.
  void avisarNoEstudo(String texto, {VoidCallback? desfazer}) {
    final rotuloDoDesfazer = AppLocalizations.of(context).desfazer;
    this
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texto),
          duration: Duration(seconds: desfazer == null ? 4 : 5),
          // Com ação, o padrão do material_ui é não sumir sozinho.
          persist: false,
          action: desfazer == null
              ? null
              : SnackBarAction(label: rotuloDoDesfazer, onPressed: desfazer),
        ),
      );
  }

  /// O DESFAZER não vale fora do estudo.
  void tirarAvisoDoEstudo() {
    if (mounted) removeCurrentSnackBar();
  }
}
