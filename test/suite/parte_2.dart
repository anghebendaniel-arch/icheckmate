// tempo-medido: 251 s
// Parte da suíte de testes (padrão do iCan, TEC-16): um processo carrega
// vários arquivos de teste. Arquivo novo entra na parte de menor
// tempo-medido (test/suite/entradas_test.dart diz as duas linhas).
import 'package:flutter_test/flutter_test.dart';

import '../app/analise_completa_test.dart' as app_analise_completa;
import '../app/conferencias_test.dart' as app_conferencias;
import '../app/cursos_prontos_test.dart' as app_cursos_prontos;
import '../app/motor_da_analise_test.dart' as app_motor_da_analise;
import '../app/preferencias_test.dart' as app_preferencias;
import '../capturas_do_driver_test.dart' as capturas_do_driver;
import '../dados/gravacao_da_montagem_test.dart' as dados_gravacao_da_montagem;
import '../dados/gravar_passo_test.dart' as dados_gravar_passo;
import '../dominio/analise_das_partidas_test.dart'
    as dominio_analise_das_partidas;
import '../dominio/arvore_test.dart' as dominio_arvore;
import '../dominio/base_de_lances_test.dart' as dominio_base_de_lances;
import '../dominio/base_do_app_test.dart' as dominio_base_do_app;
import '../dominio/comeco_da_montagem_test.dart' as dominio_comeco_da_montagem;
import '../dominio/continuar_test.dart' as dominio_continuar;
import '../dominio/diagnostico_test.dart' as dominio_diagnostico;
import '../dominio/duracao_da_teoria_test.dart' as dominio_duracao_da_teoria;
import '../dominio/etapas_da_sessao_test.dart' as dominio_etapas_da_sessao;
import '../dominio/lances_a_conferir_test.dart' as dominio_lances_a_conferir;
import '../dominio/lances_conferidos_test.dart' as dominio_lances_conferidos;
import '../dominio/leitura_da_analise_test.dart' as dominio_leitura_da_analise;
import '../dominio/leitura_de_partidas_test.dart'
    as dominio_leitura_de_partidas;
import '../dominio/montagem_do_repertorio_test.dart'
    as dominio_montagem_do_repertorio;
import '../dominio/nome_dado_pelo_app_test.dart' as dominio_nome_dado_pelo_app;
import '../dominio/ordem_das_sugestoes_test.dart'
    as dominio_ordem_das_sugestoes;
import '../dominio/plano_test.dart' as dominio_plano;
import '../dominio/planos_para_o_pgn_test.dart' as dominio_planos_para_o_pgn;
import '../dominio/posicao_montada_test.dart' as dominio_posicao_montada;
import '../dominio/regua_da_perda_test.dart' as dominio_regua_da_perda;
import '../dominio/rodada_do_treino_test.dart' as dominio_rodada_do_treino;
import '../dominio/sugestoes_da_montagem_test.dart'
    as dominio_sugestoes_da_montagem;
import '../dominio/treino_com_plano_test.dart' as dominio_treino_com_plano;
import '../dominio/variante_do_lance_test.dart' as dominio_variante_do_lance;
import '../dominio/velocidade_do_treino_test.dart'
    as dominio_velocidade_do_treino;
import '../drift/banco/migration_test.dart' as drift_banco_migration;
import '../ferramentas/base_de_lances_test.dart' as ferramentas_base_de_lances;
import '../ferramentas/contagem_test.dart' as ferramentas_contagem;
import '../ferramentas/entradas_da_base_test.dart'
    as ferramentas_entradas_da_base;
import '../guarda_de_tamanho_test.dart' as guarda_de_tamanho;
import '../guarda_de_textos_test.dart' as guarda_de_textos;
import '../guarda_do_dominio_test.dart' as guarda_do_dominio;
import '../telas/analise_layout_test.dart' as telas_analise_layout;
import '../telas/aprender_layout_test.dart' as telas_aprender_layout;
import '../telas/botoes_test.dart' as telas_botoes;
import '../telas/montagem_ordem_test.dart' as telas_montagem_ordem;
import '../telas/partidas_alto_test.dart' as telas_partidas_alto;
import '../telas/conferir_controle_test.dart' as telas_conferir_controle;
import '../telas/dialogo_de_repertorio_test.dart'
    as telas_dialogo_de_repertorio;
