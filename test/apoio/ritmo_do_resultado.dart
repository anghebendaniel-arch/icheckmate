// O efeito do resultado (R14b) nos testes e cenários. O do app é o de verdade:
// quem não confere o efeito chama uma destas.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/telas/efeito_do_resultado.dart';

/// Até o fim do teste, o resultado abre na hora, pronto.
void resultadoSemEspera() => resultadoNoRitmo(RitmoDoResultado.semEspera);

void resultadoNoRitmo(RitmoDoResultado ritmo) {
  final deAntes = RitmoDoResultado.atual;
  RitmoDoResultado.atual = ritmo;
  addTearDown(() => RitmoDoResultado.atual = deAntes);
}
