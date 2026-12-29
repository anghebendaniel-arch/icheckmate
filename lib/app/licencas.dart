import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';

bool _registradas = false;

/// Põe na tela de licenças o que não vem de pacote: a base de aberturas do
/// Lichess (CC0; origem em assets/aberturas/ORIGEM.md), as peças cburnett
/// do ícone (GPLv2+; ferramentas/icone/pecas/ORIGEM.md), os textos dos
/// repertórios prontos (CC BY-SA 4.0; assets/repertorios/ORIGEM.md), a base de
/// lances (CC0, CC BY-SA 4.0 e GPL; assets/lances/ORIGEM.md) e o ícone das
/// notificações (Apache 2.0; C02b3). Chamada
/// pelo main() e pelos cenários do emulador (o flutter drive não chama o
/// main); só registra na 1ª vez.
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
  LicenseRegistry.addLicense(
    () => Stream.value(
      LicenseEntryWithLineBreaks([
        textos.pecasDoIconeNome,
      ], textos.pecasDoIconeLicenca),
    ),
  );
  LicenseRegistry.addLicense(
    () => Stream.value(
      LicenseEntryWithLineBreaks([textos.prontosNome], textos.prontosLicenca),
    ),
  );
  LicenseRegistry.addLicense(
    () => Stream.value(
      LicenseEntryWithLineBreaks([
        textos.baseDeLancesNome,
      ], textos.baseDeLancesLicenca),
    ),
  );
  LicenseRegistry.addLicense(
    () => Stream.value(
      LicenseEntryWithLineBreaks([
        textos.iconeDaNotificacaoNome,
      ], textos.iconeDaNotificacaoLicenca),
    ),
  );
}