import '../telas/estudo_comentario_casos_test.dart'
    as telas_estudo_comentario_casos;
import '../telas/estudo_test.dart' as telas_estudo;
import '../telas/estudo_treinar_test.dart' as telas_estudo_treinar;
import '../telas/importar_planos_test.dart' as telas_importar_planos;
import '../telas/meus_treinos_test.dart' as telas_meus_treinos;
import '../telas/montagem_continuar_test.dart' as telas_montagem_continuar;
import '../telas/montagem_controle_test.dart' as telas_montagem_controle;
import '../telas/montagem_do_cartao_test.dart' as telas_montagem_do_cartao;
import '../telas/montagem_layout_test.dart' as telas_montagem_layout;
import '../telas/montagem_test.dart' as telas_montagem;
import '../telas/motor_test.dart' as telas_motor;
import '../telas/prontos_test.dart' as telas_prontos;
import '../telas/prova_test.dart' as telas_prova;
import '../telas/revisao_no_fim_test.dart' as telas_revisao_no_fim;
import '../telas/saidas_no_app_test.dart' as telas_saidas_no_app;
import '../telas/tabuleiro_livre_test.dart' as telas_tabuleiro_livre;
import '../telas/tela_principal_test.dart' as telas_tela_principal;
import '../telas/treino_escolher_test.dart' as telas_treino_escolher;
import '../telas/treino_etapas_test.dart' as telas_treino_etapas;
import '../telas/treino_motor_test.dart' as telas_treino_motor;
import '../telas/treino_plano_test.dart' as telas_treino_plano;
import '../telas/treino_test.dart' as telas_treino;
import '../app/app_parado_test.dart' as app_app_parado;
import '../app/fase_do_stockfish_test.dart' as app_fase_do_stockfish;
import '../app/fim_do_motor_test.dart' as app_fim_do_motor;
import '../app/medidor_do_aparelho_test.dart' as app_medidor_do_aparelho;
import '../dominio/uso_do_dia_test.dart' as dominio_uso_do_dia;
import '../dominio/vigia_do_processador_test.dart'
    as dominio_vigia_do_processador;
import '../dominio/sessao_do_livro_test.dart' as dominio_sessao_do_livro;
import '../telas/livro_test.dart' as telas_livro;

