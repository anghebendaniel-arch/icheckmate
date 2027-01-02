// Cenários de tela do emulador, parte 2 (TEC-11): o mesmo que cenarios_test.dart,
// noutro emulador ao mesmo tempo. Não usa o APK da pré-release. O calor simulado
// (CALOR_SIMULADO) vai só aqui, com o parado_de_verdade.
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'apoio_dos_cenarios.dart';
import 'cenario_do_app_parado.dart';
import 'cenarios_da_analise.dart';
import 'cenarios_da_montagem.dart';
import 'cenarios_da_prova.dart';
import 'cenarios_das_partidas.dart';
import 'cenarios_das_saidas.dart';
import 'cenarios_de_aprender.dart';
import 'cenarios_de_conferir.dart';
import 'cenarios_de_continuar.dart';
import 'cenarios_do_livro.dart';
import 'cenarios_do_ritmo.dart';

void main() {
  binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUp(reiniciarCaptura);

  // Conferir o repertório com o Stockfish (E06).
  cenariosDeConferir();

  // "Montar com ajuda" (R09b e R09c).
  cenariosDaMontagem();
  cenariosDeContinuar();

  // As partidas online, com a rede falsa (C02a), e o repertório nelas (C03).
  cenariosDasPartidas();
  cenariosDasSaidas();

  // A análise completa das partidas (C02b2).
  cenariosDaAnalise();

  // O ritmo e o aviso da montagem (R09d) e o tema (TEC-07).
  cenariosDoRitmo();

  // A aba Aprender (R14), com a prova e as medalhas (R14b e R12b) e o Livro (R17).
  cenariosDeAprender();
  cenariosDaProva();
  cenariosDoLivro();

  // O app parado, com o medidor e o Stockfish de verdade (TEC-10).
  cenarioDoAppParado();
}
