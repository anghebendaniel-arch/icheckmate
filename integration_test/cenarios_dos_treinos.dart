// Cenários da T06 (com T13, T17 e T18): o cartão com os números, "Treinos
// anteriores", o treino antigo e o fim com os dias seguidos e o gráfico
// (capturas 55 a 59). Chamados pelo main() de cenarios_test.dart.
// Os repertórios e os 2 treinos entram no banco ANTES de abrir o app: com ele
// aberto, os cartões não releriam os treinos. Nada é digitado.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:material_ui/material_ui.dart';

import '../test/apoio/treinos_de_teste.dart';
import 'apoio_dos_cenarios.dart';

/// Às [hora]:[minuto] de [dias] dias atrás, pelo calendário.
DateTime _ha(int dias, int hora, int minuto) {
  final hoje = DateTime.now();
  return DateTime(hoje.year, hoje.month, hoje.day - dias, hora, minuto);
}

/// Abre o app com o Caro-Kann treinado 2 vezes e o Índia do Rei sem treino;
/// devolve os ids dos dois.
Future<(int, int)> _abrirComTreinos(WidgetTester tester) async {
  final banco = BancoDoApp(NativeDatabase.memory());
  final app = repositoriosDe(banco);
  final caro = await criarCaroKann(app);
  final india = await criarComArvore(
    app,
    'Índia do Rei',
    '',
    CorDoRepertorio.pretas,
    ['d4 Nf6 c4 g6'],
  );
  final arvore = await app.arvores.observarArvore(caro).first;
  final anteontem = _ha(2, 22, 40);
  await gravarTreino(
    RepositorioDeTreinos(banco, agora: () => anteontem),
    caro,
    arvore,
    'c6 d5 dxe4 Nf6 exf6 Bd6 gxf6 Bf5',
    errados: {'Nf6': 'Bf5', 'Bd6': 'Be7'},
    comDica: {'exf6'},
  );
  final ontem = _ha(1, 21, 10);
  await gravarTreino(
    RepositorioDeTreinos(banco, agora: () => ontem),
    caro,
    arvore,
    'exf6 Bd6 gxf6 Bf5',
    errados: {'Bd6': 'Be7'},
    comeco: linhaAte(arvore, 'Nxf6+'),
  );
  await abrirApp(tester, banco: banco);
  await esperar(tester, chave('cartao-certos-$caro'));
  return (caro, india);
}

/// Os textos da linha do treino [id] em "Treinos anteriores".
void _conferirLinha(WidgetTester tester, int id, List<String> textos) {
  final linha = textoDe(tester, 'treino-antigo-$id');
  for (final texto in textos) {
    expect(linha, contains(texto));
  }
}

void cenariosDosTreinos() {
  testWidgets('55-cartao-com-treinos a 58-treino-antigo', (tester) async {
    // CT-077, CT-078 e CT-079.
    final (caro, india) = await _abrirComTreinos(tester);
    expect(textoDe(tester, 'cartao-treinos-$caro'), '2 treinos · último ontem');
    expect(textoDe(tester, 'cartao-certos-$caro'), '6 certos · 2 a rever');
    expect(find.text('Ainda não treinado'), findsOneWidget);
    expect(textoDe(tester, 'cartao-revisao-$caro'), '6 na revisão do dia');
    expect(find.text('6 lances em 1 repertório'), findsOneWidget);
    await capturarComIcones(tester, '55-cartao-com-treinos');

    await tocar(tester, 'menu-$caro');
    await esperar(tester, chave('treinos-$caro'));
    await capturar(tester, '56-menu-treinos-anteriores');
    await tocar(tester, 'treinos-$caro');
    await esperar(tester, chave('treino-antigo-1'));
    _conferirLinha(tester, 2, [
      '75%',
      'Ontem, 21:10',
      'Desde 5. Nxf6+',
      '4 lances',
      '1 a rever',
    ]);
    _conferirLinha(tester, 1, [
      '62%',
      'Repertório inteiro',
      '8 lances',
      '3 a rever',
    ]);
    await capturar(tester, '57-treinos-anteriores');

    await tocar(tester, 'treino-antigo-1');
    await esperar(tester, find.text('Repetir os 3'));
    expect(textoDe(tester, 'fim-titulo'), 'Bom treino!');
    expect(textoDe(tester, 'fim-certo'), '5');
    expect(textoDe(tester, 'fim-errado'), '2');
    expect(textoDe(tester, 'fim-dica'), '1');
    expect(textoDe(tester, 'fim-data'), endsWith(', 22:40'));
    // O ramo mais fraco (T19) vem da base de aberturas.
    await esperar(tester, find.text('Tartakower Variation · 2 para rever'));
    await capturarComIcones(tester, '58-treino-antigo');

    await tocar(tester, 'treino-antigo-voltar');
    await esperar(tester, chave('treinos-voltar'));
    await tocar(tester, 'treinos-voltar');
    await esperar(tester, chave('menu-$india'));
    await tocar(tester, 'menu-$india');
    await esperar(tester, chave('treinos-$india'));
    expect(
      tester.widget<PopupMenuItem<Object?>>(chave('treinos-$india')).enabled,
      isFalse,
    );
  });

  testWidgets('59-fim-com-grafico-escuro', (tester) async {
    // CT-080 e CT-081.
    temaEscuro(tester);
    final (caro, _) = await _abrirComTreinos(tester);
    await tester.tap(find.text('Caro-Kann'));
    await esperar(tester, find.text('1. e4')); // a árvore chegou
    await irAoNxf6(tester);
    await treinar(tester, 'treinar-daqui');
    await aparecer(tester, 'As brancas jogaram 5. Nxf6+.');
    await jogarNoTreino(tester, 'e7f6', 'Seguir');
    await tocar(tester, 'treino-seguir');
    await aparecer(tester, 'As brancas jogaram 6. c3.');
    await jogarNoTreino(tester, 'f8d6', 'Linha completa.');
    await tocar(tester, 'treino-seguir');
    await aparecer(tester, 'As brancas jogaram 5. Nxf6+.');
    await jogarNoTreino(tester, 'g7f6', 'As brancas jogaram 6. Nf3.');
    await jogarNoTreino(tester, 'c8f5', 'Perfeito!');
    await esperar(tester, find.text('3 dias seguidos'));
    await esperar(tester, chave('barra-3'));
    await capturarComIcones(tester, '59-fim-com-grafico-escuro');

    await tocar(tester, 'barra-1');
    await esperar(tester, find.text('62%'));
    await tocar(tester, 'treino-antigo-voltar');
    await esperar(tester, find.text('Perfeito!'));
    await tocar(tester, 'fim-concluir');
    await esperar(tester, chave('treinar'));
    await esperarSumir(tester, chave('fim-concluir'));
    await tester.tap(find.byType(BackButton));
    await esperar(tester, find.text('3 treinos · último hoje'));
    expect(textoDe(tester, 'cartao-certos-$caro'), '7 certos · 1 a rever');
  });
}
