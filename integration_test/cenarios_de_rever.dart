// Cenário da T22: o lance fora do repertório que também é bom, "Rever no fim", a
// lista, a posição e o lance guardado (capturas 113 a 119), e a ida e volta de
// "Montar daqui com ajuda". Chamado pelo main() de cenarios_test.dart. O ✗ dura
// pouco e não é capturado: test/telas/treino_aviso_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';

import '../test/apoio/arvore_de_teste.dart';
import '../test/apoio/motor_falso.dart';
import 'apoio_dos_cenarios.dart';

const _antesDoBf5 = 'e4 c6 d4 d5 Nc3 dxe4 Nxe4';
const _antesDoBe7 = '$_antesDoBf5 Nf6 Nxf6+ exf6 c3';

/// 4… Bf5: de 0.3 a 0.4; 6… Be7: de 0.3 a 1.3.
MotorFalso _motor() => MotorFalso(
  respostas: {
    chaveDepoisDe(_antesDoBf5): const [(30, 'g8f6 e4f6 e7f6')],
    chaveDepoisDe('$_antesDoBf5 Bf5'): const [(40, 'e4g3 f5g6')],
    chaveDepoisDe(_antesDoBe7): const [(30, 'f8d6 f1d3')],
    chaveDepoisDe('$_antesDoBe7 Be7'): const [(130, 'f1d3')],
  },
);

void cenariosDeRever() {
  testWidgets('113-treino-tambem-e-bom a 119-lance-guardado, e a montagem', (
    tester,
  ) async {
    // CT-163 a CT-168.
    final app = await abrirApp(
      tester,
      motor: _motor(),
      preferencias: Preferencias.emMemoria()
        ..ratingDosAdversarios = FaixaDeRating.de1400a1699,
    );
    final id = await criarCaroKann(app);
    await esperar(tester, find.text('Caro-Kann'));
    await tester.tap(find.text('Caro-Kann'));
    await esperar(tester, find.text('1. e4'));
    await treinar(tester, 'treinar-tudo');
    await aparecer(tester, 'As brancas jogaram 1. e4.');
    await jogarNoTreino(tester, 'c7c6', 'As brancas jogaram 2. d4.');
    await jogarNoTreino(tester, 'd7d5', 'As brancas jogaram 3. Nc3.');
    await jogarNoTreino(tester, 'd5e4', 'As brancas jogaram 4. Nxe4.');
    await jogarNoTreino(tester, 'c8f5', 'Também é bom');
    await esperarAVez(tester);
    expect(find.text('+0.4'), findsOneWidget);
    await capturar(tester, '113-treino-tambem-e-bom');
    await tocar(tester, 'treino-marcar');
    await esperar(tester, find.text('Marcado'));
    await capturar(tester, '114-treino-marcado');

    await jogarNoTreino(tester, 'g8f6', 'As brancas jogaram 5. Nxf6+.');
    await jogarNoTreino(tester, 'e7f6', 'Seguir');
    await tocar(tester, 'treino-seguir');
    await aparecer(tester, 'As brancas jogaram 6. c3.');
    await jogarNoTreino(tester, 'f8e7', 'Imprecisão · +0.3 → +1.3');
    await esperarAVez(tester);
    expect(chave('treino-marcar'), findsNothing);
    await capturar(tester, '115-treino-lance-ruim');
    await jogarNoTreino(tester, 'f8d6', 'Linha completa.');
    await tocar(tester, 'treino-seguir');
    await aparecer(tester, 'As brancas jogaram 5. Nxf6+.');
    await tocar(tester, 'treino-dica');
    await jogarNoTreino(tester, 'g7f6', 'As brancas jogaram 6. Nf3.');
    await jogarNoTreino(tester, 'c8f5', 'Ver os 3 lances para rever');
    expect(find.text('1 marcado por você'), findsOneWidget);
    await capturarComIcones(tester, '116-fim-com-marcado');

    await tocar(tester, 'fim-lista');
    await esperar(tester, find.text('MARCADOS POR VOCÊ (1)'));
    expect(find.text('OUTROS (2)'), findsOneWidget);
    await capturarComIcones(tester, '117-lances-para-rever');
    await tocar(tester, 'rever-${await idDoLance(app, id, 'Nf6')}');
    await esperar(tester, find.text('Guardar 4… Bf5 também'));
    await capturar(tester, '118-posicao-para-rever');
    // O aviso some em 5 s: a preparação da foto já foi feita na 118.
    await prepararCaptura(tester);
    await tocar(tester, 'posicao-guardar');
    await esperar(tester, find.text('DESFAZER'));
    await capturar(tester, '119-lance-guardado');

    await tocar(tester, 'posicao-montar');
    await esperar(tester, chave('falta-comecar'));
    await tocar(tester, 'falta-comecar');
    await esperar(tester, chave('montagem-sair'));
    await tocar(tester, 'montagem-sair');
    await esperar(tester, find.text('✓ Guardado'));
    expect(find.text('1 de 3'), findsOneWidget);
    expect(find.text('DESFAZER'), findsNothing);
  });
}
