// tempo-medido: 290 s
// Parte da suíte de testes (padrão do iCan, TEC-16): um processo carrega
// vários arquivos de teste. Arquivo novo entra na parte de menor
// tempo-medido (test/suite/entradas_test.dart diz as duas linhas).
import 'package:flutter_test/flutter_test.dart';

import '../app/analise_em_segundo_plano_test.dart'
    as app_analise_em_segundo_plano;
import '../app/arquivos_do_aparelho_test.dart' as app_arquivos_do_aparelho;
import '../app/comparacao_das_partidas_test.dart'
    as app_comparacao_das_partidas;
import '../app/icone_test.dart' as app_icone;
import '../app/minhas_partidas_test.dart' as app_minhas_partidas;
import '../app/motor_de_analise_test.dart' as app_motor_de_analise;
import '../app/pagina_no_navegador_test.dart' as app_pagina_no_navegador;
import '../app/rede_das_partidas_test.dart' as app_rede_das_partidas;
import '../app/registro_de_erros_test.dart' as app_registro_de_erros;
import '../app/servicos_reais_test.dart' as app_servicos_reais;
import '../dados/banco_versao_maior_test.dart' as dados_banco_versao_maior;
import '../dados/copia_antes_da_migracao_test.dart'
    as dados_copia_antes_da_migracao;
import '../dados/importacao_de_repertorio_test.dart'
    as dados_importacao_de_repertorio;
import '../dados/mensagem_tecnica_test.dart' as dados_mensagem_tecnica;
import '../dados/repositorio_da_arvore_test.dart'
    as dados_repositorio_da_arvore;
import '../dados/repositorio_de_repertorios_test.dart'
    as dados_repositorio_de_repertorios;
import '../dados/repositorio_de_treinos_test.dart'
    as dados_repositorio_de_treinos;
import '../dados/revisao_no_banco_test.dart' as dados_revisao_no_banco;
import '../dominio/aberturas_test.dart' as dominio_aberturas;
import '../dominio/analise_guardada_test.dart' as dominio_analise_guardada;
import '../dominio/comentario_test.dart' as dominio_comentario;
import '../dominio/curso_pronto_test.dart' as dominio_curso_pronto;
import '../dominio/datas_do_treino_test.dart' as dominio_datas_do_treino;
import '../dominio/descida_das_variantes_test.dart'
    as dominio_descida_das_variantes;
import '../dominio/escritor_de_pgn_test.dart' as dominio_escritor_de_pgn;
import '../dominio/esperas_do_rei_test.dart' as dominio_esperas_do_rei;
import '../dominio/lances_para_rever_test.dart' as dominio_lances_para_rever;
import '../dominio/leitor_de_pgn_test.dart' as dominio_leitor_de_pgn;
import '../dominio/linha_do_estudo_test.dart' as dominio_linha_do_estudo;
import '../dominio/linha_jogada_test.dart' as dominio_linha_jogada;
import '../dominio/medidas_da_partida_test.dart' as dominio_medidas_da_partida;
import '../dominio/montagem_presa_na_base_test.dart'
    as dominio_montagem_presa_na_base;
import '../dominio/niveis_da_abertura_test.dart' as dominio_niveis_da_abertura;
import '../dominio/nome_da_importacao_test.dart' as dominio_nome_da_importacao;
import '../dominio/posicao_no_motor_test.dart' as dominio_posicao_no_motor;
import '../dominio/prova_test.dart' as dominio_prova;
import '../dominio/ramo_mais_fraco_test.dart' as dominio_ramo_mais_fraco;
import '../dominio/relembrar_test.dart' as dominio_relembrar;
import '../dominio/repertorio_da_abertura_test.dart'
    as dominio_repertorio_da_abertura;
import '../dominio/repertorio_test.dart' as dominio_repertorio;
import '../dominio/revisao_do_dia_test.dart' as dominio_revisao_do_dia;
import '../dominio/saida_do_motor_test.dart' as dominio_saida_do_motor;
import '../dominio/saidas_do_repertorio_test.dart'
    as dominio_saidas_do_repertorio;
