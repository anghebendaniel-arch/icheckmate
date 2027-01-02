import 'package:material_ui/material_ui.dart';

import '../dominio/saida_do_motor.dart';
import '../l10n/app_localizations.dart';
import 'motor_bloco.dart';

/// Por que um lance é sugerido: as cores são iguais nos dois temas.
enum IconeDaSugestao {
  teoria(Icons.menu_book, Color(0xFFFBE3CF), Color(0xFF8A4B12)),
  maisJogado(Icons.group, Color(0xFFD7EFD8), Color(0xFF1B5E20)),
  maquina(Icons.memory, Color(0xFFD6E6FA), Color(0xFF0D47A1));

  const IconeDaSugestao(this.icone, this.fundo, this.cor);

  final IconData icone;
  final Color fundo;
  final Color cor;

  String nome(AppLocalizations textos) => switch (this) {
    teoria => textos.legendaTeoria,
    maisJogado => textos.legendaMaisJogado,
    maquina => textos.legendaMaquina,
  };
}

/// Um texto na cor da etiqueta Teoria (R17): a dela some no tema escuro.
Color corDeTeoria(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light
    ? IconeDaSugestao.teoria.cor
    : const Color(0xFFFFB866);

const _estilo = TextStyle(
  fontSize: 11,
  height: 1.2,
  letterSpacing: 0,
  fontWeight: FontWeight.w700,
);

/// Ícone e palavra juntos (R09c). [apagada]: a da máquina, enquanto o melhor
/// lance dela não se sabe.
class EtiquetaDaSugestao extends StatelessWidget {
  const EtiquetaDaSugestao(this.tipo, {super.key, this.apagada = false});

  final IconeDaSugestao tipo;
  final bool apagada;

  static const double altura = 17;

  /// Quanto ela ocupa, com a letra de [context].
  static double largura(BuildContext context, IconeDaSugestao tipo) {
    final texto = TextPainter(
      text: TextSpan(
        text: tipo.nome(AppLocalizations.of(context)),
        style: DefaultTextStyle.of(context).style.merge(_estilo),
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final largura = texto.width;
    texto.dispose();
    return largura + comAFonte(context, 13) + 13;
  }

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: apagada ? 0.45 : 1,
    child: Container(
      height: comAFonte(context, altura),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: tipo.fundo,
        borderRadius: const BorderRadius.all(Radius.circular(6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(tipo.icone, size: comAFonte(context, 13), color: tipo.cor),
          const SizedBox(width: 3),
          Text(
            tipo.nome(AppLocalizations.of(context)),
            maxLines: 1,
            style: _estilo.copyWith(color: tipo.cor),
          ),
        ],
      ),
    ),
  );
}

/// A avaliação de um lance, ou "…" enquanto ela não chega.
class CaixaDaAvaliacao extends StatelessWidget {
  const CaixaDaAvaliacao(this.avaliacao, {super.key});

  final Avaliacao? avaliacao;

  @override
  Widget build(BuildContext context) {
    if (avaliacao case final avaliacao?) return EtiquetaDaAvaliacao(avaliacao);
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return Container(
      constraints: BoxConstraints(minWidth: comAFonte(context, 42)),
      height: comAFonte(context, 20),
      decoration: BoxDecoration(
        color: cores.surfaceContainerHigh,
        borderRadius: const BorderRadius.all(Radius.circular(5)),
      ),
      // Ver [EtiquetaDaAvaliacao].
      child: Center(
        widthFactor: 1,
        child: Text(
          textos.avaliacaoPendente,
          semanticsLabel: textos.aindaConferindo,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.2,
            color: cores.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
