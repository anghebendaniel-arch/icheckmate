// Cenários da R14b, da R12b e da R14c, 162 a 172: relembrar, o lance novo,
// testar, corrigir, a parada do treino, a prova e as medalhas. Com a base de lances do app e o motor falso; o
// que já foi aprendido, e as provas, entram pelo banco. Do Android, usam só o
// toque, a rolagem, o voltar e a captura. Chamados pelo main() de
// cenarios_parte_2_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/efeito_do_resultado.dart';
import 'package:icheckmate/telas/prova_controle.dart';
import 'package:icheckmate/telas/prova_corpo.dart';

import '../test/apoio/aprender_de_teste.dart';
import 'apoio_dos_cenarios.dart';
import 'cenarios_da_montagem.dart' show tocarNoPrimeiroMais;
import 'cenarios_de_aprender.dart';
import 'cenarios_do_motor.dart' show ate;

const _caroKann = 'Caro-Kann Defense';

ControleDaProva _controle(WidgetTester tester) =>
    tester.widget<CorpoDaProva>(find.byType(CorpoDaProva)).controle;

/// Espera a peça do adversário andar (R14c).
Future<void> _ateValer(WidgetTester tester) => ate(
  tester,
  'a pergunta valer',
  () => _controle(tester).fase == FaseDaProva.pergunta,
);

/// Joga o lance guardado na pergunta e espera a próxima ou o resultado.
Future<void> _acertar(WidgetTester tester) async {
  await _ateValer(tester);
  final controle = _controle(tester);
  final numero = controle.numero;
  final uci = controle.pergunta.guardados.first.uci;
  await jogar(
    tester,
    uci.substring(0, 2),
    uci.substring(2, 4),
    tabuleiro: 'prova-tabuleiro',
    pretasEmbaixo: true,
  );
  await _aProxima(tester, numero);
}

/// "Não sei", e um toque no tabuleiro para seguir.
Future<void> _naoSaber(WidgetTester tester) async {
  await _ateValer(tester);
  final numero = _controle(tester).numero;
  await tocar(tester, 'prova-nao-sei');
  if (chave('prova-seguir').evaluate().isNotEmpty) {
    await tocar(tester, 'prova-seguir');
  }
  await _aProxima(tester, numero);
}

Future<void> _aProxima(WidgetTester tester, int numero) async {
  await ate(
    tester,
    'a pergunta ${numero + 1} ou o fim',
    () =>
        chave('prova-titulo').evaluate().isNotEmpty ||
        _controle(tester).numero > numero &&
            _controle(tester).fase == FaseDaProva.pergunta,
  );
  await tester.pumpAndSettle();
}

