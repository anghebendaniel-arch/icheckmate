// O medidor dos testes e dos cenários (TEC-10): sem Timer nem canal, com os
// valores que o teste põe. De fábrica: 2% de um núcleo, calor Normal, nada hoje.
import 'package:flutter/foundation.dart';
import 'package:icheckmate/app/medidor.dart';

class MedidorFalso implements Medidor {
  @override
  final ValueNotifier<CalorDoCelular> calor = ValueNotifier(
    CalorDoCelular.normal,
  );
  @override
  final ValueNotifier<UsoDoDia> hoje = ValueNotifier(UsoDoDia(DateTime.now()));
  @override
  final ValueNotifier<TrabalhoSemMotivo?> semMotivo =
      ValueNotifier<TrabalhoSemMotivo?>(null);
  @override
  final ValueNotifier<AppAgora> agora = ValueNotifier((
    porcento: 2,
    falhou: false,
  ));

  @override
  bool olhando = false;
  @override
  String aba = '';

  @override
  void limpar() => semMotivo.value = null;
}
