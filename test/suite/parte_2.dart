// tempo-medido: 107 s
// Parte da suíte de testes (padrão do iCan, TEC-16): um processo carrega
// vários arquivos de teste. Arquivo novo entra na parte de menor
// tempo-medido (test/suite/entradas_test.dart diz as duas linhas).
import 'package:flutter_test/flutter_test.dart';

import '../app/preferencias_test.dart' as app_preferencias;
import '../dados/gravar_passo_test.dart' as dados_gravar_passo;
import '../dominio/arvore_test.dart' as dominio_arvore;
import '../dominio/continuar_test.dart' as dominio_continuar;
import '../dominio/diagnostico_test.dart' as dominio_diagnostico;
import '../dominio/plano_test.dart' as dominio_plano;
import '../dominio/planos_para_o_pgn_test.dart' as dominio_planos_para_o_pgn;
import '../dominio/posicao_montada_test.dart' as dominio_posicao_montada;
import '../dominio/rodada_do_treino_test.dart' as dominio_rodada_do_treino;
import '../dominio/treino_com_plano_test.dart' as dominio_treino_com_plano;
import '../dominio/velocidade_do_treino_test.dart'
    as dominio_velocidade_do_treino;
import '../drift/banco/migration_test.dart' as drift_banco_migration;
import '../guarda_de_tamanho_test.dart' as guarda_de_tamanho;
import '../guarda_de_textos_test.dart' as guarda_de_textos;
import '../guarda_do_dominio_test.dart' as guarda_do_dominio;
import '../telas/dialogo_de_repertorio_test.dart'
    as telas_dialogo_de_repertorio;
import '../telas/estudo_comentario_casos_test.dart'
    as telas_estudo_comentario_casos;
import '../telas/estudo_test.dart' as telas_estudo;
import '../telas/estudo_treinar_test.dart' as telas_estudo_treinar;
import '../telas/importar_planos_test.dart' as telas_importar_planos;
import '../telas/meus_treinos_test.dart' as telas_meus_treinos;
import '../telas/motor_test.dart' as telas_motor;
import '../telas/revisao_no_fim_test.dart' as telas_revisao_no_fim;
import '../telas/tabuleiro_livre_test.dart' as telas_tabuleiro_livre;
import '../telas/tela_principal_test.dart' as telas_tela_principal;
import '../telas/treino_escolher_test.dart' as telas_treino_escolher;
import '../telas/treino_motor_test.dart' as telas_treino_motor;
import '../telas/treino_test.dart' as telas_treino;
import '../telas/treino_plano_test.dart' as telas_treino_plano;
import '../telas/prontos_test.dart' as telas_prontos;
import '../app/cursos_prontos_test.dart' as app_cursos_prontos;

void main() {
  group('app/preferencias_test.dart', app_preferencias.main);
  group('dados/gravar_passo_test.dart', dados_gravar_passo.main);
  group('dominio/arvore_test.dart', dominio_arvore.main);
  group('dominio/continuar_test.dart', dominio_continuar.main);
  group('dominio/diagnostico_test.dart', dominio_diagnostico.main);
  group('dominio/plano_test.dart', dominio_plano.main);
  group('dominio/planos_para_o_pgn_test.dart', dominio_planos_para_o_pgn.main);
  group('dominio/posicao_montada_test.dart', dominio_posicao_montada.main);
  group('dominio/rodada_do_treino_test.dart', dominio_rodada_do_treino.main);
  group('dominio/treino_com_plano_test.dart', dominio_treino_com_plano.main);
  group(
    'dominio/velocidade_do_treino_test.dart',
    dominio_velocidade_do_treino.main,
  );
  group('drift/banco/migration_test.dart', drift_banco_migration.main);
  group('guarda_de_tamanho_test.dart', guarda_de_tamanho.main);
  group('guarda_de_textos_test.dart', guarda_de_textos.main);
  group('guarda_do_dominio_test.dart', guarda_do_dominio.main);
  group(
    'telas/dialogo_de_repertorio_test.dart',
    telas_dialogo_de_repertorio.main,
  );
  group(
    'telas/estudo_comentario_casos_test.dart',
    telas_estudo_comentario_casos.main,
  );
  group('telas/estudo_test.dart', telas_estudo.main);
  group('telas/estudo_treinar_test.dart', telas_estudo_treinar.main);
  group('telas/importar_planos_test.dart', telas_importar_planos.main);
  group('telas/meus_treinos_test.dart', telas_meus_treinos.main);
  group('telas/motor_test.dart', telas_motor.main);
  group('telas/revisao_no_fim_test.dart', telas_revisao_no_fim.main);
  group('telas/tabuleiro_livre_test.dart', telas_tabuleiro_livre.main);
  group('telas/tela_principal_test.dart', telas_tela_principal.main);
  group('telas/treino_escolher_test.dart', telas_treino_escolher.main);
  group('telas/treino_motor_test.dart', telas_treino_motor.main);
  group('telas/treino_test.dart', telas_treino.main);
  group('telas/treino_plano_test.dart', telas_treino_plano.main);
  group('telas/prontos_test.dart', telas_prontos.main);
  group('app/cursos_prontos_test.dart', app_cursos_prontos.main);
}
