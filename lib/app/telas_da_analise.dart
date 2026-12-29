import 'dart:async';

import '../dominio/diagnostico.dart';
import 'relatar_erro.dart';
import 'tela_acesa.dart';

/// As telas da análise completa que estão na frente (C02b2), e a do aparelho,
/// acesa por elas.
class TelasDaAnalise {
  TelasDaAnalise({required this._manterTelaAcesa});

  final ManterTelaAcesa _manterTelaAcesa;
  final Set<Object> _telas = {};
  bool _acesa = false;

  bool get naFrente => _telas.isNotEmpty;

  /// [aoMudar]: de uma tela a outra da análise, as duas avisam no mesmo quadro,
  /// e vale o que ficou.
  void mudar(
    Object tela, {
    required bool naFrente,
    required void Function() aoMudar,
  }) {
    if (naFrente ? _telas.add(tela) : _telas.remove(tela)) {
      scheduleMicrotask(aoMudar);
    }
  }

  /// [precisa]: a análise roda, e só com o app na tela.
  void acenderOuNao({required bool precisa}) {
    final acesa = precisa && naFrente;
    if (acesa == _acesa) return;
    _acesa = acesa;
    unawaited(
      _manterTelaAcesa(acesa: acesa).onError(
        (Object erro, pilha) =>
            relatarErro(erro, pilha, AcaoDoApp.manterTelaAcesa),
      ),
    );
  }
}
