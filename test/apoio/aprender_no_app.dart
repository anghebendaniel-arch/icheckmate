// A aba Aprender no app inteiro, com motor falso e uma base de lances pequena
// (saiu de aprender_test.dart na R14b): abrir, andar pela tela da abertura,
// relembrar, montar e treinar uma variante.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/aprender_bolinha.dart';
import 'package:icheckmate/telas/barra_de_baixo.dart' show AbaDoApp;
import 'package:icheckmate/telas/montagem_tela.dart';
import 'package:icheckmate/telas/montagem_textos.dart';
import 'package:material_ui/material_ui.dart';

import 'app_de_teste.dart';
import 'arvore_de_teste.dart';
import 'lances_de_teste.dart';
import 'motor_falso.dart';
import 'ritmo_da_montagem.dart';
import 'treino_no_app.dart' show chave, esperar, jogar, telaDeCelular, tocar;
import 'treinos_de_teste.dart' show gravarTreino;

import 'ritmo_do_resultado.dart';

final aberturasDaCaroKann = BaseDeAberturas.deTsv(const [
  "B00\tKing's Pawn Game\t1. e4",
  'B10\tCaro-Kann Defense\t1. e4 c6',
  'B12\tCaro-Kann Defense: Advance Variation\t1. e4 c6 2. d4 d5 3. e5',
  'B13\tCaro-Kann Defense: Exchange Variation\t1. e4 c6 2. d4 d5 3. exd5',
]);

class AprenderNoApp {
  AprenderNoApp(this.banco, this.preferencias);

  final BancoDoApp banco;
  final Preferencias preferencias;

  Future<List<LinhaDeTreino>> treinos(WidgetTester tester) async =>
      (await tester.runAsync(() => banco.select(banco.treinos).get()))!;
}

/// [linhas]: um repertório de pretas "Meu", com elas; [emAprender]: a linha de
/// partida dele, em UCI; [treinados]: os lances já certos num treino ("c6 d5").
/// [semPosicoes]: o repertório existe, vazio. [preparar]:
/// o que entra no banco e nas preferências antes de o app abrir.
Future<AprenderNoApp> abrirEmAprender(
  WidgetTester tester, {
  List<String> linhas = const [],
  List<String>? emAprender,
  bool comRating = true,
  String? treinados,
  bool semPosicoes = false,
  AbaDoApp abaInicial = AbaDoApp.meusTreinos,
  Future<BaseDeLances> Function()? base,
  BaseDeAberturas? nomes,
  bool resultadoNaHora = true,
  Future<void> Function(BancoDoApp, Preferencias)? preparar,
}) async {
  telaDeCelular(tester);
  montarSemEspera();
  if (resultadoNaHora) resultadoSemEspera();
  final preferencias = Preferencias.emMemoria();
  if (comRating) preferencias.ratingDosAdversarios = FaixaDeRating.de1400a1599;
  final banco = (await tester.runAsync(() async {
    final banco = BancoDoApp(NativeDatabase.memory());
    await preparar?.call(banco, preferencias);
    if (linhas.isEmpty && !semPosicoes) return banco;
    final id = await RepositorioDeRepertorios(banco)
        .criar(nome: 'Meu', descricao: '', cor: CorDoRepertorio.pretas);
    for (final linha in linhas) {
      await gravarLinha(RepositorioDaArvore(banco), id, linha);
    }
    if (treinados != null) {
      await gravarTreino(
        RepositorioDeTreinos(banco),
        id,
        await RepositorioDaArvore(banco).lerArvore(id),
        treinados,
      );
    }
    return banco;
  }))!;
  if (emAprender != null) preferencias.aprender(1, emAprender);
  await abrirAppDeTeste(
    tester,
    banco: banco,
    base: nomes ?? aberturasDaCaroKann,
    motor: MotorFalso(responderTudo: true),
    preferencias: preferencias,
    baseDeLances: base ?? () async => baseDaCaroKann(),
    abaInicial: abaInicial,
  );
  await esperar(tester);
  return AprenderNoApp(banco, preferencias);
}

const partidaDaCaroKann = ['e2e4', 'c7c6'];

/// Da aba até a tela da Caro-Kann recém-criada.
Future<void> criarACaroKann(WidgetTester tester) async {
  await tocar(tester, 'aba-aprender');
  await tocar(tester, 'aprender-nova');
  await tocar(tester, 'montagem-pretas');
  await tester.ensureVisible(chave('abertura-e4 c6'));
  await tocar(tester, 'abertura-e4 c6');
}

Future<void> voltar(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await esperar(tester);
}

/// As bolinhas, na ordem do caminho: a 2ª fileira vai ao contrário na tela.
List<String> bolinhas(WidgetTester tester) => [
  for (final b
      in tester
          .widgetList<BolinhaDaVariante>(find.byType(BolinhaDaVariante))
          .toList()
        ..sort((a, b) => '${a.key}'.compareTo('${b.key}')))
    '${b.variante.nivel.name} '
        '${nomeDaVariante(AppLocalizations.of(tester.element(find.byWidget(b))), b.variante)}'
        '${b.feita ? ' ✓' : ''}${b.escolhida ? ' <' : ''}',
];

/// O "Começar" do cartão entre a escolha dos lances e o treino (R14c).
Future<void> comecarOTeste(WidgetTester tester) =>
    tocar(tester, 'agora-comecar');

/// Joga no treino: as brancas levam um tempo para responder.
Future<void> responderNoTreino(WidgetTester tester, String uci) async {
  await tester.pump(const Duration(seconds: 2));
  await jogar(tester, uci);
  await tester.pump(const Duration(seconds: 2));
  await esperar(tester);
}

Future<void> verETocar(WidgetTester tester, Finder onde) async {
  await tester.ensureVisible(onde);
  await tester.pumpAndSettle();
  await tester.tap(onde);
  await esperar(tester);
}

/// Escolhe a 1ª sugestão de cada pergunta, até a montagem sair.
Future<int> guardarTudo(WidgetTester tester) async {
  var respostas = 0;
  while (find.byType(TelaDaMontagem).evaluate().isNotEmpty) {
    expect(respostas, lessThan(9), reason: 'no máximo 8 por vez');
    final linha = find.byWidgetPredicate(
      (w) => switch (w.key) {
        ValueKey<String>(:final value) => value.startsWith('guardar-'),
        _ => false,
      },
    );
    await verETocar(tester, linha.first);
    respostas++;
  }
  return respostas;
}

/// Joga na tela da montagem os lances de antes da primeira pergunta, de memória
/// (R14b) ou ensinados (R14e).
Future<void> relembrar(WidgetTester tester, List<String> ucis) async {
  for (final uci in ucis) {
    await jogar(tester, uci, tabuleiro: 'montagem-tabuleiro');
    await esperar(tester);
  }
}
