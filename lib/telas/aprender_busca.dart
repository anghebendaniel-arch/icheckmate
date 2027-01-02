import 'dart:async';

import 'package:flutter/widgets.dart';

/// Leva a escolhida de uma abertura de Aprender para a tela, quando ela muda.
class BuscaDaEscolhida {
  /// A do widget dela.
  final chave = GlobalKey();

  /// A última que a rolagem foi buscar.
  Object? _ultima;

  /// Pelas [regras], uma de cada vez: a que já vale não rola nada.
  void levar(
    Object escolhida, {
    required List<ScrollPositionAlignmentPolicy> regras,
  }) {
    if (_ultima == escolhida) return;
    _ultima = escolhida;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final onde = chave.currentContext;
      if (onde == null || !onde.mounted) return;
      for (final regra in regras) {
        unawaited(
          Scrollable.ensureVisible(
            onde,
            alignment: switch (regra) {
              ScrollPositionAlignmentPolicy.explicit => 0.5,
              ScrollPositionAlignmentPolicy.keepVisibleAtEnd => 1,
              ScrollPositionAlignmentPolicy.keepVisibleAtStart => 0,
            },
            alignmentPolicy: regra,
            duration: const Duration(milliseconds: 250),
          ),
        );
      }
    });
  }
}
