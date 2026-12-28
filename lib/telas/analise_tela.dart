import 'package:material_ui/material_ui.dart';

import '../app/analise_completa.dart';
import '../dominio/lances_a_conferir.dart' show minutosNaTela;
import '../dominio/leitura_da_analise.dart';
import '../l10n/app_localizations.dart';
import 'analise_ajuda.dart';
import 'analise_frases.dart';
import 'analise_na_frente.dart';
import 'analise_niveis.dart';
import 'analise_normais.dart';
import 'analise_textos.dart';
import 'conferir_quadro.dart' show dataDaConferencia;
import 'partidas_fluxo.dart';
import 'partidas_pecas.dart';
import 'partidas_textos.dart';
import 'quadro_do_andamento.dart';
import 'treino_fim.dart' show BotoesDeBaixo;

/// "Análise completa" (C02b2): o andamento em cima e, embaixo, o que já se sabe.
/// A análise é da [AnaliseCompleta]: sair daqui não a para.
class TelaDaAnalise extends StatelessWidget {
  const TelaDaAnalise({super.key, required this.fluxo});

  final FluxoDasPartidas fluxo;

  AnaliseCompleta get _analise => fluxo.analise;

  @override
  Widget build(BuildContext context) => AnaliseNaFrente(
    analise: _analise,
    child: ListenableBuilder(
      listenable: Listenable.merge([_analise, fluxo.partidas]),
      builder: (context, _) {
        final textos = AppLocalizations.of(context);
        return Scaffold(
          appBar: AppBar(
            title: Text(textos.analiseCompleta),
            actions: [
              BotaoDeAjudaDaAnalise(analise: _analise),
              const SizedBox(width: 4),
            ],
          ),
          bottomNavigationBar: _analise.situacao == SituacaoDaAnalise.antes
              ? SafeArea(
                  top: false,
                  child: BotoesDeBaixo(
                    children: [_cheio('comecar', textos.conferirComecar)],
                  ),
                )
              : null,
          body: Builder(
            builder: (context) => ListView(
              key: const Key('analise-completa'),
              padding: margemDasListas(context),
              children: _corpo(context, textos),
            ),
          ),
        );
      },
    ),
  );

  List<Widget> _corpo(BuildContext context, AppLocalizations textos) {
    // Vazia só entre "Apagar" e a tela sair.
    if (fluxo.partidas.partidas.isEmpty) return const [];
    final leitura = _analise.leitura;
    // Com partidas novas por ver, o que se sabe continua valendo.
    final jaTerminou =
        _analise.terminouEm != null &&
        _analise.situacao != SituacaoDaAnalise.rodando;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
        child: Text(
          _periodo(textos),
          key: const Key('analise-periodo'),
          style: estiloMiudo(context),
        ),
      ),
      if (_analise.semTabela)
        QuadroDoAndamento(
          prefixo: 'analise-sem-tabela',
          titulo: textos.semComparacaoPorRating,
          embaixo: textos.semComparacaoPorRatingTexto,
          margem: _margem,
        ),
      ?_quadro(textos),
      if (leitura != null) ...[
        if (jaTerminou)
          for (final frase in frasesDaAnalise(textos, leitura))
            FraseEmBloco(frase),
        CartaoDosNiveis(
          leitura: leitura,
          aoAbrir: (medida) => fluxo.abrirMedida(context, medida),
        ),
        CartaoDosNormais(
          leitura: leitura,
          aoAbrir: (medida) => fluxo.abrirMedida(context, medida),
        ),
      ],
    ];
  }

  static const _margem = EdgeInsets.only(bottom: 10);

  String _periodo(AppLocalizations textos) {
    final partidas = fluxo.partidas.partidas;
    final agora = fluxo.partidas.agora();
    final terminouEm = _analise.terminouEm;
    return _analise.situacao == SituacaoDaAnalise.pronta && terminouEm != null
        ? periodoAnalisado(
            textos,
            partidas,
            agora,
            dataDaConferencia(textos, terminouEm, agora),
          )
        : periodoDasPartidas(textos, partidas, agora);
  }

  Widget _cheio(String chave, String texto) => FilledButton(
    key: Key('analise-$chave'),
    onPressed: _analise.comecar,
    child: Text(texto),
  );

  Widget? _quadro(AppLocalizations textos) {
    final AnaliseCompleta(:vistas, :total, :faltam) = _analise;
    final minutos = minutosNaTela(_analise.tempoQueResta);
    final falta = minutos == null
        ? textos.faltaMenosDeUmMinuto
        : textos.faltamUnsMinutos(minutos);
    Widget andamento({
      required String titulo,
      String? embaixo,
      Widget? botao,
      bool comBarra = false,
      bool erro = false,
    }) => QuadroDoAndamento(
      prefixo: 'analise',
      titulo: titulo,
      embaixo: embaixo,
      botao: botao,
      parte: comBarra ? vistas / total : null,
      erro: erro,
      margem: _margem,
    );
    return switch (_analise.situacao) {
      SituacaoDaAnalise.abrindo || SituacaoDaAnalise.pronta => null,
      SituacaoDaAnalise.poucas => andamento(
        titulo: textos.soTantasPartidas(total),
        embaixo: textos.analiseComecaCom(minimoParaAnalisar),
      ),
      SituacaoDaAnalise.antes => QuadroDeApresentacao(
        prefixo: 'analise',
        titulo: textos.contagemDePartidas(total),
        resumo: textos.analiseResumo,
        tempo: minutos == null
            ? textos.analiseMenosDeUmMinuto
            : textos.analiseCercaDe(minutos),
        linhas: [
          (Icons.phone_android, textos.analiseComOAppAberto),
          (Icons.pause, textos.analiseDaParaParar),
          (Icons.trending_up, textos.analiseDasMaisNovas),
          (Icons.lock, textos.analiseNoAparelho),
        ],
        margem: _margem,
      ),
      SituacaoDaAnalise.rodando => andamento(
        titulo: textos.partidasVistas(vistas, total),
        embaixo: falta,
        botao: OutlinedButton(
          key: const Key('analise-parar'),
          onPressed: _analise.parar,
          child: Text(textos.conferirParar),
        ),
        comBarra: true,
      ),
      SituacaoDaAnalise.parada => andamento(
        titulo: textos.analiseParadaEm(vistas, total),
        embaixo: falta,
        botao: _cheio('continuar', textos.conferirContinuar),
        comBarra: true,
      ),
      SituacaoDaAnalise.novas => andamento(
        titulo: textos.partidasNovasPorVer(faltam),
        embaixo: minutos == null
            ? textos.conferirMenosDeUmMinuto
            : textos.unsMinutos(minutos),
        botao: _cheio('novas', textos.analisarNovas),
      ),
      SituacaoDaAnalise.falhou => andamento(
        titulo: textos.motorNaoRespondeu,
        botao: _cheio('tentar', textos.tentarDeNovoOMotor),
        erro: true,
      ),
    };
  }
}
