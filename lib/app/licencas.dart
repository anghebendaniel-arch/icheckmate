import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';

bool _registradas = false;

/// Põe na tela de licenças o que não vem de pacote: a base de aberturas do
/// Lichess (CC0; origem em assets/aberturas/ORIGEM.md). Chamada pelo main()
/// e pelos cenários do emulador (o flutter drive não chama o main); só
/// registra na 1ª vez.
void registrarLicencas() {
  if (_registradas) return;
  _registradas = true;
  final textos = lookupAppLocalizations(const Locale('pt'));
  LicenseRegistry.addLicense(
    () => Stream.value(
      LicenseEntryWithLineBreaks([
        textos.baseDeAberturasNome,
      ], textos.baseDeAberturasLicenca),
    ),
  );
}