import '../dominio/sessao_da_variante_test.dart' as dominio_sessao_da_variante;
import '../dominio/tabela_de_niveis_test.dart' as dominio_tabela_de_niveis;
import '../dominio/texto_colado_test.dart' as dominio_texto_colado;
import '../dominio/treino_antigo_test.dart' as dominio_treino_antigo;
import '../dominio/treino_test.dart' as dominio_treino;
import '../drift/banco/esquema_test.dart' as drift_banco_esquema;
import '../ferramentas/entradas_dos_niveis_test.dart'
    as ferramentas_entradas_dos_niveis;
import '../ferramentas/niveis_test.dart' as ferramentas_niveis;
import '../ferramentas/sorteio_dos_niveis_test.dart'
    as ferramentas_sorteio_dos_niveis;
import '../ferramentas/tabela_do_app_test.dart' as ferramentas_tabela_do_app;
import '../guarda_da_politica_test.dart' as guarda_da_politica;
import '../guarda_de_dependencias_test.dart' as guarda_de_dependencias;
import '../guarda_de_erros_test.dart' as guarda_de_erros;
import '../guarda_do_apk_test.dart' as guarda_do_apk;
import '../guarda_dos_cenarios_test.dart' as guarda_dos_cenarios;
import '../suite/entradas_test.dart' as suite_entradas;
import '../telas/analise_medidas_test.dart' as telas_analise_medidas;
import '../telas/analise_test.dart' as telas_analise;
import '../telas/analise_toque_test.dart' as telas_analise_toque;
import '../telas/aprender_contas_test.dart' as telas_aprender_contas;
import '../telas/aprender_test.dart' as telas_aprender;
import '../telas/barra_do_android_test.dart' as telas_barra_do_android;
import '../telas/colar_test.dart' as telas_colar;
import '../telas/conferir_lances_test.dart' as telas_conferir_lances;
import '../telas/configuracoes_test.dart' as telas_configuracoes;
import '../telas/diagnostico_test.dart' as telas_diagnostico;
import '../telas/efeito_do_resultado_test.dart' as telas_efeito_do_resultado;
import '../telas/estudo_plano_test.dart' as telas_estudo_plano;
import '../telas/exportar_pgn_test.dart' as telas_exportar_pgn;
import '../telas/importar_repertorio_test.dart' as telas_importar_repertorio;
import '../telas/janela_do_comentario_test.dart' as telas_janela_do_comentario;
import '../telas/meus_treinos_casos_test.dart' as telas_meus_treinos_casos;
import '../telas/montagem_espera_test.dart' as telas_montagem_espera;
import '../telas/montar_posicao_test.dart' as telas_montar_posicao;
import '../telas/partidas_aberturas_test.dart' as telas_partidas_aberturas;
import '../telas/partidas_layout_test.dart' as telas_partidas_layout;
import '../telas/partidas_test.dart' as telas_partidas;
import '../telas/prontos_layout_test.dart' as telas_prontos_layout;
import '../telas/prova_tela_test.dart' as telas_prova_tela;
import '../telas/relembrar_test.dart' as telas_relembrar;
import '../telas/revisao_do_dia_test.dart' as telas_revisao_do_dia;
import '../telas/setas_dos_lances_test.dart' as telas_setas_dos_lances;
import '../telas/tabela_do_rating_test.dart' as telas_tabela_do_rating;
import '../telas/treino_aviso_test.dart' as telas_treino_aviso;
import '../telas/treino_guardar_test.dart' as telas_treino_guardar;
import '../telas/treino_posicao_test.dart' as telas_treino_posicao;
import '../telas/treino_proxima_test.dart' as telas_treino_proxima;
import '../telas/treino_rever_no_app_test.dart' as telas_treino_rever_no_app;
import '../telas/treinos_anteriores_test.dart' as telas_treinos_anteriores;
import '../telas/aprender_volta_test.dart' as telas_aprender_volta;
import '../dominio/medalhas_de_antes_test.dart' as dominio_medalhas_de_antes;
import '../dominio/livro_da_abertura_test.dart' as dominio_livro_da_abertura;

