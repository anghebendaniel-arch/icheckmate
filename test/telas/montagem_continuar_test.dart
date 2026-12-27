// "Montar com ajuda" num repertório que já existe ou de outra posição (R09c),
// sem tela: nada do que estava lá muda, o começo fica nas preferências e a
// posição na tela não é esquecida ao guardar.
import 'dart:math';

import 'package:drift/drift.dart' show DataClass;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/comeco_da_montagem.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/montagem_controle.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/arvore_de_teste.dart';
import '../apoio/bancada_da_montagem.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/montagem_de_teste.dart';
import '../apoio/motor_falso.dart';

const _pretas = CorDoRepertorio.pretas;

/// Um ramo com plano, um que chega à mesma posição por outro caminho (3. Nc3) e
/// um que a montagem ainda não pergunta (2. f4).
const _linhas = [
  'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Bf5',
  'e4 c6 Nc3 d5 d4',
  'e4 c6 d4 d5 Nd2 g6 c3 Bg7 — Nf6 — Bg4',
  'e4 c6 f4 d5',
];

/// Um repertório com as [linhas] num banco novo, continuado de [de].
Future<BancadaDaMontagem> _continuar(
  List<String> linhas, {
  String de = 'e4 c6',
  CorDoRepertorio cor = _pretas,
  BaseDeLances? base,
  MotorFalso? motor,
  bool comComentarios = false,
}) async {
  final banco = BancoDoApp(NativeDatabase.memory());
  final arvores = RepositorioDaArvore(banco);
  final id = await RepositorioDeRepertorios(banco)
      .criar(nome: 'Meu', descricao: 'antigo', cor: cor);
  for (final linha in linhas) {
    await gravarLinhaComPlano(arvores, id, linha);
  }
  if (comComentarios) {
    for (final l in (await arvores.lerArvore(id)).lances) {
      if (!l.ehEspera) await arvores.gravarComentario(l.id, 'sobre ${l.san}');
    }
  }
  return BancadaDaMontagem(
    banco: banco,
    base: base,
    motor: motor,
    comeco: ComecoDaMontagem(
      nome: 'Meu',
      cor: cor,
      lances: linhaDaMontagem(de),
      existente: (id: id, arvore: await arvores.lerArvore(id)),
    ),
  );
}

