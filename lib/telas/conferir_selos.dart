import 'package:material_ui/material_ui.dart';

import '../dominio/lances_conferidos.dart';
import '../dominio/regua_da_perda.dart';
import '../l10n/app_localizations.dart';

/// As cores de uma gravidade: não há papel no ColorScheme.
({Color texto, Color fundo}) coresDaGravidade(
  BuildContext context,
  Gravidade gravidade,
) {
  final escuro = Theme.of(context).brightness == Brightness.dark;
  return switch (gravidade) {
    Gravidade.erroGrave =>
      escuro
          ? (texto: const Color(0xFFF2B8B5), fundo: const Color(0xFF601410))
          : (texto: const Color(0xFFB3261E), fundo: const Color(0xFFF9DEDC)),
    Gravidade.erro =>
      escuro
          ? (texto: const Color(0xFFFFB68F), fundo: const Color(0xFF5C2600))
          : (texto: const Color(0xFF9C3F00), fundo: const Color(0xFFFFDCC8)),
    Gravidade.imprecisao =>
      escuro
          ? (texto: const Color(0xFFE9C349), fundo: const Color(0xFF423100))
          : (texto: const Color(0xFF7A5C00), fundo: const Color(0xFFFBE7A8)),
  };
}

String nomeDaGravidade(AppLocalizations textos, Gravidade gravidade) =>
    switch (gravidade) {
      Gravidade.erroGrave => textos.erroGrave,
      Gravidade.erro => textos.erroDoLance,
      Gravidade.imprecisao => textos.imprecisao,
    };

/// "perde 1.5", "leva mate" ou "perde o mate".
String textoDaPerda(AppLocalizations textos, LanceQuePerde item) {
  final (:tipo, :peoes) = item.naTela;
  return switch (tipo) {
    TipoDaPerda.peoes => textos.perdePeoes(peoes),
    TipoDaPerda.levaMate => textos.levaMate,
    TipoDaPerda.perdeOMate => textos.perdeOMate,
  };
}

/// O selo redondo "??", "?" ou "?!"; sem [gravidade], o de um lance mantido.
class SeloDaGravidade extends StatelessWidget {
  const SeloDaGravidade(this.gravidade, {super.key});

  final Gravidade? gravidade;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final esquema = Theme.of(context).colorScheme;
    final gravidade = this.gravidade;
    final cores = gravidade == null
        ? null
        : coresDaGravidade(context, gravidade);
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: cores?.fundo ?? esquema.surfaceContainerHigh,
      ),
      child: gravidade == null
          ? Icon(Icons.check, size: 18, color: esquema.onSurfaceVariant)
          : Text(
              switch (gravidade) {
                Gravidade.erroGrave => textos.seloDoErroGrave,
                Gravidade.erro => textos.seloDoErro,
                Gravidade.imprecisao => textos.seloDaImprecisao,
              },
              semanticsLabel: nomeDaGravidade(textos, gravidade),
              // O círculo não cresce com a fonte do sistema.
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontSize: 14,
                height: 1,
                fontWeight: FontWeight.w700,
                color: cores!.texto,
              ),
            ),
    );
  }
}
