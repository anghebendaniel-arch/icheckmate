import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/lances_a_conferir.dart';
import '../dominio/lances_conferidos.dart';
import '../dominio/regua_da_perda.dart';
import '../dominio/sugestoes_da_montagem.dart';
import '../l10n/app_localizations.dart';
import 'conferir_selos.dart';
import 'estudo_vista.dart' show corDasSetas;
import 'montagem_controle.dart';
import 'montagem_etiquetas.dart';
import 'montagem_linha.dart';
import 'montagem_moldura.dart';
import 'montagem_textos.dart';
import 'motor_barra.dart' show corDaSetaDoMotor;
import 'treino_selos.dart';

/// No lugar das sugestões, o lance que espera a pessoa decidir (R09b, R09d):
/// perde vantagem, ou não estava à vista.
class AvisoDoLance extends StatelessWidget {
  const AvisoDoLance({
    super.key,
    required this.controle,
    required this.aDecidir,
    required this.base,
  });

  final ControleDaMontagem controle;
  final LanceADecidir aDecidir;
  final BaseDeAberturas? base;

  @override
  Widget build(BuildContext context) => aDecidir.gravidade == null
      ? _naoEstavaAVista(context)
      : _naoERecomendado(context, aDecidir.gravidade!, aDecidir.perda!);

  /// Verde de propósito, embora no resto do app verde seja "já guardado": azul
  /// ficaria igual à sugestão.
  Widget _naoEstavaAVista(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final (:jogado, :avaliacao, perda: _, gravidade: _) = aDecidir;
    final primeira = controle.melhoresAlemDe(jogado.lance).firstOrNull;
    final falhou = avaliacao == null && controle.semStockfish;
    return ListView(
      key: const Key('montagem-nao-a-vista'),
      children: [
        LinhaComTraco(
          caixa: avaliacao == null ? null : CaixaDaAvaliacao(avaliacao),
          cor: corDasSetas,
          // Com a fonte grande, o selo desce.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              _Lance(
                controle.numerado(jogado.lance),
                _semParte(jogado)
                    ? textos.oSeuLanceSo
                    : textos.oSeuLanceEAParte(_parte(textos, jogado)),
              ),
              if (avaliacao != null) SeloVerde(textos.tambemEBom),
            ],
          ),
        ),
        if (primeira != null) ...[
          Divider(
            height: 1,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          LinhaComTraco(
            caixa: controle.semStockfish
                ? null
                : CaixaDaAvaliacao(controle.avaliacaoDe(primeira.lance)),
            cor: corDaSetaDoMotor,
            child: _Lance(
              controle.numerado(primeira.lance),
              _oQueEla(textos, primeira),
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(
            margemDaLinha,
            8,
            margemDaLinha,
            8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                falhou
                    ? textos.esteLanceNaoFoiConferido
                    : textos.naoEstavaAVista,
                style: _letraDoAviso.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(textos.querGuardarNoRepertorio, style: _letraDoAviso),
            ],
          ),
        ),
      ],
    );
  }

  Widget _naoERecomendado(
    BuildContext context,
    Gravidade gravidade,
    PerdaDoLance perda,
  ) {
    final textos = AppLocalizations.of(context);
    final lance = aDecidir.jogado.lance;
    final melhores = controle.melhoresAlemDe(lance);
    return ListView(
      key: const Key('montagem-lance-ruim'),
      children: [
        _Faixa(
          titulo: textos.naoERecomendado(controle.numerado(lance)),
          perda: perdaNaTela(
            perda.antes,
            perda.depois,
            lado: ladoDoLance((origem: lance.origem, uci: lance.uci)),
          ),
          gravidade: gravidade,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            margemDaLinha,
            4,
            margemDaLinha,
            0,
          ),
          child: Text(
            melhores.isEmpty
                ? textos.nadaFoiGravado
                : textos.nadaFoiGravadoMelhores,
            style: letraPequena(context).copyWith(height: 1.3),
          ),
        ),
        for (final s in melhores)
          LinhaDaSugestao.daPergunta(s, controle: controle, base: base),
      ],
    );
  }

  /// No Livro, só a teoria tem parte (R17).
  bool _semParte(Sugestao s) => controle.deMestres && !s.ehTeoria;

  String _parte(AppLocalizations textos, Sugestao s) {
    final parte = textoDaParte(textos, s.parte);
    return controle.deMestres ? textos.parteDosMestres(parte) : parte;
  }

  String _oQueEla(AppLocalizations textos, Sugestao s) {
    if (_semParte(s)) return textos.oMelhorDoStockfishSo;
    final parte = _parte(textos, s);
    if (s.ehTeoria && s.ehMaisJogado) return textos.teoriaEOMaisJogado(parte);
    if (s.ehTeoria) return textos.teoriaEAParte(parte);
    if (s.ehMaisJogado) return textos.oMaisJogadoEAParte(parte);
    if (s.ehDaMaquina) return textos.oMelhorDoStockfishEAParte(parte);
    return parte;
  }
}

