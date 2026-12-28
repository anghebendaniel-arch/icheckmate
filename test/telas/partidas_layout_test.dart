// O que cabe nas telas de "Minhas partidas" (C02a), com a Roboto de verdade:
// 320 × 640 com a letra a 1,3, claro e escuro. Texto que não cabe derruba o
// teste sozinho; aqui também se rola até o fim de cada tela.
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/conferencias.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/gravacao_da_montagem.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/erro_da_rede.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/configuracoes_partidas.dart';
import 'package:icheckmate/telas/montagem_fluxo.dart';
import 'package:icheckmate/telas/partidas_faixa.dart';
import 'package:icheckmate/telas/partidas_fluxo.dart';
import 'package:icheckmate/telas/saidas_item.dart';
import 'package:icheckmate/telas/treinos_fluxo.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/lances_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/partidas_com_repertorio.dart';
import '../apoio/partidas_no_app.dart';
import '../apoio/partidas_online_de_teste.dart';
import '../apoio/roboto.dart';
import '../apoio/treino_no_app.dart' show chave, esperar, tocar;

const _tamanho = Size(320, 640);
const _pretas = CorDoRepertorio.pretas;

/// Um nome de 30 letras, o maior que vale, nos dois sites.
const _nomeComprido = 'jogador_exemplo_de_30_letras_m';

class _Bancada {
  final banco = BancoDoApp(NativeDatabase.memory());
  final preferencias = Preferencias.emMemoria();
  final rede = RedeFalsa();
  final motor = MotorFalso(responderTudo: true);
  late MinhasPartidas partidas;
  late BuildContext _contexto;

