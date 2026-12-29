// As três linhas do alto de "Minhas partidas" e da "Análise completa" (C02b5):
// quantas partidas, quantas de cada site e de quando.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/partidas_alto.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/partidas_online_de_teste.dart';
import '../apoio/treino_no_app.dart' show texto;

const _lichess = SiteDePartidas.lichess;

List<PartidaOnline> _de(int doChessCom, int doLichess, {DateTime? ate}) {
  final data = ate ?? DateTime.utc(2026, 12, 27, 12);
  return [
    ...variasPartidas(doChessCom, data: data),
    ...variasPartidas(doLichess, data: data, site: _lichess),
  ]..sort((a, b) => b.data.compareTo(a.data));
}

Future<List<String>> _linhas(
  WidgetTester tester,
  List<PartidaOnline> partidas, {
  String? analisadas,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: AltoDasPartidas(
        chave: 'alto',
        partidas: partidas,
        agora: DateTime(2026, 12, 29),
        analisadas: analisadas,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return texto(tester, 'alto').split('\n');
}

void main() {
  testWidgets('300, menos de 300 e uma; dois sites e um só', (tester) async {
    // 210 horas são 8 dias e 18 horas.
    expect(await _linhas(tester, _de(210, 90)), [
      'Suas 300 partidas mais recentes',
      '210 do Chess.com · 90 do Lichess',
      '18/12 a 27/12',
    ]);
    expect((await _linhas(tester, _de(0, 300))).take(2), [
      'Suas 300 partidas mais recentes',
      'Todas do Lichess',
    ]);
    expect((await _linhas(tester, _de(179, 1))).take(2), [
      'Suas 180 partidas',
      '179 do Chess.com · 1 do Lichess',
    ]);
    expect(await _linhas(tester, _de(1, 0)), [
      'Sua única partida',
      'Todas do Chess.com',
      '27/12 a 27/12',
    ]);
  });

  testWidgets('analisadas; de outro ano, com o ano', (tester) async {
    expect(
      (await _linhas(tester, _de(20, 20), analisadas: 'hoje, 10:40')).last,
      '26/12 a 27/12 · analisadas hoje, 10:40',
    );
    expect(
      (await _linhas(
        tester,
        _de(2, 0, ate: DateTime.utc(2025, 12, 27, 12)),
      )).last,
      '27/12/25 a 27/12/25',
    );
  });
}