void main() {
  group('app/arquivos_do_aparelho_test.dart', app_arquivos_do_aparelho.main);
  group('app/icone_test.dart', app_icone.main);
  group('app/motor_de_analise_test.dart', app_motor_de_analise.main);
  group('app/registro_de_erros_test.dart', app_registro_de_erros.main);
  group('app/servicos_reais_test.dart', app_servicos_reais.main);
  group('dados/banco_versao_maior_test.dart', dados_banco_versao_maior.main);
  group(
    'dados/copia_antes_da_migracao_test.dart',
    dados_copia_antes_da_migracao.main,
  );
  group(
    'dados/importacao_de_repertorio_test.dart',
    dados_importacao_de_repertorio.main,
  );
  group('dados/mensagem_tecnica_test.dart', dados_mensagem_tecnica.main);
  group(
    'dados/repositorio_da_arvore_test.dart',
    dados_repositorio_da_arvore.main,
  );
  group(
    'dados/repositorio_de_repertorios_test.dart',
    dados_repositorio_de_repertorios.main,
  );
  group(
    'dados/repositorio_de_treinos_test.dart',
    dados_repositorio_de_treinos.main,
  );
  group('dados/revisao_no_banco_test.dart', dados_revisao_no_banco.main);
  group('dominio/aberturas_test.dart', dominio_aberturas.main);
  group('dominio/comentario_test.dart', dominio_comentario.main);
  group('dominio/datas_do_treino_test.dart', dominio_datas_do_treino.main);
  group(
    'dominio/descida_das_variantes_test.dart',
    dominio_descida_das_variantes.main,
  );
  group('dominio/escritor_de_pgn_test.dart', dominio_escritor_de_pgn.main);
  group('dominio/esperas_do_rei_test.dart', dominio_esperas_do_rei.main);
  group('dominio/leitor_de_pgn_test.dart', dominio_leitor_de_pgn.main);
  group('dominio/linha_do_estudo_test.dart', dominio_linha_do_estudo.main);
  group('dominio/linha_jogada_test.dart', dominio_linha_jogada.main);
  group(
    'dominio/montagem_presa_na_base_test.dart',
    dominio_montagem_presa_na_base.main,
  );
  group(
    'dominio/nome_da_importacao_test.dart',
    dominio_nome_da_importacao.main,
  );
  group(
    'dominio/niveis_da_abertura_test.dart',
    dominio_niveis_da_abertura.main,
  );
  group('dominio/posicao_no_motor_test.dart', dominio_posicao_no_motor.main);
  group('dominio/prova_test.dart', dominio_prova.main);
  group('dominio/ramo_mais_fraco_test.dart', dominio_ramo_mais_fraco.main);
  group('dominio/relembrar_test.dart', dominio_relembrar.main);
  group('dominio/repertorio_test.dart', dominio_repertorio.main);
  group('dominio/revisao_do_dia_test.dart', dominio_revisao_do_dia.main);
  group('dominio/saida_do_motor_test.dart', dominio_saida_do_motor.main);
  group(
    'dominio/sessao_da_variante_test.dart',
    dominio_sessao_da_variante.main,
  );
  group('dominio/texto_colado_test.dart', dominio_texto_colado.main);
  group('dominio/treino_antigo_test.dart', dominio_treino_antigo.main);
  group('dominio/treino_test.dart', dominio_treino.main);
  group('drift/banco/esquema_test.dart', drift_banco_esquema.main);
  group('guarda_de_dependencias_test.dart', guarda_de_dependencias.main);
  group('guarda_de_erros_test.dart', guarda_de_erros.main);
  group('guarda_do_apk_test.dart', guarda_do_apk.main);
  group('guarda_dos_cenarios_test.dart', guarda_dos_cenarios.main);
  group('suite/entradas_test.dart', suite_entradas.main);
  group('telas/aprender_test.dart', telas_aprender.main);
  group('telas/aprender_contas_test.dart', telas_aprender_contas.main);
  group('telas/colar_test.dart', telas_colar.main);
  group('telas/diagnostico_test.dart', telas_diagnostico.main);
  group('telas/efeito_do_resultado_test.dart', telas_efeito_do_resultado.main);
  group('telas/estudo_plano_test.dart', telas_estudo_plano.main);
  group('telas/exportar_pgn_test.dart', telas_exportar_pgn.main);
  group('telas/importar_repertorio_test.dart', telas_importar_repertorio.main);
  group(
    'telas/janela_do_comentario_test.dart',
    telas_janela_do_comentario.main,
  );
  group('telas/meus_treinos_casos_test.dart', telas_meus_treinos_casos.main);
  group('telas/montar_posicao_test.dart', telas_montar_posicao.main);
  group('telas/prova_tela_test.dart', telas_prova_tela.main);
  group('telas/relembrar_test.dart', telas_relembrar.main);
  group('telas/revisao_do_dia_test.dart', telas_revisao_do_dia.main);
  group('telas/tabela_do_rating_test.dart', telas_tabela_do_rating.main);
  group('telas/treino_guardar_test.dart', telas_treino_guardar.main);
  group('telas/treino_proxima_test.dart', telas_treino_proxima.main);
  group('telas/treinos_anteriores_test.dart', telas_treinos_anteriores.main);
  group('dominio/curso_pronto_test.dart', dominio_curso_pronto.main);
  group('telas/prontos_layout_test.dart', telas_prontos_layout.main);
  group('app/pagina_no_navegador_test.dart', app_pagina_no_navegador.main);
  group('guarda_da_politica_test.dart', guarda_da_politica.main);
  group('telas/configuracoes_test.dart', telas_configuracoes.main);
  group('telas/conferir_lances_test.dart', telas_conferir_lances.main);
  group('dominio/lances_para_rever_test.dart', dominio_lances_para_rever.main);
  group('telas/treino_aviso_test.dart', telas_treino_aviso.main);
  group('telas/treino_posicao_test.dart', telas_treino_posicao.main);
  group('telas/treino_rever_no_app_test.dart', telas_treino_rever_no_app.main);
  group('app/minhas_partidas_test.dart', app_minhas_partidas.main);
  group('app/rede_das_partidas_test.dart', app_rede_das_partidas.main);
  group(
    'dominio/repertorio_da_abertura_test.dart',
    dominio_repertorio_da_abertura.main,
  );
  group('telas/partidas_test.dart', telas_partidas.main);
  group('telas/partidas_aberturas_test.dart', telas_partidas_aberturas.main);
  group('telas/partidas_layout_test.dart', telas_partidas_layout.main);
  group(
    'app/comparacao_das_partidas_test.dart',
    app_comparacao_das_partidas.main,
  );
  group(
    'dominio/saidas_do_repertorio_test.dart',
    dominio_saidas_do_repertorio.main,
  );
  group('telas/setas_dos_lances_test.dart', telas_setas_dos_lances.main);
  group(
    'dominio/medidas_da_partida_test.dart',
    dominio_medidas_da_partida.main,
  );
  group('dominio/tabela_de_niveis_test.dart', dominio_tabela_de_niveis.main);
  group(
    'ferramentas/entradas_dos_niveis_test.dart',
    ferramentas_entradas_dos_niveis.main,
  );
  group('ferramentas/niveis_test.dart', ferramentas_niveis.main);
  group(
    'ferramentas/sorteio_dos_niveis_test.dart',
    ferramentas_sorteio_dos_niveis.main,
  );
  group('telas/montagem_espera_test.dart', telas_montagem_espera.main);
  group('telas/analise_test.dart', telas_analise.main);
  group('telas/analise_medidas_test.dart', telas_analise_medidas.main);
  group('telas/barra_do_android_test.dart', telas_barra_do_android.main);
  group('ferramentas/tabela_do_app_test.dart', ferramentas_tabela_do_app.main);
  group('dominio/analise_guardada_test.dart', dominio_analise_guardada.main);
  group(
    'app/analise_em_segundo_plano_test.dart',
    app_analise_em_segundo_plano.main,
  );
  group('telas/analise_toque_test.dart', telas_analise_toque.main);
  group('telas/aprender_volta_test.dart', telas_aprender_volta.main);
  group('dominio/medalhas_de_antes_test.dart', dominio_medalhas_de_antes.main);
  group('dominio/livro_da_abertura_test.dart', dominio_livro_da_abertura.main);
}
