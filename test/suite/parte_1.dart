// tempo-medido: 12 s
// Parte da suíte de testes (padrão do iCan, TEC-16): um processo carrega
// vários arquivos de teste. Arquivo novo entra na parte de menor
// tempo-medido (test/suite/entradas_test.dart diz as duas linhas).
import 'package:flutter_test/flutter_test.dart';

import '../dominio/aberturas_test.dart' as dominio_aberturas;
import '../dominio/linha_jogada_test.dart' as dominio_linha_jogada;
import '../guarda_de_dependencias_test.dart' as guarda_de_dependencias;
import '../guarda_de_erros_test.dart' as guarda_de_erros;
import '../suite/entradas_test.dart' as suite_entradas;

void main() {
  group('dominio/aberturas_test.dart', dominio_aberturas.main);
  group('dominio/linha_jogada_test.dart', dominio_linha_jogada.main);
  group('guarda_de_dependencias_test.dart', guarda_de_dependencias.main);
  group('guarda_de_erros_test.dart', guarda_de_erros.main);
  group('suite/entradas_test.dart', suite_entradas.main);
}
