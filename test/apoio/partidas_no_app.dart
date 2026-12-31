// O app com "Minhas partidas" (C02a) nos testes de tela: a rede falsa, as
// partidas de exemplo e as bases que as telas pedem.
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/analise_completa.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/servico_da_analise.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/analise_guardada.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/saidas_do_repertorio.dart';

import 'app_de_teste.dart';
import 'arvore_com_planos.dart';
import 'lances_de_teste.dart';
import 'medidor_falso.dart';
import 'motor_falso.dart';
import 'partidas_online_de_teste.dart';
import 'tabela_de_niveis_de_teste.dart';
import 'treino_no_app.dart';

final aberturasDeVerdade = baseDeAberturasDeVerdade();

/// Um repertório para criar antes de abrir o app.
typedef RepertorioDoTeste = ({
  String nome,
  CorDoRepertorio cor,
  List<String> linhas,
});

const caroKannDePretas = (
  nome: 'Meu',
  cor: CorDoRepertorio.pretas,
  linhas: ['e4 c6 d4 d5'],
);

/// As guardadas de [site], com a conta de exemplo.
PartidasGuardadas guardadasDe(
  List<PartidaOnline> partidas, {
  SiteDePartidas site = SiteDePartidas.chessCom,
}) => {site: PartidasDaConta(nome: contaDeExemplo, partidas: partidas)};

/// Grava os [repertorios], do mais antigo ao mais novo. Devolve os ids, pelo
/// nome.
Future<Map<String, int>> criarRepertorios(
  BancoDoApp banco,
  List<RepertorioDoTeste> repertorios,
) async {
  final ids = <String, int>{};
  for (final (:nome, :cor, :linhas) in repertorios) {
    final id = ids[nome] = await RepositorioDeRepertorios(banco)
        .criar(nome: nome, descricao: '', cor: cor);
    for (final linha in linhas) {
      await gravarLinhaComPlano(RepositorioDaArvore(banco), id, linha);
    }
  }
  return ids;
}

class AppComPartidas {
  AppComPartidas._({required this.guardadas, required FaixaDeRating? rating}) {
    if (rating != null) preferencias.ratingDosAdversarios = rating;
    preferencias.guardarContas({
      for (final MapEntry(key: site, value: conta) in guardadas.entries)
        site: conta.nome,
    });
  }

  /// Abre o app em Meus treinos, com os [repertorios], do mais antigo ao mais
  /// novo. [servico]: o do Android para a análise (o padrão não liga).
  static Future<AppComPartidas> abrir(
    WidgetTester tester, {
    PartidasGuardadas guardadas = const {},
    List<RepertorioDoTeste> repertorios = const [caroKannDePretas],
    FaixaDeRating? rating = FaixaDeRating.de1400a1599,
    Future<BaseDeLances> Function()? baseDeLances,
    MotorFalso? motor,
    AnaliseGuardada analisadas = nenhumaAnalise,
    Object? erroDaTabela,
    ServicoDaAnalise servico = const SemServicoDaAnalise(),
  }) async {
    telaDeCelular(tester);
    final app = AppComPartidas._(guardadas: guardadas, rating: rating)
      ..erroDaTabela = erroDaTabela;
    await tester.runAsync(
      () async =>
          app.ids.addAll(await criarRepertorios(app.banco, repertorios)),
    );
    await abrirAppDeTeste(
      tester,
      banco: app.banco,
      base: aberturasDeVerdade,
      motor: app.motor = motor ?? MotorFalso(responderTudo: true),
      abrirPagina: app._abrirPagina,
      preferencias: app.preferencias,
      registro: app.registro,
      medidor: app.medidor,
      partidas: app.partidas,
      analise: app.analise = AnaliseCompleta.emMemoria(
        partidas: app.partidas,
        motor: app.motor,
        carregarTabela: () async => switch (app.erroDaTabela) {
          final erro? => throw erro,
          null => tabelaDaAnalise,
        },
        manterTelaAcesa: ({required acesa}) async => app.telaAcesa.add(acesa),
        servico: servico,
        guardada: analisadas,
        calor: app.medidor.calor,
      ),
      baseDeLances: baseDeLances ?? () async => baseDaCaroKann(),
    );
    await esperar(tester);
    return app;
  }

  final PartidasGuardadas guardadas;
  final banco = BancoDoApp(NativeDatabase.memory());
  final registro = RegistroDeErros.emMemoria();
  final medidor = MedidorFalso();
  final preferencias = Preferencias.emMemoria();
  final rede = RedeFalsa();
  final Map<String, int> ids = {};
  late final MotorFalso motor;

  /// A análise completa; com [erroDaTabela], a tabela por rating não abre.
  late final AnaliseCompleta analise;
  Object? erroDaTabela;

  /// O que foi pedido à tela do aparelho, na ordem.
  final List<bool> telaAcesa = [];

  /// As páginas abertas no navegador; com [erroDaPagina], ele não abre.
  final List<Uri> paginas = [];
  Object? erroDaPagina;

  /// A comparação com os repertórios fica esperando até o completer.
  Completer<void>? segurarComparacao;
  bool comparacaoFalha = false;

  /// Quantas comparações já começaram.
  int comparacoes = 0;

  Future<R> _naLinha<Q, R>(R Function(Q) conta, Q pedido) async {
    if (pedido is PedidoDaComparacao) {
      comparacoes++;
      await segurarComparacao?.future;
      if (comparacaoFalha) throw StateError('sem memória');
    }
    return conta(pedido);
  }

  Future<void> _abrirPagina(Uri pagina) async {
    paginas.add(pagina);
    if (erroDaPagina case final erro?) throw erro;
  }

  late final partidas = MinhasPartidas.emMemoria(
    preferencias: preferencias,
    abrirConexao: rede.abrir,
    agora: hojeDosTestes,
    guardadas: guardadas,
    foraDaTela: _naLinha,
  );
}

/// As de [partidas], de cada site, com a conta de exemplo.
PartidasGuardadas guardadasDosDois(List<PartidaOnline> partidas) => {
  for (final site in SiteDePartidas.values)
    ...guardadasDe(partidas.where((p) => p.site == site).toList(), site: site),
};

/// Sem partidas, para as telas que só a recebem.
AnaliseCompleta analiseVazia() => AnaliseCompleta.emMemoria(
  partidas: MinhasPartidas.emMemoria(preferencias: Preferencias.emMemoria()),
  motor: MotorFalso(),
  carregarTabela: () async => tabelaDaAnalise,
);