void main() {
  group('app/preferencias_test.dart', app_preferencias.main);
  group('dados/gravar_passo_test.dart', dados_gravar_passo.main);
  group('dominio/arvore_test.dart', dominio_arvore.main);
  group('dominio/continuar_test.dart', dominio_continuar.main);
  group('dominio/diagnostico_test.dart', dominio_diagnostico.main);
  group('dominio/etapas_da_sessao_test.dart', dominio_etapas_da_sessao.main);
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
  group('telas/botoes_test.dart', telas_botoes.main);
  group(
    'telas/dialogo_de_repertorio_test.dart',
    telas_dialogo_de_repertorio.main,
  );
  group(
    'telas/estudo_comentario_casos_test.dart',
    telas_estudo_comentario_casos.main,
  );
  group('telas/aprender_layout_test.dart', telas_aprender_layout.main);
  group('telas/estudo_test.dart', telas_estudo.main);
  group('telas/estudo_treinar_test.dart', telas_estudo_treinar.main);
  group('telas/importar_planos_test.dart', telas_importar_planos.main);
  group('telas/meus_treinos_test.dart', telas_meus_treinos.main);
  group('telas/motor_test.dart', telas_motor.main);
  group('telas/prova_test.dart', telas_prova.main);
  group('telas/revisao_no_fim_test.dart', telas_revisao_no_fim.main);
  group('telas/tabuleiro_livre_test.dart', telas_tabuleiro_livre.main);
  group('telas/tela_principal_test.dart', telas_tela_principal.main);
  group('telas/treino_escolher_test.dart', telas_treino_escolher.main);
  group('telas/treino_etapas_test.dart', telas_treino_etapas.main);
  group('telas/treino_motor_test.dart', telas_treino_motor.main);
  group('telas/treino_test.dart', telas_treino.main);
  group('telas/treino_plano_test.dart', telas_treino_plano.main);
  group('telas/prontos_test.dart', telas_prontos.main);
  group('app/cursos_prontos_test.dart', app_cursos_prontos.main);
  group('dominio/regua_da_perda_test.dart', dominio_regua_da_perda.main);
  group('dominio/lances_a_conferir_test.dart', dominio_lances_a_conferir.main);
  group('dominio/lances_conferidos_test.dart', dominio_lances_conferidos.main);
  group('app/conferencias_test.dart', app_conferencias.main);
  group('telas/conferir_controle_test.dart', telas_conferir_controle.main);
  group('dominio/base_de_lances_test.dart', dominio_base_de_lances.main);
  group('ferramentas/contagem_test.dart', ferramentas_contagem.main);
  group(
    'ferramentas/base_de_lances_test.dart',
    ferramentas_base_de_lances.main,
  );
  group(
    'ferramentas/entradas_da_base_test.dart',
    ferramentas_entradas_da_base.main,
  );
  group(
    'dados/gravacao_da_montagem_test.dart',
    dados_gravacao_da_montagem.main,
  );
  group('dominio/base_do_app_test.dart', dominio_base_do_app.main);
  group(
    'dominio/montagem_do_repertorio_test.dart',
    dominio_montagem_do_repertorio.main,
  );
  group(
    'dominio/sugestoes_da_montagem_test.dart',
    dominio_sugestoes_da_montagem.main,
  );
  group('telas/montagem_controle_test.dart', telas_montagem_controle.main);
  group('telas/montagem_test.dart', telas_montagem.main);
  group(
    'dominio/comeco_da_montagem_test.dart',
    dominio_comeco_da_montagem.main,
  );
  group('telas/montagem_continuar_test.dart', telas_montagem_continuar.main);
  group('telas/montagem_do_cartao_test.dart', telas_montagem_do_cartao.main);
  group('telas/montagem_layout_test.dart', telas_montagem_layout.main);
  group('dominio/variante_do_lance_test.dart', dominio_variante_do_lance.main);
  group(
    'dominio/leitura_de_partidas_test.dart',
    dominio_leitura_de_partidas.main,
  );
  group(
    'dominio/analise_das_partidas_test.dart',
    dominio_analise_das_partidas.main,
  );
  group('telas/saidas_no_app_test.dart', telas_saidas_no_app.main);
  group('telas/analise_layout_test.dart', telas_analise_layout.main);
  group('telas/partidas_alto_test.dart', telas_partidas_alto.main);
  group('app/analise_completa_test.dart', app_analise_completa.main);
  group('app/motor_da_analise_test.dart', app_motor_da_analise.main);
  group(
    'dominio/leitura_da_analise_test.dart',
    dominio_leitura_da_analise.main,
  );
  group('dominio/duracao_da_teoria_test.dart', dominio_duracao_da_teoria.main);
  group(
    'dominio/nome_dado_pelo_app_test.dart',
    dominio_nome_dado_pelo_app.main,
  );
  group(
    'dominio/ordem_das_sugestoes_test.dart',
    dominio_ordem_das_sugestoes.main,
  );
  group('telas/montagem_ordem_test.dart', telas_montagem_ordem.main);
  group('capturas_do_driver_test.dart', capturas_do_driver.main);
  group('app/app_parado_test.dart', app_app_parado.main);
  group('app/fase_do_stockfish_test.dart', app_fase_do_stockfish.main);
  group('app/fim_do_motor_test.dart', app_fim_do_motor.main);
  group('app/medidor_do_aparelho_test.dart', app_medidor_do_aparelho.main);
  group('dominio/uso_do_dia_test.dart', dominio_uso_do_dia.main);
  group('dominio/sessao_do_livro_test.dart', dominio_sessao_do_livro.main);
  group('telas/livro_test.dart', telas_livro.main);
  group(
    'dominio/vigia_do_processador_test.dart',
    dominio_vigia_do_processador.main,
  );
}
