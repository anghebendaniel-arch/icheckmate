import 'package:material_ui/material_ui.dart';

import '../app/minhas_partidas.dart';
import '../dominio/busca_de_partidas.dart';
import '../dominio/partida_online.dart';
import '../l10n/app_localizations.dart';
import 'partidas_pecas.dart';
import 'partidas_textos.dart';

/// O que não deu certo na última busca (C02a), um quadro por aviso.
class AvisosDaBuscaNaTela extends StatelessWidget {
  const AvisosDaBuscaNaTela({
    super.key,
    required this.partidas,
    required this.avisos,
  });

  final MinhasPartidas partidas;
  final List<AvisoDaBusca> avisos;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [for (final aviso in avisos) _quadro(context, aviso)],
  );

  Widget _quadro(BuildContext context, AvisoDaBusca aviso) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final (icone, titulo, texto) = _dizer(textos, aviso);
    // Com as duas contas, de qual site é.
    final contas = {...partidas.contas.keys, ...?partidas.tentadas?.keys};
    final comSite = switch (aviso.site) {
      final site?
          when contas.length > 1 && aviso.tipo != TipoDeAviso.nomeNaoExiste =>
        textos.noSite(nomeDoSite(textos, site), titulo),
      _ => titulo,
    };
    return Container(
      // Os dois sites podem falhar do mesmo jeito.
      key: Key('aviso-${aviso.tipo.name}-${aviso.site?.texto}'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cores.surfaceContainerHigh,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: cores.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  comSite,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (texto != null) Text(texto, style: estiloMiudo(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  (IconData, String, String?) _dizer(
    AppLocalizations textos,
    AvisoDaBusca aviso,
  ) => switch (aviso.tipo) {
    TipoDeAviso.nomeNaoExiste => (
      Icons.person_off_outlined,
      textos.contaNaoExiste(nomeDoSite(textos, aviso.site!)),
      null,
    ),
    TipoDeAviso.semInternet => (
      Icons.wifi_off,
      textos.avisoSemInternet,
      partidas.partidas.isEmpty
          ? textos.avisoConfiraAConexao
          : textos.avisoFicamAsBaixadas(
              diaDaMaisNova(partidas.partidas, partidas.agora()),
            ),
    ),
    TipoDeAviso.esperar => (
      Icons.hourglass_empty,
      textos.avisoEsperar,
      textos.avisoEsperarTexto,
    ),
    TipoDeAviso.nenhumaNova => (
      Icons.check_circle_outline,
      textos.avisoNenhumaNova,
      partidas.contas.containsKey(SiteDePartidas.chessCom)
          ? textos.avisoNenhumaNovaTexto
          : null,
    ),
    TipoDeAviso.nenhumaServe => (
      Icons.search_off,
      textos.avisoNenhumaServe,
      textos.avisoNenhumaServeTexto,
    ),
    TipoDeAviso.falhou => (
      Icons.cloud_off,
      textos.avisoFalhou,
      textos.avisoFalhouTexto,
    ),
  };
}

/// "Buscando no Chess.com", "Novembro · 180 de 300 partidas" e a barra.
class CartaoDoAndamento extends StatelessWidget {
  const CartaoDoAndamento(this.andamento, {super.key});

  final AndamentoDaBusca andamento;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return CartaoDasPartidas(
      key: const Key('andamento-da-busca'),
      children: [
        Text(
          textos.buscandoNo(nomeDoSite(textos, andamento.site)),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 2),
        // Sem o detalhe, a altura é a mesma: o cartão não pula.
        Text(
          detalheDoAndamento(textos, andamento) ?? '',
          style: estiloMiudo(context),
        ),
        const SizedBox(height: 10),
        // Sempre com um valor: uma que gira sem parar trava os testes.
        BarraDeParte(parte: andamento.parte, altura: 6),
      ],
    );
  }
}
