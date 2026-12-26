import 'package:material_ui/material_ui.dart';

import '../app/preferencias.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/proxima_linha.dart';
import '../dominio/revisao_do_dia.dart';
import '../dominio/tamanho_do_treino.dart';
import '../dominio/tipo_de_treino.dart';
import '../dominio/treino.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'icone_do_treino.dart';
import 'revisao_ajuda.dart';
import 'revisao_textos.dart';

/// O que a folha "Treinar" oferece: uma sessão sem tamanho de cada opção, para
/// os números. [daqui]: a que parte da posição do estudo; nula na posição
/// inicial. [revisao] (T07) e [novos] (T08): nulas se a leitura dos treinos
/// falhou.
typedef OpcoesDeTreinar = ({
  SessaoDeTreino tudo,
  SessaoDeTreino? daqui,
  OpcaoDaRevisao? revisao,
  SessaoDeTreino? novos,
});

/// A "Revisão do dia" da folha: dos lances que a [sessao] pede, quantos são
/// [comErro] ou ajuda na última vez; [quando]: os do repertório todo, para dizer
/// quando voltam.
typedef OpcaoDaRevisao = ({
  SessaoDeTreino sessao,
  int comErro,
  RevisaoDoDia quando,
});

/// A folha "Treinar" (T01b, T02, T07, T08, T16, T20): devolve a opção escolhida, nula
/// se a pessoa a fechou. O tamanho e a próxima linha ficam nas [preferencias].
Future<TipoDeTreino?> mostrarFolhaDeTreinar(
  BuildContext context, {
  required OpcoesDeTreinar opcoes,
  required Preferencias preferencias,
}) => showModalBottomSheet<TipoDeTreino>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  ),
  builder: (context) => _Folha(opcoes: opcoes, preferencias: preferencias),
);

class _Folha extends StatelessWidget {
  const _Folha({required this.opcoes, required this.preferencias});

  final OpcoesDeTreinar opcoes;
  final Preferencias preferencias;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final (:tudo, :daqui, :revisao, :novos) = opcoes;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                textos.treinar,
                key: const Key('folha-titulo'),
                style: TextStyle(
                  fontSize: 20,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _Opcao(
                    key: const Key('treinar-revisao'),
                    icone: IconeDoTreino.revisao,
                    nome: textos.revisaoDoDia,
                    embaixo: _embaixo(
                      textos,
                      revisao?.sessao,
                      (total) => _osDoisGrupos(textos, total, revisao!.comErro),
                      semNenhum: () => _nadaParaHoje(textos, revisao!.quando),
                    ),
                    tipo: TipoDeTreino.revisaoDoDia,
                    sessao: revisao?.sessao,
                  ),
                ),
                const BotaoDeAjudaDaRevisao(
                  key: Key('treinar-revisao-ajuda'),
                  lado: 48,
                ),
                const SizedBox(width: 6),
              ],
            ),
            _Opcao(
              key: const Key('treinar-tudo'),
              icone: IconeDoTreino.repertorio,
              nome: textos.repertorioInteiro,
              embaixo: tudo.total == 0
                  ? textos.nenhumLanceSeuParaTreinar
                  : textos.linhasELances(
                      textos.contagemDeLinhas(tudo.totalDeLinhas),
                      textos.contagemDeLancesSeus(tudo.total),
                    ),
              tipo: TipoDeTreino.repertorioInteiro,
              sessao: tudo,
            ),
            _Opcao(
              key: const Key('treinar-daqui'),
              icone: IconeDoTreino.ramo,
              nome: textos.daquiParaAFrente,
              embaixo: switch (daqui) {
                null => textos.andeAteUmaPosicao,
                _ when daqui.total == 0 => textos.nenhumLanceSeuParaTreinar,
                _ => textos.deOnde(
                  _ultimoLance(daqui.linha),
                  textos.linhasELances(
                    textos.contagemDeLinhas(daqui.totalDeLinhas),
                    textos.contagemDeLances(daqui.total),
                  ),
                ),
              },
              tipo: TipoDeTreino.daquiParaAFrente,
              sessao: daqui,
            ),
            _Opcao(
              key: const Key('treinar-novos'),
              icone: IconeDoTreino.novos,
              nome: textos.treinarNovos,
              embaixo: _embaixo(
                textos,
                novos,
                textos.lancesAindaNaoTreinados,
                semNenhum: () => textos.voceJaTreinouTodos,
              ),
              tipo: TipoDeTreino.novos,
              sessao: novos,
            ),
            _Escolhas(preferencias: preferencias),
          ],
        ),
      ),
    );
  }

  /// "Revisão do dia" e "Novos": quantos lances, ou por que a opção está apagada.
  String _embaixo(
    AppLocalizations textos,
    SessaoDeTreino? sessao,
    String Function(int) lances, {
    required String Function() semNenhum,
  }) => switch (sessao?.total) {
    _ when opcoes.tudo.total == 0 => textos.nenhumLanceSeuParaTreinar,
    null => textos.naoFoiPossivelAbrirOsTreinos,
    0 => semNenhum(),
    final total => lances(total),
  };

  /// "23 lances: 8 com erro ou ajuda e 15 para não esquecer".
  String _osDoisGrupos(AppLocalizations textos, int total, int comErro) =>
      switch (total - comErro) {
        0 => textos.lancesComErroOuAjuda(total),
        _ when comErro == 0 => textos.lancesParaNaoEsquecer(total),
        final outros => textos.lancesDosDoisGrupos(
          textos.contagemDeLances(total),
          comErro,
          outros,
        ),
      };

  String _nadaParaHoje(AppLocalizations textos, RevisaoDoDia quando) =>
      quando.voltam == 0
      ? textos.treineParaARevisaoComecar
      : textos.nadaParaRevisarHoje(lancesQueVoltam(textos, quando));

  String _ultimoLance(LinhaDoEstudo linha) =>
      lanceNumerado(linha.lances.length - 1, linha.lances.last.san);
}

