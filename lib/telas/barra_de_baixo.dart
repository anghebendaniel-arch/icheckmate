import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'medida_do_texto.dart';

/// As abas, na ordem da barra (R14c): Aprender, Treinar, que é Meus treinos,
/// Analisar, Tabuleiro e Ajustar, que é Configurações.
enum AbaDoApp { aprender, meusTreinos, analise, tabuleiroLivre, configuracoes }

/// A barra de baixo. Os rótulos crescem com a fonte até o limite do Material
/// (1,3): os de duas palavras quebram, com a barra mais alta, e nenhuma palavra
/// passa da largura do botão.
class BarraDeBaixo extends StatelessWidget {
  const BarraDeBaixo({
    super.key,
    required this.aba,
    required this.aoEscolher,
    this.porcentoDaAnalise,
  });

  final AbaDoApp aba;
  final ValueChanged<AbaDoApp> aoEscolher;

  /// O sinal no botão Analisar (TEC-10); nulo, sem ele.
  final int? porcentoDaAnalise;

  static const _maiorEscala = 1.3; // a do NavigationBar
  static const _altura = 80.0; // a do Material 3, com uma linha de rótulo

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final rotulos = [
      textos.aprender,
      textos.meusTreinos,
      textos.analise,
      textos.tabuleiro,
      textos.configuracoes,
    ];
    final estilo = Theme.of(context).textTheme.labelMedium!;
    final tela = MediaQuery.of(context);
    final largura =
        (tela.size.width - tela.padding.horizontal) / rotulos.length - 2;

    Widget comEscala(double escala, Widget Function(BuildContext) fazer) =>
        MediaQuery(
          data: tela.copyWith(textScaler: TextScaler.linear(escala)),
          child: Builder(builder: fazer),
        );

    // A escala em que a palavra mais comprida ainda cabe no botão.
    return comEscala(1, (context) {
      final maior = [
        for (final rotulo in rotulos)
          for (final palavra in rotulo.split(' '))
            medirTexto(context, TextSpan(text: palavra, style: estilo)).width,
      ].reduce(max);
      final pedida = tela.textScaler.scale(estilo.fontSize!) / estilo.fontSize!;
      final escala = [pedida, _maiorEscala, largura / maior].reduce(min);
      return comEscala(escala, (context) {
        double altura(String rotulo, {double largura = double.infinity}) =>
            medirTexto(
              context,
              TextSpan(text: rotulo, style: estilo),
              largura: largura,
            ).height;
        final aMais = [
          for (final rotulo in rotulos)
            altura(rotulo, largura: largura) - altura(rotulo),
        ].reduce(max);
        return NavigationBar(
          height: _altura + aMais,
          selectedIndex: aba.index,
          onDestinationSelected: (i) => aoEscolher(AbaDoApp.values[i]),
          destinations: [
            for (final (destino, chave, icone, marcado) in _botoes)
              // O rótulo de duas linhas fica centrado.
              DefaultTextStyle.merge(
                textAlign: TextAlign.center,
                child: _comSinal(
                  context,
                  destino,
                  (enfeitar) => NavigationDestination(
                    key: Key(chave),
                    icon: enfeitar(Icon(icone)),
                    selectedIcon: enfeitar(Icon(marcado)),
                    label: rotulos[destino.index],
                  ),
                ),
              ),
          ],
        );
      });
    });
  }

  /// Põe a etiqueta no ícone de Analisar. O leitor de tela lê o rótulo antes da
  /// porcentagem: por isso a frase inteira vem daqui.
  Widget _comSinal(
    BuildContext context,
    AbaDoApp destino,
    Widget Function(Widget Function(Widget icone) enfeitar) fazer,
  ) {
    final porcento = porcentoDaAnalise;
    if (destino != AbaDoApp.analise || porcento == null) {
      return Semantics(child: fazer((icone) => icone));
    }
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final qual = MaterialLocalizations.of(context)
        .tabLabel(tabIndex: destino.index + 1, tabCount: _botoes.length);
    return Semantics(
      excludeSemantics: true,
      button: true,
      label: '${textos.analiseComSinal(textos.analise, porcento)}\n$qual',
      onTap: () => aoEscolher(destino),
      child: fazer(
        (icone) => Badge(
          backgroundColor: cores.primary,
          textColor: cores.onPrimary,
          label: Text(
            textos.porcento(porcento),
            key: const Key('sinal-da-analise'),
          ),
          child: icone,
        ),
      ),
    );
  }

  static const _botoes = [
    (AbaDoApp.aprender, 'aba-aprender', Icons.school_outlined, Icons.school),
    (
      AbaDoApp.meusTreinos,
      'aba-meus-treinos',
      Icons.menu_book_outlined,
      Icons.menu_book,
    ),
    (AbaDoApp.analise, 'aba-analise', Icons.query_stats, Icons.query_stats),
    (
      AbaDoApp.tabuleiroLivre,
      'aba-tabuleiro-livre',
      Icons.grid_on_outlined,
      Icons.grid_on,
    ),
    (
      AbaDoApp.configuracoes,
      'aba-configuracoes',
      Icons.settings_outlined,
      Icons.settings,
    ),
  ];
}
