import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dados/banco.dart';
import '../dados/gravacao_da_montagem.dart';
import '../dados/importacao_de_repertorio.dart';
import '../dados/repositorio_da_arvore.dart';
import '../dados/repositorio_de_repertorios.dart';
import '../dados/repositorio_de_treinos.dart';
import '../dominio/aberturas.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/tema_do_app.dart';
import '../l10n/app_localizations.dart';
import '../telas/barra_de_baixo.dart' show AbaDoApp;
import '../telas/tela_principal.dart';
import 'analise_completa.dart';
import 'arquivos_do_aparelho.dart';
import 'conferencias.dart';
import 'medidor.dart';
import 'minhas_partidas.dart';
import 'motor_de_analise.dart';
import 'pagina_no_navegador.dart';
import 'preferencias.dart';
import 'registro_de_erros.dart';
import 'tema.dart';
import 'versao.dart';

/// O app: o tema (lib/app/tema.dart; claro, escuro ou igual ao celular, como a
/// pessoa escolheu, TEC-07) e textos em português.
class ICheckmateApp extends StatefulWidget {
  const ICheckmateApp({
    super.key,
    required this.carregarAberturas,
    required this.carregarBaseDeLances,
    required this.banco,
    required this.lerVersao,
    required this.escolherArquivo,
    required this.salvarArquivo,
    required this.abrirPagina,
    required this.registro,
    required this.preferencias,
    required this.motor,
    required this.conferencias,
    required this.partidas,
    required this.analise,
    required this.medidor,
    this.abaInicial = abaDeFabrica,
  });

  /// Enquanto não há tela inicial (R11).
  static const abaDeFabrica = AbaDoApp.aprender;

  /// Onde o app abre e aonde o "voltar" leva (R14e). O main.dart não a escolhe;
  /// os testes que começam em Treinar, sim.
  final AbaDoApp abaInicial;

  /// Carrega a base de aberturas; no app, a dos assets
  /// ([carregarAberturasDosAssets]).
  final Future<BaseDeAberturas> Function() carregarAberturas;

  /// A base de lances de "Montar com ajuda" (R09b); no app, a dos assets
  /// ([carregarBaseDeLancesDosAssets]).
  final Future<BaseDeLances> Function() carregarBaseDeLances;

  /// Banco do aparelho (main.dart) ou em memória (testes). Quem cria, fecha.
  final BancoDoApp banco;

  /// Versão do app instalado; no app, [lerVersaoDoAparelho].
  final LeitorDeVersao lerVersao;

  /// O arquivo a importar (P01b); no app, [escolherArquivoDoAparelho].
  final EscolherArquivo escolherArquivo;

  /// Onde gravar o PGN exportado (P04); no app, [salvarArquivoNoAparelho].
  final SalvarArquivo salvarArquivo;

  /// O navegador (POL-04); no app, [abrirPaginaNoNavegador].
  final AbrirPagina abrirPagina;

  /// Último erro de cada área (Diagnóstico); no app, o do aparelho
  /// ([abrirRegistroDoAparelho]); nos testes, um em memória.
  final RegistroDeErros registro;

  /// O que a pessoa escolheu (a velocidade do treino, T03); no app, as do
  /// aparelho ([abrirPreferenciasDoAparelho]); nos testes, em memória.
  final Preferencias preferencias;

  /// O Stockfish (E01), um só para o app inteiro; no app, um [ServicoDoMotor]
  /// com o do aparelho (main.dart); nos testes, um falso. Quem cria, fecha.
  final MotorDeAnalise motor;

  /// Os repertórios conferidos com o Stockfish e a tela acesa (E06); no app, os
  /// do aparelho ([Conferencias.doAparelho]); nos testes, em memória.
  final Conferencias conferencias;

  /// As partidas online e a busca delas (C02a); no app,
  /// [MinhasPartidas.doAparelho]; nos testes, em memória, com as mesmas
  /// [preferencias].
  final MinhasPartidas partidas;

  /// O Stockfish nas [partidas] (C02b2); no app, [AnaliseCompleta.doAparelho];
  /// nos testes, em memória, com as mesmas [partidas] e o mesmo [motor].
  final AnaliseCompleta analise;

  /// O processador, o calor e quanto o Stockfish trabalha (TEC-10); no app, o
  /// MedidorDoAparelho; nos testes, um falso.
  final Medidor medidor;

  @override
  State<ICheckmateApp> createState() => _ICheckmateAppState();
}

class _ICheckmateAppState extends State<ICheckmateApp> {
  late final RepositorioDeRepertorios _repertorios = RepositorioDeRepertorios(
    widget.banco,
  );
  late final RepositorioDaArvore _arvores = RepositorioDaArvore(widget.banco);
  late final RepositorioDeTreinos _treinos = RepositorioDeTreinos(widget.banco);
  late final ImportacaoDeRepertorio _importacao = ImportacaoDeRepertorio(
    widget.banco,
  );

  late final GravacaoDaMontagem _montagem = GravacaoDaMontagem(widget.banco);

  /// A base é carregada uma vez só e dividida entre o Tabuleiro livre e o
  /// estudo (R02b).
  Future<BaseDeAberturas>? _base;
  Future<BaseDeAberturas> _carregarAberturas() =>
      _base ??= widget.carregarAberturas();

  /// Na 1ª vez que alguém abre "Montar com ajuda". Falhou: a próxima vez tenta
  /// de novo.
  Future<BaseDeLances>? _lances;
  Future<BaseDeLances> _carregarBaseDeLances() =>
      _lances ??= _tentarBaseDeLances();
  Future<BaseDeLances> _tentarBaseDeLances() async {
    try {
      return await widget.carregarBaseDeLances();
    } catch (_) {
      _lances = null;
      rethrow;
    }
  }

  @override
  void initState() {
    super.initState();
    unawaited(
      widget.partidas.carregar((
        aberturas: _carregarAberturas,
        lances: _carregarBaseDeLances,
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.preferencias.aoMudarOTema,
      builder: (context, tema, _) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).tituloDoApp,
        theme: temaDoApp(Brightness.light),
        darkTheme: temaDoApp(Brightness.dark),
        themeMode: switch (tema) {
          TemaDoApp.claro => ThemeMode.light,
          TemaDoApp.escuro => ThemeMode.dark,
          TemaDoApp.sistema => ThemeMode.system,
        },
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: TelaPrincipal(
          abaInicial: widget.abaInicial,
          repertorios: _repertorios,
          arvores: _arvores,
          treinos: _treinos,
          importacao: _importacao,
          gravacaoDaMontagem: _montagem,
          escolherArquivo: widget.escolherArquivo,
          salvarArquivo: widget.salvarArquivo,
          abrirPagina: widget.abrirPagina,
          carregarAberturas: _carregarAberturas,
          carregarBaseDeLances: _carregarBaseDeLances,
          lerVersao: widget.lerVersao,
          registro: widget.registro,
          preferencias: widget.preferencias,
          motor: widget.motor,
          conferencias: widget.conferencias,
          partidas: widget.partidas,
          analise: widget.analise,
          medidor: widget.medidor,
        ),
      ),
    );
  }
}
