// As etapas de uma sessão de variante (R14c): os ícones, as cores e a faixa
// embaixo do tabuleiro. O trilho: etapas_trilho.dart; o cartão:
// etapas_cartao.dart.
import 'package:material_ui/material_ui.dart';

import '../dominio/etapas_da_sessao.dart';
import '../l10n/app_localizations.dart';
import 'medida_do_texto.dart';

IconData iconeDaEtapa(EtapaDaSessao etapa) => switch (etapa) {
  EtapaDaSessao.relembrar => Icons.history,
  EtapaDaSessao.aprender => Icons.school,
  EtapaDaSessao.testar => Icons.psychology,
  EtapaDaSessao.corrigir => Icons.build,
};

/// As da faixa e do círculo do cartão. As de Aprender são as do "Lance novo.".
({Color fundo, Color texto}) coresDaEtapa(
  BuildContext context,
  EtapaDaSessao etapa,
) {
  final claro = Theme.of(context).brightness == Brightness.light;
  final (fundo, texto) = switch (etapa) {
    EtapaDaSessao.relembrar =>
      claro ? (0xFFE8DEF8, 0xFF21005D) : (0xFF4A4458, 0xFFE8DEF8),
    EtapaDaSessao.aprender =>
      claro ? (0xFFFFE3C2, 0xFF4A2B00) : (0xFF4A3520, 0xFFFFDDB5),
    EtapaDaSessao.testar =>
      claro ? (0xFFD6E6FA, 0xFF062B5C) : (0xFF1E3A5C, 0xFFD6E6FA),
    EtapaDaSessao.corrigir =>
      claro ? (0xFFFFDAD6, 0xFF5C1010) : (0xFF5C2320, 0xFFFFDAD6),
  };
  return (fundo: Color(fundo), texto: Color(texto));
}

/// "De memória. As brancas jogaram 3. e5. Qual é o seu lance?": o começo em
/// negrito e o resto.
class FaixaDaEtapa extends StatelessWidget {
  const FaixaDaEtapa(
    this.etapa, {
    super.key,
    required this.comeco,
    required this.resto,
    required this.chaveDoTexto,
  });

  final EtapaDaSessao etapa;
  final String comeco;
  final List<String> resto;
  final Key chaveDoTexto;

  static const _fora = EdgeInsets.symmetric(horizontal: 10);
  static const _dentro = EdgeInsets.fromLTRB(10, 8, 12, 8);
  static const _icone = 20.0;
  static const _entre = 8.0;

  static TextSpan _texto(String comeco, List<String> resto) => TextSpan(
    style: const TextStyle(fontSize: 13.6, height: 1.35),
    children: [
      TextSpan(
        text: comeco,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      for (final frase in resto) TextSpan(text: ' $frase'),
    ],
  );

  /// Quanto ela ocupa na [largura] da tela.
  static double altura(
    BuildContext context,
    double largura, {
    required String comeco,
    required List<String> resto,
  }) =>
      _dentro.vertical +
      medirTexto(
        context,
        _texto(comeco, resto),
        largura:
            (largura - _fora.horizontal - _dentro.horizontal - _icone - _entre)
                .clamp(0, double.infinity),
      ).height;

  @override
  Widget build(BuildContext context) {
    final cores = coresDaEtapa(context, etapa);
    return Padding(
      padding: _fora,
      child: DecoratedBox(
        key: Key('faixa-${etapa.name}'),
        decoration: BoxDecoration(
          color: cores.fundo,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
        ),
        child: Padding(
          padding: _dentro,
          child: Row(
            children: [
              Icon(iconeDaEtapa(etapa), size: _icone, color: cores.texto),
              const SizedBox(width: _entre),
              Expanded(
                child: Text.rich(
                  _texto(comeco, resto),
                  key: chaveDoTexto,
                  style: TextStyle(color: cores.texto),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String nomeDaEtapa(AppLocalizations textos, EtapaDaSessao etapa) =>
    textos.nomeDaEtapa(etapa.name);
