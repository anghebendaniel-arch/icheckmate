import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/pagina_no_navegador.dart';
import '../app/relatar_erro.dart';
import '../dominio/diagnostico.dart';
import '../dominio/endereco_da_partida.dart';
import '../dominio/grupos_das_saidas.dart';
import '../dominio/partida_online.dart';
import '../dominio/posicao_da_saida.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'partidas_pecas.dart';
import 'saidas_textos.dart';

/// As partidas de uma posição (C03), da mais nova à mais velha. Um toque abre a
/// partida no site.
class TelaDasPartidasDaPosicao extends StatefulWidget {
  const TelaDasPartidasDaPosicao({
    super.key,
    required this.item,
    required this.cor,
    required this.agora,
    required this.abrirPagina,
  });

  final PosicaoDaSaida item;

  /// A do repertório.
  final CorDoRepertorio cor;
  final DateTime agora;
  final AbrirPagina abrirPagina;

  @override
  State<TelaDasPartidasDaPosicao> createState() => _TelaDasPartidasState();
}

class _TelaDasPartidasState extends State<TelaDasPartidasDaPosicao> {
  /// Dois toques rápidos abrem uma página só: o navegador responde antes de
  /// cobrir a tela, e o 2º ainda chegaria aqui.
  static const _entreToques = Duration(seconds: 1);
  Timer? _acabouDeTocar;

  @override
  void dispose() {
    _acabouDeTocar?.cancel();
    super.dispose();
  }

  Future<void> _abrir(Uri pagina) async {
    if (_acabouDeTocar?.isActive ?? false) return;
    _acabouDeTocar = Timer(_entreToques, () {});
    try {
      await widget.abrirPagina(pagina);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirPartida);
      if (!mounted) return;
      final naoAbriu = AppLocalizations.of(context).naoFoiPossivelAbrirAPagina;
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(naoAbriu)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final posicao = widget.item.posicao;
    final partidas = posicao.partidas;
    return Scaffold(
      appBar: AppBar(title: Text(textos.contagemDePartidas(partidas.length))),
      body: SafeArea(
        top: false,
        child: ListView.builder(
          key: const Key('partidas-da-posicao'),
          itemCount: partidas.length + 1,
          itemBuilder: (context, i) => i == 0
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    fraseDaPosicao(textos, widget.item, widget.cor),
                    key: const Key('frase-da-posicao'),
                    style: const TextStyle(fontSize: 15),
                  ),
                )
              : _linha(
                  textos,
                  partidas[i - 1],
                  tempo: posicao is Demorou ? posicao.tempos[i - 1] : null,
                ),
        ),
      ),
    );
  }

  /// [tempo]: o que ela pensou, em centésimos, no lugar de como acabou.
  Widget _linha(AppLocalizations textos, PartidaOnline p, {int? tempo}) {
    final pagina = paginaDaPartida(p);
    final cores = Theme.of(context).colorScheme;
    return InkWell(
      key: Key('partida-${p.endereco}'),
      onTap: pagina == null ? null : () => _abrir(pagina),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          children: [
            Semantics(
              label: textos.nomeDoResultado(p.resultado.name),
              excludeSemantics: true,
              child: CircleAvatar(
                radius: 14,
                backgroundColor: corDoResultado(p.resultado),
                child: Text(
                  textos.letraDoResultado(p.resultado.name),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFFFFFFF),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quandoFoi(textos, p.data, widget.agora),
                    style: TextStyle(fontSize: 15, color: cores.onSurface),
                  ),
                  Text(
                    textos.juntos(
                      ritmoETempo(textos, p),
                      tempo == null
                          ? textos.acabouComo(p.fim.name)
                          : textos.pensouTanto(segundosInteiros(textos, tempo)),
                    ),
                    style: estiloMiudo(context),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              textos.contraORating(p.ratingDele),
              style: estiloMiudo(context),
            ),
            // O espaço do ícone fica, para os números não saírem da linha.
            SizedBox(
              width: 32,
              child: pagina == null
                  ? null
                  : Icon(
                      Icons.open_in_new,
                      size: 18,
                      color: cores.onSurfaceVariant,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
