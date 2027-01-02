// Auxiliares dos cenários do emulador (cenarios_test.dart e
// cenarios_parte_2_test.dart):
// abrir o app num banco em memória, capturar, esperar o banco e a base,
// jogar no tabuleiro e montar árvores pelo repositório, sem toques (R02b).
import 'dart:convert';
import 'dart:io';

import 'package:chessground/chessground.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/analise_completa.dart';
import 'package:icheckmate/app/arquivos_do_aparelho.dart';
import 'package:icheckmate/app/carregar_aberturas.dart';
import 'package:icheckmate/app/carregar_base_de_lances.dart';
import 'package:icheckmate/app/conferencias.dart';
import 'package:icheckmate/app/icheckmate_app.dart';
import 'package:icheckmate/app/licencas.dart';
import 'package:icheckmate/app/medidor.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/pagina_no_navegador.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/versao.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/tema_do_app.dart';
import 'package:icheckmate/telas/barra_de_baixo.dart' show AbaDoApp;
import 'package:icheckmate/telas/diagnostico.dart' show TelaDiagnostico;
import 'package:icheckmate/telas/efeito_do_resultado.dart';
import 'package:icheckmate/telas/icone_do_treino.dart';
import 'package:icheckmate/telas/montagem_espera.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/apoio/arvore_de_teste.dart';
import '../test/apoio/medidor_falso.dart';
import '../test/apoio/motor_falso.dart';
import '../test/apoio/ritmo_da_montagem.dart';
import '../test/apoio/ritmo_do_resultado.dart';
import '../test/apoio/tabela_de_niveis_de_teste.dart';
import '../test_driver/capturas.dart';

// Preparado na 1ª linha do main(), antes de qualquer testWidgets. Variável de
// topo com inicializador só roda no 1º uso, e aí o testWidgets já criou outro
// binding, e o resultado não chega ao driver (TEC-02b).
late final IntegrationTestWidgetsFlutterBinding binding;

bool _superficieConvertida = false;

/// No setUp de cada cenário: a 1ª captura converte a superfície de novo.
void reiniciarCaptura() => _superficieConvertida = false;

/// Captura a tela com o nome dado. No Android, a superfície do Flutter
/// precisa virar imagem antes da 1ª captura de cada cenário: o
/// integration_test desfaz a conversão no fim de cada teste (TEC-02c). A foto
/// vai ao driver em base64, não na lista de bytes do integration_test (R14d);
/// por isso o takeScreenshot só aparece aqui (guarda_dos_cenarios_test.dart).
Future<void> capturar(WidgetTester tester, String nome) async {
  await prepararCaptura(tester);
  // O quadro pode ainda não ter chegado à imagem: 300 ms de verdade e mais um
  // quadro antes da foto (T06).
  await Future<void>.delayed(const Duration(milliseconds: 300));
  await tester.pump();
  final bytes = await binding.takeScreenshot(nome);
  guardarCaptura(binding.reportData!, nome, bytes);
}

/// O que a 1ª captura faz antes da foto. À parte, para adiantar num cenário
/// que captura um aviso que some.
Future<void> prepararCaptura(WidgetTester tester) async {
  if (!_superficieConvertida) {
    await binding.convertFlutterSurfaceToImage();
    _superficieConvertida = true;
  }
  await tester.pumpAndSettle();
}

/// O tema escuro do celular, até o fim do cenário, antes do [abrirApp], que põe
/// o app em "Igual ao celular" (de fábrica, ele abre no claro: TEC-07).
void temaEscuro(WidgetTester tester) {
  tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
}

/// Digita [texto] em [campo] (um widget com chave), o único jeito de digitar
/// nos cenários (test/guarda_dos_cenarios_test.dart). Ao abrir, o teclado do
/// emulador pode apagar o que foi digitado antes dele: espera o teclado
/// aparecer (até 5 s), digita, confere o campo e tenta até 3 vezes.
Future<void> digitar(WidgetTester tester, Finder campo, String texto) async {
  final editavel = find.descendant(
    of: campo,
    matching: find.byType(EditableText),
    matchRoot: true,
  );
  var lido = '';
  for (var vez = 0; vez < 3; vez++) {
    await tester.ensureVisible(campo);
    await tester.pumpAndSettle();
    await tester.tap(campo);
    await esperarTeclado(tester, const Duration(seconds: 5));
    await tester.enterText(campo, texto);
    // O Android responde depois: um tempo para o campo assentar.
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    lido = tester.widget<EditableText>(editavel).controller.text;
    if (lido == texto) return;
  }
  final chave = switch (tester.widget(campo).key) {
    ValueKey<String>(:final value) => value,
    final outra => '$outra',
  };
  fail("o campo $chave ficou com '$lido' em vez de '$texto'");
}

