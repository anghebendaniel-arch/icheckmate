// A fila das perguntas da montagem com ajuda (R09b), com bases pequenas. Os
// números com a base do app: base_do_app_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';

import '../apoio/arvore_de_teste.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/montagem_de_teste.dart';

final _base = baseDaCaroKann();

MontagemDeTeste _caro() => MontagemDeTeste(_base, 'Caro-Kann Defense');

void main() {
  test('as etapas: 1 em 20, 1 em 50 e 1 em 100', () {
    final m = _caro();
    List<String> perguntas(EtapaDaMontagem etapa) => [
      for (final p in m.montagem.percorrer(m.arvore, etapa).perguntas)
        m.sansDe(p),
    ];
    expect(perguntas(EtapaDaMontagem.primeira), ['d4', 'Nf3', 'Nc3']);
    expect(perguntas(EtapaDaMontagem.segunda), [
      'd4', 'Nf3', 'Nc3', 'd3', 'a4', //
    ]);
    expect(EtapaDaMontagem.primeira.corte, 0.05);
    expect(EtapaDaMontagem.terceira.corte, 0.01);
    expect(EtapaDaMontagem.primeira.proxima, EtapaDaMontagem.segunda);
    expect(EtapaDaMontagem.terceira.proxima, isNull);
  });

  test('a chance é a da posição vezes a parte da resposta; a vez da pessoa não '
      'a muda', () {
    final m = _caro()..guardar('d5');
    final e5 = m.percurso.posicao(chaveDepoisDe('e4 c6 d4 d5 e5'))!;
    expect(e5.chance, closeTo(0.5 * 0.4, 1e-9));
    expect(
      m.percurso.posicao(chaveDepoisDe('e4 c6 d4 d5'))!.chance,
      closeTo(0.5, 1e-9),
    );
    expect(e5.caminho.map((l) => l.san), ['e4', 'c6', 'd4', 'd5', 'e5']);
    expect(e5.chaves.first, chaveInicial);
  });

  test('a próxima vem depois do lance guardado; acabou ali, a de maior chance '
      'entre todas', () {
    final m = _caro();
    expect(m.ondeEsta, 'd4');
    m.guardar('d5');
    expect(m.ondeEsta, 'd4 d5 e5', reason: '20%, menos que o 2. Nf3');
    m.guardar('Bf5');
    // Nada depois do 3… Bf5 na base: a de maior chance entre todas.
    expect(m.ondeEsta, 'Nf3');
  });

  test('no empate, a ordem do UCI', () {
    final m = _caro()..guardar('d5', _caro().percurso.perguntas[1]);
    // Depois do 2. Nf3 d5: 3. exd5 (e4d5) e 3. e5 (e4e5), 15% cada.
    expect(m.ondeEsta, 'Nf3 d5 exd5');
  });

  test('a pulada não volta nem conta', () {
    final m = _caro();
    final antes = m.uns;
    m.puladas.add(m.pergunta!.chave);
    expect(m.ondeEsta, 'Nf3');
    expect(m.uns, lessThan(antes));
  });

  test('"uns N": os guardados, sem a linha da abertura, mais os que faltam '
      'aceitando a 1ª sugestão', () {
    final m = _caro();
    expect(m.montagem.guardados(m.arvore), 0);
    final total = m.uns;
    var quantos = 0;
    while (m.pergunta != null) {
      m.aceitar();
      quantos++;
      expect(m.montagem.guardados(m.arvore), quantos);
      expect(m.uns, total, reason: 'aceitando sempre a 1ª, não muda');
    }
    expect(quantos, total);
  });

  test('posição com menos de 20 partidas encerra o ramo', () {
    final m = MontagemDeTeste(
      baseDeLancesPequena({
        'e4 c6': {'d4': 19, 'Nf3': 21},
      }),
      'Caro-Kann Defense',
    );
    expect(m.percurso.perguntas.map(m.sansDe), ['Nf3']);
  });

  test('mate encerra o ramo', () {
    // 1. e4 e5 2. Bc4 Nc6 3. Qh5 Nf6 4. Qxf7#
    final m = MontagemDeTeste(
      baseDeLancesPequena({
        'e4 e5': {'Bc4': 1000},
        'e4 e5 Bc4 Nc6': {'Qh5': 1000},
        'e4 e5 Bc4 Nc6 Qh5 Nf6': {'Qxf7#': 1000},
      }),
      "King's Pawn Game",
    );
    m
      ..guardar('Nc6')
      ..guardar('Nf6');
    expect(m.pergunta, isNull);
  });

  test('guardar grava os lances que faltam no caminho, na ordem', () {
    final m = _caro();
    expect(m.guardar('d5'), ['e4', 'c6', 'd4', 'd5']);
    expect(m.guardar('Bf5'), ['e5', 'Bf5']);
    expect(m.guardar('d5'), ['Nf3', 'd5']);
  });

  group('transposição', () {
    // 2. d4 d5 3. Nc3 e 2. Nc3 d5 3. d4 são a mesma posição.
    test('a mesma posição por dois caminhos é uma pergunta só, com a maior '
        'chance', () {
      final m = _caro()
        ..guardar('d5')
        ..guardar('d5', _caro().percurso.perguntas[2]);
      final dela = chaveDepoisDe('e4 c6 d4 d5 Nc3');
      final perguntas = m.percurso.perguntas.where((p) => p.chave == dela);
      expect(perguntas, hasLength(1));
      expect(perguntas.single.chance, closeTo(0.5 * 0.2, 1e-9));
    });

    test('a resposta que cai numa posição já respondida é gravada junto', () {
      final m = _caro()..guardar('d5');
      final nc3 = m.percurso.perguntas.firstWhere(
        (p) => m.sansDe(p) == 'd4 d5 Nc3',
      );
      m.guardar('dxe4', nc3);
      final outro = m.percurso.perguntas.firstWhere(
        (p) => m.sansDe(p) == 'Nc3',
      );
      expect(m.guardar('d5', outro), ['Nc3', 'd5', 'd4']);
      expect(
        m.arvore.lanceGuardado(chaveDepoisDe('e4 c6 Nc3 d5'), 'd2d4'),
        isNotNull,
      );
      expect(m.percurso.transposicoes, isEmpty);
    });

    test('ao contrário também: responder a posição grava as respostas que '
        'chegam a ela pelos outros caminhos', () {
      final m = _caro()..guardar('d5');
      m.guardar(
        'd5',
        m.percurso.perguntas.firstWhere((p) => m.sansDe(p) == 'Nc3'),
      );
      final dela = m.percurso.posicao(chaveDepoisDe('e4 c6 d4 d5 Nc3'))!;
      expect(m.guardar('dxe4', dela), ['Nc3', 'dxe4', 'd4']);
    });

    test('fora da etapa, não', () {
      final m = MontagemDeTeste(
        baseDeLancesPequena({
          'e4 c6': {'d4': 900, 'Nc3': 100},
          'e4 c6 d4 d5': {'Nc3': 900},
          // 10% × 40% = 4%: só na etapa 2.
          'e4 c6 Nc3 d5': {'d4': 40, 'Nf3': 60},
        }),
        'Caro-Kann Defense',
      )..guardar('d5');
      m.guardar('dxe4');
      expect(m.ondeEsta, 'Nc3');
      expect(m.guardar('d5'), ['Nc3', 'd5']);
      m.etapa = EtapaDaMontagem.segunda;
      expect(m.percurso.transposicoes.map((l) => l.san), ['d4']);
    });
  });

  group('lance que repete', () {
    // As torres e os cavalos que voltam: 2. Nf3 Nf6 3. Ng1 Ng8 é o 1. e4 c6.
    final base = baseDeLancesPequena({
      'e4 c6': {'Nf3': 1000},
      'e4 c6 Nf3': {'Nf6': 1000},
      'e4 c6 Nf3 Nf6': {'Ng1': 900, 'e5': 100},
      'e4 c6 Nf3 Nf6 Ng1': {'Ng8': 800, 'd5': 100},
    });

    test('o que volta a uma posição do caminho não é seguido', () {
      final m = MontagemDeTeste(base, 'Caro-Kann Defense')..guardar('Nf6');
      expect(m.ondeEsta, 'Nf3 Nf6 Ng1');
      // 3… Ng8 seria a posição do 1. e4 c6: a 1ª sugestão é o 3… d5.
      expect(m.sugestoes.aVista.map((s) => s.lance.san), ['d5']);
      expect(m.aceitar(), ['Ng1', 'd5']);
    });

    test('guardar um que fecha o círculo lança, e nada muda', () {
      final m = MontagemDeTeste(base, 'Caro-Kann Defense')..guardar('Nf6');
      final antes = m.arvore;
      expect(() => m.guardar('Ng8'), throwsStateError);
      expect(m.arvore, same(antes));
    });

    test('a resposta que fecharia o círculo por outro caminho da árvore não é '
        'seguida nem gravada', () {
      final m = _caro()..guardar('d5');
      final c = chaveDepoisDe('e4 c6 d4 d5');
      // A árvore tem o caminho; o lance de volta é inventado.
      expect(m.arvore.fechaCirculo(c, chaveInicial), isTrue);
      expect(m.arvore.fechaCirculo(chaveInicial, c), isFalse);
      expect(m.arvore.fechaCirculo(c, chaveDepoisDe('d4')), isFalse);
    });
  });

  group('trocar', () {
    test('conta os lances da pessoa depois do antigo, sem ele nem os do '
        'adversário', () {
      final m = _caro()..guardar('d5');
      m
        ..guardar('Bf5', m.percurso.posicao(chaveDepoisDe('e4 c6 d4 d5 e5')))
        ..guardar(
          'cxd5',
          m.percurso.perguntas.firstWhere((p) => m.sansDe(p) == 'd4 d5 exd5'),
        );
      final d4 = m.percurso.posicao(chaveDepoisDe('e4 c6 d4'))!;
      final antigo = m.arvore.lanceGuardado(d4.chave, 'd7d5')!;
      final plano = m.montagem.planejar(
        m.arvore,
        m.etapa,
        d4,
        lanceDaMontagem(d4.chave, posicaoDaChave(d4.chave).parseSan('g6')!)!,
      );
      expect(m.montagem.seusDepoisDe(plano.depois, antigo), 2);
    });

    test('a continuação que serve aos dois não conta', () {
      // 3. e5 Bf5 4. Nf3 h6 e 3. e5 h6 4. Nf3 Bf5 dão na mesma posição.
      final m = MontagemDeTeste(
        baseDeLancesPequena({
          'e4 c6': {'d4': 1000},
          'e4 c6 d4 d5': {'e5': 1000},
          'e4 c6 d4 d5 e5 Bf5': {'Nf3': 1000},
          'e4 c6 d4 d5 e5 Bf5 Nf3 h6': {'Be2': 1000},
          'e4 c6 d4 d5 e5 h6': {'Nf3': 1000},
        }),
        'Caro-Kann Defense',
      );
      for (final san in ['d5', 'Bf5', 'h6', 'Nd7']) {
        m.guardar(san);
      }
      final e5 = m.percurso.posicao(chaveDepoisDe('e4 c6 d4 d5 e5'))!;
      final antigo = m.arvore.lanceGuardado(e5.chave, 'c8f5')!;
      m
        ..guardar('h6', e5)
        ..guardar('Bf5');
      // Do 3… Bf5 sai só o 4… h6; o 5… Nd7 se alcança pelo 3… h6.
      expect(m.montagem.seusDepoisDe(m.arvore, antigo), 1);
    });
  });
}
