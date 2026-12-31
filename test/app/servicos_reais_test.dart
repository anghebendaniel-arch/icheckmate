// O app instala os serviços reais (regra 5 do CLAUDE.md): os testes de tela
// usam banco em memória e versão falsa, então este confere que o main.dart
// passa o banco do aparelho, o leitor de versão do package_info_plus,
// registra as licenças, copia o banco antes de abri-lo (R02a) e abre o
// registro do Diagnóstico com o capturador antes da cópia (TEC-03). O banco
// real abrir no Android, o cenário banco_real_abre do emulador prova.
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/analise_completa.dart';
import 'package:icheckmate/app/arquivos_do_aparelho.dart';
import 'package:icheckmate/app/carregar_base_de_lances.dart';
import 'package:icheckmate/app/carregar_tabela_de_niveis.dart';
import 'package:icheckmate/app/conferencias.dart';
import 'package:icheckmate/app/medidor.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/pagina_no_navegador.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/processo_do_stockfish.dart';
import 'package:icheckmate/app/rede_das_partidas.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/app/servico_da_analise.dart';
import 'package:icheckmate/app/tela_acesa.dart';
import 'package:icheckmate/app/versao.dart';
import 'package:icheckmate/dados/conexao.dart';
import 'package:icheckmate/dominio/analise_guardada.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';

var _vezes = 0;

int _contar(int quanto) => _vezes += quanto;