/// Espera o teclado do Android subir por até [limite]. Se o emulador não o
/// mostrar, o cenário segue.
Future<void> esperarTeclado(WidgetTester tester, Duration limite) async {
  final fim = DateTime.now().add(limite);
  while (tester.view.viewInsets.bottom == 0 && DateTime.now().isBefore(fim)) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Tira o foco e espera o teclado descer (até 5 s).
Future<void> fecharTeclado(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final fim = DateTime.now().add(const Duration(seconds: 5));
  while (tester.view.viewInsets.bottom > 0 && DateTime.now().isBefore(fim)) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

bool _licencasDosPacotesRegistradas = false;

Future<String> lerNotices() async {
  final bytes = await rootBundle.load('NOTICES.Z');
  return utf8.decode(gzip.decode(bytes.buffer.asUint8List()));
}

/// O TestWidgetsFlutterBinding.initLicenses() (flutter_test, binding.dart) não
/// registra licença nenhuma, e o integration_test herda isso; no app de
/// verdade, o ServicesBinding (flutter, services/binding.dart, _addLicenses e
/// _parseLicenses) registra um coletor que lê o NOTICES.Z. Este faz o mesmo,
/// só aqui: no APK o Flutter já registra as licenças dos pacotes (R01b).
void _registrarLicencasDosPacotes() {
  if (_licencasDosPacotesRegistradas) return;
  _licencasDosPacotesRegistradas = true;
  LicenseRegistry.addLicense(() async* {
    final texto = await lerNotices();
    for (final licenca in texto.split('\n${'-' * 80}\n')) {
      final corte = licenca.indexOf('\n\n');
      if (corte >= 0) {
        yield LicenseEntryWithLineBreaks(
          licenca.substring(0, corte).split('\n'),
          licenca.substring(corte + 2),
        );
      } else {
        yield LicenseEntryWithLineBreaks(const <String>[], licenca);
      }
    }
  });
}

/// O app aberto num cenário: o banco e os repositórios, para preparar dados
/// sem toques.
typedef AppDoCenario = ({
  BancoDoApp banco,
  RepositorioDeRepertorios repertorios,
  RepositorioDaArvore arvores,
});

/// Abre o app como o main.dart (base dos assets, versão do app instalado,
/// licenças), mas num banco em memória novo (ou [banco], do cenário) e com o
/// registro de erros em memória (ou [registro]) e um seletor de arquivos que
/// volta sem escolher (ou [escolherArquivo]) e uma tela "Salvar" que volta sem
/// salvar (ou [salvarArquivo]), um navegador que não abre (ou [abrirPagina]:
/// o de verdade tiraria o app da frente), as preferências em memória, com o
/// treino em 1x e o motor desligado (ou [preferencias]), um Stockfish falso (ou
/// [motor]: o pumpAndSettle não combina com números que mudam) e as conferências em
/// memória, sem mexer na tela do aparelho (ou [conferencias]) e as partidas
/// online vazias e sem rede (ou [partidas]: nenhum cenário acessa a internet), a
/// análise completa delas em memória, com uma tabela por rating inventada (ou
/// [analise], com o mesmo motor e as mesmas partidas), um medidor falso, frio e
/// parado (ou [medidor]), e "Montar com ajuda" sem a
/// espera entre as perguntas (ou no [ritmo]), os resultados sem a parada nem o
/// movimento (ou no [resultado]), na aba Treinar (ou na [abaInicial]; a do app é
/// `ICheckmateApp.abaDeFabrica`); devolve o banco e os repositórios
/// para preparar dados. O app sai da tela e o banco fecha no fim do cenário.
Future<AppDoCenario> abrirApp(
  WidgetTester tester, {
  BancoDoApp? banco,
  RegistroDeErros? registro,
  EscolherArquivo? escolherArquivo,
  SalvarArquivo? salvarArquivo,
  AbrirPagina? abrirPagina,
  Preferencias? preferencias,
  MotorDeAnalise? motor,
  Conferencias? conferencias,
  MinhasPartidas? partidas,
  AnaliseCompleta? analise,
  Medidor? medidor,
  RitmoDaMontagem ritmo = RitmoDaMontagem.semEspera,
  RitmoDoResultado resultado = RitmoDoResultado.semEspera,
  AbaDoApp abaInicial = AbaDoApp.meusTreinos,
}) async {
  montarNoRitmo(ritmo);
  resultadoNoRitmo(resultado);
  registrarLicencas();
  _registrarLicencasDosPacotes();
  final asPreferencias = preferencias ?? Preferencias.emMemoria();
  if (tester.platformDispatcher.platformBrightness == Brightness.dark) {
    asPreferencias.tema = TemaDoApp.sistema;
  }
  final bancoDoCenario = banco ?? BancoDoApp(NativeDatabase.memory());
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await bancoDoCenario.close();
  });
  final oMotor = motor ?? MotorFalso();
  final oMedidor = medidor ?? MedidorFalso();
  final asPartidas =
      partidas ?? MinhasPartidas.emMemoria(preferencias: asPreferencias);
  await tester.pumpWidget(
    ICheckmateApp(
      abaInicial: abaInicial,
      carregarAberturas: carregarAberturasDosAssets,
      carregarBaseDeLances: carregarBaseDeLancesDosAssets,
      banco: bancoDoCenario,
      lerVersao: lerVersaoDoAparelho,
      escolherArquivo: escolherArquivo ?? () async => null,
      salvarArquivo: salvarArquivo ?? (_, _) async => false,
      abrirPagina: abrirPagina ?? (_) async {},
      registro: registro ?? RegistroDeErros.emMemoria(),
      preferencias: asPreferencias,
      motor: oMotor,
      conferencias:
          conferencias ?? Conferencias.emMemoria(calor: oMedidor.calor),
      partidas: asPartidas,
      analise:
          analise ??
          AnaliseCompleta.emMemoria(
            partidas: asPartidas,
            motor: oMotor,
            carregarTabela: () async => tabelaDaAnalise,
            calor: oMedidor.calor,
          ),
      medidor: oMedidor,
    ),
  );
  await tester.pumpAndSettle();
  return repositoriosDe(bancoDoCenario);
}

