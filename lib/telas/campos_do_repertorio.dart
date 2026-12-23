// O que o diálogo de repertório e a tela de importar têm em comum (P01b).
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';

/// Fecha a rota de [context] só se ela ainda é a de cima. Dois toques antes
/// do próximo quadro chamam o botão duas vezes: um segundo `pop` levaria
/// junto a tela de trás (P03c).
void fecharRota<T>(BuildContext context, [T? resultado]) {
  if (ModalRoute.of(context)?.isCurrent ?? false) {
    Navigator.of(context).pop(resultado);
  }
}

/// "Nome" e "Descrição (opcional)", com os limites deles.
class CamposDoRepertorio extends StatelessWidget {
  const CamposDoRepertorio({
    super.key,
    required this.nome,
    required this.descricao,
    required this.aoMudar,
    required this.espaco,
    this.focarNoNome = false,
    this.somenteLeitura = false,
  });

  final TextEditingController nome;
  final TextEditingController descricao;
  final VoidCallback aoMudar;

  /// Entre os dois campos.
  final double espaco;
  final bool focarNoNome;
  final bool somenteLeitura;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('campo-nome'),
          controller: nome,
          autofocus: focarNoNome,
          readOnly: somenteLeitura,
          maxLength: limiteDoNome,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: textos.nome,
            border: const OutlineInputBorder(),
            counterText: '',
          ),
          onChanged: (_) => aoMudar(),
        ),
        SizedBox(height: espaco),
        TextField(
          key: const Key('campo-descricao'),
          controller: descricao,
          readOnly: somenteLeitura,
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
          onChanged: (_) => aoMudar(),
        ),
      ],
    );
  }
}

/// Brancas | Pretas; [cor] nula: nenhuma marcada (importação sem sugestão).
/// Depois de marcada, uma cor só dá lugar à outra.
class EscolhaDeCor extends StatelessWidget {
  const EscolhaDeCor({super.key, required this.cor, required this.aoEscolher});

  final CorDoRepertorio? cor;

  /// Nulo: desligada.
  final ValueChanged<CorDoRepertorio>? aoEscolher;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final aoEscolher = this.aoEscolher;
    return SegmentedButton<CorDoRepertorio>(
      segments: [
        ButtonSegment(
          value: CorDoRepertorio.brancas,
          label: Text(textos.brancas, key: const Key('cor-brancas')),
        ),
        ButtonSegment(
          value: CorDoRepertorio.pretas,
          label: Text(textos.pretas, key: const Key('cor-pretas')),
        ),
      ],
      selected: {?cor},
      emptySelectionAllowed: cor == null,
      onSelectionChanged: aoEscolher == null
          ? null
          : (escolha) => aoEscolher(escolha.single),
    );
  }
}

/// "Não foi possível salvar. Tente de novo.", acima dos botões (P03c): o
/// SnackBar ficava atrás do teclado e do diálogo.
class LinhaDeErroAoSalvar extends StatelessWidget {
  const LinhaDeErroAoSalvar({super.key});

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.error;
    return Row(
      key: const Key('erro-ao-salvar'),
      children: [
        Icon(Icons.error_outline, size: 18, color: cor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            AppLocalizations.of(context).naoFoiPossivelSalvar,
            style: TextStyle(fontSize: 13, color: cor),
          ),
        ),
      ],
    );
  }
}