void main() {
  final main = File('lib/main.dart').readAsStringSync();

  test('o main.dart usa o banco do aparelho e a versão do app instalado', () {
    expect(main, contains('final banco = abrirBancoDoAparelho();'));
    expect(main, contains('banco: banco,'));
    expect(main, contains('lerVersao: lerVersaoDoAparelho'));
    // Garante que o nome acima é o leitor real.
    const LeitorDeVersao leitor = lerVersaoDoAparelho;
    expect(leitor, isNotNull);
  });

  test('o main.dart usa o "Abrir" e o "Salvar" do Android (P01b, P04)', () {
    expect(main, contains('escolherArquivo: escolherArquivoDoAparelho,'));
    expect(main, contains('salvarArquivo: salvarArquivoNoAparelho,'));
    const EscolherArquivo escolher = escolherArquivoDoAparelho;
    const SalvarArquivo salvar = salvarArquivoNoAparelho;
    expect(escolher, isNotNull);
    expect(salvar, isNotNull);
    // Os dois falam com o canal do próprio app.
    final canal = File('lib/app/arquivos_do_aparelho.dart').readAsStringSync();
    expect(canal, contains("MethodChannel('app.icheckmate/arquivos')"));
  });

  test('o main.dart abre as páginas no navegador do Android (POL-04)', () {
    expect(main, contains('abrirPagina: abrirPaginaNoNavegador,'));
    const AbrirPagina abrir = abrirPaginaNoNavegador;
    expect(abrir, isNotNull);
    final canal = File('lib/app/pagina_no_navegador.dart').readAsStringSync();
    expect(canal, contains("MethodChannel('app.icheckmate/paginas')"));
  });

  test('o main.dart guarda as conferências no aparelho e mantém a tela dele '
      'acesa (E06)', () {
    expect(
      main,
      contains(
        'final conferencias = Conferencias.doAparelho(calor: medidor.calor);',
      ),
    );
    expect(main, contains('conferencias: conferencias,'));
    expect(
      Conferencias.doAparelho(calor: semCalor).manterTelaAcesa,
      manterTelaAcesaNoAparelho,
    );
    final canal = File('lib/app/tela_acesa.dart').readAsStringSync();
    expect(canal, contains("MethodChannel('app.icheckmate/tela')"));
  });

  test('o main.dart usa a rede, a pasta e o outro isolate de verdade para as '
      'partidas online (C02a)', () async {
    expect(
      main,
      contains(
        'final partidas = MinhasPartidas.doAparelho(\n'
        '    preferencias: preferencias,\n'
        '    lerVersao: lerVersaoDoAparelho,\n',
      ),
    );
    expect(main, contains('partidas: partidas,'));
    final partidas = MinhasPartidas.doAparelho(
      preferencias: Preferencias.emMemoria(),
      lerVersao: lerVersaoDoAparelho,
    );
    final conexao = partidas.abrirConexao();
    addTearDown(conexao.fechar);
    expect(conexao, isA<ConexaoDeVerdade>());
    // Noutro isolate: o que muda lá não muda aqui.
    _vezes = 0;
    expect(await partidas.foraDaTela(_contar, 1), 1);
    expect(_vezes, 0);

    // A pasta: o arquivo pede a do canal do próprio app.
    TestWidgetsFlutterBinding.ensureInitialized();
    const canal = MethodChannel('app.icheckmate/pasta');
    final pasta = Directory.systemTemp.createTempSync('no_backup');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final pedidos = <String>[];
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(canal, (pedido) async {
            pedidos.add(pedido.method);
            return pasta.path;
          });
    addTearDown(() => mensageiro.setMockMethodCallHandler(canal, null));
    await partidas.arquivo.gravar(const {});
    expect(pedidos, ['semBackup']);
    expect(File('${pasta.path}/partidas.json').existsSync(), isTrue);
    final kotlin = File(
      'android/app/src/main/kotlin/app/icheckmate/CanalDaPasta.kt',
    ).readAsStringSync();
    expect(kotlin, contains('noBackupFilesDir'));
    expect(kotlin, contains('app.icheckmate/pasta'));
    expect(
      File('android/app/src/main/kotlin/app/icheckmate/MainActivity.kt')
          .readAsStringSync(),
      contains('CanalDaPasta('),
    );
  });

  test('o main.dart usa o arquivo e a tabela de verdade na análise completa, com '
      'as mesmas partidas e o mesmo Stockfish das telas (C02b2)', () async {
    expect(
      main,
      contains(
        'final analise = AnaliseCompleta.doAparelho(\n'
        '    partidas: partidas,\n'
        '    motor: motor,\n'
        '    manterTelaAcesa: conferencias.manterTelaAcesa,\n'
        '    calor: medidor.calor,\n',
      ),
    );
    expect('AnaliseCompleta.'.allMatches(main), hasLength(1));
    TestWidgetsFlutterBinding.ensureInitialized();
    final partidas = MinhasPartidas.doAparelho(
      preferencias: Preferencias.emMemoria(),
      lerVersao: lerVersaoDoAparelho,
    );
    final analise = AnaliseCompleta.doAparelho(
      calor: semCalor,
      partidas: partidas,
      motor: ServicoDoMotor(abrir: abrirStockfish),
      manterTelaAcesa: manterTelaAcesaNoAparelho,
    );
    addTearDown(analise.dispose);

    // O serviço do Android, pelo canal do próprio app, com os nomes dos canais
    // de notificação do .arb (C02b3).
    expect(
      analise.servico,
      isA<ServicoDaAnaliseNoAndroid>().having((s) => s.canais, 'canais', (
        andamento: 'Andamento da análise',
        pronta: 'Análise pronta',
      )),
    );

    // A tabela do asset abre, com os nós que o app usa.
    final tabela = await analise.carregarTabela();
    expect((tabela.mes, tabela.partidasPorCelula), ('2026-11', 1000));
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- $arquivoDaTabelaDeNiveis\n'));
    expect(pubspec, isNot(contains('- assets/niveis/\n')));

    // O arquivo, na pasta sem backup, e montado noutro isolate.
    const canal = MethodChannel('app.icheckmate/pasta');
    final pasta = Directory.systemTemp.createTempSync('no_backup');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(canal, (_) async => pasta.path);
    addTearDown(() => mensageiro.setMockMethodCallHandler(canal, null));
    await analise.arquivo.gravar(nenhumaAnalise);
    expect(File('${pasta.path}/analise.json').existsSync(), isTrue);
    _vezes = 0;
    expect(await analise.arquivo.foraDaTela(_contar, 1), 1);
    expect(_vezes, 0);
  });

  test('o main.dart usa a base de lances de verdade, a dos assets '
      '(R09b)', () async {
    expect(
      main,
      contains('carregarBaseDeLances: carregarBaseDeLancesDosAssets,'),
    );
    TestWidgetsFlutterBinding.ensureInitialized();
    final base = await carregarBaseDeLancesDosAssets();
    expect(base.posicoes, 202133);
    // Só o arquivo vai no APK, sem o ORIGEM.md.
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- $arquivoDaBaseDeLances\n'));
    expect(pubspec, isNot(contains('- assets/lances/\n')));
  });

  test('o main.dart usa o Stockfish do aparelho, um só (E01)', () {
    const motor = 'final motor = ServicoDoMotor(abrir: abrirStockfish);';
    expect(motor.allMatches(main), hasLength(1));
    expect('ServicoDoMotor('.allMatches(main), hasLength(1));
    const AbrirProcesso abrir = abrirStockfish;
    expect(abrir, isNotNull);
    // O real é o do pacote, no sabor da rede pequena; em mais nenhum lugar.
    final criam = [
      for (final arquivo
          in Directory('lib')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart')))
        if (arquivo.readAsStringSync().contains('Stockfish.create('))
          arquivo.path,
    ];
    expect(criam, ['lib/app/processo_do_stockfish.dart']);
    expect(
      File(criam.single).readAsStringSync(),
      contains('flavor: StockfishFlavor.light,'),
    );
  });

  test('o main.dart mede com o canal do Android, liga o vigia e encerra o app '
      'com o motor preso depois de tudo gravado (TEC-10)', () {
    for (final trecho in [
      'final processador = CanalDoProcessadorDoAndroid();',
      'MedidorDoAparelho(motor: motor, canal: processador);',
      'medidor.comecar(buscandoPartidas: () => partidas.buscando);',
      'medidor: medidor,',
      'servicoLigado: () => analise.podeSairDoApp,',
      'encerrar: processador.encerrar,',
      for (final quem in [
        'registro.gravado',
        'preferencias.gravado',
        'conferencias.gravado',
        'partidas.arquivo.gravado',
        'analise.gravado',
        'medidor.arquivo.gravado',
        'terminarGravacoes(banco)',
      ])
        '      $quem,\n',
    ]) {
      expect(main, contains(trecho));
    }
    // O arquivo, na pasta sem backup.
    expect(
      File('lib/app/arquivo_do_medidor.dart').readAsStringSync(),
      contains('extends ArquivoSemBackup<MedidaGuardada>'),
    );
    expect(
      File('lib/app/arquivo_sem_backup.dart').readAsStringSync(),
      contains('this._pasta = pastaSemBackupDoAparelho'),
    );
  });

  test('o main.dart registra as licenças antes de abrir o app', () {
    expect(main.indexOf('registrarLicencas();'), greaterThan(0));
    expect(
      main.indexOf('registrarLicencas();'),
      lessThan(main.indexOf('runApp(')),
    );
  });

  test('o banco do aparelho é o arquivo "icheckmate" do drift_flutter', () {
    final conexao = File('lib/dados/conexao.dart').readAsStringSync();
    expect(conexao, contains("driftDatabase(name: 'icheckmate')"));
    // A cópia calcula o mesmo arquivo à parte: '<name>.sqlite'.
    expect(nomeDoArquivoDoBanco, 'icheckmate.sqlite');
  });

  test('o main.dart copia o banco antes de abri-lo, e relata a falha', () {
    const copiar = 'await copiarBancoAntesDeAbrir(relatar: relatarErro);';
    expect(main.indexOf(copiar), greaterThan(0));
    expect(
      main.indexOf(copiar),
      lessThan(main.indexOf('abrirBancoDoAparelho()')),
    );
    expect(
      main.indexOf('WidgetsFlutterBinding.ensureInitialized();'),
      lessThan(main.indexOf(copiar)),
    );
    expect(copiar.allMatches(main), hasLength(1), reason: 'uma cópia só');
  });

  test('o main.dart abre o registro real e instala o capturador antes da '
      'cópia do banco, e passa o registro ao app', () {
    const abrir = 'final registro = await abrirRegistroDoAparelho();';
    const instalar = 'instalarCapturadorDeErros(registro);';
    const copiar = 'await copiarBancoAntesDeAbrir(';
    final ordem = [
      'WidgetsFlutterBinding.ensureInitialized();',
      abrir,
      instalar,
      'registrarLicencas();',
      // Depois do capturador: a falha ao ler vai ao Diagnóstico (T03).
      'final preferencias = await abrirPreferenciasDoAparelho();',
      copiar,
      'runApp(',
    ].map(main.indexOf).toList();
    expect(ordem.every((i) => i > 0), isTrue, reason: '$ordem');
    expect(ordem, [...ordem]..sort());
    expect(main, contains('registro: registro,'));
    expect(main, contains('preferencias: preferencias,'));
  });

  group('registro real e capturador', () {
    late FlutterExceptionHandler? anterior;
    late ErrorCallback? anteriorDaPlataforma;
    late Directory pasta;

    setUp(() {
      anterior = FlutterError.onError;
      anteriorDaPlataforma = PlatformDispatcher.instance.onError;
      pasta = Directory.systemTemp.createTempSync('servicos_reais');
    });
    tearDown(() {
      FlutterError.onError = anterior;
      PlatformDispatcher.instance.onError = anteriorDaPlataforma;
      pasta.deleteSync(recursive: true);
    });

    test('abrirRegistroDoAparelho grava diagnostico.json na pasta de suporte, '
        'e um erro relatado chega ao arquivo', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final registro = await abrirRegistroDoAparelho(pasta: () async => pasta);
      FlutterError.onError = (_) {};
      instalarCapturadorDeErros(registro);
      relatarErro(StateError('x'), StackTrace.current, AcaoDoApp.copiarBanco);
      await registro.gravado;
      final arquivo = File('${pasta.path}/$nomeDoArquivoDoRegistro');
      expect(arquivo.readAsStringSync(), contains('copia_ultimo_erro'));
    });

    test('abrirPreferenciasDoAparelho grava preferencias.json na pasta de '
        'suporte; sem a pasta, o app abre em 1x e o erro vai ao '
        'Diagnóstico', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final preferencias = await abrirPreferenciasDoAparelho(
        pasta: () async => pasta,
      );
      preferencias.velocidade = VelocidadeDoTreino.tresVezes;
      await preferencias.gravado;
      final arquivo = File('${pasta.path}/$nomeDoArquivoDasPreferencias');
      expect(
        arquivo.readAsStringSync(),
        '{"velocidade_do_treino":"3x","velocidade_de_aprender":"1x",'
        '"tamanho_do_treino":"50",'
        '"proxima_linha_do_treino":"bifurcacao","motor_ligado":false,'
        '"motor_tempo":15,"motor_linhas":3,"tema":"claro"}',
      );

      final registro = RegistroDeErros.emMemoria();
      FlutterError.onError = (_) {};
      instalarCapturadorDeErros(registro);
      final semPasta = await abrirPreferenciasDoAparelho(
        pasta: () async => throw const FileSystemException('sem pasta'),
      );
      expect(semPasta.velocidade, VelocidadeDoTreino.umaVez);
      expect(
        registro.erros[AreaDoDiagnostico.outros]!.acao,
        AcaoDoApp.lerPreferencias,
      );
    });

    test(
      'sem a pasta de suporte, o registro fica em memória e o app abre',
      () async {
        final registro = await abrirRegistroDoAparelho(
          pasta: () async => throw const FileSystemException('sem pasta'),
        );
        expect(registro.erros, isEmpty);
      },
    );
  });
}