/// Os repositórios de um [banco], também antes de abrir o app nele.
AppDoCenario repositoriosDe(BancoDoApp banco) => (
  banco: banco,
  repertorios: RepositorioDeRepertorios(banco),
  arvores: RepositorioDaArvore(banco),
);

/// Espera [alvo] aparecer (Stream do banco, base em isolate, versão).
Future<void> esperar(WidgetTester tester, Finder alvo) async {
  final limite = DateTime.now().add(const Duration(seconds: 20));
  while (alvo.evaluate().isEmpty && DateTime.now().isBefore(limite)) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
  await tester.pumpAndSettle();
  expect(alvo, findsWidgets);
}

Finder chave(String chave) => find.byKey(Key(chave));

/// Os 3 repertórios do mockup; devolve os ids pelo nome.
Future<Map<String, int>> tresRepertorios(
  WidgetTester tester,
  RepositorioDeRepertorios repo,
) async {
  final ids = {
    'Índia do Rei': await repo.criar(
      nome: 'Índia do Rei',
      descricao: 'Contra d4, c4 e Nf3',
      cor: CorDoRepertorio.pretas,
    ),
    'Caro-Kann': await repo.criar(
      nome: 'Caro-Kann',
      descricao: descricaoDaCaro,
      cor: CorDoRepertorio.pretas,
    ),
    'Abert. Inglesa': await repo.criar(
      nome: 'Abert. Inglesa',
      descricao: 'Sistema com g3 e Bg2 contra tudo',
      cor: CorDoRepertorio.brancas,
    ),
  };
  await esperar(tester, find.text('Abert. Inglesa'));
  return ids;
}

const descricaoDaCaro = 'Tartakower e Clássica; contra o Avanço, c5';

/// Nomes dos cartões, de cima para baixo.
List<String> nomesNaTela(WidgetTester tester, List<String> nomes) {
  final visiveis = [
    for (final n in nomes)
      if (find.text(n).evaluate().isNotEmpty) n,
  ];
  visiveis.sort(
    (a, b) => tester
        .getTopLeft(find.text(a))
        .dy
        .compareTo(tester.getTopLeft(find.text(b)).dy),
  );
  return visiveis;
}

const nomes = ['Abert. Inglesa', 'Caro-Kann', 'Índia do Rei', 'Inglesa'];

/// Vai ao Tabuleiro livre.
Future<void> abrirTabuleiroLivre(WidgetTester tester) async {
  await tester.tap(chave('aba-tabuleiro-livre'));
  await tester.pumpAndSettle();
  expect(find.widgetWithText(AppBar, 'Tabuleiro livre'), findsOneWidget);
}

