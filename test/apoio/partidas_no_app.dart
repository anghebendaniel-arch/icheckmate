// O app com "Minhas partidas" (C02a) nos testes de tela: a rede falsa, as
// partidas de exemplo e as bases que as telas pedem.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import 'app_de_teste.dart';
import 'arvore_com_planos.dart';
import 'lances_de_teste.dart';
import 'motor_falso.dart';
import 'partidas_online_de_teste.dart';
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

class AppComPartidas {
  AppComPartidas._({required this.guardadas, required FaixaDeRating? rating}) {
    if (rating != null) preferencias.ratingDosAdversarios = rating;
    preferencias.guardarContas({
      for (final MapEntry(key: site, value: conta) in guardadas.entries)
        site: conta.nome,
    });
  }

  /// Abre o app em Meus treinos, com os [repertorios], do mais antigo ao mais
  /// novo.
  static Future<AppComPartidas> abrir(
    WidgetTester tester, {
    PartidasGuardadas guardadas = const {},
    List<RepertorioDoTeste> repertorios = const [caroKannDePretas],
    FaixaDeRating? rating = FaixaDeRating.de1400a1699,
    Future<BaseDeLances> Function()? baseDeLances,
  }) async {
    telaDeCelular(tester);
    final app = AppComPartidas._(guardadas: guardadas, rating: rating);
    await tester.runAsync(() async {
      for (final (:nome, :cor, :linhas) in repertorios) {
        final id = await RepositorioDeRepertorios(app.banco)
            .criar(nome: nome, descricao: '', cor: cor);
        app.ids[nome] = id;
        for (final linha in linhas) {
          await gravarLinhaComPlano(RepositorioDaArvore(app.banco), id, linha);
        }
      }
    });
    await abrirAppDeTeste(
      tester,
      banco: app.banco,
      base: aberturasDeVerdade,
      motor: MotorFalso(responderTudo: true),
      preferencias: app.preferencias,
      registro: app.registro,
      partidas: app.partidas,
      baseDeLances: baseDeLances ?? () async => baseDaCaroKann(),
    );
    await esperar(tester);
    return app;
  }

  final PartidasGuardadas guardadas;
  final banco = BancoDoApp(NativeDatabase.memory());
  final registro = RegistroDeErros.emMemoria();
  final preferencias = Preferencias.emMemoria();
  final rede = RedeFalsa();
  final Map<String, int> ids = {};
  late final partidas = MinhasPartidas.emMemoria(
    preferencias: preferencias,
    abrirConexao: rede.abrir,
    agora: hojeDosTestes,
    guardadas: guardadas,
  );
}
