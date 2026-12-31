// O treino no app inteiro, com banco em memória: abrir o estudo do repertório
// "Caro-Kann", tocar, jogar e esperar o banco.
import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:material_ui/material_ui.dart';

import 'app_de_teste.dart';
import 'arvore_de_teste.dart';

const caroKannDoApp = [
  'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ exf6 c3 Bd6',
  'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ gxf6 Nf3 Bf5',
];

Finder chave(String nome) => find.byKey(Key(nome));

/// Dá tempo ao banco e termina as animações. O pumpAndSettle volta antes das
/// esperas do treino.
Future<void> esperar(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pumpAndSettle();
}

Future<void> tocar(WidgetTester tester, String nome) async {
  await tester.tap(chave(nome));
  await esperar(tester);
}

String texto(WidgetTester tester, String nome) {
  final t = tester.widget<Text>(chave(nome));
  return t.data ?? t.textSpan!.toPlainText();
}

/// Depois de um lance errado no treino, espera a peça dele voltar (T22).
Future<void> jogar(
  WidgetTester tester,
  String uci, {
  String tabuleiro = 'treino-tabuleiro',
}) async {
  bool fora() => tester
      .widget<Chessboard>(chave(tabuleiro))
      .annotations
      .values
      .any((a) => a.symbol == '✗');
  for (var i = 0; i < 30 && fora(); i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  final r = tester.getRect(chave(tabuleiro));
  final lado = r.width / 8;
  final brancasEmbaixo =
      tester.widget<Chessboard>(chave(tabuleiro)).orientation == Side.white;
  for (final casa in [uci.substring(0, 2), uci.substring(2, 4)]) {
    // Com as pretas embaixo, a h1 é a do alto, à esquerda.
    final x = casa.codeUnitAt(0) - 97;
    final y = int.parse(casa[1]) - 1;
    final (coluna, fileira) = brancasEmbaixo ? (x, 7 - y) : (7 - x, y);
    await tester.tapAt(
      r.topLeft + Offset((coluna + 0.5) * lado, (fileira + 0.5) * lado),
    );
    await tester.pump();
  }
}

/// Grava [linha] com o app aberto: o banco pode esperar por uma consulta que anda
/// com o relógio do teste.
Future<void> gravarComATela(
  WidgetTester tester,
  BancoDoApp banco,
  int id,
  String linha, {
  DateTime Function()? agora,
}) async {
  var feito = false;
  unawaited(
    gravarLinha(
      RepositorioDaArvore(banco, agora: agora),
      id,
      linha,
    ).then((_) => feito = true),
  );
  for (var i = 0; i < 400 && !feito; i++) {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2)),
    );
  }
  expect(feito, isTrue);
}

/// Abre o app com o repertório "Caro-Kann" (pretas) e entra no estudo.
Future<(BancoDoApp, int)> abrirEstudo(
  WidgetTester tester, {
  List<String> linhas = caroKannDoApp,
  MotorDeAnalise? motor,
  Preferencias? preferencias,
}) async {
  telaDeCelular(tester);
  final banco = await abrirAppDeTeste(
    tester,
    motor: motor,
    preferencias: preferencias,
  );
  late int id;
  await tester.runAsync(() async {
    final criado = RepositorioDeRepertorios(banco)
        .criar(nome: 'Caro-Kann', descricao: '', cor: CorDoRepertorio.pretas);
    id = await criado;
  });
  await esperar(tester);
  for (final linha in linhas) {
    await gravarComATela(tester, banco, id, linha);
  }
  await esperar(tester);
  await tester.tap(find.text('Caro-Kann'));
  await esperar(tester);
  return (banco, id);
}

Future<int> idDe(WidgetTester tester, BancoDoApp banco, String san) async =>
    (await tester.runAsync(
      () async => (await banco.select(banco.lances).get())
          .singleWhere((l) => l.san == san)
          .id,
    ))!;

/// Um banco com o "Caro-Kann" (pretas) já gravado, para preparar treinos ANTES
/// de abrir o app: com ele aberto, os cartões não os releriam.
Future<(BancoDoApp, int, ArvoreDoRepertorio)> bancoComCaroKann(
  WidgetTester tester,
) async => (await tester.runAsync(() async {
  final banco = BancoDoApp(NativeDatabase.memory());
  final id = await RepositorioDeRepertorios(banco)
      .criar(nome: 'Caro-Kann', descricao: '', cor: CorDoRepertorio.pretas);
  final arvores = RepositorioDaArvore(banco);
  for (final linha in caroKannDoApp) {
    await gravarLinha(arvores, id, linha);
  }
  return (banco, id, await arvores.observarArvore(id).first);
}))!;

/// Tela de celular comum (411 × 914 dp).
void telaDeCelular(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}
