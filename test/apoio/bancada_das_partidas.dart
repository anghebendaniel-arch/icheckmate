// A bancada dos testes de layout de "Minhas partidas" (C02a) e da análise
// completa (C02b2).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/analise_completa.dart';
import 'package:icheckmate/app/conferencias.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/servico_da_analise.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/gravacao_da_montagem.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/barra_de_baixo.dart';
import 'package:icheckmate/telas/configuracoes_partidas.dart';
import 'package:icheckmate/telas/montagem_fluxo.dart';
import 'package:icheckmate/telas/partidas_aba.dart';
import 'package:icheckmate/telas/partidas_fluxo.dart';
import 'package:icheckmate/telas/treinos_fluxo.dart';
import 'package:material_ui/material_ui.dart';

import 'lances_de_teste.dart';
import 'motor_falso.dart';
import 'partidas_no_app.dart';
import 'partidas_online_de_teste.dart';
import 'roboto.dart';
import 'tabela_de_niveis_de_teste.dart';
import 'treino_no_app.dart' show esperar;

/// As telas de "Minhas partidas" com a Roboto de verdade, numa tela do tamanho,
/// da fonte e das barras do sistema que o teste pedir. Abre em Configurações; a
/// barra de baixo leva à aba Análise.
class BancadaDasPartidas {
  BancadaDasPartidas({
    MotorFalso? motor,
    this.servico = const SemServicoDaAnalise(),
  }) : motor = motor ?? MotorFalso(responderTudo: true);

  final banco = BancoDoApp(NativeDatabase.memory());
  final preferencias = Preferencias.emMemoria();
  final rede = RedeFalsa();
  final MotorFalso motor;

  /// O do Android para a análise (o padrão não liga).
  final ServicoDaAnalise servico;
  late MinhasPartidas partidas;
  late AnaliseCompleta analise;
  late FluxoDasPartidas fluxo;
  late BuildContext _contexto;

  Future<void> abrir(
    WidgetTester tester,
    Brightness brilho, {
    PartidasGuardadas guardadas = const {},
    List<RepertorioDoTeste> comRepertorios = const [],
    Size tamanho = const Size(320, 640),
    double fonte = 1.3,
    double barraDoSistema = 0,
    bool semTabela = false,
  }) async {
    await carregarRoboto(tester);
    final barras = FakeViewPadding(bottom: barraDoSistema);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = tamanho
      ..padding = barras
      ..viewPadding = barras;
    tester.platformDispatcher.textScaleFactorTestValue = fonte;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    preferencias.guardarContas({
      for (final MapEntry(key: site, value: conta) in guardadas.entries)
        site: conta.nome,
    });
    partidas = MinhasPartidas.emMemoria(
      preferencias: preferencias,
      abrirConexao: rede.abrir,
      agora: hojeDosTestes,
      guardadas: guardadas,
    );
    await partidas.carregar((
      aberturas: () async => aberturasDeVerdade,
      lances: () async => baseDaCaroKann(),
    ));
    final repertorios = RepositorioDeRepertorios(banco);
    late final FluxoDaMontagem fluxoDaMontagem;
    await tester.runAsync(() => criarRepertorios(banco, comRepertorios));
    analise = AnaliseCompleta.emMemoria(
      partidas: partidas,
      motor: motor,
      carregarTabela: () async =>
          semTabela ? throw StateError('sem o asset') : tabelaDaAnalise,
      servico: servico,
    );
    fluxo = FluxoDasPartidas(
      partidas: partidas,
      analise: analise,
      repertorios: repertorios,
      arvores: RepositorioDaArvore(banco),
      preferencias: preferencias,
      montagem: fluxoDaMontagem = FluxoDaMontagem(
        gravacao: GravacaoDaMontagem(banco),
        preferencias: preferencias,
        partidas: partidas,
        motor: motor,
        carregarAberturas: () async => aberturasDeVerdade,
        carregarBaseDeLances: () async => baseDaCaroKann(),
        rotaDoEstudo: _semEstudo,
      ),
      carregarBaseDeLances: () async => baseDaCaroKann(),
      rotaDoEstudo: _semEstudo,
      carregarAberturas: () async => aberturasDeVerdade,
      motor: motor,
      abrirPagina: (_) async => throw StateError('não abre'),
      abrirPorCima: (abrir) => abrir(),
      fluxoDosTreinos: (repertorio) => FluxoDosTreinos(
        _contexto,
        repertorio: repertorio,
        repertorios: repertorios,
        arvores: RepositorioDaArvore(banco),
        treinos: RepositorioDeTreinos(banco),
        salvarArquivo: (_, _) async => false,
        preferencias: preferencias,
        motor: motor,
        conferencias: Conferencias.emMemoria(),
        carregarAberturas: () async => aberturasDeVerdade,
        montarDaqui: fluxoDaMontagem.daqui,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          fontFamily: robotoDosTestes,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6750A4),
            brightness: brilho,
          ),
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: _Abas(
          analise: ({required escolhida}) =>
              AbaDaAnalise(fluxo: fluxo, escolhida: escolhida),
          configuracoes: Builder(
            builder: (context) {
              _contexto = context;
              return Scaffold(
                body: ListView(
                  children: [
                    ConfiguracoesDasPartidas(
                      partidas: partidas,
                      analise: analise,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
    await esperar(tester);
  }

  static Route<void> _semEstudo(int id, {required bool treinar}) =>
      throw StateError('o teste não abre o estudo');

  Future<void> fechar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(banco.close);
  }
}

/// A barra de baixo de verdade, com as duas abas que a bancada tem.
class _Abas extends StatefulWidget {
  const _Abas({required this.analise, required this.configuracoes});

  final Widget Function({required bool escolhida}) analise;
  final Widget configuracoes;

  @override
  State<_Abas> createState() => _AbasState();
}

class _AbasState extends State<_Abas> {
  AbaDoApp _aba = AbaDoApp.configuracoes;

  @override
  Widget build(BuildContext context) {
    final naAnalise = _aba == AbaDoApp.analise;
    return Scaffold(
      body: IndexedStack(
        index: naAnalise ? 0 : 1,
        children: [
          widget.analise(escolhida: naAnalise),
          widget.configuracoes,
        ],
      ),
      bottomNavigationBar: BarraDeBaixo(
        aba: _aba,
        aoEscolher: (aba) => setState(() => _aba = aba),
      ),
    );
  }
}
