// Onde cada partida saiu do repertório e onde a pessoa demorou (C03).
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/caminhos_sem_espera.dart';
import 'package:icheckmate/dominio/grupos_das_saidas.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/posicao_da_saida.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/saidas_do_repertorio.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/arvore_de_teste.dart';
import '../apoio/arvore_do_pgn.dart';
import '../apoio/partidas_online_de_teste.dart';

const _brancas = CorDoRepertorio.brancas;
const _pretas = CorDoRepertorio.pretas;
const _voce = QuemSaiu.voce;
const _adversario = QuemSaiu.adversario;
const _ninguem = QuemSaiu.ninguem;

RepertorioComArvore _repertorio(
  List<String> linhas, {
  int id = 1,
  CorDoRepertorio cor = _pretas,
  int dia = 1,
}) => (
  repertorio: Repertorio(
    id: id,
    nome: 'Repertório $id',
    descricao: '',
    cor: cor,
    criadoEm: DateTime(2026, 12, dia),
    atualizadoEm: DateTime(2026, 12, dia),
  ),
  arvore: arvoreComPlanos(linhas),
);

/// Os relógios de uma partida sem acréscimo: a pessoa gasta [meus] segundos, do
/// 2º lance dela em diante; o adversário, 1 s por lance.
List<int> _relogios(CorDoRepertorio cor, List<num> meus) {
  final eu = cor == _brancas ? 0 : 1;
  final restam = [60000, 60000];
  final saida = <int>[60000, 60000];
  for (final segundos in meus) {
    for (final lado in [0, 1]) {
      restam[lado] -= lado == eu ? (segundos * 100).round() : 100;
      saida.add(restam[lado]);
    }
  }
  return saida;
}

