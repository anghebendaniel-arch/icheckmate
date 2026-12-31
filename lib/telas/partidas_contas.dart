import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/minhas_partidas.dart';
import '../dominio/busca_de_partidas.dart';
import '../dominio/partida_online.dart';
import '../l10n/app_localizations.dart';
import 'partidas_avisos.dart';
import 'partidas_pecas.dart';
import 'partidas_textos.dart';
import 'titulo_da_barra.dart';

/// Os nomes de usuário e a busca (C02a). Sair e voltar encontra o andamento: a
/// busca é do app, não daqui.
class TelaDasContas extends StatefulWidget {
  const TelaDasContas({
    super.key,
    required this.titulo,
    required this.partidas,
    required this.aoTerminar,
  });

  /// "Análise", na aba, ou "Suas contas", por cima de outra tela.
  final String titulo;
  final MinhasPartidas partidas;

  /// A busca deu certo em todos os sites pedidos.
  final VoidCallback aoTerminar;

  @override
  State<TelaDasContas> createState() => _TelaDasContasState();
}

class _TelaDasContasState extends State<TelaDasContas> {
  late final Map<SiteDePartidas, TextEditingController> _campos = {
    for (final site in SiteDePartidas.values)
      site: TextEditingController(
        text: (widget.partidas.tentadas ?? widget.partidas.contas)[site],
      ),
  };

  /// Os campos com letra que não vale, desde o último toque em "Buscar".
  final Set<SiteDePartidas> _invalidos = {};
  late int _certas;
  late bool _buscando;

  @override
  void initState() {
    super.initState();
    _certas = widget.partidas.buscasCertas;
    _buscando = widget.partidas.buscando;
    widget.partidas.addListener(_aoMudar);
  }

  @override
  void dispose() {
    widget.partidas
      ..removeListener(_aoMudar)
      ..esquecerTentadas();
    for (final campo in _campos.values) {
      campo.dispose();
    }
    super.dispose();
  }

  void _aoMudar() {
    if (widget.partidas.buscasCertas != _certas) {
      _certas = widget.partidas.buscasCertas;
      widget.aoTerminar();
      return;
    }
    // Os nomes da busca que começou, daqui ou de Configurações.
    if (widget.partidas.buscando != _buscando) {
      _buscando = !_buscando;
      if (_buscando) {
        for (final MapEntry(key: site, value: campo) in _campos.entries) {
          campo.text = widget.partidas.tentadas?[site] ?? '';
        }
      }
    }
    setState(() {});
  }

  String _limpo(SiteDePartidas site) => limparConta(_campos[site]!.text);

  void _buscar() {
    final pedidas = {
      for (final site in SiteDePartidas.values)
        if (_limpo(site) case final nome when nome.isNotEmpty) site: nome,
    };
    setState(() {
      _invalidos
        ..clear()
        ..addAll(pedidas.keys.where((s) => !contaValida(pedidas[s]!)));
    });
    if (_invalidos.isNotEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(widget.partidas.buscar(pedidas));
  }

  /// O aviso de que o nome escrito no campo de [site] não existe.
  bool _naoExiste(AvisoDaBusca aviso, SiteDePartidas site) =>
      aviso.tipo == TipoDeAviso.nomeNaoExiste &&
      aviso.site == site &&
      mesmaConta(aviso.conta ?? '', _limpo(site));

  String? _erroDo(AppLocalizations textos, SiteDePartidas site) {
    if (_invalidos.contains(site)) return textos.contaInvalida;
    return widget.partidas.avisos.any((a) => _naoExiste(a, site))
        ? textos.contaNaoExiste(nomeDoSite(textos, site))
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final andamento = widget.partidas.andamento;
    return Scaffold(
      appBar: AppBar(title: TituloDaAba(widget.titulo)),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(top: false, child: _embaixo(textos)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          Text(textos.contasTexto, style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 16),
          for (final site in SiteDePartidas.values) _campo(textos, site),
          if (andamento != null)
            CartaoDoAndamento(andamento)
          else ...[
            AvisosDaBuscaNaTela(
              partidas: widget.partidas,
              avisos: [
                for (final aviso in widget.partidas.avisos)
                  if (aviso.tipo != TipoDeAviso.nomeNaoExiste &&
                      aviso.tipo != TipoDeAviso.nenhumaNova)
                    aviso,
              ],
            ),
            Text(textos.contasQuais, style: estiloMiudo(context)),
            const SizedBox(height: 12),
            CartaoDasPartidas(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lock_outline,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        textos.contasPrivacidade,
                        style: estiloMiudo(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Text(textos.contasSemLigacao, style: estiloMiudo(context)),
          ],
        ],
      ),
    );
  }

  Widget _campo(AppLocalizations textos, SiteDePartidas site) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextField(
      key: Key('conta-${site.texto}'),
      controller: _campos[site],
      enabled: !widget.partidas.buscando,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword, // sem espaço nem correção
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        labelText: nomeDoSite(textos, site),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        hintText: textos.opcional,
        border: const OutlineInputBorder(),
        errorText: _erroDo(textos, site),
        errorMaxLines: 3,
      ),
      onChanged: (_) => setState(() => _invalidos.remove(site)),
    ),
  );

  Widget _embaixo(AppLocalizations textos) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
    child: Align(
      alignment: Alignment.centerRight,
      heightFactor: 1,
      child: widget.partidas.buscando
          ? OutlinedButton(
              key: const Key('cancelar-busca'),
              onPressed: widget.partidas.cancelar,
              child: Text(textos.cancelar),
            )
          : FilledButton(
              key: const Key('buscar-partidas'),
              onPressed: SiteDePartidas.values.every((s) => _limpo(s).isEmpty)
                  ? null
                  : _buscar,
              child: Text(textos.buscarPartidas),
            ),
    ),
  );
}