/// Centro da casa (ex.: "e2") pelo retângulo do tabuleiro de chave
/// [tabuleiro]; com as pretas embaixo, colunas e fileiras invertem.
Offset centroDaCasa(
  WidgetTester tester,
  String casa, {
  String tabuleiro = 'tabuleiro',
  bool pretasEmbaixo = false,
}) {
  final r = tester.getRect(find.byKey(Key(tabuleiro)));
  var coluna = casa.codeUnitAt(0) - 'a'.codeUnitAt(0);
  var deCima = 7 - (int.parse(casa[1]) - 1);
  if (pretasEmbaixo) {
    coluna = 7 - coluna;
    deCima = 7 - deCima;
  }
  final lado = r.width / 8;
  return Offset(r.left + (coluna + 0.5) * lado, r.top + (deCima + 0.5) * lado);
}

/// Toca a casa de origem e depois a de destino.
Future<void> jogar(
  WidgetTester tester,
  String de,
  String para, {
  String tabuleiro = 'tabuleiro',
  bool pretasEmbaixo = false,
}) async {
  for (final casa in [de, para]) {
    await tester.tapAt(
      centroDaCasa(
        tester,
        casa,
        tabuleiro: tabuleiro,
        pretasEmbaixo: pretasEmbaixo,
      ),
    );
    await tester.pumpAndSettle();
  }
}

/// O nome da abertura nas 2 linhas, como o rótulo da base ("C50 Italian
/// Game", "B15 Caro-Kann Defense: Main Line").
String nomeNaTela(WidgetTester tester) {
  final primeira = textoDe(tester, 'estudo-nome-1');
  final segunda = textoDe(tester, 'estudo-nome-2');
  return segunda.isEmpty ? primeira : '$primeira: $segunda';
}

/// Espera o texto do nome da abertura (a base carrega num isolate).
Future<void> esperarNome(WidgetTester tester, String esperado) async {
  final limite = DateTime.now().add(const Duration(seconds: 20));
  while (nomeNaTela(tester) != esperado && DateTime.now().isBefore(limite)) {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await tester.pump();
  }
  expect(nomeNaTela(tester), esperado);
}

/// Cria um repertório e grava as [linhas] (SAN) pelo repositório da árvore.
Future<int> criarComArvore(
  AppDoCenario app,
  String nome,
  String descricao,
  CorDoRepertorio cor, [
  List<String> linhas = const [],
]) async {
  final id = await app.repertorios.criar(
    nome: nome,
    descricao: descricao,
    cor: cor,
  );
  for (final linha in linhas) {
    await gravarLinha(app.arvores, id, linha);
  }
  return id;
}

/// O id do lance [san] da árvore do repertório (único).
Future<int> idDoLance(AppDoCenario app, int repertorioId, String san) async {
  final arvore = await app.arvores.observarArvore(repertorioId).first;
  return arvore.lances.singleWhere((l) => l.san == san).id;
}

/// O id do último lance da linha [sans] ("e4 c6 d4 d5 Nc3"), achado pela
/// posição de onde ele sai: para um SAN que aparece mais de uma vez na árvore.
Future<int> idDoFimDaLinha(
  AppDoCenario app,
  int repertorioId,
  String sans,
) async {
  final arvore = await app.arvores.observarArvore(repertorioId).first;
  var posicao = arvore.raiz!;
  late LanceDaArvore lance;
  for (final san in sans.split(' ')) {
    lance = arvore.lancesDe(posicao).singleWhere((l) => l.san == san);
    posicao = arvore.posicaoPorId(lance.paraPosicaoId)!;
  }
  return lance.id;
}

/// Os textos do widget de [chaveDoWidget] (ele mesmo ou dentro dele), juntos
/// por espaço.
String textoDe(WidgetTester tester, String chaveDoWidget) => [
  for (final e
      in find
          .descendant(
            of: chave(chaveDoWidget),
            matching: find.byType(Text),
            matchRoot: true,
          )
          .evaluate())
    (e.widget as Text).data ?? '',
].join(' ');

/// As fichas da linha atual do estudo.
List<String> fichas(WidgetTester tester) => [
  for (var i = 0; chave('ficha-$i').evaluate().isNotEmpty; i++)
    textoDe(tester, 'ficha-$i'),
];

