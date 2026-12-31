// Os resultados da conferência no arquivo (E06) e o canal da tela acesa. O
// formato: test/dominio/lances_conferidos_test.dart. A tela que não apaga de
// verdade: CT-146.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/conferencias.dart';
import 'package:icheckmate/app/medidor.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/app/tela_acesa.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/erro_da_tela_acesa.dart';
import 'package:icheckmate/dominio/lances_a_conferir.dart';

import '../apoio/arvore_de_teste.dart';

const _canal = MethodChannel('app.icheckmate/tela');
const _codigos = ['sem_valor', 'nao_mudou'];
final ChaveDoLance _c6 = (origem: chaveDepoisDe('e4'), uci: 'c7c6');
final ChaveDoLance _c5 = (origem: chaveDepoisDe('e4'), uci: 'c7c5');

void main() {
  final mensageiro =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  group('o arquivo', () {
    late Directory pasta;
    late RegistroDeErros registro;
    late void Function() desinstalar;
    late FlutterExceptionHandler? tratador;

    setUp(() {
      pasta = Directory.systemTemp.createTempSync('conferencias');
      registro = RegistroDeErros.emMemoria();
      tratador = FlutterError.onError;
      FlutterError.onError = (_) {};
      desinstalar = instalarCapturadorDeErros(registro);
    });
    tearDown(() {
      desinstalar();
      FlutterError.onError = tratador;
      pasta.deleteSync(recursive: true);
    });

    Conferencias abrir() =>
        Conferencias.doAparelho(pasta: () async => pasta, calor: semCalor);
    AcaoDoApp? acao() => registro.erros[AreaDoDiagnostico.outros]?.acao;

    test('grava em conferencias/<id>.json, um por repertório, e relê com o app '
        'aberto de novo', () async {
      final antes = abrir();
      final guardada = await antes.abrir(7);
      expect(identical(await antes.abrir(7), guardada), isTrue);
      guardada.lances.marcar(_c6, null);
      guardada.gravar();
      // Mudou durante a gravação: fica o estado mais novo.
      guardada.lances.marcar(_c5, null);
      guardada.gravar();
      await guardada.gravado;
      expect(
        [
          for (final f in Directory('${pasta.path}/conferencias').listSync())
            f.uri.pathSegments.last,
        ],
        ['7.json'],
      );
      final depois = abrir();
      expect((await depois.abrir(7)).lances.contem(_c6), isTrue);
      expect((await depois.abrir(7)).lances.contem(_c5), isTrue);
      expect((await depois.abrir(8)).lances.contem(_c6), isFalse);
      expect(registro.erros, isEmpty);
    });

    test('arquivo corrompido: do zero, sem erro', () async {
      File('${pasta.path}/conferencias/7.json')
        ..createSync(recursive: true)
        ..writeAsStringSync('{"versao":1,');
      expect((await abrir().abrir(7)).lances.contem(_c6), isFalse);
      expect(registro.erros, isEmpty);
    });

    test('sem a pasta ou sem poder gravar: vale na memória, e o erro vai ao '
        'Diagnóstico', () async {
      final sem = Conferencias.doAparelho(
        calor: semCalor,
        pasta: () async => throw const FileSystemException('sem pasta'),
      );
      final guardada = await sem.abrir(7);
      expect(acao(), AcaoDoApp.lerConferencia);
      guardada.lances.marcar(_c6, null);
      guardada.gravar();
      await guardada.gravado;
      expect((await sem.abrir(7)).lances.contem(_c6), isTrue);

      // Um arquivo no lugar da pasta.
      File('${pasta.path}/conferencias').writeAsStringSync('x');
      final outra = await abrir().abrir(7);
      outra.gravar();
      await outra.gravado;
      expect(acao(), AcaoDoApp.gravarConferencia);
    });
  });

  group('a tela acesa', () {
    tearDown(() => mensageiro.setMockMethodCallHandler(_canal, null));

    test('manda ligar e desligar', () async {
      final pedidos = <Object?>[];
      mensageiro.setMockMethodCallHandler(_canal, (chamada) async {
        expect(chamada.method, 'manterAcesa');
        pedidos.add(chamada.arguments);
        return null;
      });
      await manterTelaAcesaNoAparelho(acesa: true);
      await manterTelaAcesaNoAparelho(acesa: false);
      expect(pedidos, [
        {'acesa': true},
        {'acesa': false},
      ]);
    });

    test(
      'cada código vira ErroDaTelaAcesa, cujo texto é só o código',
      () async {
        for (final codigo in _codigos) {
          mensageiro.setMockMethodCallHandler(
            _canal,
            (_) async => throw PlatformException(code: codigo, message: 'x'),
          );
          await expectLater(
            manterTelaAcesaNoAparelho(acesa: true),
            throwsA(
              isA<ErroDaTelaAcesa>().having((e) => '$e', 'texto', codigo),
            ),
          );
        }
      },
    );

    test('o lado Android usa o mesmo canal, método e códigos, marca a janela, '
        'não pede permissão e não escreve no log', () {
      const pasta = 'android/app/src/main/kotlin/app/icheckmate';
      final kotlin = File('$pasta/CanalDaTela.kt').readAsStringSync();
      for (final texto in [_canal.name, 'manterAcesa', 'acesa', ..._codigos]) {
        expect(kotlin, contains('"$texto"'));
      }
      // A marca da janela só vale com o app na frente; um WakeLock pediria a
      // permissão WAKE_LOCK e valeria com ele fechado.
      expect(kotlin, contains('addFlags(WindowManager.LayoutParams.FLAG_KEEP'));
      expect(kotlin, contains('clearFlags(WindowManager.LayoutParams.FLAG_KE'));
      expect(kotlin, isNot(contains('WakeLock')));
      expect(kotlin, isNot(contains('Log.')));
      expect(
        File('$pasta/MainActivity.kt').readAsStringSync(),
        contains('CanalDaTela(this, '),
      );
    });
  });
}
