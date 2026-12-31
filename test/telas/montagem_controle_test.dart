// O andamento de "Montar com ajuda" (R09b), sem tela: motor falso, banco em
// memória e uma base de lances pequena. As telas: montagem_test.dart.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';
import 'package:icheckmate/dominio/regua_da_perda.dart';
import 'package:icheckmate/dominio/sugestoes_da_montagem.dart';
import 'package:icheckmate/telas/montagem_controle.dart';

import '../apoio/bancada_da_montagem.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/ritmo_da_montagem.dart';

const _curto = Duration(milliseconds: 200);
const _longo = Duration(seconds: 1);

void main() {
  setUp(montarSemEspera);

  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late FlutterExceptionHandler? tratador;
  late RegistroDeErros registro;
  late void Function() desinstalar;
  late BancadaDaMontagem b;

  setUp(() {
    registro = RegistroDeErros.emMemoria();
    tratador = FlutterError.onError;
    FlutterError.onError = (_) {};
    desinstalar = instalarCapturadorDeErros(registro);
  });
  tearDown(() async {
    desinstalar();
    FlutterError.onError = tratador;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    b.controle.dispose();
    await b.banco.close();
  });

  Future<void> abrir([BancadaDaMontagem? bancada]) async {
    b = bancada ?? BancadaDaMontagem();
    b.controle.comecar();
    await andar();
  }

  group('ao abrir', () {
    test('antes da conta, só a posição da abertura; depois, a pergunta de '
        'maior chance', () async {
      b = BancadaDaMontagem();
      expect(b.controle.calculando, isTrue);
      expect(b.onde, '');
      b.controle.comecar();
      expect(b.controle.calculando, isFalse);
      expect(b.onde, 'd4');
      expect(b.controle.guardados, 0);
      expect(b.uns, greaterThan(0));
      expect(b.controle.podeVoltar, isFalse);
      expect(b.controle.lanceDoAdversario, (numerado: '2. d4', parte: 0.5));
      await andar();
      expect(await b.repertorios(), 0);
    });

    test(
      'as linhas à vista são conferidas por 0,2 s, uma por vez; os "+" acendem '
      'juntos, com a ordem, e o chip aparece no fim',
      () async {
        b = BancadaDaMontagem(motor: MotorFalso(segurar: true));
        b.controle.comecar();
        await andar();
        final d5 = b.lance('d5');
        final g6 = b.lance('g6');
        expect(b.linhas, ['d5', 'g6']);
        expect(b.controle.podeGuardar(d5), isFalse);
        expect(b.controle.avaliacaoDe(d5), isNull);
        expect(b.motor.pedidos.map((p) => p.chave), [c6('d4')]);

        b.motor.mandar([(30, 'd7d5')], terminou: true);
        await andar();
        // O 2… d5 é o do motor: vale a avaliação da posição. Falta o 2… g6.
        // Nenhum "+" acende antes da ordem (R14c).
        expect(b.controle.podeGuardar(d5), isFalse);
        expect(b.controle.avaliacaoDe(d5)!.texto, '+0.3');
        expect(b.controle.podeGuardar(g6), isFalse);
        expect(b.linhas, ['d5', 'g6'], reason: 'sem a etiqueta ainda');
        expect(b.controle.sugestoes.reserva, 2);
        expect(b.controle.ordemDecidida, isFalse);

        b.motor.mandar([(35, 'b1c3')], terminou: true);
        await andar();
        expect(b.linhas, ['d5 M', 'g6']);
        expect(b.controle.sugestoes.reserva, isNull);
        expect(b.controle.podeGuardar(d5), isTrue);
        expect(b.controle.podeGuardar(g6), isTrue);
        expect(b.motor.tempos, everyElement(_curto));
        expect(b.motor.pedidos, hasLength(2));
        expect(b.motor.abertos, isEmpty);
      },
    );

    test('a suspeita vai de novo com 1 s, e quem perde 5 pontos ou mais sai da '
        'lista; o chip é o da busca mais longa', () async {
      final motor = MotorFalso(segurar: true);
      b = BancadaDaMontagem(motor: motor);
      b.controle.comecar();
      await andar();
      motor.mandar([(30, 'd7d5')], terminou: true);
      await andar();
      motor.mandar([(200, 'b1c3')], terminou: true);
      await andar();
      expect(motor.tempos, [_curto, _curto, _longo]);
      motor.mandar([(30, 'e7e6')], terminou: true);
      await andar();
      motor.mandar([(190, 'b1c3')], terminou: true);
      await andar();
      expect(b.linhas, ['d5', 'e6 M']);
      expect(b.controle.podeGuardar(b.lance('e6')), isTrue);
      expect(b.controle.avaliacaoDe(b.lance('e6'))!.texto, '+0.3');
    });

    test('a conferência do "Mais N" não muda o chip de lugar', () async {
      // Cinco candidatos: o 2… a6, com 14%, é o último do "Mais N".
      final base = baseDeLancesPequena(const {
        'e4 c6': {'d4': 1000},
        'e4 c6 d4': {
          'd5': 300, 'g6': 200, 'e6': 200, 'd6': 160, 'a6': 140, //
        },
      });
      final motor = MotorFalso(
        responderTudo: true,
        respostas: {
          c6('d4'): [(0, 'd7d5')],
          c6('d4 a6'): [(150, 'd1d3')],
        },
      );
      b = BancadaDaMontagem(motor: motor, base: base);
      // Quando o 2… a6 é conferido, a posição ganha uma busca de 1 s com outro
      // melhor lance.
      b.controle.addListener(() {
        if (b.controle.sugestoes.aVista.any((s) => s.ehDaMaquina)) {
          motor.respostas[c6('d4')] = [(0, 'e7e6')];
        }
      });
      b.controle.comecar();
      await andar();
      expect(motor.tempos, contains(_longo));
      expect(b.linhas.first, 'd5 M');
      expect(b.controle.sugestoes.mais, isEmpty, reason: 'o 2… a6 saiu');
    });

    test('o motor desligado no meio: o lance é pedido de novo', () async {
      final motor = MotorFalso(segurar: true);
      b = BancadaDaMontagem(motor: motor);
      b.controle.comecar();
      await andar();
      motor.interromper();
      await andar();
      expect(motor.pedidos.map((p) => p.chave), [c6('d4'), c6('d4')]);
    });
  });

  group('guardar', () {
    test('o 1º lance cria o repertório, com a linha da abertura, e vai para a '
        'próxima', () async {
      await abrir();
      await b.guardar('d5');
      final r = (await RepositorioDeRepertorios(
        b.banco,
      ).observarAtivos().first).single;
      expect(r.nome, 'Caro-Kann Defense');
      expect(r.id, b.controle.repertorioId);
      expect((await b.gravada()).totalDePosicoes, 4);
      expect(b.onde, 'd4 d5 e5');
      expect(b.controle.guardados, 1);
      expect(b.controle.podeVoltar, isTrue);
    });

    test('dois toques rápidos gravam uma vez, e as buscas que sobraram são '
        'canceladas', () async {
      final motor = MotorFalso(segurar: true);
      b = BancadaDaMontagem(
        motor: motor,
        base: baseDeLancesPequena(const {
          'e4 c6': {'d4': 1000},
          'e4 c6 d4': {
            'd5': 300, 'g6': 200, 'e6': 200, 'd6': 160, 'a6': 140, //
          },
          'e4 c6 d4 d5': {'e5': 300},
        }),
      );
      b.controle.comecar();
      await andar();
      // As quatro à vista já têm resultado, e falta o "Mais N".
      motor.mandar([(30, 'd7d5')], terminou: true);
      await andar();
      for (var i = 0; i < 3; i++) {
        motor.mandar([(35, 'b1c3')], terminou: true);
        await andar();
      }
      expect(motor.abertos.single.$1, c6('d4 a6'));
      final d5 = b.lance('d5');
      b.controle
        ..escolher(d5)
        ..escolher(d5);
      expect(b.controle.ocupado, isTrue);
      expect(motor.abertos, isEmpty);
      await andar();
      expect(await b.repertorios(), 1);
      expect(b.onde, 'd4 d5 e5');
      expect(motor.abertos.single.$1, c6('d4 d5 e5'));
    });

    test('o "+" apagado não grava', () async {
      b = BancadaDaMontagem(motor: MotorFalso(segurar: true));
      b.controle.comecar();
      await b.guardar('d5');
      expect(await b.repertorios(), 0);
    });

    test('falha ao gravar: avisa, a pergunta fica e nada muda; depois dá '
        'certo', () async {
      await abrir();
      await b.banco.customStatement(
        'CREATE TRIGGER recusa BEFORE INSERT ON lances '
        "BEGIN SELECT RAISE(ABORT, 'recusado'); END",
      );
      await b.guardar('d5');
      expect(b.avisos, [AvisoDaMontagem.naoSalvou]);
      expect(
        registro.erros[AreaDoDiagnostico.repertorios]?.acao,
        AcaoDoApp.gravarLance,
      );
      expect(await b.repertorios(), 0);
      expect(b.onde, 'd4');
      expect(b.controle.ocupado, isFalse);
      await b.banco.customStatement('DROP TRIGGER recusa');
      await b.guardar('d5');
      expect(b.onde, 'd4 d5 e5');
    });
  });

  group('outro lance no tabuleiro', () {
    test('bom, mas fora da lista: conferido, não grava e espera a pessoa '
        'decidir', () async {
      await abrir();
      b.jogar('e6');
      expect(b.controle.jogado?.san, 'e6');
      await andar();
      final aDecidir = b.controle.aDecidir!;
      expect(aDecidir.jogado.lance.san, 'e6');
      expect(aDecidir.gravidade, isNull);
      expect(aDecidir.avaliacao!.texto, '0.0');
      expect(b.controle.jogado, isNull);
      expect(b.onde, 'd4');
      expect(await b.repertorios(), 0);
      b.controle.guardarMesmoAssim();
      await andar();
      expect(b.controle.aDecidir, isNull);
      expect(b.onde, isNot('d4'));
      expect(await b.em('d4'), ['e6']);
    });

    test('no "Mais N": fechado, pergunta; aberto, grava direto', () async {
      final base = baseDeLancesPequena(const {
        'e4 c6': {'d4': 1000},
        'e4 c6 d4': {
          'd5': 400, 'g6': 200, 'e6': 150, 'd6': 100, 'Nf6': 80, //
        },
      });
      await abrir(BancadaDaMontagem(base: base));
      final escondido = b.controle.sugestoes.mais.first.lance.san;
      b.jogar(escondido);
      await andar();
      expect(b.controle.aDecidir?.jogado.lance.san, escondido);
      expect(await b.repertorios(), 0);
      b.controle
        ..escolherOutro()
        ..verMais();
      expect(b.controle.comTodas, isTrue);
      b.jogar(escondido);
      await andar();
      expect(b.controle.aDecidir, isNull);
      expect(await b.em('d4'), [escondido]);
    });

    test('à vista quando a pessoa jogou, grava direto, mesmo que a lista mude '
        'enquanto o Stockfish confere', () async {
      final motor = MotorFalso(segurar: true, responderTudo: true);
      b = BancadaDaMontagem(
        motor: motor,
        base: baseDeLancesPequena(const {
          'e4 c6': {'d4': 1000},
          'e4 c6 d4': {'d5': 400, 'g6': 200, 'e6': 150, 'd6': 100},
        }),
      );
      b.controle.comecar();
      await andar();
      expect(b.linhas, ['d5', 'g6', 'e6']);
      b.jogar('e6');
      motor.soltar();
      await andar();
      expect(b.controle.aDecidir, isNull);
      expect(await b.em('d4'), ['e6']);
    });

    test('com um aviso na tela, o "+" de uma sugestão grava ela', () async {
      await abrir();
      b.jogar('h5');
      await andar();
      final aDecidir = b.controle.aDecidir!;
      expect(aDecidir.gravidade, Gravidade.erroGrave);
      expect(
        [
          for (final s in b.controle.melhoresAlemDe(aDecidir.jogado.lance))
            s.lance.san,
        ],
        ['d5', 'g6'],
      );
      await b.guardar('g6');
      expect(b.controle.aDecidir, isNull);
      expect(await b.em('d4'), ['g6']);
    });

    test('"Melhores aqui" não repete um lance já guardado que perde '
        'vantagem', () async {
      await abrir();
      b.jogar('a6');
      await andar();
      b.controle.guardarMesmoAssim();
      await andar();
      b.controle.voltar();
      await andar();
      expect(b.linhas, contains('a6'));
      b.jogar('h5');
      await andar();
      expect(
        [for (final s in b.controle.melhoresAlemDe(b.lance('h5'))) s.lance.san],
        ['d5', 'g6'],
      );
    });

    test('uma das sugestões já conferidas: grava na hora, sem nova '
        'busca', () async {
      await abrir();
      final antes = b.motor.pedidos.length;
      b.jogar('d5');
      expect(b.controle.ocupado, isTrue);
      expect(b.motor.pedidos, hasLength(antes));
      await andar();
      expect(b.onde, 'd4 d5 e5');
    });

    test('ruim: mostra a perda e não grava; "Escolher outro" volta às '
        'sugestões', () async {
      await abrir();
      b.jogar('a6');
      await andar();
      final ruim = b.controle.aDecidir!;
      expect(ruim.gravidade, Gravidade.imprecisao);
      expect(ruim.jogado.parte, 0);
      expect(b.controle.jogado, isNull);
      expect(await b.repertorios(), 0);
      b.controle.escolherOutro();
      expect(b.controle.aDecidir, isNull);
      expect(b.onde, 'd4');
      expect(await b.repertorios(), 0);
    });

    test('ruim, "Guardar mesmo assim": grava uma vez e segue', () async {
      await abrir();
      b.jogar('h5');
      await andar();
      expect(b.controle.aDecidir!.gravidade, Gravidade.erroGrave);
      b.controle
        ..guardarMesmoAssim()
        ..guardarMesmoAssim();
      await andar();
      expect(b.controle.aDecidir, isNull);
      expect(await b.em('d4'), ['h5']);
      expect(b.controle.guardados, 1);
    });

    test('passa à frente das sugestões; enquanto espera, nenhum outro lance '
        'vale', () async {
      final motor = MotorFalso(segurar: true);
      b = BancadaDaMontagem(motor: motor);
      b.controle.comecar();
      await andar();
      motor.mandar([(0, 'd7d5')], terminou: true);
      await andar();
      expect(motor.abertos.single.$1, c6('d4 g6'));
      b.jogar('a6');
      await andar();
      expect(motor.abertos.single.$1, c6('d4 a6'));
      b.jogar('e6');
      b.controle.escolher(b.lance('d5'));
      await andar();
      expect(b.controle.jogado?.san, 'a6');
      expect(b.controle.ocupado, isFalse);
      expect(motor.abertos.single.$1, c6('d4 a6'));
    });

    test('enquanto espera, "Pular este" e "Voltar" valem, e o resultado '
        'atrasado não grava nada', () async {
      await abrir();
      await b.guardar('d5');
      b.motor.segurar = true;
      b.jogar('a6');
      await andar();
      b.controle.voltar();
      expect(b.onde, 'd4');
      expect(b.controle.jogado, isNull);
      b.motor.soltar();
      await andar();
      expect(b.controle.guardados, 1);
      // De volta à pergunta, e de novo, com o "Pular este".
      b.controle.escolher(b.lance('d5'));
      expect(b.onde, 'd4 d5 e5');
      b.motor.segurar = true;
      b.jogar('h5');
      await andar();
      b.controle.pular();
      expect(b.onde, isNot('d4 d5 e5'));
      b.motor.soltar();
      await andar();
      expect(b.controle.guardados, 1);
    });

    test('que repete uma posição do caminho: avisa e não grava', () async {
      await abrir(
        BancadaDaMontagem(
          base: baseDeLancesPequena(const {
            'e4 c6': {'Nf3': 1000},
            'e4 c6 Nf3': {'Nf6': 1000},
            'e4 c6 Nf3 Nf6': {'Ng1': 1000},
            'e4 c6 Nf3 Nf6 Ng1': {'d5': 1000},
          }),
        ),
      );
      await b.guardar('Nf6');
      expect(b.onde, 'Nf3 Nf6 Ng1');
      b.jogar('Ng8');
      expect(b.avisos, [AvisoDaMontagem.repete]);
      expect(b.controle.jogado, isNull);
      await andar();
      expect(b.controle.guardados, 1);
    });

    test('que dá mate: grava sem busca', () async {
      // O cavalo dá mate no rei cercado pelas próprias peças.
      await abrir(
        BancadaDaMontagem(
          base: baseDeLancesPequena(const {
            'e4 c6': {'Ne2': 1000},
            'e4 c6 Ne2': {'Na6': 1000},
            'e4 c6 Ne2 Na6': {'c3': 1000},
            'e4 c6 Ne2 Na6 c3': {'Nc5': 1000},
            'e4 c6 Ne2 Na6 c3 Nc5': {'a3': 1000},
            'e4 c6 Ne2 Na6 c3 Nc5 a3': {'Nd3#': 500, 'd5': 500},
          }),
        ),
      );
      await b.guardar('Na6');
      await b.guardar('Nc5');
      expect(b.controle.avaliacaoDe(b.lance('Nd3#'))!.texto, '−M1');
      expect(
        b.motor.pedidos.map((p) => p.chave),
        isNot(contains(c6('Ne2 Na6 c3 Nc5 a3 Nd3#'))),
      );
      await b.guardar('Nd3#');
      expect(b.controle.fim, isNotNull);
    });
  });

  group('o Stockfish em falha', () {
    test('as sugestões ficam sem avaliação e sem chip, os "+" acendem e o '
        'Diagnóstico registra; a próxima pergunta tenta de novo', () async {
      await abrir(BancadaDaMontagem(motor: MotorFalso(falhar: true)));
      expect(b.controle.semStockfish, isTrue);
      expect(b.linhas, ['d5', 'g6']);
      expect(b.controle.podeGuardar(b.lance('g6')), isTrue);
      expect(b.controle.avaliacaoDe(b.lance('d5')), isNull);
      expect(
        registro.erros[AreaDoDiagnostico.stockfish]?.acao,
        AcaoDoApp.analisarPosicao,
      );
      final pedidos = b.motor.pedidos.length;
      await b.guardar('g6');
      expect(b.controle.guardados, 1);
      expect(b.motor.pedidos.length, greaterThan(pedidos));
    });

    test(
      'o lance jogado que não estava à vista pergunta, sem avaliação, também '
      'se a falha vem no meio; o que estava grava',
      () async {
        final motor = MotorFalso(segurar: true);
        b = BancadaDaMontagem(motor: motor);
        b.controle.comecar();
        await andar();
        b.jogar('h5');
        await andar();
        motor.abertos.single.$2.addError(StateError('morreu'));
        await andar();
        final aDecidir = b.controle.aDecidir!;
        expect((aDecidir.avaliacao, aDecidir.gravidade), (null, null));
        expect(b.controle.semStockfish, isTrue);
        expect(await b.repertorios(), 0);
        b.controle.escolherOutro();
        b.jogar('a5');
        expect(b.controle.aDecidir?.jogado.lance.san, 'a5');
        b.controle.escolherOutro();
        b.jogar('g6');
        await andar();
        expect(await b.em('d4'), ['g6']);
      },
    );
  });

  group('voltar e trocar', () {
    Future<void> comTresGuardados() async {
      await abrir();
      await b.guardar('d5');
      await b.guardar('Bf5');
      expect(b.onde, 'Nf3', reason: '30%: a de maior chance entre todas');
      await b.guardar('d5');
    }

    test('mostra as respondidas, na ordem; o ✓ segue em frente', () async {
      await comTresGuardados();
      final pendente = b.onde;
      b.controle.voltar();
      expect(b.onde, 'Nf3');
      b.controle.voltar();
      expect(b.onde, 'd4 d5 e5');
      expect(b.controle.estaGuardado(b.lance('Bf5')), isTrue);
      b.controle.voltar();
      expect(b.onde, 'd4');
      expect(b.controle.podeVoltar, isFalse);
      b.controle.voltar();
      expect(b.onde, 'd4');
      for (final onde in ['d4 d5 e5', 'Nf3', pendente]) {
        final guardado = b.controle.arvore
            .guardadosEm(b.controle.aqui.chave)
            .single;
        b.controle.escolher(b.lance(guardado.san));
        expect(b.onde, onde);
      }
      expect(b.controle.guardados, 3);
    });

    test('"Guardar os dois" grava o novo e segue por ele', () async {
      await comTresGuardados();
      b.controle
        ..voltar()
        ..voltar();
      await andar();
      b.resposta = EscolhaDaTroca.guardarOsDois;
      await b.guardar('c5');
      expect(b.decisoes, [(antigo: '3… Bf5', novo: '3… c5', saem: 0)]);
      expect(await b.em('d4 d5 e5'), ['Bf5', 'c5']);
      expect(b.controle.guardados, 4);
      // A respondida agora é a última do caminho de volta.
      b.controle.voltar();
      expect(b.onde, 'd4 d5 e5');
    });

    test('"Trocar" apaga o ramo do antigo, e as perguntas dele saem do caminho '
        'de volta', () async {
      await comTresGuardados();
      b.controle
        ..voltar()
        ..voltar()
        ..voltar();
      await andar();
      b.resposta = EscolhaDaTroca.trocar;
      await b.guardar('g6');
      expect(b.decisoes, [(antigo: '2… d5', novo: '2… g6', saem: 1)]);
      expect(await b.em('d4'), ['g6']);
      expect(await b.em('d4 d5 e5'), isEmpty);
      expect(b.controle.guardados, 2);
      b.controle.voltar();
      expect(b.onde, 'd4');
      b.controle.voltar();
      expect(b.onde, 'Nf3');
      expect(b.controle.podeVoltar, isFalse);
    });

    test('"Cancelar": nada muda', () async {
      await comTresGuardados();
      b.controle.voltar();
      await andar();
      final antes = b.controle.arvore;
      b.resposta = null;
      b.jogar('e6');
      await andar();
      expect(b.decisoes, isEmpty, reason: 'pergunta só depois do aviso');
      b.controle.guardarMesmoAssim();
      await andar();
      expect(b.decisoes, hasLength(1));
      expect(b.controle.aDecidir, isNull);
      expect(b.controle.arvore, same(antes));
      expect(b.onde, 'Nf3');
      expect(b.controle.ocupado, isFalse);
      expect(b.controle.jogado, isNull);
    });

    test('a troca que falha não muda nada', () async {
      await comTresGuardados();
      b.controle
        ..voltar()
        ..voltar();
      await andar();
      await b.banco.customStatement(
        'CREATE TRIGGER recusa BEFORE DELETE ON lances '
        "BEGIN SELECT RAISE(ABORT, 'recusado'); END",
      );
      b.resposta = EscolhaDaTroca.trocar;
      await b.guardar('c5');
      expect(b.avisos, [AvisoDaMontagem.naoSalvou]);
      expect(b.onde, 'd4 d5 e5');
      expect(await b.em('d4 d5 e5'), ['Bf5']);
      expect(b.controle.guardados, 3);
    });
  });

  group('pular e o fim da etapa', () {
    test('pular não grava e conta; responder depois tira da conta', () async {
      await abrir();
      final total = b.uns;
      b.controle.pular();
      expect(b.onde, 'Nf3');
      expect(b.uns, lessThan(total));
      expect(await b.repertorios(), 0);
      b.controle.voltar();
      expect(b.onde, 'd4');
      await andar();
      await b.guardar('d5');
      expect(b.uns, total);
    });

    test('responder tudo: o fim, com a conta e o que a próxima acrescenta; '
        '"Continuar" vai para ela', () async {
      await abrir();
      final total = b.uns;
      while (b.controle.fim == null) {
        // O que a conta espera: o de teoria mais jogado.
        await b.guardar(
          primeiraSugestao(
                b.controle.montagem.consulta,
                b.controle.aqui,
                b.controle.arvore,
              )?.lance.san ??
              b.controle.sugestoes.aVista.first.lance.san,
        );
      }
      final fim = b.controle.fim!;
      expect(fim.guardados, total);
      expect(fim.pulados, 0);
      expect(fim.acrescenta, greaterThan(0));
      b.controle.continuar();
      expect(b.controle.fim, isNull);
      expect(b.controle.etapa, EtapaDaMontagem.segunda);
      expect(b.uns, total + fim.acrescenta);
    });

    test('pulou tudo: sem repertório', () async {
      await abrir();
      while (b.controle.fim == null) {
        b.controle.pular();
      }
      expect(b.controle.fim!.pulados, 3);
      expect(b.controle.fim!.guardados, 0);
      expect(b.controle.repertorioId, isNull);
      expect(await b.repertorios(), 0);
    });
  });

  group('sair', () {
    test('desliga o motor uma vez, só se a pessoa não o deixou ligado, e nada '
        'mais é pedido', () async {
      await abrir();
      b.controle
        ..sair()
        ..sair();
      expect(b.motor.vezesDesligado, 1);
      final pedidos = b.motor.pedidos.length;
      b.jogar('e6');
      await andar();
      expect(b.motor.pedidos, hasLength(pedidos));
      expect(await b.repertorios(), 0);
    });

    test('com o motor ligado pela pessoa, só cancela', () async {
      b = BancadaDaMontagem(motor: MotorFalso(segurar: true));
      b.preferencias.motorLigado = true;
      b.controle.comecar();
      await andar();
      b.controle.sair();
      expect(b.motor.vezesDesligado, 0);
      expect(b.motor.abertos, isEmpty);
    });

    test('com um lance esperando a conferência, não grava', () async {
      await abrir();
      b.motor.segurar = true;
      b.jogar('e6');
      await andar();
      b.controle.sair();
      b.motor.soltar();
      await andar();
      expect(await b.repertorios(), 0);
    });
  });

  test('em segundo plano a busca para; na volta, a conferência da posição '
      'continua', () async {
    final motor = MotorFalso(segurar: true);
    b = BancadaDaMontagem(motor: motor);
    b.controle.comecar();
    await andar();
    for (final estado in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      binding.handleAppLifecycleStateChanged(estado);
    }
    await andar();
    expect(motor.abertos, isEmpty);
    for (final estado in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(estado);
    }
    await andar();
    expect(motor.abertos.single.$1, c6('d4'));
  });
}
