// Monta o app inteiro para testes de tela: banco em memória, base de
// aberturas mínima (ou a dada), versão falsa e registro de erros em memória
// (ou o dado).
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/analise_completa.dart';
import 'package:icheckmate/app/arquivos_do_aparelho.dart';
import 'package:icheckmate/app/conferencias.dart';
import 'package:icheckmate/app/icheckmate_app.dart';
import 'package:icheckmate/app/medidor.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/pagina_no_navegador.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/versao.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';
import 'package:icheckmate/telas/barra_de_baixo.dart' show AbaDoApp;

import 'lances_de_teste.dart';
import 'medidor_falso.dart';
import 'motor_falso.dart';
import 'tabela_de_niveis_de_teste.dart';

/// Base mínima: só o 1. e4 tem nome.
final BaseDeAberturas baseDeTeste = BaseDeAberturas.deTsv(const [
  "B00\tKing's Pawn Game\t1. e4",
]);

/// A base de lances mínima: só o 1. e4 c6 2. d4.
final BaseDeLances baseDeLancesDeTeste = baseDeLancesPequena(const {
  'e4 c6': {'d4': 1000},
});

/// Abre o app num banco em memória novo (ou em [banco]) e devolve o banco. No fim do teste,
/// [fecharApp].
/// [base]: outra base de aberturas (o estudo usa a real, lida do disco).
/// [baseDeLances]: a de "Montar com ajuda" (o padrão é a mínima).
/// [escolherArquivo]: o seletor da importação (o padrão volta sem escolher).
/// [salvarArquivo]: a tela "Salvar" (o padrão volta sem salvar).
/// [abrirPagina]: o navegador (o padrão não faz nada).
/// [preferencias]: a velocidade do treino (o padrão é 2x, em memória).
/// [motor]: o Stockfish (o padrão é um falso sem respostas).
/// [conferencias]: as do Stockfish (o padrão são novas, em memória).
/// [partidas]: as online (o padrão são novas, em memória e sem rede, com as
/// mesmas [preferencias]).
/// [analise]: a completa (o padrão é uma nova, em memória, com as mesmas
/// [partidas] e o mesmo [motor]).
/// [medidor]: o do processador (o padrão é um falso, com valores fixos).
/// [assets]: os arquivos do app (o padrão são os de verdade).
/// [registro]: o registro do Diagnóstico (o padrão é um novo, em memória).
/// [abaInicial]: onde abre e aonde o voltar leva (o padrão é Treinar; a do app é
/// `ICheckmateApp.abaDeFabrica`).
Future<BancoDoApp> abrirAppDeTeste(
  WidgetTester tester, {
  LeitorDeVersao? lerVersao,
  BaseDeAberturas? base,
  RegistroDeErros? registro,
  Preferencias? preferencias,
  EscolherArquivo? escolherArquivo,
  SalvarArquivo? salvarArquivo,
  AbrirPagina? abrirPagina,
  BancoDoApp? banco,
  MotorDeAnalise? motor,
  Conferencias? conferencias,
  MinhasPartidas? partidas,
  AnaliseCompleta? analise,
  Medidor? medidor,
  AssetBundle? assets,
  Future<BaseDeLances> Function()? baseDeLances,
  AbaDoApp abaInicial = AbaDoApp.meusTreinos,
}) async {
  banco ??= BancoDoApp(NativeDatabase.memory());
  preferencias ??= Preferencias.emMemoria()
    ..velocidade = VelocidadeDoTreino.duasVezes;
  motor ??= MotorFalso();
  medidor ??= MedidorFalso();
  partidas ??= MinhasPartidas.emMemoria(preferencias: preferencias);
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: assets ?? rootBundle,
      child: ICheckmateApp(
        abaInicial: abaInicial,
        carregarAberturas: () async => base ?? baseDeTeste,
        carregarBaseDeLances: baseDeLances ?? () async => baseDeLancesDeTeste,
        banco: banco,
        lerVersao:
            lerVersao ??
            () async => const VersaoDoApp(versao: '1.0.0', build: '1'),
        escolherArquivo: escolherArquivo ?? () async => null,
        salvarArquivo: salvarArquivo ?? (_, _) async => false,
        abrirPagina: abrirPagina ?? (_) async {},
        registro: registro ?? RegistroDeErros.emMemoria(),
        preferencias: preferencias,
        motor: motor,
        conferencias:
            conferencias ?? Conferencias.emMemoria(calor: medidor.calor),
        partidas: partidas,
        analise:
            analise ??
            AnaliseCompleta.emMemoria(
              partidas: partidas,
              motor: motor,
              carregarTabela: () async => tabelaDaAnalise,
              calor: medidor.calor,
            ),
        medidor: medidor,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return banco;
}

/// Desmonta o app (o drift solta as consultas observadas) e fecha o banco.
Future<void> fecharApp(WidgetTester tester, BancoDoApp banco) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
  await tester.runAsync(banco.close);
}
