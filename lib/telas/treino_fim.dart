import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dominio/rodada_do_treino.dart';
import '../l10n/app_localizations.dart';
import 'icone_do_treino.dart';

/// O fim do treino, completo ou em pausa: a porcentagem, os 4 contadores e o
/// que dá para fazer. [paraRever]: quantos lances há para repetir.
class CorpoDoFim extends StatelessWidget {
  const CorpoDoFim({
    super.key,
    required this.numeros,
    required this.paraRever,
    required this.aoContinuar,
    required this.aoVerLista,
    required this.aoRepetir,
    required this.aoConcluir,
  });

  final NumerosDoFim numeros;
  final int paraRever;
  final VoidCallback aoContinuar;
  final VoidCallback aoVerLista;
  final VoidCallback aoRepetir;
  final VoidCallback aoConcluir;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final repete = paraRever > 0;
    final opcoes = [
      if (numeros.interrompido && repete)
        _Opcao(
          key: const Key('fim-continuar'),
          icone: IconeDoTreino.continuar,
          nome: textos.continuar,
          embaixo: textos.faltamLancesParaContinuar(numeros.faltam),
          aoTocar: aoContinuar,
        ),
      if (repete)
        _Opcao(
          key: const Key('fim-lista'),
          icone: IconeDoTreino.lista,
          nome: textos.verLancesParaRever(paraRever),
          embaixo: textos.umToqueAbreNoEstudo,
          aoTocar: aoVerLista,
        ),
    ];
    return SafeArea(
      top: false,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              children: [
                _cabecalho(textos, cores),
                const SizedBox(height: 18),
                _Quadros(numeros: numeros),
                const SizedBox(height: 10),
                for (final (i, opcao) in opcoes.indexed) ...[
                  if (i > 0) Divider(height: 1, color: cores.outlineVariant),
                  opcao,
                ],
              ],
            ),
          ),
          BotoesDeBaixo(
            children: [
              if (repete || numeros.interrompido)
                TextButton(
                  key: const Key('fim-concluir'),
                  onPressed: aoConcluir,
                  child: Text(textos.concluir),
                ),
              if (repete)
                FilledButton(
                  key: const Key('fim-repetir'),
                  onPressed: aoRepetir,
                  child: Text(textos.repetirOsLances(paraRever)),
                )
              else if (numeros.interrompido)
                FilledButton(
                  key: const Key('fim-continuar'),
                  onPressed: aoContinuar,
                  child: Text(textos.continuar),
                )
              else
                FilledButton(
                  key: const Key('fim-concluir'),
                  onPressed: aoConcluir,
                  child: Text(textos.concluir),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cabecalho(AppLocalizations textos, ColorScheme cores) => Row(
    children: [
      _Anel(porcentagem: numeros.porcentagem),
      const SizedBox(width: 18),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              switch (numeros.titulo) {
                TituloDoFim.perfeito => textos.fimPerfeito,
                TituloDoFim.muitoBom => textos.fimMuitoBom,
                TituloDoFim.bomTreino => textos.fimBomTreino,
                TituloDoFim.continueTreinando => textos.fimContinueTreinando,
                TituloDoFim.emPausa => textos.fimEmPausa,
              },
              key: const Key('fim-titulo'),
              style: TextStyle(fontSize: 24, color: cores.onSurface),
            ),
            const SizedBox(height: 2),
            Text(
              numeros.interrompido
                  ? textos.parouEm(numeros.respondidos, numeros.total)
                  : textos.linhasELances(
                      textos.contagemDeLinhas(numeros.linhas),
                      textos.contagemDeLancesSeus(numeros.total),
                    ),
              key: const Key('fim-resumo'),
              style: TextStyle(fontSize: 14, color: cores.onSurfaceVariant),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Os botões fixos do fim e da lista, à direita.
class BotoesDeBaixo extends StatelessWidget {
  const BotoesDeBaixo({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
    child: SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: children,
      ),
    ),
  );
}

/// 92 dp, com a porcentagem no meio.
class _Anel extends StatelessWidget {
  const _Anel({required this.porcentagem});

  final int porcentagem;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _TracoDoAnel(
        porcentagem / 100,
        fundo: cores.secondaryContainer,
        cor: cores.primary,
      ),
      child: SizedBox.square(
        dimension: 92,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              AppLocalizations.of(context).porcentagem(porcentagem),
              key: const Key('fim-porcentagem'),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: cores.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TracoDoAnel extends CustomPainter {
  const _TracoDoAnel(this.parte, {required this.fundo, required this.cor});

  final double parte;
  final Color fundo;
  final Color cor;

  static const _largura = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _largura
      ..strokeCap = StrokeCap.round;
    final area = (Offset.zero & size).deflate(_largura / 2);
    canvas.drawArc(area, 0, 2 * math.pi, false, pincel..color = fundo);
    if (parte > 0) {
      canvas.drawArc(
        area,
        -math.pi / 2,
        2 * math.pi * parte,
        false,
        pincel..color = cor,
      );
    }
  }

  @override
  bool shouldRepaint(_TracoDoAnel anterior) =>
      anterior.parte != parte || anterior.fundo != fundo || anterior.cor != cor;
}

/// Certos, errados, com dica e viu a resposta, lado a lado.
class _Quadros extends StatelessWidget {
  const _Quadros({required this.numeros});

  final NumerosDoFim numeros;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final quadros = [
      (
        IconeDoTreino.certo,
        numeros.certos,
        textos.legendaCertos(numeros.certos),
        corDeCertos(context),
      ),
      (
        IconeDoTreino.errado,
        numeros.errados,
        textos.legendaErrados(numeros.errados),
        corDeErrados(context),
      ),
      (
        IconeDoTreino.dica,
        numeros.comDica,
        textos.comDica,
        corDeComDica(context),
      ),
      (
        IconeDoTreino.resposta,
        numeros.viuAResposta,
        textos.legendaViuAResposta,
        corDeViuAResposta(context),
      ),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (icone, n, legenda, cor)) in quadros.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: _quadro(context, icone, n, legenda, cor)),
          ],
        ],
      ),
    );
  }

  Widget _quadro(
    BuildContext context,
    IconeDoTreino icone,
    int n,
    String legenda,
    Color cor,
  ) {
    final cores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      decoration: BoxDecoration(
        color: cores.surfaceContainer,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Column(
        children: [
          icone.comLado(34),
          Text(
            n.toString(),
            key: Key('fim-${icone.name}'),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: cor,
            ),
          ),
          Text(
            legenda,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: cores.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _Opcao extends StatelessWidget {
  const _Opcao({
    super.key,
    required this.icone,
    required this.nome,
    required this.embaixo,
    required this.aoTocar,
  });

  final IconeDoTreino icone;
  final String nome;
  final String embaixo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return InkWell(
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            icone.comLado(40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nome,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: cores.onSurface,
                    ),
                  ),
                  Text(
                    embaixo,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: cores.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: cores.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
