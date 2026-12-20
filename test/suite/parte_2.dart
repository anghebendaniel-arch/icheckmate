// tempo-medido: 9 s
// Parte da suíte de testes (padrão do iCan, TEC-16): um processo carrega
// vários arquivos de teste. Arquivo novo entra na parte de menor
// tempo-medido (test/suite/entradas_test.dart diz as duas linhas).
import 'package:flutter_test/flutter_test.dart';

import '../guarda_de_tamanho_test.dart' as guarda_de_tamanho;
import '../guarda_de_textos_test.dart' as guarda_de_textos;
import '../guarda_do_dominio_test.dart' as guarda_do_dominio;
import '../telas/dialogo_de_repertorio_test.dart'
    as telas_dialogo_de_repertorio;
import '../telas/meus_treinos_test.dart' as telas_meus_treinos;
import '../telas/tabuleiro_livre_test.dart' as telas_tabuleiro_livre;
import '../telas/tela_principal_test.dart' as telas_tela_principal;

void main() {
  group('guarda_de_tamanho_test.dart', guarda_de_tamanho.main);
  group('guarda_de_textos_test.dart', guarda_de_textos.main);
  group('guarda_do_dominio_test.dart', guarda_do_dominio.main);
  group(
    'telas/dialogo_de_repertorio_test.dart',
    telas_dialogo_de_repertorio.main,
  );
  group('telas/meus_treinos_test.dart', telas_meus_treinos.main);
  group('telas/tabuleiro_livre_test.dart', telas_tabuleiro_livre.main);
  group('telas/tela_principal_test.dart', telas_tela_principal.main);
}