/// "Tamanho" (T16) e "Próxima linha" (T20), cada um com as fichas dele. A
/// escolha fica nas [preferencias].
class _Escolhas extends StatefulWidget {
  const _Escolhas({required this.preferencias});

  final Preferencias preferencias;

  @override
  State<_Escolhas> createState() => _EscolhasState();
}

class _EscolhasState extends State<_Escolhas> {
  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final preferencias = widget.preferencias;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _linha(textos.tamanhoDoTreino, [
          for (final tamanho in TamanhoDoTreino.values)
            _Ficha(
              key: Key('tamanho-${tamanho.texto}'),
              texto: tamanho.lances == null
                  ? textos.tamanhoTudo
                  : tamanho.texto,
              marcada: preferencias.tamanho == tamanho,
              aoTocar: () => setState(() => preferencias.tamanho = tamanho),
            ),
        ]),
        _linha(textos.deOndeSaiAProxima, [
          for (final proxima in ProximaLinha.values)
            _Ficha(
              key: Key('proxima-${proxima.texto}'),
              texto: switch (proxima) {
                ProximaLinha.bifurcacao => textos.daBifurcacao,
                ProximaLinha.comeco => textos.doComeco,
              },
              marcada: preferencias.proximaLinha == proxima,
              aoTocar: () =>
                  setState(() => preferencias.proximaLinha = proxima),
            ),
        ]),
      ],
    );
  }

  /// O rótulo e as fichas, que descem se não couberem ao lado dele.
  Widget _linha(String rotulo, List<Widget> fichas) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          rotulo,
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        ...fichas,
      ],
    ),
  );
}

class _Ficha extends StatelessWidget {
  const _Ficha({
    super.key,
    required this.texto,
    required this.marcada,
    required this.aoTocar,
  });

  final String texto;
  final bool marcada;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final cor = marcada ? cores.onSecondaryContainer : cores.onSurface;
    return Semantics(
      button: true,
      selected: marcada,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: marcada ? cores.secondaryContainer : Colors.transparent,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: cores.outline),
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (marcada) ...[
                  Icon(Icons.check, size: 16, color: cor),
                  const SizedBox(width: 4),
                ],
                Text(
                  texto,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: cor,
                  ),
                ),
              ],
            ),
          ),
        ),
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
    required this.tipo,
    required this.sessao,
  });

  final IconeDoTreino icone;
  final String nome;
  final String embaixo;

  final TipoDeTreino tipo;

  /// Nula ou sem nada a pedir: apagada.
  final SessaoDeTreino? sessao;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final ligada = (sessao?.total ?? 0) > 0;
    return Semantics(
      button: true,
      enabled: ligada,
      child: InkWell(
        onTap: ligada ? () => fecharRota(context, tipo) : null,
        child: Opacity(
          opacity: ligada ? 1 : 0.38,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
            child: Row(
              children: [
                icone.comLado(46),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nome,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: cores.onSurface,
                        ),
                      ),
                      Text(
                        embaixo,
                        style: TextStyle(
                          fontSize: 13,
                          color: cores.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
