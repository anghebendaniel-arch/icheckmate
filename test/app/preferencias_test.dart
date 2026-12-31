// Preferências (T03, T16, T20): a velocidade, o tamanho e a próxima linha do
// treino gravados num JSON na pasta de suporte. O main.dart usar a real: servicos_reais_test.dart.
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/escolhas_do_motor.dart';
import 'package:icheckmate/dominio/proxima_linha.dart';
import 'package:icheckmate/dominio/tamanho_do_treino.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/tema_do_app.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory pasta;
  late File arquivo;
  late RegistroDeErros registro;
  late FlutterExceptionHandler? anterior;
  late ErrorCallback? anteriorDaPlataforma;

  setUp(() {
    pasta = Directory.systemTemp.createTempSync('preferencias');
    arquivo = File('${pasta.path}/$nomeDoArquivoDasPreferencias');
    anterior = FlutterError.onError;
    anteriorDaPlataforma = PlatformDispatcher.instance.onError;
    FlutterError.onError = (_) {};
    registro = RegistroDeErros.emMemoria();
    instalarCapturadorDeErros(registro);
  });
  tearDown(() {
    FlutterError.onError = anterior;
    PlatformDispatcher.instance.onError = anteriorDaPlataforma;
    pasta.deleteSync(recursive: true);
  });

  Future<VelocidadeDoTreino> lida() async =>
      (await Preferencias.abrir(arquivo)).velocidade;

  test('grava a escolha e lê de volta; seguidas, fica a última', () async {
    final preferencias = await Preferencias.abrir(arquivo);
    expect(preferencias.velocidade, VelocidadeDoTreino.umaVez);
    preferencias
      ..velocidade = VelocidadeDoTreino.duasVezes
      ..velocidade = VelocidadeDoTreino.umaVez
      ..velocidade = VelocidadeDoTreino.tresVezes;
    await preferencias.gravado;
    expect(await lida(), VelocidadeDoTreino.tresVezes);
    expect(pasta.listSync(), hasLength(1), reason: 'sem temporário');
    expect(registro.erros, isEmpty);
  });

  test('a velocidade de Aprender é outra e começa em 1x, também para quem já '
      'tem 2x em Treinar (R14c)', () async {
    arquivo.writeAsStringSync('{"velocidade_do_treino":"2x"}');
    final preferencias = await Preferencias.abrir(arquivo);
    expect(preferencias.velocidade, VelocidadeDoTreino.duasVezes);
    expect(preferencias.velocidadeDeAprender, VelocidadeDoTreino.umaVez);
    preferencias.velocidadeDeAprender = VelocidadeDoTreino.tresVezes;
    await preferencias.gravado;
    final depois = await Preferencias.abrir(arquivo);
    expect(depois.velocidade, VelocidadeDoTreino.duasVezes);
    expect(depois.velocidadeDeAprender, VelocidadeDoTreino.tresVezes);
  });

  test('ausente, corrompido ou com valor desconhecido: 1x', () async {
    expect(await lida(), VelocidadeDoTreino.umaVez);
    for (final texto in [
      '',
      '{"velocidade_do_tr',
      '[3]',
      '{}',
      '{"velocidade_do_treino":"4x"}',
      '{"velocidade_do_treino":3}',
    ]) {
      arquivo.writeAsStringSync(texto);
      expect(await lida(), VelocidadeDoTreino.umaVez, reason: texto);
    }
    expect(registro.erros, isEmpty);
  });

  test('o tamanho e a velocidade ficam no mesmo arquivo, e gravar um não apaga '
      'o outro; arquivo antigo, só com a velocidade: 50', () async {
    arquivo.writeAsStringSync('{"velocidade_do_treino":"2x"}');
    final preferencias = await Preferencias.abrir(arquivo);
    expect(preferencias.tamanho, TamanhoDoTreino.cinquenta);
    preferencias.tamanho = TamanhoDoTreino.tudo;
    await preferencias.gravado;
    var lidas = await Preferencias.abrir(arquivo);
    expect(
      (lidas.velocidade, lidas.tamanho),
      (VelocidadeDoTreino.duasVezes, TamanhoDoTreino.tudo),
    );
    lidas.velocidade = VelocidadeDoTreino.tresVezes;
    await lidas.gravado;
    lidas = await Preferencias.abrir(arquivo);
    expect(
      (lidas.velocidade, lidas.tamanho),
      (VelocidadeDoTreino.tresVezes, TamanhoDoTreino.tudo),
    );
    expect(jsonDecode(arquivo.readAsStringSync()), {
      'velocidade_do_treino': '3x',
      'velocidade_de_aprender': '1x',
      'tamanho_do_treino': 'tudo',
      'proxima_linha_do_treino': 'bifurcacao',
      'motor_ligado': false,
      'motor_tempo': 15,
      'motor_linhas': 3,
      'tema': 'claro',
    });
    arquivo.writeAsStringSync('{"tamanho_do_treino":"100"}');
    expect(
      (await Preferencias.abrir(arquivo)).tamanho,
      TamanhoDoTreino.cinquenta,
    );
    expect(registro.erros, isEmpty);
  });

  test('a próxima linha (T20): guardada com as outras; ausente, corrompida ou '
      'desconhecida: da bifurcação', () async {
    for (final texto in [
      '',
      '{"velocidade_do_treino":"2x"}',
      '{"proxima_linha_do_treino":"meio"}',
      '{"proxima_linha_do_treino":1}',
    ]) {
      arquivo.writeAsStringSync(texto);
      expect(
        (await Preferencias.abrir(arquivo)).proximaLinha,
        ProximaLinha.bifurcacao,
        reason: texto,
      );
    }
    arquivo.writeAsStringSync('{"velocidade_do_treino":"2x"}');
    final preferencias = await Preferencias.abrir(arquivo);
    preferencias.proximaLinha = ProximaLinha.comeco;
    await preferencias.gravado;
    final lidas = await Preferencias.abrir(arquivo);
    expect(
      (lidas.velocidade, lidas.proximaLinha),
      (VelocidadeDoTreino.duasVezes, ProximaLinha.comeco),
    );
    expect(registro.erros, isEmpty);
  });

  test('o Stockfish (E01, E05): ligado, tempo e linhas guardados; ausentes ou '
      'desconhecidos: desligado, 15 s e 3 linhas', () async {
    for (final texto in [
      '',
      '{"velocidade_do_treino":"2x"}',
      '{"motor_ligado":"sim","motor_tempo":10,"motor_linhas":6}',
      '{"motor_ligado":1,"motor_tempo":"5","motor_linhas":0}',
    ]) {
      arquivo.writeAsStringSync(texto);
      final p = await Preferencias.abrir(arquivo);
      expect(
        (p.motorLigado, p.tempoDoMotor, p.linhasDoMotor),
        (false, TempoDeAnalise.quinze, 3),
        reason: texto,
      );
    }
    final preferencias = await Preferencias.abrir(arquivo);
    preferencias
      ..motorLigado = true
      ..tempoDoMotor = TempoDeAnalise.trinta
      ..linhasDoMotor = 5;
    await preferencias.gravado;
    final lidas = await Preferencias.abrir(arquivo);
    expect(
      (lidas.motorLigado, lidas.tempoDoMotor, lidas.linhasDoMotor),
      (true, TempoDeAnalise.trinta, 5),
    );
    expect(registro.erros, isEmpty);
  });

  test(
    'o tema (TEC-07): ausente ou desconhecido, claro; gravado, avisa e volta '
    'igual, com as outras escolhas',
    () async {
      for (final texto in [
        '',
        '{"velocidade_do_treino":"2x"}',
        '{"tema":"azul"}',
        '{"tema":1}',
      ]) {
        arquivo.writeAsStringSync(texto);
        expect(
          (await Preferencias.abrir(arquivo)).tema,
          TemaDoApp.claro,
          reason: texto,
        );
      }
      for (final (tema, texto) in [
        (TemaDoApp.escuro, 'escuro'),
        (TemaDoApp.sistema, 'sistema'),
      ]) {
        arquivo.writeAsStringSync('{"velocidade_do_treino":"2x"}');
        final preferencias = await Preferencias.abrir(arquivo);
        var avisos = 0;
        preferencias.aoMudarOTema.addListener(() => avisos++);
        preferencias.tema = tema;
        await preferencias.gravado;
        expect(avisos, 1);
        expect(
          jsonDecode(arquivo.readAsStringSync()),
          containsPair('tema', texto),
        );
        final lidas = await Preferencias.abrir(arquivo);
        expect(
          (lidas.tema, lidas.velocidade),
          (tema, VelocidadeDoTreino.duasVezes),
        );
      }
      expect(registro.erros, isEmpty);
    },
  );

  test('o rating dos adversários (R09b): sem escolha ou desconhecido, nulo; '
      'gravado, avisa e volta igual', () async {
    for (final texto in ['', '{"rating_dos_adversarios":"1500"}']) {
      arquivo.writeAsStringSync(texto);
      final p = await Preferencias.abrir(arquivo);
      expect(p.ratingDosAdversarios, isNull, reason: texto);
    }
    // De antes da R12: vale a faixa mais parecida, e nada é regravado.
    const antigo = '{"rating_dos_adversarios":"2000-ou-mais"}';
    arquivo.writeAsStringSync(antigo);
    final preferencias = await Preferencias.abrir(arquivo);
    expect(preferencias.ratingDosAdversarios, FaixaDeRating.de2000a2199);
    await preferencias.gravado;
    expect(arquivo.readAsStringSync(), antigo);
    var avisos = 0;
    preferencias.aoMudarORating.addListener(() => avisos++);
    preferencias.ratingDosAdversarios = FaixaDeRating.de1800a1999;
    await preferencias.gravado;
    expect(avisos, 1);
    expect(
      jsonDecode(arquivo.readAsStringSync()),
      containsPair('rating_dos_adversarios', '1800-2000'),
    );
    expect(
      (await Preferencias.abrir(arquivo)).ratingDosAdversarios,
      FaixaDeRating.de1800a1999,
    );
    expect(registro.erros, isEmpty);
  });

  test('o começo da montagem (R09c): guardado pelo id; arquivo antigo abre '
      'normal; sem nenhum, a chave não é gravada; o estragado é '
      'ignorado', () async {
    Future<Preferencias> ler() => Preferencias.abrir(arquivo);
    arquivo.writeAsStringSync('{"velocidade_do_treino":"2x"}');
    var preferencias = await ler();
    expect(preferencias.velocidade, VelocidadeDoTreino.duasVezes);
    expect(preferencias.comecoDaMontagem(3), isNull);
    preferencias
      ..velocidade = VelocidadeDoTreino.umaVez
      ..guardarComecoDaMontagem(3, const []);
    await preferencias.gravado;
    expect(arquivo.readAsStringSync(), isNot(contains('comecos_da_montagem')));

    preferencias
      ..guardarComecoDaMontagem(3, ['d2d4', 'g8f6', 'c1f4'])
      ..guardarComecoDaMontagem(12, ['e2e4', 'c7c6']);
    await preferencias.gravado;
    preferencias = await ler();
    expect(preferencias.comecoDaMontagem(3), ['d2d4', 'g8f6', 'c1f4']);
    expect(preferencias.comecoDaMontagem(12), ['e2e4', 'c7c6']);
    // Mudar outra escolha não os apaga.
    preferencias.velocidade = VelocidadeDoTreino.tresVezes;
    await preferencias.gravado;
    expect((await ler()).comecoDaMontagem(3), ['d2d4', 'g8f6', 'c1f4']);

    for (final valor in [
      '3', 'null', '"d2d4"', '["d2d4"]', '{"3":""}', '{"3":"d2d4  c1f4"}', //
      '{"3":"d9d4"}', '{"3":["d2d4"]}', '{"x":"d2d4"}',
    ]) {
      arquivo.writeAsStringSync('{"comecos_da_montagem":$valor}');
      expect((await ler()).comecoDaMontagem(3), isNull, reason: valor);
    }
    arquivo.writeAsStringSync('{"comecos_da_montagem":{"3":"zz","4":"e2e4"}}');
    expect((await ler()).comecoDaMontagem(4), ['e2e4']);
    expect(registro.erros, isEmpty);
  });

  test('os repertórios em Aprender: guardam a linha, também a vazia, avisam '
      'quem escuta, e valor estragado é ninguém (R14)', () async {
    Future<Preferencias> ler() => Preferencias.abrir(arquivo);
    var preferencias = await ler();
    expect(preferencias.aprendendo.value, isEmpty);
    var avisos = 0;
    preferencias.aprendendo.addListener(() => avisos++);
    preferencias
      ..aprender(3, const ['e2e4', 'c7c6'])
      ..aprender(4, const []);
    expect(avisos, 2);
    await preferencias.gravado;
    preferencias = await ler();
    expect(preferencias.aprendendo.value, {
      3: ['e2e4', 'c7c6'],
      4: <String>[],
    });
    expect(preferencias.comecoDaMontagem(3), isNull);

    preferencias
      ..deixarDeAprender(3)
      ..deixarDeAprender(4);
    expect(preferencias.aprendendo.value, isEmpty);
    await preferencias.gravado;
    expect(arquivo.readAsStringSync(), isNot(contains('aprendendo')));

    for (final valor in ['3', 'null', '"a"', '["e2e4"]', '{"3":"zz"}']) {
      arquivo.writeAsStringSync('{"aprendendo":$valor}');
      expect((await ler()).aprendendo.value, isEmpty, reason: valor);
    }
    arquivo.writeAsStringSync('{"aprendendo":{"3":" ","x":"","5":""}}');
    expect((await ler()).aprendendo.value, {5: <String>[]});
    expect(registro.erros, isEmpty);
  });

  test('as contas das partidas online: guardam, saem, e nome que não vale é '
      'ignorado (C02a)', () async {
    const chessCom = SiteDePartidas.chessCom;
    const lichess = SiteDePartidas.lichess;
    final preferencias = await Preferencias.abrir(arquivo);
    expect(preferencias.contas, isEmpty);
    preferencias.guardarContas({chessCom: 'Ana-1', lichess: 'ana_2'});
    await preferencias.gravado;
    expect(arquivo.readAsStringSync(), contains('"conta_do_lichess":"ana_2"'));
    var lidas = await Preferencias.abrir(arquivo);
    expect(lidas.contas, {chessCom: 'Ana-1', lichess: 'ana_2'});

    lidas.guardarContas({lichess: 'ana_2'});
    await lidas.gravado;
    expect(arquivo.readAsStringSync(), isNot(contains('conta_do_chess_com')));
    lidas = await Preferencias.abrir(arquivo);
    expect(lidas.contas, {lichess: 'ana_2'});

    for (final valor in ['3', 'null', '""', '"a"', '"a/b"', '["ana"]']) {
      arquivo.writeAsStringSync('{"conta_do_chess_com":$valor}');
      expect((await Preferencias.abrir(arquivo)).contas, isEmpty);
    }
    expect(registro.erros, isEmpty);
  });

  test('falha ao gravar vai ao Diagnóstico, e a escolha vale até fechar o '
      'app; a gravação seguinte funciona', () async {
    final preferencias = await Preferencias.abrir(arquivo);
    // Uma pasta no lugar do temporário: não dá para escrever nele.
    final noLugar = Directory('${arquivo.path}.tmp')..createSync();
    preferencias.velocidade = VelocidadeDoTreino.duasVezes;
    await preferencias.gravado;
    expect(preferencias.velocidade, VelocidadeDoTreino.duasVezes);
    expect(
      registro.erros[AreaDoDiagnostico.outros]!.acao,
      AcaoDoApp.gravarPreferencias,
    );

    noLugar.deleteSync();
    preferencias.velocidade = VelocidadeDoTreino.tresVezes;
    await preferencias.gravado;
    expect(await lida(), VelocidadeDoTreino.tresVezes);
  });

  test('falha ao ler vai ao Diagnóstico e fica 1x', () async {
    arquivo.writeAsBytesSync([0xff, 0xfe, 0x00]); // não é UTF-8
    expect(await lida(), VelocidadeDoTreino.umaVez);
    expect(
      registro.erros[AreaDoDiagnostico.outros]!.acao,
      AcaoDoApp.lerPreferencias,
    );
  });
}
