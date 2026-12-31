// O andamento da conferência (E06), sem tela: o motor é um falso, e a tela
// acesa, uma lista. A pilha de pedidos do motor de verdade: o grupo "com o
// serviço de verdade", no fim.
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/conferencias.dart';
import 'package:icheckmate/app/medidor.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/regua_da_perda.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/conferir_controle.dart';

import '../apoio/arvore_de_teste.dart';
import '../apoio/caro_kann_do_treino.dart';
import '../apoio/motor_falso.dart';

const _duasDefesas = ['e4 c6 d4 d5', 'e4 c5'];
final _e4 = chaveDepoisDe('e4');

const _curto = Duration(milliseconds: 200);
const _longo = Duration(seconds: 3);

/// Deixa andar tudo o que não espera o relógio.
Future<void> _andar() => Future<void>.delayed(Duration.zero);

/// Uma conferência das pretas, com o que ela usa do app.
class _Bancada {
  _Bancada({
    List<String> linhas = _duasDefesas,
    this._motor,
    this.falhaATela = false,
    Conferencias? conferencias,
    this.cor = CorDoRepertorio.pretas,
  }) : arvore = arvoreDasLinhas(linhas) {
    if (conferencias != null) this.conferencias = conferencias;
  }

  final MotorDeAnalise? _motor;
  ArvoreDoRepertorio? arvore;
  final bool falhaATela;
  final CorDoRepertorio cor;
  final motor = MotorFalso(responderTudo: true);
  final preferencias = Preferencias.emMemoria();
  DateTime agora = DateTime(2026, 12, 26, 11, 52);

  final calor = ValueNotifier(CalorDoCelular.normal);

  /// O que a tela do aparelho recebeu.
  final List<bool> acesa = [];
  late Conferencias conferencias = Conferencias.emMemoria(
    manterTelaAcesa: ({required acesa}) async {
      this.acesa.add(acesa);
      if (falhaATela) throw StateError('sem janela');
    },
    calor: calor,
  );
  late ControleDaConferencia controle;

  Future<ControleDaConferencia> abrir() async {
    controle = ControleDaConferencia(
      repertorio: Repertorio(
        id: 1,
        nome: 'x',
        descricao: '',
        cor: cor,
        criadoEm: agora,
        atualizadoEm: agora,
      ),
      motor: _motor ?? motor,
      preferencias: preferencias,
      conferencias: conferencias,
      lerArvore: () async => arvore ?? (throw StateError('sem banco')),
      agora: () => agora,
    );
    await controle.abrir();
    return controle;
  }

  List<String> get perdem => [
    for (final l in controle.retrato!.perdem) l.lance.numerado,
  ];
  (int, int) get conta =>
      (controle.retrato!.conferidos, controle.retrato!.total);

  /// As buscas pedidas na posição de [sans], pelo tempo.
  List<Duration> buscas(String sans) => [
    for (final (i, p) in motor.pedidos.indexed)
      if (p.chave == chaveDepoisDe(sans)) motor.tempos[i],
  ];
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late FlutterExceptionHandler? tratador;
  late RegistroDeErros registro;
  late void Function() desinstalar;

