import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/diagnostico.dart';
import '../dominio/texto_colado.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';

/// O texto da área de transferência, para o "Colar" (P05); nulo se ela está
/// vazia, só tem espaços ou não tem texto. Falha ao ler: nulo, e o erro vai ao
/// Diagnóstico, em Outros.
Future<String?> lerAreaDeTransferencia() async {
  try {
    final texto = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    return texto == null || texto.trim().isEmpty ? null : texto;
  } catch (erro, pilha) {
    relatarErro(erro, pilha, AcaoDoApp.lerAreaDeTransferencia);
    return null;
  }
}

/// Abre a janela "Colar FEN ou PGN" (P05), com o campo já preenchido com
/// [copiado]. Devolve o texto lido em "Abrir"; nulo em Cancelar, no voltar ou
/// ao tocar fora. Texto que não serve: a janela fica, com a mensagem.
Future<TextoColado?> mostrarJanelaDeColar(
  BuildContext context, {
  required String? copiado,
}) => showDialog<TextoColado>(
  context: context,
  builder: (_) => _JanelaDeColar(copiado: copiado),
);

class _JanelaDeColar extends StatefulWidget {
  const _JanelaDeColar({required this.copiado});

  final String? copiado;

  @override
  State<_JanelaDeColar> createState() => _EstadoDaJanelaDeColar();
}

class _EstadoDaJanelaDeColar extends State<_JanelaDeColar> {
  /// O texto copiado nunca é cortado: grande demais, não entra no campo.
  late final bool _grandeDemais =
      (widget.copiado?.length ?? 0) > limiteDoTextoColado;
  late final TextEditingController _texto = TextEditingController(
    text: _grandeDemais ? '' : widget.copiado ?? '',
  );

  /// A pessoa ainda não mudou o que veio da área de transferência.
  late bool _comAjuda = widget.copiado != null;
  ErroDoTextoColado? _erro;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  void _abrir() {
    try {
      fecharRota(context, lerTextoColado(_texto.text));
    } on ErroDoTextoColado catch (erro) {
      setState(() => _erro = erro);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final erro = _erro;
    return AlertDialog(
      title: Text(textos.colarFenOuPgn),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              textos.colarExplicacao,
              style: TextStyle(fontSize: 13, color: cores.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('colar-campo'),
              controller: _texto,
              minLines: 4,
              maxLines: 6,
              keyboardType: TextInputType.multiline,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              // O teclado trocaria "Nf3", "e4" e as aspas dos cabeçalhos.
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.none,
              smartDashesType: SmartDashesType.disabled,
              smartQuotesType: SmartQuotesType.disabled,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                helperText: !_comAjuda
                    ? null
                    : _grandeDemais
                    ? textos.textoCopiadoGrandeDemais
                    : textos.veioDaAreaDeTransferencia,
                helperMaxLines: 3,
                helperStyle: TextStyle(
                  fontSize: 12,
                  color: cores.onSurfaceVariant,
                ),
                errorText: erro == null ? null : _mensagem(textos, erro),
                errorMaxLines: 3,
                errorStyle: TextStyle(fontSize: 12, color: cores.error),
              ),
              onChanged: (_) => setState(() {
                _comAjuda = false;
                _erro = null;
              }),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('colar-cancelar'),
          onPressed: () => fecharRota<TextoColado>(context),
          child: Text(textos.cancelar),
        ),
        TextButton(
          key: const Key('colar-abrir'),
          onPressed: _texto.text.trim().isEmpty ? null : _abrir,
          child: Text(textos.abrir),
        ),
      ],
    );
  }
}

String _mensagem(AppLocalizations textos, ErroDoTextoColado erro) =>
    switch (erro.tipo) {
      TipoDeErroDoTextoColado.lanceIlegal => textos.colarLanceIlegal(
        erro.lance ?? '',
      ),
      TipoDeErroDoTextoColado.fenInvalido => textos.colarFenInvalido,
      TipoDeErroDoTextoColado.naoEntendido => textos.colarNaoEntendido,
      TipoDeErroDoTextoColado.grandeDemais => textos.textoCopiadoGrandeDemais,
    };
