import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'cartao_de_repertorio.dart';
import 'montagem_controle.dart';
import 'montagem_legenda.dart';
import 'montagem_textos.dart';
import 'titulo_da_barra.dart';

/// A barra de cima: o X, o nome do repertório com "Montagem · etapa 1 · faltam
/// uns 11" ou, em Aprender, "Advance Variation · faltam uns 3" (R14) ou
/// "· relembrando" (R14b) embaixo, o "?" e a bolinha da cor (R09c).
AppBar barraDaMontagem(
  BuildContext context,
  ControleDaMontagem controle, {
  required VoidCallback aoSair,
  bool relembrando = false,
}) {
  final textos = AppLocalizations.of(context);
  final faltam = controle.faltam;
  return AppBar(
    toolbarHeight: 48,
    leading: IconButton(
      key: const Key('montagem-sair'),
      tooltip: textos.sairDaMontagem,
      onPressed: aoSair,
      icon: const Icon(Icons.close),
    ),
    titleSpacing: 0,
    title: TituloDaBarra(
      controle.comeco.nome,
      // No fim da etapa, a tela já diz qual é.
      embaixo: faltam == null || controle.fim != null
          ? null
          : switch (controle.presa) {
              null => textos.etapaEFaltam(faltam, controle.etapa.numero),
              final presa when relembrando => textos.relembrando(
                nomeDaVariante(textos, presa.variante),
              ),
              final presa => textos.varianteEFaltam(
                faltam,
                nomeDaVariante(textos, presa.variante),
              ),
            },
      chaveDeBaixo: const Key('montagem-etapa'),
    ),
    actions: [
      BotaoDaLegenda(deMestres: controle.deMestres),
      BolinhaDaCor(cor: controle.comeco.cor),
      const SizedBox(width: 16),
    ],
  );
}

/// Quanto da montagem já foi: os lances guardados nela sobre esses mais os que
/// faltam na etapa.
class AndamentoDaMontagem extends StatelessWidget {
  const AndamentoDaMontagem(this.controle, {super.key});

  final ControleDaMontagem controle;

  @override
  Widget build(BuildContext context) {
    final guardados = controle.guardados;
    final total = guardados + (controle.faltam ?? 0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 2),
      child: LinearProgressIndicator(
        key: const Key('montagem-barra'),
        minHeight: 4,
        value: total == 0 ? 0 : guardados / total,
      ),
    );
  }
}

/// "Voltar", "Pular este" e "Parar aqui".
class RodapeDaMontagem extends StatelessWidget {
  const RodapeDaMontagem({
    super.key,
    required this.controle,
    required this.aoParar,
  });

  final ControleDaMontagem controle;
  final VoidCallback aoParar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    // Na espera, só "Parar aqui" (R09d).
    final podeParar = !controle.ocupado && !controle.calculando;
    final livre = podeParar && controle.espera == null;
    return RodapeDeBotoes([
      BotaoDoRodape(
        'montagem-voltar',
        textos.voltarAPergunta,
        livre && controle.podeVoltar ? controle.voltar : null,
      ),
      BotaoDoRodape(
        'montagem-pular',
        textos.pularEste,
        livre ? controle.pular : null,
      ),
      BotaoDoRodape(
        'montagem-parar',
        textos.pararAqui,
        podeParar ? aoParar : null,
      ),
    ]);
  }
}

/// Um botão do rodapé: de contorno ou [cheio].
class BotaoDoRodape extends StatelessWidget {
  const BotaoDoRodape(
    this.chave,
    this.texto,
    this.aoTocar, {
    super.key,
    this.cheio = false,
  });

  final String chave;
  final String texto;
  final VoidCallback? aoTocar;
  final bool cheio;

  @override
  Widget build(BuildContext context) {
    const tamanho = Size(0, 36);
    const lados = EdgeInsets.symmetric(horizontal: 8);
    const alvo = MaterialTapTargetSize.shrinkWrap;
    final dentro = FittedBox(fit: BoxFit.scaleDown, child: Text(texto));
    return cheio
        ? FilledButton(
            key: Key(chave),
            style: FilledButton.styleFrom(
              minimumSize: tamanho,
              padding: lados,
              tapTargetSize: alvo,
            ),
            onPressed: aoTocar,
            child: dentro,
          )
        : OutlinedButton(
            key: Key(chave),
            style: OutlinedButton.styleFrom(
              minimumSize: tamanho,
              padding: lados,
              tapTargetSize: alvo,
            ),
            onPressed: aoTocar,
            child: dentro,
          );
  }
}

/// Os botões lado a lado, com a mesma altura na pergunta e nos avisos: o
/// tabuleiro não muda de tamanho.
class RodapeDeBotoes extends StatelessWidget {
  const RodapeDeBotoes(this.botoes, {super.key});

  final List<Widget> botoes;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
    child: Row(
      children: [
        for (final (i, botao) in botoes.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: botao),
        ],
      ],
    ),
  );
}