  Future<void> abrir(
    WidgetTester tester,
    Brightness brilho, {
    PartidasGuardadas guardadas = const {},
    List<RepertorioDoTeste> comRepertorios = const [],
  }) async {
    await carregarRoboto(tester);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = _tamanho;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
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
    final fluxo = FluxoDasPartidas(
      partidas: partidas,
      repertorios: repertorios,
      arvores: RepositorioDaArvore(banco),
      preferencias: preferencias,
      montagem: fluxoDaMontagem = FluxoDaMontagem(
        gravacao: GravacaoDaMontagem(banco),
        preferencias: preferencias,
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
        home: Scaffold(
          body: Builder(
            builder: (context) {
              _contexto = context;
              return ListView(
                children: [
                  FaixaDasPartidas(
                    partidas: partidas,
                    aoTocar: () => unawaited(fluxo.abrir(context)),
                  ),
                  ConfiguracoesDasPartidas(partidas: partidas),
                ],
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

/// Rola a lista da tela até o fim e confere que [ultimo] aparece inteiro.
Future<void> _ateOFim(WidgetTester tester, Finder ultimo) async {
  final lista = find.byType(ListView).hitTestable().last;
  for (var i = 0; i < 12; i++) {
    await tester.drag(lista, const Offset(0, -300));
    await tester.pumpAndSettle();
  }
  expect(ultimo.hitTestable(), findsOneWidget);
  expect(tester.getRect(ultimo).bottom, lessThanOrEqualTo(_tamanho.height));
}

void main() {
  for (final brilho in Brightness.values) {
    group(brilho.name, () {
      testWidgets('as contas: vazias, com erro nos dois campos, avisos e '
          'buscando', (tester) async {
        final b = _Bancada();
        await b.abrir(tester, brilho);
        await tocar(tester, 'partidas-faixa');
        await _ateOFim(
          tester,
          find.textContaining('O iCheckmate não é ligado'),
        );
        await tester.drag(find.byType(ListView), const Offset(0, 900));
        await tester.pumpAndSettle();
        for (final site in SiteDePartidas.values) {
          await tester.enterText(chave('conta-${site.texto}'), _nomeComprido);
        }
        await tocar(tester, 'buscar-partidas');
        expect(find.textContaining('Não existe esse nome'), findsNWidgets(2));

        final desligar = instalarCapturadorDeErros(RegistroDeErros.emMemoria());
        final doTeste = FlutterError.onError;
        FlutterError.onError = (d) {
          // O da rede é relatado; outro é defeito da tela.
          if (d.exception is! ErroDaRede) doTeste?.call(d);
        };
        for (final chave in ['meses', 'lichess']) {
          b.rede.respostas['$chave/$_nomeComprido'] = const ErroDaRede(
            ErroDaRede.tempoEsgotado,
          );
        }
        await tocar(tester, 'buscar-partidas');
        FlutterError.onError = doTeste;
        desligar();
        await _ateOFim(tester, find.textContaining('O iCheckmate não é'));
        expect(
          find.textContaining('Lichess: Não foi possível', skipOffstage: false),
          findsOneWidget,
        );

        b.rede.segurar['meses/$_nomeComprido'] = Completer();
        await tocar(tester, 'buscar-partidas');
        await _ateOFim(tester, chave('andamento-da-busca'));
        await tocar(tester, 'cancelar-busca');
        await b.fechar(tester);
      });

      testWidgets('o resumo, as aberturas e uma abertura', (tester) async {
        final b = _Bancada();
        final doLichess = [
          for (var i = 0; i < 4; i++)
            partida(
              site: SiteDePartidas.lichess,
              lances: 'e4 c6 d4 d5 e5 Bf5',
              data: DateTime.utc(2025, 12, 30, 15 - i),
            ),
          for (var i = 0; i < 4; i++)
            partida(
              site: SiteDePartidas.lichess,
              lances: 'd4 Nf6 c4 g6 Nc3 d5',
              data: DateTime.utc(2025, 12, 30, 10 - i),
              cor: _pretas,
            ),
        ];
        await b.abrir(
          tester,
          brilho,
          guardadas: {
            SiteDePartidas.chessCom: PartidasDaConta(
              nome: _nomeComprido,
              partidas: partidasDeExemplo(),
            ),
            SiteDePartidas.lichess: PartidasDaConta(
              nome: _nomeComprido,
              partidas: doLichess,
            ),
          },
        );
        // Configurações, com os dois nomes compridos.
        expect(find.textContaining(' · Lichess: '), findsOneWidget);
        await tocar(tester, 'partidas-faixa');
        await _ateOFim(tester, chave('cartao-das-derrotas'));

        b.rede.segurar['meses/$_nomeComprido'] = Completer();
        unawaited(b.partidas.atualizar());
        await tester.pump();
        await tester.drag(find.byType(ListView), const Offset(0, 3000));
        await tester.pumpAndSettle();
        // O alto mudou de altura fora da tela: a lista ainda se acerta.
        await tester.drag(find.byType(ListView), const Offset(0, 300));
        await tester.pumpAndSettle();
        expect(chave('atualizando-partidas'), findsOneWidget);
        await tocar(tester, 'cancelar-busca');

        await tester.scrollUntilVisible(
          chave('ver-todas-aberturas'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tocar(tester, 'ver-todas-aberturas');
        await _ateOFim(tester, find.textContaining('Queen').last);
        await tester.drag(
          find.byType(ListView).hitTestable().last,
          const Offset(0, 3000),
        );
        await tester.pumpAndSettle();
        await tocar(tester, 'abertura-Caro-Kann Defense');
        await _ateOFim(tester, chave('cartao-das-variantes'));
        expect(chave('botao-da-abertura').hitTestable(), findsOneWidget);
        await b.fechar(tester);
      });

      testWidgets('o repertório nas partidas: o cartão, as listas, as três '
          'posições e as partidas', (tester) async {
        final b = _Bancada();
        await b.abrir(
          tester,
          brilho,
          guardadas: guardadasDe(partidasComRepertorio()),
          comRepertorios: const [caroKannDasPartidas, italianaDasPartidas],
        );
        Future<void> voltar() async {
          await tester.binding.handlePopRoute();
          await esperar(tester);
        }

        Future<void> rolarETocar(Finder alvo) async {
          await tester.scrollUntilVisible(
            alvo,
            150,
            scrollable: find
                .descendant(
                  of: find.byType(Scaffold).hitTestable().last,
                  matching: find.byType(Scrollable),
                )
                .last,
          );
          await tester.pumpAndSettle();
          await tester.tap(alvo);
          await esperar(tester);
        }

        await tocar(tester, 'partidas-faixa');
        await rolarETocar(chave('ver-as-posicoes'));
        await _ateOFim(tester, chave('mostrar-de-uma-so'));
        await tocar(tester, 'mostrar-de-uma-so');
        await _ateOFim(tester, find.textContaining('1 partida').last);
        await tester.tap(find.byType(ItemDaSaida).hitTestable().last);
        await esperar(tester);
        expect(chave('posicao-guardar').hitTestable(), findsOneWidget);
        await tester.ensureVisible(chave('ver-as-partidas'));
        await tocar(tester, 'ver-as-partidas');
        expect(chave('partidas-da-posicao'), findsOneWidget);
        await voltar();
        await voltar();
        await tocar(tester, 'ver-adversario');
        await tester.tap(find.byType(ItemDaSaida).hitTestable().first);
        await esperar(tester);
        expect(chave('posicao-montar').hitTestable(), findsOneWidget);
        await voltar();
        await voltar();
        await rolarETocar(chave('ver-demoras'));
        await tester.tap(find.byType(ItemDaSaida).hitTestable().first);
        await esperar(tester);
        await tester.ensureVisible(chave('ver-as-partidas'));
        await tocar(tester, 'ver-as-partidas');
        expect(find.textContaining('pensou'), findsWidgets);
        await b.fechar(tester);
      });
    });
  }
}
