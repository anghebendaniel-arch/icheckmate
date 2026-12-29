import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'tela_bloqueada.dart';

/// Grava o que o diálogo confirmou (nome e descrição ainda sem limpar).
typedef GravarRepertorio = Future<void> Function(
  String nome,
  String descricao,
  CorDoRepertorio cor,
);

/// Abre "Novo repertório" ([editando] nulo) ou "Editar repertório". O
/// diálogo só fecha depois de gravar; se a gravação falhar, fica
/// aberto, com o texto digitado e o aviso acima dos botões (P03c). Cancelar, tocar fora ou o "voltar"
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
  bool _falhou = false;

  @override
  void dispose() {
    _nome.dispose();
    _descricao.dispose();
    super.dispose();
  }

  Future<void> _confirmar() async {
    // Dois toques antes do próximo quadro: o botão ainda parece ligado.
    if (_gravando) return;
    setState(() {
      _gravando = true;
      _falhou = false;
    });
    try {
      await semSerCoberta(
        () => widget.gravar(_nome.text, _descricao.text, _cor),
      );
      // O diálogo não fecha durante a gravação (PopScope); aqui ainda está aberto.
      if (mounted) fecharRota<void>(context);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.gravarRepertorio);
      if (!mounted) return;
      setState(() {
        _gravando = false;
        _falhou = true;
      });
    }
  }

  void _cancelar() {
    if (!_gravando) fecharRota<void>(context);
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
        // O erro fica fora da rolagem: com o teclado aberto, continua à vista.
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CamposDoRepertorio(
                      nome: _nome,
                      descricao: _descricao,
                      focarNoNome: true,
                      espaco: 12,
                      aoMudar: () => setState(() {}),
                    ),
                    if (criando) ...[
                      const SizedBox(height: 16),
                      EscolhaDeCor(
                        cor: _cor,
                        aoEscolher: _gravando
                            ? null
                            : (cor) => setState(() => _cor = cor),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (_falhou) ...[
              const SizedBox(height: 12),
              const LinhaDeErroAoSalvar(),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: _gravando ? null : _cancelar,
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
