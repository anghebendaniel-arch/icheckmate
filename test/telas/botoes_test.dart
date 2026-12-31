// Os botões do app (R14c): fundo, contorno, sombra e negrito, acesos, apertados
// e apagados, nos dois temas.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/tema.dart';
import 'package:icheckmate/telas/relevo.dart';
import 'package:icheckmate/telas/relevo_do_botao.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/roboto.dart';

Material _material(WidgetTester tester, String chave) =>
    tester.widget<Material>(
      find
          .descendant(
            of: find.byKey(Key(chave)),
            matching: find.byType(Material),
          )
          .first,
    );

List<BoxShadow> _sombras(WidgetTester tester, String chave) =>
    switch (_material(tester, chave).shape) {
      FormaComSombra(:final sombras) => sombras,
      _ => const [],
    };

void main() {
  for (final brilho in Brightness.values) {
    final claro = brilho == Brightness.light;
    testWidgets('fundo, sombra e negrito, ${brilho.name}', (tester) async {
      await carregarRoboto(tester);
      final tema = temaDoApp(brilho);
      Widget par(String nome, Widget Function(Key, VoidCallback?) botao) =>
          Column(
            children: [
              botao(Key(nome), () {}),
              botao(Key('$nome-apagado'), null),
            ],
          );
      await tester.pumpWidget(
        MaterialApp(
          theme: tema,
          home: Scaffold(
            body: Column(
              children: [
                par(
                  'contorno',
                  (k, f) => OutlinedButton(
                    key: k,
                    onPressed: f,
                    child: const Text('Voltar'),
                  ),
                ),
                par(
                  'cheio',
                  (k, f) => FilledButton(
                    key: k,
                    onPressed: f,
                    child: const Text('Começar'),
                  ),
                ),
                par(
                  'tonal',
                  (k, f) => FilledButton.tonal(
                    key: k,
                    onPressed: f,
                    child: const Text('Seguir'),
                  ),
                ),
                par(
                  'texto',
                  (k, f) => TextButton(
                    key: k,
                    onPressed: f,
                    child: const Text('Agora não'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      final aceso = _material(tester, 'contorno');
      expect(aceso.color, Color(claro ? 0xFFF0E9FB : 0xFF2D2838));
      expect(
        (aceso.shape! as OutlinedBorder).side,
        BorderSide(color: Color(claro ? 0xFFCDBFE8 : 0xFF5A4F72)),
      );
      final apagado = _material(tester, 'contorno-apagado');
      expect(apagado.color, Color(claro ? 0xFFF6F1FA : 0xFF1D1B20));
      expect(
        (apagado.shape! as OutlinedBorder).side,
        BorderSide(color: Color(claro ? 0xFFE6DFEE : 0xFF35313B)),
      );
      expect(aceso.textStyle!.color, tema.colorScheme.primary);

      for (final botao in ['contorno', 'cheio', 'tonal', 'texto']) {
        for (final chave in [botao, '$botao-apagado']) {
          final letra = _material(tester, chave).textStyle!;
          expect(letra.fontWeight, FontWeight.w700, reason: chave);
          expect(letra.fontSize, 14, reason: chave);
          // A altura não mudou.
          expect(tester.getSize(find.byKey(Key(chave))).height, 48);
        }
        final esperadas = botao == 'texto'
            ? const <BoxShadow>[]
            : sombrasDoCartao(brilho);
        expect(_sombras(tester, botao), esperadas, reason: botao);
        expect(_sombras(tester, '$botao-apagado'), isEmpty, reason: botao);
      }

      final dedo = await tester.press(find.byKey(const Key('cheio')));
      await tester.pumpAndSettle();
      expect(_sombras(tester, 'cheio'), [sombrasDoCartao(brilho).first]);
      await dedo.up();
      await tester.pumpAndSettle();
      expect(_sombras(tester, 'cheio'), sombrasDoCartao(brilho));
    });
  }
}
