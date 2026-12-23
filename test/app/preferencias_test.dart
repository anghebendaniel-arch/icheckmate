// Preferências (T03): a velocidade do treino gravada num JSON na pasta de
// suporte. O main.dart usar a real: servicos_reais_test.dart.
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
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