/// Todas as linhas das posições e dos lances, pelo id.
Future<Map<int, DataClass>> _posicoes(BancoDoApp banco) async => {
  for (final p in await banco.select(banco.posicoes).get()) p.id: p,
};
Future<Map<int, DataClass>> _lances(BancoDoApp banco) async => {
  for (final l in await banco.select(banco.lances).get()) l.id: l,
};

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late FlutterExceptionHandler? tratador;
  late void Function() desinstalar;
  late BancadaDaMontagem b;

  setUp(() {
    tratador = FlutterError.onError;
    FlutterError.onError = (_) {};
    desinstalar = instalarCapturadorDeErros(RegistroDeErros.emMemoria());
  });
  tearDown(() async {
    desinstalar();
    FlutterError.onError = tratador;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    b.controle.dispose();
    await b.banco.close();
  });

  Future<void> comecar(BancadaDaMontagem bancada) async {
    b = bancada;
    b.controle.comecar();
    await andar();
  }

  void mudarDeEstado(List<AppLifecycleState> estados) =>
      estados.forEach(binding.handleAppLifecycleStateChanged);

  group('só acrescenta', () {
    test('guardar, "Guardar os dois" e "Trocar", ao acaso, por três etapas: as '
        'linhas de antes ficam iguais', () async {
      final feitas = <EscolhaDaTroca>{};
      for (var semente = 0; semente < 6; semente++) {
        final sorteio = Random(semente);
        await comecar(await _continuar(_linhas, comComentarios: true));
        final banco = b.banco;
        final posicoes = await _posicoes(banco);
        final lances = await _lances(banco);
        final antiga = b.controle.arvore;
        expect(lances.length, greaterThan(20));
        for (var passo = 0; passo < 40; passo++) {
          final controle = b.controle;
          if (controle.fim != null) {
            if (controle.etapa.proxima == null) break;
            controle.continuar();
            await andar();
            continue;
          }
          // Nenhuma pergunta é de uma posição que já tinha resposta.
          expect(antiga.guardadosEm(controle.aqui.chave), isEmpty);
          if (controle.podeVoltar && sorteio.nextInt(3) == 0) {
            controle.voltar();
            await andar();
          }
          final novos = [
            for (final s in [
              ...controle.sugestoes.aVista,
              ...controle.sugestoes.mais,
            ])
              if (!controle.estaGuardado(s.lance)) s.lance.san,
          ];
          if (novos.isEmpty) {
            controle.pular();
            await andar();
            continue;
          }
          final antes = b.decisoes.length;
          b.resposta = sorteio.nextBool()
              ? EscolhaDaTroca.trocar
              : EscolhaDaTroca.guardarOsDois;
          await b.guardar(novos[sorteio.nextInt(novos.length)]);
          if (b.decisoes.length > antes) feitas.add(b.resposta!);
        }
        expect(b.avisos, isEmpty);
        final depoisP = await _posicoes(banco);
        final depoisL = await _lances(banco);
        for (final MapEntry(key: id, value: antes) in posicoes.entries) {
          expect(depoisP[id], antes);
        }
        for (final MapEntry(key: id, value: antes) in lances.entries) {
          expect(depoisL[id], antes);
        }
        expect(depoisL.length, greaterThan(lances.length));
        if (semente < 5) {
          b.controle.dispose();
          await banco.close();
        }
      }
      expect(feitas, EscolhaDaTroca.values.toSet());
    });

    test(
      'a janela "Você já guardou" só vem para lance guardado agora',
      () async {
        await comecar(await _continuar(['e4 c6 d4 d5']));
        expect(b.onde, 'Nf3', reason: 'o 2. d4 já tem resposta');
        expect(b.controle.repertorioId, isNotNull);
        await b.guardar('d5');
        expect(b.decisoes, isEmpty);
        b.controle.voltar();
        await andar();
        b.resposta = EscolhaDaTroca.trocar;
        b.jogar('d6');
        await andar();
        expect(b.decisoes.single.antigo, '2… d5');
        expect(await b.em('Nf3'), ['d6']);
        expect(await b.em('d4'), ['d5']);
        expect(await b.repertorios(), 1);
      },
    );

    test('a resposta que cai num ramo antigo entra com a dele', () async {
      await comecar(await _continuar(['e4 c6 d4 d5 Nc3 dxe4', 'e4 c6 Nf3 d5']));
      while (b.onde != 'Nc3') {
        b.controle.pular();
        await andar();
      }
      await b.guardar('d5');
      // 2. Nc3 d5 3. d4 é a posição do 2. d4 d5 3. Nc3, já respondida.
      expect(await b.em('Nc3 d5'), ['d4']);
      expect(b.controle.guardados, 1, reason: 'só o 2… d5 é da pessoa');
    });

    test('com a etapa 1 completa, começa na 2', () async {
      await comecar(
        await _continuar(['e4 c6 d4 g6', 'e4 c6 Nf3 d6', 'e4 c6 Nc3 g6']),
      );
      expect(b.controle.etapa, EtapaDaMontagem.segunda);
      expect(b.onde, 'd3');
    });
  });

  group('o começo guardado', () {
    test('com o 1º lance confirmado no banco, a linha inteira; uma vez '
        'só', () async {
      await comecar(BancadaDaMontagem());
      await b.guardar('d5');
      final id = b.controle.repertorioId!;
      expect(b.preferencias.comecoDaMontagem(id), ['e2e4', 'c7c6']);
      await b.guardar('Bf5');
      expect(b.preferencias.comecoDaMontagem(id), ['e2e4', 'c7c6']);
      // Uma linha só guardada: o cartão ainda parte do começo dela.
      expect(
        deOndeContinuar(
          await b.gravada(),
          _pretas,
          guardada: b.preferencias.comecoDaMontagem(id),
        ),
        b.comeco.lances,
      );
    });

    test('se a gravação falha, nada', () async {
      await comecar(BancadaDaMontagem());
      await b.banco.customStatement(
        'CREATE TRIGGER recusa BEFORE INSERT ON lances '
        "BEGIN SELECT RAISE(ABORT, 'recusado'); END",
      );
      await b.guardar('d5');
      expect(b.avisos, [AvisoDaMontagem.naoSalvou]);
      expect(b.preferencias.comecoDaMontagem(1), isNull);
    });

    test('continuar não o muda', () async {
      await comecar(await _continuar(['e4 c6 d4 d5'], de: 'e4 c6 d4 d5'));
      await b.guardar('Bf5');
      expect(b.controle.guardados, 1);
      expect(b.preferencias.comecoDaMontagem(b.controle.repertorioId!), isNull);
    });
  });

  group('de uma posição na vez da pessoa', () {
    test('a 1ª pergunta é ela mesma, com o último lance sem '
        'porcentagem', () async {
      await comecar(
        BancadaDaMontagem(
          comeco: ComecoDaMontagem(
            nome: 'Minha',
            cor: _pretas,
            lances: linhaDaMontagem('e4 c6 d4'),
          ),
        ),
      );
      expect(b.onde, '');
      expect(b.controle.lanceDoAdversario, (numerado: '2. d4', parte: null));
      await b.guardar('d5');
      expect(b.controle.lanceDoAdversario!.parte, isNotNull);
      expect((await b.gravada()).totalDePosicoes, 4);
    });

    test('na posição inicial, sem lance antes', () async {
      await comecar(
        await _continuar(
          const [],
          de: '',
          cor: CorDoRepertorio.brancas,
          base: baseDeLancesPequena(const {
            '': {'e4': 600, 'd4': 400},
          }),
        ),
      );
      expect(b.controle.lanceDoAdversario, isNull);
      expect(b.linhas, ['e4', 'd4', 'Na3 M']);
      await b.guardar('d4');
      expect((await b.gravada()).lances.single.san, 'd4');
    });
  });

  group('o lance que fecharia um círculo pelo caminho da pergunta', () {
    // Ver linhasDoCirculo: o 3. Ng1 ainda não daria erro na árvore gravada.
    Future<BancadaDaMontagem> doCirculo(MotorFalso motor) => _continuar(
      linhasDoCirculo,
      de: 'Nf3 e5 e4',
      cor: CorDoRepertorio.brancas,
      base: baseDoCirculo(),
      motor: motor,
    );

    test('no tabuleiro, avisa; na lista e como o melhor do Stockfish, não '
        'aparece', () async {
      await comecar(
        await doCirculo(
          MotorFalso(
            responderTudo: true,
            respostas: {
              chaveDepoisDe('Nf3 e5 e4 Nf6'): [(0, 'f3g1')],
            },
          ),
        ),
      );
      expect(b.onde, 'Nf6');
      expect(b.linhas, ['Nc3']);
      expect(b.controle.sugestoes.reserva, isNull);
      b.jogar('Ng1');
      expect(b.avisos, [AvisoDaMontagem.repete]);
      await andar();
      expect(b.controle.guardados, 0);
      await b.guardar('Nc3');
      expect(b.controle.guardados, 1);
    });
  });

  group('ao guardar', () {
    test('a etiqueta da máquina e os reprovados ficam como estavam até a '
        'próxima pergunta', () async {
      final motor = MotorFalso(
        responderTudo: true,
        respostas: {
          c6('d4'): [(0, 'e7e6')],
          c6('d4 g6'): [(300, 'b1c3')],
        },
      );
      await comecar(BancadaDaMontagem(motor: motor));
      expect(b.linhas, ['d5', 'e6 M'], reason: 'o 2… g6 saiu');
      final vistas = <String>{};
      b.controle.addListener(() {
        if (b.onde == 'd4') vistas.add(b.linhas.join(' '));
      });
      await b.guardar('d5');
      expect(vistas, {'d5 e6 M'});
      expect(b.onde, isNot('d4'));
    });

    test('com a janela aberta, a volta do segundo plano não recomeça a '
        'busca; cancelar recomeça', () async {
      await comecar(BancadaDaMontagem());
      await b.guardar('d5');
      b.controle.voltar();
      b.motor.segurar = true;
      await andar();
      final pedidos = b.motor.pedidos.length;
      b.aoDecidir = () async {
        mudarDeEstado(const [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]);
        await andar();
        expect(b.motor.abertos, isEmpty);
        expect(b.motor.pedidos, hasLength(pedidos));
      };
      b.resposta = null;
      b.controle.escolher(b.lance('g6'));
      await andar();
      await andar();
      expect(b.decisoes, hasLength(1));
      expect(b.controle.ocupado, isFalse);
      expect(b.onde, 'd4');
    });
  });
}
