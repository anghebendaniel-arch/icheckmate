import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';

/// Grava o que o diálogo confirmou (nome e descrição ainda sem limpar).
typedef GravarRepertorio = Future<void> Function(
  String nome,
  String descricao,
  CorDoRepertorio cor,
);

/// Abre "Novo repertório" ([editando] nulo) ou "Editar repertório". O
/// diálogo só fecha depois de gravar; se a gravação falhar, mostra o aviso
/// e fica aberto, com o texto digitado. Cancelar, tocar fora ou o "voltar"
/// não gravam nada; durante a gravação ficam desligados e o diálogo não fecha.
Future<void> mostrarDialogoDeRepertorio(
  BuildContext context, {
  Repertorio? editando,
  required GravarRepertorio gravar,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) =>
        _DialogoDeRepertorio(editando: editando, gravar: gravar),
  );
}

class _DialogoDeRepertorio extends StatefulWidget {
  const _DialogoDeRepertorio({required this.editando, required this.gravar});

  final Repertorio? editando;
  final GravarRepertorio gravar;

  @override
  State<_DialogoDeRepertorio> createState() => _DialogoDeRepertorioState();
}

class _DialogoDeRepertorioState extends State<_DialogoDeRepertorio> {
  late final TextEditingController _nome = TextEditingController(
    text: widget.editando?.nome ?? '',
  );
  late final TextEditingController _descricao = TextEditingController(
    text: widget.editando?.descricao ?? '',
  );
  late CorDoRepertorio _cor = widget.editando?.cor ?? CorDoRepertorio.brancas;
  bool _gravando = false;

  @override
  void dispose() {
    _nome.dispose();
    _descricao.dispose();
    super.dispose();
  }

  Future<void> _confirmar() async {
    setState(() => _gravando = true);
    final navegador = Navigator.of(context);
    final avisos = ScaffoldMessenger.of(context);
    final textos = AppLocalizations.of(context);
    try {
      await widget.gravar(_nome.text, _descricao.text, _cor);
      // O diálogo não fecha durante a gravação (PopScope); aqui ainda está aberto.
      if (mounted) navegador.pop();
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.gravarRepertorio);
      avisos
        ..removeCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(textos.naoFoiPossivelSalvar)));
      if (mounted) setState(() => _gravando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final criando = widget.editando == null;
    final podeConfirmar =
        !_gravando &&
        nomeValido(_nome.text) &&
        descricaoValida(_descricao.text);
    return PopScope(
      canPop: !_gravando,
      child: AlertDialog(
        title: Text(criando ? textos.novoRepertorio : textos.editarRepertorio),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('campo-nome'),
                controller: _nome,
                autofocus: true,
                maxLength: limiteDoNome,
                maxLengthEnforcement: MaxLengthEnforcement.enforced,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: textos.nome,
                  border: const OutlineInputBorder(),
                  counterText: '',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('campo-descricao'),
                controller: _descricao,
                minLines: 3,
                maxLines: 3,
                maxLength: limiteDaDescricao,
                maxLengthEnforcement: MaxLengthEnforcement.enforced,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: textos.descricaoOpcional,
                  helperText: textos.ateDuzentosCaracteres,
                  border: const OutlineInputBorder(),
                  counterText: '',
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (criando) ...[
                const SizedBox(height: 16),
                SegmentedButton<CorDoRepertorio>(
                  segments: [
                    ButtonSegment(
                      value: CorDoRepertorio.brancas,
                      label: Text(
                        textos.brancas,
                        key: const Key('cor-brancas'),
                      ),
                    ),
                    ButtonSegment(
                      value: CorDoRepertorio.pretas,
                      label: Text(textos.pretas, key: const Key('cor-pretas')),
                    ),
                  ],
                  selected: {_cor},
                  onSelectionChanged: _gravando
                      ? null
                      : (escolha) => setState(() => _cor = escolha.single),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _gravando ? null : () => Navigator.of(context).pop(),
            child: Text(textos.cancelar),
          ),
          FilledButton(
            key: const Key('confirmar-dialogo'),
            onPressed: podeConfirmar ? _confirmar : null,
            child: Text(criando ? textos.criar : textos.salvar),
          ),
        ],
      ),
    );
  }
}
