import 'package:material_ui/material_ui.dart';

import '../dominio/treino_feito.dart';
import '../l10n/app_localizations.dart';
import 'efeito_do_resultado.dart';
import 'icone_do_treino.dart';
import 'treino_anel.dart';
import 'treino_quadros.dart';

/// O fim do treino, completo ou em pausa: a porcentagem, os 4 contadores e o
/// que dá para fazer. [paraRever]: quantos lances há para repetir.
class CorpoDoFim extends StatelessWidget {
  const CorpoDoFim({
    super.key,
    required this.numeros,
    required this.paraRever,
    required this.continuar,
    required this.ramo,
    required this.aoVerLista,
    required this.aoRepetir,
    required this.aoConcluir,
    this.marcados = 0,
    this.corrige = false,
    this.embaixoDoResumo = const [],
    this.voltas,
    this.proxima,
    this.grafico,
  });

  final NumerosDoFim numeros;
  final int paraRever;

  /// Numa sessão de variante (R14c), "Corrigir" no lugar de "Repetir".
  final bool corrige;

  /// Quantos deles a pessoa marcou com "Rever no fim" (T22).
  final int marcados;

  /// Quantos lances faltam no treino que "Continuar" segue, e se ele é o do
  /// repertório inteiro que acabou pelo tamanho (T16). Nulo: sem "Continuar",
  /// como no treino antigo (T18).
  final ({int faltam, bool doRepertorio, VoidCallback aoTocar})? continuar;

  /// O ramo mais fraco (T19); nulo: sem a opção.
  final ({String nome, int quantos, VoidCallback aoTocar})? ramo;
  final VoidCallback aoVerLista;
  final VoidCallback aoRepetir;
  final VoidCallback aoConcluir;

  /// Os dias seguidos, a data do treino antigo ou o aviso de que não gravou.
  final List<Widget> embaixoDoResumo;

  /// Quando os lances voltam, no fim da revisão, antes das opções (T07).
  final Widget? voltas;

  /// O próximo repertório da revisão (T07); nulo: sem a opção.
  final ({String nome, int lances, VoidCallback aoTocar})? proxima;

  /// O gráfico dos últimos treinos, depois das opções (T17).
  final Widget? grafico;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final repete = paraRever > 0;
    final continuar = this.continuar;
    final opcoes = [
      if (continuar != null && repete)
        _Opcao(
          key: const Key('fim-continuar'),
          icone: IconeDoTreino.continuar,
          nome: textos.continuar,
          embaixo: continuar.doRepertorio
              ? textos.faltamLancesDoRepertorio(continuar.faltam)
              : textos.faltamLancesParaContinuar(continuar.faltam),
          aoTocar: continuar.aoTocar,
        ),
      if (ramo case final ramo?)
        _Opcao(
          key: const Key('fim-ramo'),
          icone: IconeDoTreino.alvo,
          nome: textos.treinarORamoMaisFraco,
          embaixo: textos.ramoParaRever(ramo.nome, ramo.quantos),
          aoTocar: ramo.aoTocar,
        ),
      if (repete)
        _Opcao(
          key: const Key('fim-lista'),
          icone: IconeDoTreino.lista,
          nome: textos.verLancesParaRever(paraRever),
          embaixo: marcados > 0
              ? textos.marcadosPorVoce(marcados)
              : textos.umToqueAbreAPosicao,
          corDeBaixo: marcados > 0 ? corDeCertos(context) : null,
          aoTocar: aoVerLista,
        ),
      if (proxima case final proxima?)
        _Opcao(
          key: const Key('fim-proximo'),
          icone: IconeDoTreino.revisao,
          nome: textos.proximoRepertorio(proxima.nome),
          umaLinha: true,
          embaixo: textos.maisLancesNaRevisao(proxima.lances),
          aoTocar: proxima.aoTocar,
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
                _cabecalho(context, textos, cores),
                const SizedBox(height: 18),
                QuadrosDoFim(numeros: numeros),
                const SizedBox(height: 10),
                if (voltas case final voltas?) ...[
                  voltas,
                  const SizedBox(height: 10),
                ],
                for (final (i, opcao) in opcoes.indexed) ...[
                  if (i > 0) Divider(height: 1, color: cores.outlineVariant),
                  opcao,
                ],
                if (grafico case final grafico?) ...[
                  const SizedBox(height: 10),
                  grafico,
                ],
              ],
            ),
          ),
          BotoesDeBaixo(
            children: [
              if (repete || continuar != null)
                TextButton(
                  key: const Key('fim-concluir'),
                  onPressed: aoConcluir,
                  child: Text(textos.concluir),
                ),
              if (repete)
                FilledButton(
                  key: const Key('fim-repetir'),
                  onPressed: aoRepetir,
                  child: Text(repetirOuCorrigir(textos, paraRever, corrige)),
                )
              else if (continuar != null)
                FilledButton(
                  key: const Key('fim-continuar'),
                  onPressed: continuar.aoTocar,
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

  Widget _cabecalho(
    BuildContext context,
    AppLocalizations textos,
    ColorScheme cores,
  ) => Row(
    children: [
      ValueListenableBuilder(
        valueListenable: EfeitoDoResultado.anel(context),
        builder: (context, cheio, _) => AnelDoTreino(
          porcentagem: numeros.porcentagem,
          cheio: cheio,
          lado: 92,
          traco: 8,
          fonte: 22,
          chaveDoTexto: const Key('fim-porcentagem'),
        ),
      ),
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
                TituloDoFim.emPausa =>
                  continuar == null
                      ? textos.treinoInterrompido
                      : textos.fimEmPausa,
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
            for (final widget in embaixoDoResumo) ...[
              const SizedBox(height: 8),
              widget,
            ],
          ],
        ),
      ),
    ],
  );
}

/// "Repetir os N" ou, numa sessão de variante, "Corrigir os N lances" (R14c).
String repetirOuCorrigir(AppLocalizations textos, int quantos, bool corrige) =>
    corrige
    ? textos.corrigirOsLances(quantos)
    : textos.repetirOsLances(quantos);

/// Embaixo do resumo do fim: alguma resposta não foi gravada (T06).
class AvisoDeNaoGuardado extends StatelessWidget {
  const AvisoDeNaoGuardado({super.key});

  @override
  Widget build(BuildContext context) => Text(
    AppLocalizations.of(context).naoFoiPossivelGuardarOTreino,
    key: const Key('fim-nao-guardado'),
    style: TextStyle(
      fontSize: 12.5,
      color: Theme.of(context).colorScheme.error,
    ),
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

class _Opcao extends StatelessWidget {
  const _Opcao({
    super.key,
    required this.icone,
    required this.nome,
    required this.embaixo,
    required this.aoTocar,
    this.umaLinha = false,
    this.corDeBaixo,
  });

  final IconeDoTreino icone;
  final String nome;
  final String embaixo;
  final VoidCallback aoTocar;

  /// O [nome] corta, com reticências.
  final bool umaLinha;

  /// A de [embaixo]; nula, a de sempre.
  final Color? corDeBaixo;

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
                    maxLines: umaLinha ? 1 : null,
                    overflow: umaLinha ? TextOverflow.ellipsis : null,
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
                      color: corDeBaixo ?? cores.onSurfaceVariant,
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