const _letraDoAviso = TextStyle(fontSize: 13.5, height: 1.3);

class _Lance extends StatelessWidget {
  const _Lance(this.numerado, this.embaixo);

  final String numerado;
  final String embaixo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(numerado, style: letraDoLance(context)),
      Text(embaixo, style: letraPequena(context)),
    ],
  );
}

/// "5… Nd5 não é recomendado.", com a avaliação de antes e a de depois.
class _Faixa extends StatelessWidget {
  const _Faixa({
    required this.titulo,
    required this.perda,
    required this.gravidade,
  });

  final String titulo;
  final PerdaNaTela perda;
  final Gravidade gravidade;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    // Não há papel no ColorScheme.
    final (
      :fundo,
      :texto,
      :icone,
    ) = Theme.of(context).brightness == Brightness.dark
        ? const (
            fundo: Color(0xFF601410),
            texto: Color(0xFFF9DEDC),
            icone: Color(0xFFF2B8B5),
          )
        : const (
            fundo: Color(0xFFF9DEDC),
            texto: Color(0xFF410E0B),
            icone: Color(0xFF8C1D18),
          );
    return Container(
      key: const Key('montagem-faixa'),
      margin: const EdgeInsets.symmetric(horizontal: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber, size: 24, color: icone),
          const SizedBox(width: 8),
          Expanded(
            // Com a fonte grande, o selo desce.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 4,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: _letraDoAviso.copyWith(
                        fontWeight: FontWeight.w700,
                        color: texto,
                      ),
                    ),
                    Text(
                      switch (perda.tipo) {
                        TipoDaPerda.avaliacao => textos.avaliacaoDoLance(
                          textoDaPerda(textos, perda),
                        ),
                        TipoDaPerda.levaMate => textos.avisoLevaMate,
                        TipoDaPerda.perdeOMate => textos.avisoPerdeOMate,
                      },
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.3,
                        color: texto,
                      ),
                    ),
                  ],
                ),
                SeloDeTexto(
                  nomeDaGravidade(textos, gravidade),
                  cores: coresDaGravidade(context, gravidade),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Os botões do aviso, no lugar do rodapé e com a altura dele.
class BotoesDoAviso extends StatelessWidget {
  const BotoesDoAviso(this.controle, this.aDecidir, {super.key});

  final ControleDaMontagem controle;
  final LanceADecidir aDecidir;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final ruim = aDecidir.gravidade != null;
    final guardar = BotaoDoRodape(
      'guardar-mesmo-assim',
      ruim
          ? textos.guardarMesmoAssim
          : textos.guardarOLance(controle.numerado(aDecidir.jogado.lance)),
      controle.ocupado ? null : controle.guardarMesmoAssim,
      cheio: !ruim,
    );
    final outro = BotaoDoRodape(
      'escolher-outro',
      textos.escolherOutro,
      controle.ocupado ? null : controle.escolherOutro,
      cheio: ruim,
    );
    return RodapeDeBotoes(ruim ? [guardar, outro] : [outro, guardar]);
  }
}
