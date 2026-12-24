import '../dominio/datas_do_treino.dart';
import '../l10n/app_localizations.dart';

/// "último hoje", "último ontem", "último em 16/12" (T13).
String ultimoTreino(AppLocalizations textos, DateTime quando, DateTime agora) {
  final (:dia, :data, hora: _) = diaDoTreino(quando, agora);
  return switch (dia) {
    DiaDoTreino.hoje => textos.ultimoHoje,
    DiaDoTreino.ontem => textos.ultimoOntem,
    DiaDoTreino.data => textos.ultimoEm(data),
  };
}

/// "Hoje, 14:32", "Ontem, 21:10", "21/12, 13:05"; [noMeio] da frase, com
/// minúscula.
String dataDoTreino(
  AppLocalizations textos,
  DateTime quando,
  DateTime agora, {
  bool noMeio = false,
}) {
  final (:dia, :data, :hora) = diaDoTreino(quando, agora);
  return switch (dia) {
    DiaDoTreino.hoje =>
      noMeio ? textos.hojeAsNoMeio(hora) : textos.hojeAs(hora),
    DiaDoTreino.ontem =>
      noMeio ? textos.ontemAsNoMeio(hora) : textos.ontemAs(hora),
    DiaDoTreino.data => textos.dataAs(data, hora),
  };
}