void main() {
  const caro = ['e4 c6 d4 d5 e5 c5', 'e4 c6 d4 d5 exd5 cxd5'];
  var minuto = 0;

  /// De pretas, cada uma mais velha que a anterior.
  PartidaOnline de(String lances, {CorDoRepertorio cor = _pretas}) => partida(
    lances: lances,
    cor: cor,
    data: DateTime.utc(2026, 12, 20).subtract(Duration(minutes: minuto++)),
  );

  ComparacaoDasPartidas comparar(
    List<PartidaOnline> partidas, [
    List<RepertorioComArvore>? repertorios,
  ]) => compararPartidas((
    partidas: partidas,
    repertorios: repertorios ?? [_repertorio(caro)],
  ));

  SaidaDaPartida uma(
    String lances, [
    List<RepertorioComArvore>? repertorios,
    CorDoRepertorio cor = _pretas,
  ]) => comparar([de(lances, cor: cor)], repertorios).saidas.single;

  AbaDasSaidas aba(
    List<PartidaOnline> partidas,
    QuemSaiu quem, [
    List<RepertorioComArvore>? repertorios,
  ]) => AbaDasSaidas.de(comparar(partidas, repertorios).saidas, quem);

  String sans(PosicaoDasPartidas p) => p.linha.map((l) => l.san).join(' ');

  group('quem saiu', () {
    test('você: vez da pessoa, com lance guardado, e ela jogou outro', () {
      final s = uma('e4 c6 d4 d5 e5 Bf5 Nf3 e6');
      expect(s.quem, _voce);
      expect(s.lance!.san, 'Bf5');
      expect(s.linha.map((l) => l.san), ['e4', 'c6', 'd4', 'd5', 'e5']);
      expect(s.linhaJogada, isTrue);
    });

    test('o adversário: o lance dele não está guardado, e há outros', () {
      final s = uma('e4 c6 d4 d5 Nc3 dxe4');
      expect((s.quem, s.lance!.san, s.resposta), (_adversario, 'Nc3', 'dxe4'));
      expect(s.linha.last.san, 'Nc3');
      // A partida acabou no lance dele.
      expect(uma('e4 c6 d4 d5 Nc3').resposta, isNull);
      expect(uma('e4 c6 d4 d5 Nc3').quem, _adversario);
    });

    test('o adversário: o lance dele está guardado, sem resposta depois', () {
      final repertorio = [
        _repertorio(['e4 c6 d4 d5 e5 c5 dxc5']),
      ];
      final s = uma('e4 c6 d4 d5 e5 c5 dxc5 Nc6', repertorio);
      expect((s.quem, s.lance!.san, s.resposta), (_adversario, 'dxc5', 'Nc6'));
      // Se a partida acaba ali, acabou dentro do repertório.
      expect(uma('e4 c6 d4 d5 e5 c5 dxc5', repertorio).quem, _ninguem);
    });

    test('ninguém: a linha acabou num lance da pessoa, a partida acabou dentro '
        'ou chegou ao 60º meio-lance', () {
      expect(uma('e4 c6 d4 d5 e5 c5 dxc5').quem, _ninguem);
      expect(uma('e4 c6 d4 d5').quem, _ninguem);
      // Uma espera não é lance do adversário.
      expect(
        uma('e4 c6 d4 d5', [
          _repertorio(['e4 c6 — d5']),
        ]).quem,
        _ninguem,
      );
      final longa = partidasDeExemplo().firstWhere(
        (p) => p.sans.length == 34 && p.cor == _pretas,
      );
      final mais = _completar(longa.sans, 64);
      final guardada = [
        _repertorio([mais.take(61).join(' ')]),
      ];
      expect(uma(mais.join(' '), guardada).quem, _ninguem);
    });

    test('quem trocou a ordem e voltou ao repertório não saiu ali', () {
      // 1. d4 c6 2. e4 d5 é a mesma posição: a saída é depois.
      final s = uma('d4 c6 e4 d5 e5 Bf5');
      expect((s.quem, s.lance!.san), (_voce, 'Bf5'));
      expect(s.linhaJogada, isFalse);
      expect(s.linha.map((l) => l.san), ['e4', 'c6', 'd4', 'd5', 'e5']);
    });

    test('o lance dele leva por outra ordem ao fim de uma linha', () {
      final repertorio = [
        _repertorio(['e4 c6 d4 d5 e5 c5', 'd4 c6 c4 d5 Nc3 Nf6 Nf3']),
      ];
      final s = uma('d4 c6 Nf3 d5 c4 Nf6 Nc3 e6', repertorio);
      expect((s.quem, s.lance!.san, s.resposta), (_adversario, 'Nc3', 'e6'));
      expect(s.linhaJogada, isFalse);
      // A posição de antes não está na árvore: a linha é a guardada até ali.
      expect(s.linha.last.san, 'Nf3');
      expect(s.linha.last.destino, s.lance!.destino);
    });

    test('o roque', () {
      final repertorio = [
        _repertorio(['e4 e5 Nf3 Nc6 Bc4 Bc5 O-O Nf6'], cor: _brancas),
      ];
      final s = uma('e4 e5 Nf3 Nc6 Bc4 Bc5 O-O d6', repertorio, _brancas);
      expect((s.quem, s.lance!.san), (_adversario, 'd6'));
      final outra = uma('e4 e5 Nf3 Nc6 Bc4 Bc5 d3', repertorio, _brancas);
      expect((outra.quem, outra.lance!.san), (_voce, 'd3'));
    });
  });

  group('qual repertório', () {
    test('sem nenhum lance da pessoa guardado, não passou', () {
      expect(comparar([de('d4 Nf6 c4')]).saidas, isEmpty);
      // De brancas, outro 1º lance.
      expect(
        comparar(
          [de('d4 d5 c4 e6', cor: _brancas)],
          [
            _repertorio(['e4 e5 Nf3'], cor: _brancas),
          ],
        ).saidas,
        isEmpty,
      );
      // Só o da outra cor; um sem lances.
      expect(
        comparar(
          [de('e4 c6 d4 d5')],
          [_repertorio(caro, cor: _brancas), _repertorio([], id: 2)],
        ).saidas,
        isEmpty,
      );
    });

    test(
      'vale o que vai mais longe; empate, o de mais posições; depois, o mais '
      'antigo',
      () {
        const lances = 'e4 c6 d4 d5 e5 Bf5';
        int escolhido(List<RepertorioComArvore> repertorios) =>
            uma(lances, repertorios).repertorioId;
        final curto = _repertorio(['e4 c6 d4 d5 Nc3 dxe4 Nxe4 Bf5']);
        final longo = _repertorio(['e4 c6 d4 d5 e5 c5'], id: 2);
        expect(escolhido([curto, longo]), 2);
        final maior = _repertorio(caro, id: 3);
        expect(escolhido([longo, maior]), 3);
        final antigo = _repertorio(caro, id: 5);
        final novo = _repertorio(caro, id: 4, dia: 2);
        expect(escolhido([novo, antigo]), 5);
      },
    );

    test('posição a que só se chega por uma espera não conta', () {
      final repertorio = [
        _repertorio(['e4 c6 — d5 e5', 'e3 c6']),
      ];
      final caminhos = CaminhosSemEspera(repertorio.single.arvore);
      expect(caminhos.alcanca(chaveDepoisDe('e4 c6')), isTrue);
      final depois = repertorio.single.arvore.posicoes.where(
        (p) => !caminhos.alcanca(p.chave),
      );
      expect(depois, hasLength(3));
      expect(caminhos.ate(depois.last.chave), isNull);
      // 2. e4 cai na posição de depois da espera, que tem o … d5 guardado: sem
      // ela, a linha acaba em 1… c6.
      expect(uma('e3 c6 e4 g6 d4', repertorio).quem, _ninguem);
    });
  });

  group('os grupos', () {
    test('você: por posição e lance, mais partidas primeiro; empate, a última '
        'mais nova', () {
      final partidas = [
        de('e4 c6 d4 d5 exd5 Qxd5'),
        de('e4 c6 d4 d5 e5 Bf5'),
        de('e4 c6 d4 d5 e5 e6'),
        de('e4 c6 d4 d5 e5 Bf5'),
        de('e4 c6 d4 d5 exd5 Qxd5'),
        de('e4 c6 d4 d5 e5 Bf5'),
        de('e4 c6 d4 Nf6'),
      ];
      final a = aba(partidas, _voce);
      expect(
        [for (final p in a.repetidas) (p as VoceSaiu).jogado.san],
        ['Bf5', 'Qxd5'],
      );
      expect(a.repetidas.first.partidas, [
        partidas[1],
        partidas[3],
        partidas[5],
      ]);
      // As de uma partida só: a mais nova antes.
      expect(
        [for (final p in a.deUmaSo) (p as VoceSaiu).jogado.san],
        ['e6', 'Nf6'],
      );
      expect((a.numero, a.escondidas), (2, 2));
      expect(a.aMostra(todas: false), hasLength(2));
      expect(a.aMostra(todas: true), hasLength(4));
      expect(a.repetidas.first.id, isNot(a.repetidas.last.id));
    });

    test('na mesma data, a ordem é a da chave', () {
      final data = DateTime.utc(2026, 12, 1);
      List<String> ordem(List<String> linhas) => [
        for (final p in aba([
          for (final l in linhas) partida(lances: l, cor: _pretas, data: data),
        ], _voce).deUmaSo)
          p.id,
      ];
      const linhas = ['e4 c6 d4 d5 e5 Bf5', 'e4 c6 d4 d5 exd5 Qxd5'];
      expect(ordem(linhas), ordem(linhas.reversed.toList()));
    });

    test('só de uma partida: aparecem direto, e o número é o delas', () {
      final a = aba([de('e4 c6 d4 d5 e5 Bf5')], _voce);
      expect((a.numero, a.escondidas), (1, 0));
      expect(a.aMostra(todas: false), hasLength(1));
      final vazia = aba([], _voce);
      expect((vazia.numero, vazia.vazia), (0, true));
    });

    test(
      'o adversário: o mesmo destino por dois caminhos é um grupo só, com as '
      'respostas',
      () {
        final repertorio = [
          _repertorio(['e4 c6 d4 d5 e5 c5', 'e4 c6 Nf3 d5 e5 Bg4']),
        ];
        // 3. Nf3 e 3. d4 levam à mesma posição, que não está guardada.
        final a = aba(
          [
            de('e4 c6 Nf3 d5 d4 dxe4'),
            de('e4 c6 d4 d5 Nf3 Bg4'),
            de('e4 c6 d4 d5 Nf3 dxe4'),
            de('e4 c6 d4 d5 Nf3'),
          ],
          _adversario,
          repertorio,
        );
        final grupo = a.repetidas.single as AdversarioSaiu;
        expect(grupo.partidas, hasLength(4));
        expect(sans(grupo), 'e4 c6 d4 d5 Nf3');
        expect(grupo.respostas, [
          (san: 'dxe4', vezes: 2),
          (san: 'Bg4', vezes: 1),
        ]);
      },
    );

    test('a linha é a mais repetida que está inteira na árvore; sem nenhuma, a '
        'mais curta', () {
      final repertorio = [
        _repertorio(['e4 c6 d4 d5 e5 c5', 'd4 d5 e4 c6']),
      ];
      const porD4 = 'd4 d5 e4 c6 e5 Bf5';
      const porE4 = 'e4 c6 d4 d5 e5 Bf5';
      const deFora = 'd4 c6 e4 d5 e5 Bf5';
      String linha(List<String> lances) => sans(
        aba(
          [for (final l in lances) de(l)],
          _voce,
          repertorio,
        ).repetidas.single,
      );
      expect(linha([porE4, porD4, porD4]), 'd4 d5 e4 c6 e5');
      // As de fora são mais, mas não estão guardadas.
      expect(linha([deFora, deFora, porD4]), 'd4 d5 e4 c6 e5');
      expect(linha([deFora, deFora]), 'e4 c6 d4 d5 e5');
    });

    test('só as partidas de uma abertura', () {
      final partidas = [
        de('e4 c6 d4 d5 e5 Bf5'),
        de('e4 c6 d4 d5 e5 Bf5'),
        de('e4 c6 d4 d5 e5 e6'),
      ];
      final a = AbaDasSaidas.de(
        comparar(partidas).saidas,
        _voce,
        enderecos: {partidas[0].endereco, partidas[2].endereco},
      );
      expect((a.numero, a.deUmaSo.length), (2, 2));
    });
  });

  group('a posição na árvore de agora', () {
    PosicaoDasPartidas daAba(String lances, QuemSaiu quem, List<String> r) =>
        aba([de(lances)], quem, [_repertorio(r)]).deUmaSo.single;

    test('você saiu: os guardados, o jogado e de onde a montagem parte', () {
      final posicao = daAba('e4 c6 d4 d5 e5 Bf5', _voce, caro);
      final antes = PosicaoDaSaida.de(posicao, arvoreComPlanos(caro))!;
      expect(antes.doRepertorio.map((l) => l.san), ['c5']);
      expect((antes.jogadoGuardado, antes.repete), (null, false));
      expect(antes.paraMontar, isNull);
      expect(antes.numerado('c5'), '3… c5');
      expect(textoDoCaminho(antes.noEstudo.lances), '1. e4 c6 2. d4 d5 3. e5');
      expect(antes.chaves.last, chaveDepoisDe('e4 c6 d4 d5 e5 c5'));

      final depois = PosicaoDaSaida.de(
        posicao,
        arvoreComPlanos([...caro, 'e4 c6 d4 d5 e5 Bf5']),
      )!;
      expect(depois.doRepertorio.map((l) => l.san), ['c5']);
      expect(depois.jogadoGuardado!.san, 'Bf5');
      expect(depois.paraMontar!.last.san, 'Bf5');
      // Sem lance da pessoa ali, ou fora do repertório.
      expect(
        PosicaoDaSaida.de(posicao, arvoreComPlanos(['e4 c6 d4 d5 e5'])),
        isNull,
      );
      expect(
        PosicaoDaSaida.de(posicao, arvoreComPlanos(['e4 c6 d4 d5'])),
        isNull,
      );
      // A linha mudou, e a posição continua por outra.
      final outra = PosicaoDaSaida.de(
        posicao,
        arvoreComPlanos(['d4 d5 e4 c6 e5 c5']),
      )!;
      expect(outra.linha.first.san, 'd4');
    });

    test('o adversário saiu: o lance solto, o guardado e o já respondido', () {
      final posicao = daAba('e4 c6 d4 d5 Nc3 dxe4', _adversario, caro);
      final solto = PosicaoDaSaida.de(posicao, arvoreComPlanos(caro))!;
      expect(textoDoCaminho(solto.noEstudo.lances), '1. e4 c6 2. d4 d5');
      expect(solto.paraMontar!.last.san, 'Nc3');
      expect(solto.chave, chaveDepoisDe('e4 c6 d4 d5 Nc3'));
      final guardado = PosicaoDaSaida.de(
        posicao,
        arvoreComPlanos([...caro, 'e4 c6 d4 d5 Nc3']),
      )!;
      expect(guardado.noEstudo.lances.last.san, 'Nc3');
      expect(
        PosicaoDaSaida.de(
          posicao,
          arvoreComPlanos([...caro, 'e4 c6 d4 d5 Nc3 dxe4']),
        ),
        isNull,
      );
      expect(PosicaoDaSaida.de(posicao, ArvoreDoRepertorio.vazia), isNull);
    });
  });

  group('demorou', () {
    const lances = 'e4 c6 d4 d5 e5 c5 dxc5 e6';
    final repertorio = [
      _repertorio([lances]),
    ];

    /// Uma de pretas em que ela gasta [meus] segundos no 2º, 3º e 4º lances.
    PartidaOnline com(
      List<num> meus, {
      RitmoDaPartida ritmo = RitmoDaPartida.blitz,
      int acrescimo = 0,
      bool berserk = false,
    }) {
      final p = partida(
        lances: lances,
        cor: _pretas,
        data: DateTime.utc(2026, 12, 20).subtract(Duration(minutes: minuto++)),
        ritmo: ritmo,
        acrescimo: acrescimo,
        meuBerserk: berserk,
        relogios: _relogios(_pretas, meus),
      );
      return p;
    }

    List<Demorou> demoras(List<PartidaOnline> partidas) =>
        comparar(partidas, repertorio).demoras;

    test('a mediana, o normal do ritmo e as partidas', () {
      final d = demoras([
        for (final s in [14, 13, 15, 14, 14, 2, 16, 14]) com([4, s, 4]),
      ]).single;
      expect(d.chave, chaveDepoisDe('e4 c6 d4 d5 e5'));
      expect((emSegundos(d.tempo), emSegundos(d.normal)), (14, 4));
      expect(d.tempos.map(emSegundos), [14, 13, 15, 14, 14, 2, 16, 14]);
      expect(d.partidas, hasLength(8));
      expect(d.jogados, {'c6c5'});
      expect(sans(d), 'e4 c6 d4 d5 e5');
    });

    test('um tempo muito alto sozinho não engana a mediana', () {
      expect(
        demoras([
          for (final s in [200, 4, 4, 4, 4, 4, 4]) com([4, s, 4]),
        ]),
        isEmpty,
      );
    });

    test('menos de 5 s, menos do triplo, uma partida só', () {
      expect(
        demoras([
          for (var i = 0; i < 8; i++) com([1, 4.9, 1]),
        ]),
        isEmpty,
      );
      expect(
        demoras([
          for (var i = 0; i < 8; i++) com([1, 5, 1]),
        ]),
        hasLength(1),
      );
      expect(
        demoras([
          for (var i = 0; i < 8; i++) com([4, 11.9, 4]),
        ]),
        isEmpty,
      );
      final outras = [
        for (var i = 0; i < 20; i++)
          partida(
            lances: 'e4 c6 d4 d5',
            cor: _pretas,
            relogios: _relogios(_pretas, [2]),
          ),
      ];
      expect(
        demoras([
          com([2, 30, 2]),
          ...outras,
        ]),
        isEmpty,
      );
      expect(
        demoras([
          com([2, 30, 2]),
          com([2, 30, 2]),
          ...outras,
        ]),
        hasLength(1),
      );
    });

    test('dois ritmos: cada um com o seu normal, e o mostrado é o do que tem '
        'mais partidas', () {
      final d = demoras([
        for (var i = 0; i < 7; i++) com([2, 8, 2]),
        for (var i = 0; i < 8; i++)
          com([10, 40, 10], ritmo: RitmoDaPartida.rapida),
      ]).single;
      expect(d.partidas, hasLength(15));
      expect((d.ritmo, emSegundos(d.normal)), (RitmoDaPartida.rapida, 10));
      // 8 s não é demora na rápida.
      expect(
        demoras([
          for (var i = 0; i < 7; i++) com([2, 2, 2]),
          for (var i = 0; i < 8; i++)
            com([10, 8, 10], ritmo: RitmoDaPartida.rapida),
        ]),
        isEmpty,
      );
    });

    test('ritmo com menos de 20 lances no repertório fica fora', () {
      // 6 partidas: 18 lances. 7: 21.
      expect(
        demoras([
          for (var i = 0; i < 6; i++) com([2, 20, 2]),
        ]),
        isEmpty,
      );
      final d = demoras([
        for (var i = 0; i < 7; i++) com([2, 20, 2]),
        com([2, 20, 2], ritmo: RitmoDaPartida.classica),
      ]).single;
      expect(d.partidas, hasLength(7));
    });

    test('com acréscimo, em berserk e sem relógio', () {
      // 3 s de acréscimo entram no tempo de cada lance.
      final d = demoras([
        for (var i = 0; i < 7; i++) com([1, 12, 1], acrescimo: 3),
      ]).single;
      expect((emSegundos(d.tempo), emSegundos(d.normal)), (15, 4));
      // Em berserk, não.
      final b = demoras([
        for (var i = 0; i < 7; i++)
          com([1, 12, 1], acrescimo: 3, berserk: true),
      ]).single;
      expect((emSegundos(b.tempo), emSegundos(b.normal)), (12, 1));
      expect(demoras([for (var i = 0; i < 9; i++) de(lances)]), isEmpty);
    });

    test('normal 0, de lances antecipados: a conta não divide por zero', () {
      final d = demoras([
        // Na 3ª posição, um lance de 0 s e um de 12 s; na 4ª, só de 12 s.
        com([0, 0, 12]),
        com([0, 12, 12]),
        for (var i = 0; i < 18; i++)
          partida(
            lances: 'e4 c6 d4 d5',
            cor: _pretas,
            relogios: _relogios(_pretas, [0]),
          ),
      ]);
      expect(
        [for (final x in d) (x.chave, emSegundos(x.tempo), x.normal)],
        unorderedEquals([
          (chaveDepoisDe('e4 c6 d4 d5 e5'), 6, 0),
          (chaveDepoisDe('e4 c6 d4 d5 e5 c5 dxc5'), 12, 0),
        ]),
      );
    });
  });

  test(
    'por outro isolate, com 300 partidas e árvores grandes, em até 2 s',
    () async {
      final arvore = arvoreDoPgn(muitasTransposicoes());
      final base = partidasDeExemplo();
      final partidas = [
        for (var i = 0; i < 300; i++)
          partida(
            lances: _completar(base[i % base.length].sans, 80).join(' '),
            cor: base[i % base.length].cor,
          ),
      ];
      final repertorios = [
        _repertorio(caro),
        _repertorio(['e4 e5 Nf3 Nc6 Bc4 Bc5 O-O'], id: 2, cor: _brancas),
        for (var i = 3; i < 9; i++)
          (
            repertorio: _repertorio(
              [],
              id: i,
              cor: i.isOdd ? _pretas : _brancas,
            ).repertorio,
            arvore: arvore,
          ),
      ];
      final relogio = Stopwatch()..start();
      final c = await compute(compararPartidas, (
        partidas: partidas,
        repertorios: repertorios,
      ));
      relogio.stop();
      // ignore: avoid_print — o tempo vai para o resumo da sprint
      print('comparação de 300 partidas: ${relogio.elapsedMilliseconds} ms');
      expect(relogio.elapsedMilliseconds, lessThan(2000));
      expect(c.saidas, isNotEmpty);
      expect(
        [for (final q in QuemSaiu.values) c.quantas(q)].reduce((a, b) => a + b),
        c.saidas.length,
      );
    },
  );
}

/// Com lances legais quaisquer até [ate] meios-lances.
List<String> _completar(List<String> sans, int ate) =>
    completarPartida(sans, ate, 5);
