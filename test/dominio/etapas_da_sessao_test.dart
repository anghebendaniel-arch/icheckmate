// As etapas de uma sessão de variante em Aprender, o nome dela nos treinos e
// quantos lances do app faltam até a pergunta (R14c).
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/etapas_da_sessao.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/rodada_do_treino.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino.dart';

import '../apoio/caro_kann_do_treino.dart';

const _pretas = CorDoRepertorio.pretas;

void main() {
  test('a sessão só tem as etapas dela; Testar e Corrigir, sempre', () {
    List<String> nomes(List<EtapaDaSessao> etapas) => [
      for (final e in etapas) e.name,
    ];
    // Há lance já treinado antes da pergunta.
    expect(nomes(EtapaDaSessao.daSessao(escolhe: true, relembra: true)), [
      'relembrar',
      'aprender',
      'testar',
      'corrigir',
    ]);
    // Todos ensinados, ou nenhum antes da pergunta (R14e).
    expect(nomes(EtapaDaSessao.daSessao(escolhe: true)), [
      'aprender',
      'testar',
      'corrigir',
    ]);
    for (final relembra in [false, true]) {
      final etapas = EtapaDaSessao.daSessao(escolhe: false, relembra: relembra);
      expect(nomes(etapas), ['testar', 'corrigir']);
      expect(EtapaDaSessao.testar.depoisEm(etapas), EtapaDaSessao.corrigir);
      expect(EtapaDaSessao.corrigir.depoisEm(etapas), isNull);
    }
    expect(
      EtapaDaSessao.relembrar.depoisEm(EtapaDaSessao.values),
      EtapaDaSessao.aprender,
    );
    for (final tipo in TipoDeTreino.values) {
      expect(
        EtapaDaSessao.doTreino(tipo),
        tipo == TipoDeTreino.repeticao
            ? EtapaDaSessao.corrigir
            : EtapaDaSessao.testar,
      );
    }
  });

  final arvore = caroKannDoTreino();
  void jogar(RodadaDoTreino r, String uci) {
    expect(r.sessao.vez, isA<SuaVez>());
    r.responder(Move.parse(uci)!);
  }

  test('os lances do app até a pergunta: os do adversário e os da pessoa que '
      'não são pedidos, sem mudar a sessão', () {
    final rodada = RodadaDoTreino(
      SessaoDeTreino(arvore, _pretas),
      tipo: TipoDeTreino.repertorioInteiro,
    );
    final inteiro = rodada.sessao;
    // 1. e4, e daí em diante um de cada vez.
    for (final uci in ['c7c6', 'd7d5', 'd5e4', 'g8f6']) {
      expect(inteiro.lancesAteAPergunta, 1);
      expect(inteiro.lancesAteAPergunta, 1);
      inteiro.jogarDoApp();
      expect(inteiro.lancesAteAPergunta, 0);
      jogar(rodada, uci);
    }

    // Só o 6… Bd6: 6 das brancas e 5 das pretas.
    final bd6 = arvore.lances.singleWhere((l) => l.san == 'Bd6').id;
    final soUm = SessaoDeTreino(arvore, _pretas, alvos: {bd6});
    for (var faltam = 11; faltam > 0; faltam--) {
      expect(soUm.lancesAteAPergunta, faltam);
      soUm.jogarDoApp();
    }
    expect(soUm.lancesAteAPergunta, 0);
    expect(soUm.vez, isA<SuaVez>());
  });

  test('o nome da variante vai do treino dela para as repetições, e só', () {
    RodadaDoTreino rodada(TipoDeTreino tipo, {String? rotulo}) =>
        RodadaDoTreino(
          SessaoDeTreino(arvore, _pretas),
          tipo: tipo,
          rotulo: rotulo,
        );
    final variante = rodada(TipoDeTreino.variante, rotulo: 'Advance Variation');
    expect(variante.nomeDaVariante, 'Advance Variation');
    expect(
      rodada(TipoDeTreino.ramoMaisFraco, rotulo: 'Tartakower').nomeDaVariante,
      isNull,
    );
    variante.sessao.jogarDoApp();
    jogar(variante, 'e7e5');
    jogar(variante, 'c7c6');
    final repeticao = variante.repetir(arvore)!;
    expect(repeticao.rotulo, isNull);
    expect(repeticao.nomeDaVariante, 'Advance Variation');
    repeticao.sessao.jogarDoApp();
    jogar(repeticao, 'e7e5');
    jogar(repeticao, 'c7c6');
    expect(repeticao.repetir(arvore)!.nomeDaVariante, 'Advance Variation');
  });
}
