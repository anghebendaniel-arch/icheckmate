// tempo-medido: 9 s
// Parte da suíte de testes (padrão do iCan, TEC-16): um processo carrega
// vários arquivos de teste. Arquivo novo entra na parte de menor
// tempo-medido (test/suite/entradas_test.dart diz as duas linhas).
import 'package:flutter_test/flutter_test.dart';

import '../guarda_de_tamanho_test.dart' as guarda_de_tamanho;
import '../guarda_de_textos_test.dart' as guarda_de_textos;
import '../guarda_do_dominio_test.dart' as guarda_do_dominio;
import '../telas/tela_inicial_test.dart' as telas_tela_inicial;

void main() {
  group('guarda_de_tamanho_test.dart', guarda_de_tamanho.main);
  group('guarda_de_textos_test.dart', guarda_de_textos.main);
  group('guarda_do_dominio_test.dart', guarda_do_dominio.main);
  group('telas/tela_inicial_test.dart', telas_tela_inicial.main);
}
