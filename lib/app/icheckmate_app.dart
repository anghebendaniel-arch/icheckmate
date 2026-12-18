import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../l10n/app_localizations.dart';
import '../telas/tela_inicial.dart';

/// O app: tema padrão do Material 3 (claro e escuro conforme o sistema) e
/// textos em português.
class ICheckmateApp extends StatelessWidget {
  const ICheckmateApp({super.key, required this.carregarAberturas});

  /// Carrega a base de aberturas; no app, a dos assets
  /// ([carregarAberturasDosAssets]).
  final Future<BaseDeAberturas> Function() carregarAberturas;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).tituloDoApp,
      theme: ThemeData(brightness: Brightness.light),
      darkTheme: ThemeData(brightness: Brightness.dark),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: TelaInicial(carregarAberturas: carregarAberturas),
    );
  }
}
