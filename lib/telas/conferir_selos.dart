import 'package:material_ui/material_ui.dart';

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

/// "−0.1 → +0.7", com os números das caixas (R09d), "leva mate" ou "perde o
/// mate".
String textoDaPerda(AppLocalizations textos, PerdaNaTela perda) {
  final (:tipo, :antes, :depois) = perda;
  return switch (tipo) {
    TipoDaPerda.avaliacao => textos.antesEDepois(antes.texto, depois.texto),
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

/// "Imprecisão · −0.1 → +0.7", com as cores da gravidade (E06, R09b).
class SeloDaPerda extends StatelessWidget {
  const SeloDaPerda(this.gravidade, this.perda, {super.key});

  final Gravidade gravidade;
  final PerdaNaTela perda;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return SeloDeTexto(
      textos.gravidadeEPerda(
        nomeDaGravidade(textos, gravidade),
        textoDaPerda(textos, perda),
      ),
      cores: coresDaGravidade(context, gravidade),
    );
  }
}

const letraDoSelo = TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600);
const respiroDoSelo = EdgeInsets.symmetric(horizontal: 10, vertical: 4);

/// O desenho do [SeloDaPerda], com outro texto e outras cores (T22).
class SeloDeTexto extends StatelessWidget {
  const SeloDeTexto(this.texto, {super.key, required this.cores});

  final String texto;
  final ({Color texto, Color fundo}) cores;

  @override
  Widget build(BuildContext context) => Container(
    padding: respiroDoSelo,
    decoration: BoxDecoration(
      color: cores.fundo,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
    ),
    child: Text(texto, style: letraDoSelo.copyWith(color: cores.texto)),
  );
}

/// Um lance do tabuleiro: a caixa da avaliação, se há, um traço da cor da seta e
/// o que vem à direita.
class LinhaComTraco extends StatelessWidget {
  const LinhaComTraco({
    super.key,
    this.caixa,
    required this.cor,
    required this.child,
  });

  final Widget? caixa;
  final Color cor;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
    child: Row(
      children: [
        if (caixa case final caixa?) ...[caixa, const SizedBox(width: 10)],
        Container(width: 4, height: 36, color: cor.withValues(alpha: 1)),
        const SizedBox(width: 10),
        Expanded(child: child),
      ],
    ),
  );
}

TextStyle letraPequena(BuildContext context) => TextStyle(
  fontSize: 12.5,
  color: Theme.of(context).colorScheme.onSurfaceVariant,
);

TextStyle letraDoLance(BuildContext context) => TextStyle(
  fontSize: 14.5,
  fontWeight: FontWeight.w600,
  color: Theme.of(context).colorScheme.onSurface,
);