  setUp(() {
    registro = RegistroDeErros.emMemoria();
    tratador = FlutterError.onError;
    FlutterError.onError = (_) {};
    desinstalar = instalarCapturadorDeErros(registro);
  });
  tearDown(() {
    desinstalar();
    FlutterError.onError = tratador;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  void segundoPlano() {
    for (final estado in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      binding.handleAppLifecycleStateChanged(estado);
    }
  }

  void voltarDoSegundoPlano() {
    for (final estado in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(estado);
    }
  }

  test('abrir não começa nada; Começar confere tudo com 1 linha, e a tela '
      'acesa liga e desliga uma vez', () async {
    final b = _Bancada();
    final c = await b.abrir();
    await _andar();
    expect(b.motor.pedidos, isEmpty);
    expect(b.acesa, isEmpty);
    c.comecar();
    c.comecar();
    await _andar();
    expect(b.conta, (3, 3));
    expect(b.motor.pedidos.every((p) => p.linhas == 1), isTrue);
    expect(b.motor.tempos.toSet(), {_curto});
    expect(c.terminouEm, b.agora);
    expect(c.ligada, isFalse);
    expect(b.acesa, [true, false]);
    c.dispose();
  });

  test('a origem com 2 lances é buscada uma vez por tempo, e o suspeito é '
      'refeito com 3 s', () async {
    final b = _Bancada();
    b.motor.respostas.addAll({
      _e4: [(20, 'e7e5')],
      chaveDepoisDe('e4 c6'): [(200, 'd2d4')],
      chaveDepoisDe('e4 c5'): [(120, 'g1f3')],
    });
    final c = await b.abrir();
    c.comecar();
    await _andar();
    expect(b.buscas('e4'), [_curto, _longo]);
    expect(b.buscas('e4 c6'), [_curto, _longo]);
    expect(b.buscas('e4 c5'), [_curto, _longo]);
    // Sem perda na busca curta, não há outra.
    expect(b.buscas('e4 c6 d4 d5'), [_curto]);
    expect(b.perdem, ['1… c6', '1… c5']);
    c.dispose();
  });

  test('o melhor é o próprio lance: perda zero, sem a 2ª busca', () async {
    final b = _Bancada(linhas: ['e4 e5 Nf3 Nc6 Bc4 Bc5 O-O Nf6 d3 O-O']);
    final antesDoRoque = chaveDepoisDe('e4 e5 Nf3 Nc6 Bc4 Bc5 O-O Nf6 d3');
    // O roque com o rei na torre é o mesmo lance.
    b.motor.respostas[antesDoRoque] = [(-900, 'e8h8')];
    final c = await b.abrir();
    c.comecar();
    await _andar();
    expect(b.perdem, isEmpty);
    expect(b.buscas('e4 e5 Nf3 Nc6 Bc4 Bc5 O-O Nf6 d3 O-O'), isEmpty);
    c.dispose();
  });

  /// Anda a conferência com o motor na mão do teste: cada resposta, pela ordem.
  Future<_Bancada> comRespostas(List<(int, String)> respostas) async {
    final b = _Bancada(linhas: ['e4 c6']);
    b.motor.segurar = true;
    final c = await b.abrir();
    c.comecar();
    for (final r in respostas) {
      await _andar();
      b.motor.mandar([r], terminou: true);
    }
    await _andar();
    expect(b.conta, (1, 1));
    return b;
  }

  test('vale o 2º resultado, nos dois sentidos', () async {
    final sumiu = await comRespostas([
      (20, 'e7e5'), (200, 'd2d4'), (20, 'e7e5'), (30, 'd2d4'), //
    ]);
    expect(sumiu.perdem, isEmpty);
    // Suspeito com menos de 5 pontos, e erro grave com 3 s.
    final piorou = await comRespostas([
      (20, 'e7e5'), (60, 'd2d4'), (20, 'e7e5'), (300, 'd2d4'), //
    ]);
    expect(
      piorou.controle.retrato!.perdem.single.gravidade,
      Gravidade.erroGrave,
    );
    // Com 3 s, o melhor passa a ser o próprio lance.
    final igual = await comRespostas([
      (20, 'e7e5'), (200, 'd2d4'), (20, 'c7c6'), //
    ]);
    expect(igual.perdem, isEmpty);
    for (final b in [sumiu, piorou, igual]) {
      b.controle.dispose();
    }
  });

  test('só vale o resultado final: o do meio não conta', () async {
    final b = _Bancada(linhas: ['e4 c6']);
    b.motor.segurar = true;
    final c = await b.abrir();
    c.comecar();
    await _andar();
    b.motor.mandar([(20, 'c7c6')]);
    await _andar();
    expect(b.conta, (0, 1));
    b.motor.mandar([(20, 'c7c6')], terminou: true);
    await _andar();
    expect(b.conta, (1, 1));
    c.dispose();
  });

  test('posições que não vão ao motor: mate dado e empate depois do '
      'lance', () async {
    // 2… Qh4#: não há busca depois dele.
    final mate = _Bancada(linhas: ['f3 e5 g4 Qh4#']);
    final antes = chaveDepoisDe('f3 e5 g4');
    mate.motor.respostas[antes] = [(-900, 'a7a6')];
    (await mate.abrir()).comecar();
    await _andar();
    expect(mate.conta, (2, 2));
    expect(mate.perdem, isEmpty);
    expect(mate.motor.pedidos.map((p) => p.chave), isNot(contains(antes)));
    mate.controle.dispose();

    // O afogamento mais curto: 10. Qe6 joga fora uma partida ganha.
    const linha =
        'e3 a5 Qh5 Ra6 Qxa5 h5 h4 Rah6 Qxc7 f6 Qxd7+ Kf7 Qxb7 Qd3 Qxb8 '
        'Qh7 Qxc8 Kg6';
    final empate = _Bancada(
      linhas: ['$linha Qe6'],
      cor: CorDoRepertorio.brancas,
    );
    empate.motor.respostas[chaveDepoisDe(linha)] = [(900, 'c8f5')];
    (await empate.abrir()).comecar();
    await _andar();
    final perde = empate.controle.retrato!.perdem.single;
    expect(perde.lance.numerado, '10. Qe6');
    expect(perde.perda.depois.centipeoes, 0);
    expect(empate.buscas('$linha Qe6'), isEmpty);
    expect(empate.buscas(linha), [_curto, _longo]);
    empate.controle.dispose();
  });

  test('parar no meio não grava lance pela metade; Continuar refaz o '
      'lance', () async {
    final b = _Bancada();
    b.motor.segurarDesde = chaveDepoisDe('e4 c5');
    final c = await b.abrir();
    c.comecar();
    await _andar();
    expect(b.conta, (1, 3));
    expect(b.motor.abertos, hasLength(1));
    c.parar();
    await _andar();
    expect(b.motor.abertos, isEmpty, reason: 'a busca foi cancelada');
    expect(b.conta, (1, 3));
    expect(b.acesa, [true, false]);
    b.motor.soltar();
    c.comecar();
    await _andar();
    expect(b.conta, (3, 3));
    c.dispose();
  });

  test('alguém desliga o motor no meio: o lance é refeito na hora', () async {
    final b = _Bancada();
    b.motor.segurarDesde = chaveDepoisDe('e4 c5');
    final c = await b.abrir();
    c.comecar();
    await _andar();
    b.motor.segurarDesde = null;
    b.motor.segurar = false;
    b.motor.interromper();
    await _andar();
    expect(b.conta, (3, 3));
    expect(b.buscas('e4 c5'), hasLength(2));
    expect(c.falhou, isFalse);
    expect(registro.erros, isEmpty);
    c.dispose();
  });

  test('segundo plano: para, apaga a tela e continua sozinha na volta; com o '
      'estudo por cima, só na volta dele', () async {
    final b = _Bancada();
    b.motor.segurarDesde = chaveDepoisDe('e4 c5');
    final c = await b.abrir();
    c.comecar();
    await _andar();
    segundoPlano();
    expect(b.motor.abertos, isEmpty);
    expect(b.acesa, [true, false]);
    expect(c.ligada, isTrue);
    voltarDoSegundoPlano();
    await _andar();
    expect(b.motor.abertos, hasLength(1));
    expect(b.acesa, [true, false, true]);

    c.pausar(PausaDaConferencia.estudo);
    segundoPlano();
    voltarDoSegundoPlano();
    expect(b.motor.abertos, isEmpty, reason: 'o estudo está por cima');
    expect(b.acesa.last, isFalse);
    b.motor.soltar();
    await c.relerArvore();
    c.despausar(PausaDaConferencia.estudo);
    await _andar();
    expect(b.conta, (3, 3));
    c.dispose();
  });

  test('celular quente: solta o motor na hora, apaga a tela e volta do mesmo '
      'lance; soma com o estudo e o segundo plano (TEC-10)', () async {
    final b = _Bancada();
    b.motor.segurarDesde = chaveDepoisDe('e4 c5');
    final c = await b.abrir();
    c.comecar();
    await _andar();
    expect(b.motor.abertos, hasLength(1));
    final antes = b.conta;
    b.calor.value = CalorDoCelular.quente;
    expect(b.motor.abertos, isEmpty);
    expect((c.ligada, c.pausadaPorCalor), (true, true));
    expect(b.acesa, [true, false]);
    segundoPlano();
    voltarDoSegundoPlano();
    c
      ..pausar(PausaDaConferencia.estudo)
      ..despausar(PausaDaConferencia.estudo);
    await _andar();
    expect(b.motor.abertos, isEmpty, reason: 'continua quente');
    expect(b.conta, antes);
    b.calor.value = CalorDoCelular.morno;
    await _andar();
    expect(c.pausadaPorCalor, isFalse);
    expect(b.motor.abertos, hasLength(1));
    expect(b.acesa, [true, false, true]);
    b.motor.soltar();
    await _andar();
    expect(b.conta, (3, 3));
    c.dispose();
    b.calor.value = CalorDoCelular.quente;
  });

  test('começar com o celular quente: já entra pausada; "Parar" vale na '
      'pausa (TEC-10)', () async {
    final b = _Bancada()..calor.value = CalorDoCelular.quente;
    final c = await b.abrir();
    expect(c.pausadaPorCalor, isFalse, reason: 'ninguém mandou começar');
    c.comecar();
    await _andar();
    expect((c.ligada, c.pausadaPorCalor), (true, true));
    expect(b.motor.pedidos, isEmpty);
    expect(b.acesa, isEmpty);
    c.parar();
    b.calor.value = CalorDoCelular.normal;
    await _andar();
    expect(b.motor.pedidos, isEmpty);
    c.comecar();
    await _andar();
    expect(b.conta, (3, 3));
    c.dispose();
  });

  test('parada pela pessoa, a volta do segundo plano não a continua', () async {
    final b = _Bancada();
    b.motor.segurar = true;
    final c = await b.abrir();
    c.comecar();
    c.parar();
    segundoPlano();
    voltarDoSegundoPlano();
    expect(b.motor.abertos, isEmpty);
    expect(b.acesa, [true, false]);
    c.dispose();
  });

  test('falha: para, registra e guarda o que já foi; Tentar de novo '
      'continua', () async {
    final b = _Bancada();
    b.motor.segurarDesde = chaveDepoisDe('e4 c5');
    final c = await b.abrir();
    c.comecar();
    await _andar();
    // A busca presa acaba, e a próxima falha.
    b.motor.falhar = true;
    b.motor.interromper();
    await _andar();
    expect((c.falhou, c.ligada), (true, false));
    expect(b.conta, (1, 3));
    expect(b.acesa, [true, false]);
    expect(
      registro.erros[AreaDoDiagnostico.stockfish]!.acao,
      AcaoDoApp.analisarPosicao,
    );
    b.motor
      ..falhar = false
      ..soltar();
    c.comecar();
    expect(c.falhou, isFalse);
    await _andar();
    expect(b.conta, (3, 3));
    c.dispose();
  });

  test('a tela que não fica acesa vai ao Diagnóstico, e a conferência '
      'segue', () async {
    final b = _Bancada(falhaATela: true);
    (await b.abrir()).comecar();
    await _andar();
    expect(b.conta, (3, 3));
    expect(
      registro.erros[AreaDoDiagnostico.outros]!.acao,
      AcaoDoApp.manterTelaAcesa,
    );
    b.controle.dispose();
  });

  test('lance que sai da árvore não conta e volta conferido; lance novo é '
      'conferido à parte', () async {
    final b = _Bancada();
    final c = await b.abrir();
    c.comecar();
    await _andar();
    b.arvore = arvoreDasLinhas(['e4 c6 d4 d5']);
    await c.relerArvore();
    expect(b.conta, (2, 2));
    b.arvore = arvoreDasLinhas([..._duasDefesas, 'e4 e6']);
    await c.relerArvore();
    expect(b.conta, (3, 4));
    expect(c.retrato!.faltam.single.numerado, '1… e6');
    final antes = b.motor.pedidos.length;
    b.agora = DateTime(2026, 12, 27, 9);
    c.comecar();
    await _andar();
    expect(b.conta, (4, 4));
    // A posição de antes e a de depois do 1… e6, e mais nada.
    expect(b.motor.pedidos.length - antes, lessThanOrEqualTo(2));
    expect(c.terminouEm, b.agora);
    c.dispose();
  });

  group('os lances que faltavam foram apagados', () {
    /// Parada em 1 de 3: falta o 1… c5 e o 2… d5.
    Future<_Bancada> parada() async {
      final b = _Bancada();
      b.motor.segurarDesde = chaveDepoisDe('e4 c5');
      final c = await b.abrir();
      c.comecar();
      await _andar();
      c.parar();
      expect(b.conta, (1, 3));
      expect(c.terminouEm, isNull);
      return b;
    }

    test('no estudo normal: ao abrir a tela, ela terminou agora', () async {
      final b = await parada();
      b.controle.sair();
      b.controle.dispose();
      b
        ..arvore = arvoreDasLinhas(['e4 c6'])
        ..agora = DateTime(2026, 12, 27, 9);
      final c = await b.abrir();
      expect(b.conta, (1, 1));
      expect(c.terminouEm, b.agora);
      expect(c.ligada, isFalse);
      // Abrir outra vez não muda a data.
      c.dispose();
      b.agora = DateTime(2026, 12, 28, 9);
      expect((await b.abrir()).terminouEm, DateTime(2026, 12, 27, 9));
      b.controle.dispose();
    });

    test('no estudo aberto pela conferência: na volta', () async {
      final b = await parada();
      b.controle.pausar(PausaDaConferencia.estudo);
      b.arvore = arvoreDasLinhas(['e4 c6']);
      await b.controle.relerArvore();
      b.controle.despausar(PausaDaConferencia.estudo);
      expect(b.controle.terminouEm, b.agora);
      b.controle.dispose();
    });

    test('sem nenhum lance a conferir, não conta como terminada', () async {
      final b = await parada();
      b.arvore = ArvoreDoRepertorio.vazia;
      await b.controle.relerArvore();
      expect(b.conta, (0, 0));
      expect(b.controle.terminouEm, isNull);
      b.controle.dispose();
      final c = await b.abrir();
      expect(c.terminouEm, isNull);
      c.dispose();
      // Rodando, com tudo apagado no estudo: para, também sem terminar.
      final rodando = _Bancada();
      rodando.motor.segurar = true;
      final r = await rodando.abrir();
      r.comecar();
      r.pausar(PausaDaConferencia.estudo);
      rodando.arvore = ArvoreDoRepertorio.vazia;
      await r.relerArvore();
      r.despausar(PausaDaConferencia.estudo);
      expect((r.ligada, r.terminouEm), (false, null));
      expect(rodando.motor.abertos, isEmpty);
      r.dispose();
    });
  });

  test('a árvore não abre na volta do estudo: a conferência fica '
      'parada', () async {
    final b = _Bancada();
    b.motor.segurar = true;
    final c = await b.abrir();
    c.comecar();
    c.pausar(PausaDaConferencia.estudo);
    b.arvore = null;
    await c.relerArvore();
    c.despausar(PausaDaConferencia.estudo);
    expect((c.semArvore, c.ligada), (true, false));
    expect(b.motor.abertos, isEmpty);
    expect(
      registro.erros[AreaDoDiagnostico.repertorios]!.acao,
      AcaoDoApp.abrirRepertorio,
    );
    c.dispose();
  });

  group('sair', () {
    test(
      'no meio e reabrir na hora: tudo o que foi conferido está lá',
      () async {
        final b = _Bancada();
        b.motor.segurarDesde = chaveDepoisDe('e4 c5');
        final c = await b.abrir();
        c.comecar();
        await _andar();
        c.sair();
        expect(b.motor.abertos, isEmpty);
        expect(b.motor.vezesDesligado, 1);
        expect(b.acesa, [true, false]);
        // A tela nova abre e começa antes do dispose da antiga.
        final antiga = c;
        final nova = await b.abrir();
        expect(b.conta, (1, 3));
        expect(nova.ligada, isFalse);
        nova.comecar();
        await _andar();
        antiga.dispose();
        expect(b.motor.vezesDesligado, 1, reason: 'o dispose não desliga');
        expect(b.motor.abertos, hasLength(1), reason: 'a nova segue');
        expect(b.acesa, [true, false, true]);
        b.motor.soltar();
        await _andar();
        expect(b.conta, (3, 3));
        nova.dispose();
      },
    );

    test('com a escolha das outras telas ligada, o motor não é '
        'desligado', () async {
      final b = _Bancada()..preferencias.motorLigado = true;
      final c = await b.abrir();
      c.sair();
      c.dispose();
      expect(b.motor.vezesDesligado, 0);
    });

    test('só o dispose: para e guarda, sem desligar', () async {
      final b = _Bancada();
      b.motor.segurar = true;
      final c = await b.abrir();
      c.comecar();
      await _andar();
      c.dispose();
      expect(b.motor.abertos, isEmpty);
      expect(b.motor.vezesDesligado, 0);
      expect(b.acesa, [true, false]);
    });
  });

  test('grava no máximo a cada 5 s, e sempre ao parar e ao sair: o arquivo '
      'tem tudo, também com a tela fechada', () async {
    final pasta = Directory.systemTemp.createTempSync('conferir');
    addTearDown(() => pasta.deleteSync(recursive: true));
    Conferencias doArquivo() => Conferencias.doAparelho(
      pasta: () async => pasta,
      manterTelaAcesa: ({required acesa}) async {},
      calor: semCalor,
    );
    final conferencias = doArquivo();
    final b = _Bancada(
      linhas: ['e4 c6 d4 d5 e5 Bf5 Nf3 e6'],
      conferencias: conferencias,
    );
    Future<int> noArquivo() async {
      await (await conferencias.abrir(1)).gravado;
      final arquivo = File('${pasta.path}/conferencias/1.json');
      return arquivo.existsSync()
          ? '"uci"'.allMatches(arquivo.readAsStringSync()).length
          : 0;
    }

    b.motor.segurar = true;
    final c = await b.abrir();
    Future<void> conferirUm(String proprio) async {
      await _andar();
      b.motor.mandar([(0, proprio)], terminou: true);
      await _andar();
    }

    c.comecar();
    await conferirUm('c7c6');
    expect((b.conta.$1, await noArquivo()), (1, 0));
    b.agora = b.agora.add(const Duration(seconds: 5));
    await conferirUm('d7d5');
    expect((b.conta.$1, await noArquivo()), (2, 2));
    await conferirUm('c8f5');
    expect((b.conta.$1, await noArquivo()), (3, 2));
    c.sair();
    c.dispose();
    expect(await noArquivo(), 3);
    // O app fechado e aberto de novo.
    final depois = _Bancada(
      linhas: ['e4 c6 d4 d5 e5 Bf5 Nf3 e6'],
      conferencias: doArquivo(),
    );
    await depois.abrir();
    expect(depois.conta, (3, 4));
    depois.controle.dispose();
  });

  test('mantido sai dos que perdem e volta com o Desfazer', () async {
    final b = _Bancada();
    b.motor.respostas.addAll({
      _e4: [(20, 'e7e5')],
      chaveDepoisDe('e4 c6'): [(200, 'd2d4')],
    });
    final c = await b.abrir();
    c.comecar();
    await _andar();
    final chave = c.retrato!.perdem.single.chave;
    c.manter(chave);
    expect(b.perdem, isEmpty);
    expect(c.retrato!.mantidos.single.chave, chave);
    c.desfazerManter(chave);
    expect(b.perdem, ['1… c6']);
    c.dispose();
  });

  group('com o serviço de verdade', () {
    test('outra tela pede por cima: a busca volta do começo quando ela '
        'cancela, e só o resultado novo vale', () async {
      late ProcessoFalso processo;
      final servico = ServicoDoMotor(
        abrir: ({required aoLer, required aoMorrer}) async =>
            processo = ProcessoFalso(aoLer: aoLer, aoMorrer: aoMorrer),
      );
      final b = _Bancada(linhas: ['e4 c6'], motor: servico);
      final c = await b.abrir();
      c.comecar();
      await _andar();
      final daConferencia = 'position fen $_e4 0 1';
      expect(processo.tirarComandos(), contains(daConferencia));
      processo.aoLer('info depth 9 multipv 1 score cp -20 pv c7c6');

      // O estudo de baixo pede no meio de uma transição.
      final outra = servico
          .analisar(
            chaveInicial,
            linhas: 3,
            tempo: const Duration(seconds: 5),
            uso: UsoDoMotor.estudo,
          )
          .listen((_) {});
      await _andar();
      expect(processo.tirarComandos(), ['stop']);
      processo.aoLer('bestmove c7c6');
      await _andar();
      expect(b.conta, (0, 1), reason: 'o resultado interrompido não vale');
      expect(
        processo.tirarComandos(),
        contains('position fen $chaveInicial 0 1'),
      );
      unawaited(outra.cancel());
      await _andar();
      expect(processo.tirarComandos(), ['stop']);
      processo.aoLer('bestmove e2e4');
      await _andar();
      expect(
        processo.tirarComandos(),
        containsAllInOrder([daConferencia, 'go movetime 200']),
      );
      processo
        ..aoLer('info depth 9 multipv 1 score cp -20 pv c7c6')
        ..aoLer('bestmove c7c6');
      await _andar();
      expect(b.conta, (1, 1));

      c.sair();
      await _andar();
      expect(processo.fechado, isTrue);
      c.dispose();
      await servico.fechar();
    });

    test('desligar no meio: o motor reabre e o lance é refeito', () async {
      final processos = <ProcessoFalso>[];
      final servico = ServicoDoMotor(
        abrir: ({required aoLer, required aoMorrer}) async {
          processos.add(ProcessoFalso(aoLer: aoLer, aoMorrer: aoMorrer));
          return processos.last;
        },
      );
      final b = _Bancada(linhas: ['e4 c6'], motor: servico);
      final c = await b.abrir();
      c.comecar();
      await _andar();
      await servico.desligar();
      await _andar();
      expect(processos, hasLength(2));
      expect(processos.first.fechado, isTrue);
      processos.last
        ..aoLer('info depth 9 multipv 1 score cp -20 pv c7c6')
        ..aoLer('bestmove c7c6');
      await _andar();
      expect(b.conta, (1, 1));
      expect(registro.erros, isEmpty);
      c.dispose();
      await servico.fechar();
    });
  });
}
