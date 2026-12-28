// O ritmo de "Montar com ajuda" (R09d) nos testes e cenários. O do app é o de
// verdade: quem não quer a espera chama uma destas.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/telas/montagem_espera.dart';

/// Até o fim do teste, as montagens que abrem vão direto à próxima pergunta.
void montarSemEspera() => montarNoRitmo(RitmoDaMontagem.semEspera);

void montarNoRitmo(RitmoDaMontagem ritmo) {
  final deAntes = RitmoDaMontagem.atual;
  RitmoDaMontagem.atual = ritmo;
  addTearDown(() => RitmoDaMontagem.atual = deAntes);
}