/// Espera o texto de [chaveDoWidget] ficar [esperado] (base em isolate,
/// banco).
Future<void> esperarTexto(
  WidgetTester tester,
  String chaveDoWidget,
  String esperado,
) async {
  final limite = DateTime.now().add(const Duration(seconds: 20));
  while (textoDe(tester, chaveDoWidget) != esperado &&
      DateTime.now().isBefore(limite)) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
  await tester.pumpAndSettle();
  expect(textoDe(tester, chaveDoWidget), esperado);
}

/// Espera [alvo] sumir (Stream do banco).
Future<void> esperarSumir(WidgetTester tester, Finder alvo) async {
  final limite = DateTime.now().add(const Duration(seconds: 20));
  while (alvo.evaluate().isNotEmpty && DateTime.now().isBefore(limite)) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
  await tester.pumpAndSettle();
  expect(alvo, findsNothing);
}

// O treino (cenarios_do_treino.dart e cenarios_dos_treinos.dart).

const comentarioDoExf6 =
    'Aceito os peões dobrados em troca de peças ativas e roque rápido.';

/// O "Caro-Kann" dos cenários do treino: 8 lances das pretas em 2 linhas, com
/// um comentário no 5… exf6.
Future<int> criarCaroKann(AppDoCenario app) async {
  final id = await criarComArvore(
    app,
    'Caro-Kann',
    '',
    CorDoRepertorio.pretas,
    [
      'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ exf6 c3 Bd6',
      'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ gxf6 Nf3 Bf5',
    ],
  );
  await app.arvores.gravarComentario(
    await idDoLance(app, id, 'exf6'),
    comentarioDoExf6,
  );
  return id;
}

/// Rola Configurações até [c], que pode estar na dobra ou embaixo dela.
Future<void> rolarConfiguracoes(WidgetTester tester, String c) async {
  await tester.scrollUntilVisible(
    chave(c),
    150,
    scrollable: find.byType(Scrollable).hitTestable().first,
  );
  await tester.ensureVisible(chave(c));
  await tester.pumpAndSettle();
}

Future<void> tocar(WidgetTester tester, String c) async {
  await tester.tap(chave(c));
  await tester.pumpAndSettle();
}

/// O » até o 5. Nxf6+, a única bifurcação.
Future<void> irAoNxf6(WidgetTester tester) async {
  await tocar(tester, 'estudo-bifurcacao-proxima');
  expect(fichas(tester).last, '5. Nxf6+');
}

/// Abre a folha e escolhe [opcao].
Future<void> treinar(WidgetTester tester, String opcao) async {
  await tocar(tester, 'treinar');
  await esperar(tester, chave('folha-titulo'));
  await tocar(tester, opcao);
  await esperar(tester, chave('treino-tabuleiro'));
}

/// Espera o tabuleiro do treino aceitar lance: depois de um erro, a peça vai,
/// leva o ✗ e volta (T22).
Future<void> esperarAVez(WidgetTester tester) async {
  bool aceita() =>
      tester
          .widget<Chessboard>(chave('treino-tabuleiro'))
          .controller
          .game
          .playerSide !=
      PlayerSide.none;
  final limite = DateTime.now().add(const Duration(seconds: 20));
  while (!aceita() && DateTime.now().isBefore(limite)) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
  await tester.pumpAndSettle();
  expect(aceita(), isTrue);
}

/// Espera a vez da pessoa, joga pelas pretas (ou, sem [pretasEmbaixo], pelas
/// brancas) e espera [depois], um texto que só o próximo estado tem.
Future<void> jogarNoTreino(
  WidgetTester tester,
  String uci,
  String depois, {
  bool pretasEmbaixo = true,
}) async {
  await esperarAVez(tester);
  await jogar(
    tester,
    uci.substring(0, 2),
    uci.substring(2, 4),
    tabuleiro: 'treino-tabuleiro',
    pretasEmbaixo: pretasEmbaixo,
  );
  await aparecer(tester, depois);
}

Future<void> aparecer(WidgetTester tester, String texto) =>
    esperar(tester, find.textContaining(texto));

Future<void> capturarComIcones(WidgetTester tester, String nome) async {
  final contexto = tester.element(find.byType(Scaffold).last);
  for (final icone in IconeDoTreino.values) {
    await precacheImage(icone.imagem, contexto);
  }
  await tester.pump();
  await capturar(tester, nome);
}

/// Na tela do Diagnóstico: a lista só monta o que está perto da vista.
Future<void> rolarODiagnostico(
  WidgetTester tester,
  Finder alvo, {
  double passo = 150,
}) async {
  await tester.scrollUntilVisible(
    alvo,
    passo,
    scrollable: find.descendant(
      of: find.byType(TelaDiagnostico),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
}