void cenariosDaProva() {
  testWidgets('162-relembrar, 163-lance-novo, 170-agora-testar e 171-testar', (
    tester,
  ) async {
    // CT-231 e CT-238.
    final ids = await comAberturas(
      tester,
      {_caroKann: asDoBronze},
      provas: {
        _caroKann: {NivelDaAbertura.bronze},
      },
    );
    await tocar(tester, 'aprender-${ids.single}');
    await esperarOsNiveis(tester);
    await verETocar(tester, 'variante-prata-1');
    expect(textoDe(tester, 'aprender-nome'), 'Advance Variation');
    await tocar(tester, 'aprender-treinar');
    await esperar(tester, chave('relembrar-mostrar'));
    await relembrar(tester, ['c7c6', 'd7d5']);
    await esperar(tester, find.textContaining('3. e5', findRichText: true));
    expect(textoDe(tester, 'relembrar-lance'), 'Lance 3 de 7');
    expect(textoDe(tester, 'relembrar-novo'), 'o novo é o 7');
    await capturar(tester, '162-relembrar');

    await relembrar(tester, ['c8f5', 'e7e6', 'f5d3', 'c6c5']);
    await esperar(tester, chave('montagem-lance-novo'));
    await capturar(tester, '163-lance-novo');

    while (chave('agora-testar').evaluate().isEmpty) {
      await tocarNoPrimeiroMais(tester);
    }
    await capturar(tester, '170-agora-testar');
    await tocar(tester, 'agora-comecar');
    await aparecer(tester, 'De memória.');
    await capturar(tester, '171-testar');
  });

  testWidgets('172-corrigir', (tester) async {
    // CT-239. A Advance já montada, com um erro no 4… e6.
    final ids = await comAberturas(tester, {_caroKann: (_) => 2});
    await tocar(tester, 'aprender-${ids.single}');
    await esperarOsNiveis(tester);
    await verETocar(tester, 'variante-bronze-1');
    expect(textoDe(tester, 'aprender-nome'), 'Advance Variation');
    await tocar(tester, 'aprender-treinar');
    await esperar(tester, chave('treino-tabuleiro'));
    await jogarNoTreino(tester, 'c7c6', 'As brancas jogaram 2. d4.');
    await jogarNoTreino(tester, 'd7d5', 'As brancas jogaram 3. e5.');
    await jogarNoTreino(tester, 'c8f5', 'As brancas jogaram 4. Nf3.');
    await jogarNoTreino(tester, 'a7a6', 'Tente de novo');
    await jogarNoTreino(tester, 'e7e6', 'As brancas jogaram 5. Bd3.');
    await jogarNoTreino(tester, 'f5d3', 'As brancas jogaram 6. Qxd3.');
    await jogarNoTreino(tester, 'c6c5', 'Corrigir 1 lance');
    await tocar(tester, 'fim-repetir');
    await aparecer(tester, 'As brancas jogaram 4. Nf3. Tente de novo.');
    await tester.pumpAndSettle();
    await capturar(tester, '172-corrigir');
  });

  testWidgets('164-treino-completo', (tester) async {
    // CT-233. A parada, segurada.
    final app = await abrirApp(
      tester,
      resultado: const RitmoDoResultado(parada: Duration(minutes: 5)),
    );
    final id = await criarComArvore(
      app,
      'Caro-Kann',
      '',
      CorDoRepertorio.pretas,
      ['e4 c6 d4 d5'],
    );
    await esperar(tester, chave('cartao-$id'));
    await tocar(tester, 'cartao-$id');
    await esperar(tester, chave('treinar'));
    await treinar(tester, 'treinar-tudo');
    await jogarNoTreino(tester, 'c7c6', 'As brancas jogaram 2. d4.');
    await jogarNoTreino(tester, 'd7d5', 'Treino completo');
    await capturar(tester, '164-treino-completo');
    await tocar(tester, 'treino-parada');
    await esperar(tester, chave('fim-titulo'));
  });

  testWidgets('165-prova-pronta, 166-prova-pergunta, 167-prova-medalha e '
      '168-prova-nao-passou', (tester) async {
    // CT-234. A 1ª prova não passa; a 2ª dá a medalha.
    final ids = await comAberturas(tester, {_caroKann: asDoBronze});
    await tocar(tester, 'aprender-${ids.single}');
    await esperarOsNiveis(tester);
    expect(textoDe(tester, 'aprender-nome'), 'Prova da medalha de Bronze');
    await capturar(tester, '165-prova-pronta');

    await tocar(tester, 'aprender-fazer-prova');
    await esperar(tester, chave('prova-tabuleiro'));
    expect(textoDe(tester, 'prova-numero'), '1 de 12');
    await _acertar(tester);
    await _naoSaber(tester);
    await capturar(tester, '166-prova-pergunta');
    for (var i = 0; i < 3; i++) {
      await _naoSaber(tester);
    }
    while (chave('prova-titulo').evaluate().isEmpty) {
      await _acertar(tester);
    }
    expect(textoDe(tester, 'prova-titulo'), '8 de 12');
    await esperarAsMedalhas(tester);
    await capturar(tester, '168-prova-nao-passou');

    await tocar(tester, 'prova-de-novo');
    await esperar(tester, chave('prova-tabuleiro'));
    while (chave('prova-titulo').evaluate().isEmpty) {
      await _acertar(tester);
    }
    expect(textoDe(tester, 'prova-titulo'), 'Parabéns!');
    await esperarAsMedalhas(tester);
    // CT-263: "O Livro abriu" (R17), com a conta já feita, leva à aba dele.
    await ate(
      tester,
      'a conta do Livro',
      () => find
          .textContaining('Você já começa com')
          .hitTestable()
          .evaluate()
          .isNotEmpty,
    );
    await capturar(tester, '167-prova-medalha');
    await verETocar(tester, 'prova-livro-abriu');
    await esperar(tester, chave('livro-alto'));
    await tocar(tester, 'aba-medalhas');
    await esperar(tester, chave('nivel-prata'));
  });

  testWidgets('169-aprender-medalhas', (tester) async {
    await comAberturas(
      tester,
      {
        _caroKann: ateONivel(NivelDaAbertura.prata),
        'London System': asDoBronze,
        'Italian Game': (_) => 0,
      },
      provas: {
        _caroKann: {NivelDaAbertura.bronze, NivelDaAbertura.prata},
        'London System': {NivelDaAbertura.bronze},
      },
    );
    await esperarAsMedalhas(tester);
    await capturar(tester, '169-aprender-medalhas');
  });
}
