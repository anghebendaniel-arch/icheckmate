// Cenários do ritmo e do aviso de "Montar com ajuda" (R09d), 137 a 139, e do
// tema (TEC-07), 140 e 141. A base de lances é a do app e o motor é o falso de
// cenarios_da_montagem.dart. Chamados pelo main() de cenarios_parte_2_test.dart. Do
// Android, usam só o toque e a captura.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/tema_do_app.dart';
import 'package:icheckmate/telas/montagem_espera.dart';
import 'package:material_ui/material_ui.dart';

import 'apoio_dos_cenarios.dart';
import 'cenarios_da_montagem.dart';
import 'cenarios_do_motor.dart' show ate;

/// "guardado" e "outra linha" ficam na tela até um toque no tabuleiro: a
/// captura leva um tempo que varia.
const _ateOToque = RitmoDaMontagem(
  guardado: Duration(hours: 1),
  mudanca: Duration(hours: 1),
);

Future<void> _aCaroKann(WidgetTester tester, {RitmoDaMontagem? ritmo}) async {
  await abrirApp(
    tester,
    motor: motorDaMontagem(),
    preferencias: comRating(FaixaDeRating.de1400a1599),
    ritmo: ritmo ?? RitmoDaMontagem.semEspera,
  );
  await abrirALista(tester);
  await escolherAbertura(tester, 'e4 c6');
  await esperarPergunta(tester, '2. d4');
}

/// A frase da espera, ou nulo fora dela.
String? _espera(WidgetTester tester) {
  final frase = chave('montagem-espera').evaluate();
  if (frase.isEmpty) return null;
  return (frase.single.widget as Text).textSpan!.toPlainText();
}

/// O toque no tabuleiro, que na espera tem uma camada por cima.
Future<void> _pular(WidgetTester tester) =>
    tester.tapAt(tester.getCenter(chave('montagem-tabuleiro')));

void cenariosDoRitmo() {
  testWidgets('137-lance-guardado e 138-outra-linha', (tester) async {
    // CT-187 e CT-188.
    await _aCaroKann(tester, ritmo: _ateOToque);
    await guardarLance(tester, 'd7d5');
    expect(_espera(tester), '2… d5 guardado.');
    await capturar(tester, '137-lance-guardado');

    // O toque no tabuleiro pula; a 1ª sugestão, até a próxima ser de outra
    // linha.
    for (var i = 0; i < 30; i++) {
      await _pular(tester);
      await tester.pump();
      if (_espera(tester) == 'Agora, outra linha.') break;
      await ate(
        tester,
        'a próxima pergunta',
        () => chave('montagem-pergunta').evaluate().isNotEmpty,
      );
      await tocarNoPrimeiroMais(tester, comEspera: true);
    }
    expect(_espera(tester), 'Agora, outra linha.');
    await capturar(tester, '138-outra-linha');
    await _pular(tester);
    await ate(
      tester,
      'a pergunta da outra linha',
      () => chave('montagem-pergunta').evaluate().isNotEmpty,
    );
    await tocar(tester, 'montagem-sair');
  });

  testWidgets('139-nao-estava-a-vista', (tester) async {
    // CT-189.
    await _aCaroKann(tester);
    expect(chave('sugestao-e7e6'), findsNothing);
    await jogar(
      tester,
      'e7',
      'e6',
      tabuleiro: 'montagem-tabuleiro',
      pretasEmbaixo: true,
    );
    await esperar(tester, chave('montagem-nao-a-vista'));
    expect(find.text('Também é bom'), findsOneWidget);
    expect(find.text('Guardar 2… e6'), findsOneWidget);
    await capturar(tester, '139-nao-estava-a-vista');
    await tocar(tester, 'escolher-outro');
    await esperarPergunta(tester, '2. d4');
    await tocar(tester, 'montagem-sair');
  });

  testWidgets('140-tema e 141-tema-escuro', (tester) async {
    // CT-193, com as preferências em memória; o arquivo: preferencias_test.
    final preferencias = Preferencias.emMemoria();
    await abrirApp(tester, preferencias: preferencias);
    await tocar(tester, 'aba-configuracoes');
    Brightness brilho() => Theme.of(tester.element(chave('tema'))).brightness;
    expect(brilho(), Brightness.light);
    expect(find.text('Aparência'), findsOneWidget);
    await capturar(tester, '140-tema');
    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();
    expect(brilho(), Brightness.dark);
    expect(preferencias.tema, TemaDoApp.escuro);
    await capturar(tester, '141-tema-escuro');
  });
}
