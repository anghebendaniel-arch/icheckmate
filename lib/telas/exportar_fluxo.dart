// "Exportar PGN" do cartão e do estudo (P04): a árvore, a janela dos
// comentários, os planos convertidos e o texto gerado fora da tela e a tela "Salvar" do Android.
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../app/arquivos_do_aparelho.dart';
import '../app/relatar_erro.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/escritor_de_pgn.dart';
import '../dominio/planos_para_o_pgn.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'tela_bloqueada.dart';

/// Exporta o repertório [nome] e mostra em [avisar] o que houve; quem volta
/// ou cancela não vê aviso. A tela fica coberta do toque até o fim: dois
/// toques abrem um "Salvar" só.
Future<void> exportarPgn(
  BuildContext context, {
  required String nome,
  required Future<ArvoreDoRepertorio> Function() lerArvore,
  required SalvarArquivo salvar,
  required ValueChanged<String> avisar,
}) async {
  final aviso = await comTelaBloqueada(
    context,
    (_) => _exportar(context, nome, lerArvore, salvar),
  );
  if (aviso != null && context.mounted) avisar(aviso);
}

/// O aviso a mostrar; nulo = nenhum.
Future<String?> _exportar(
  BuildContext context,
  String nome,
  Future<ArvoreDoRepertorio> Function() lerArvore,
  SalvarArquivo salvar,
) async {
  final textos = AppLocalizations.of(context);
  final ArvoreDoRepertorio lida;
  try {
    lida = await lerArvore();
  } catch (erro, pilha) {
    relatarErro(erro, pilha, AcaoDoApp.abrirRepertorio);
    return textos.naoFoiPossivelAbrirORepertorio;
  }
  var arvore = lida;
  var deFora = 0;
  if (lida.lances.any((l) => l.ehEspera)) {
    try {
      (:arvore, :deFora) = await compute(planosEmLancesDoRei, lida);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.exportarPgn);
      return textos.naoFoiPossivelExportar;
    }
  }
  if (arvore.raiz == null) return textos.repertorioSemLances;
  final comentarios = arvore.lances.where((l) => l.comentario != null).length;
  var incluir = false;
  if (comentarios > 0) {
    if (!context.mounted) return null;
    final escolha = await showDialog<bool>(
      context: context,
      builder: (_) => _JanelaDeExportar(
        nome: nome,
        posicoes: arvore.totalDePosicoes,
        comentarios: comentarios,
      ),
    );
    if (escolha == null) return null;
    incluir = escolha;
  }
  try {
    final bytes = await compute(escreverPgnEmBytes, (
      arvore: arvore,
      nome: nome,
      data: DateTime.now(),
      incluirComentarios: incluir,
    ));
    final salvou = await salvar(nomeDoArquivoPgn(nome), bytes);
    if (!salvou) return null;
    return deFora == 0 ? textos.pgnSalvo : textos.pgnSalvoSemPlanos(deFora);
  } catch (erro, pilha) {
    relatarErro(erro, pilha, AcaoDoApp.exportarPgn);
    return textos.naoFoiPossivelExportar;
  }
}

/// Devolve se os comentários vão no arquivo; nulo se a pessoa desistiu.
class _JanelaDeExportar extends StatefulWidget {
  const _JanelaDeExportar({
    required this.nome,
    required this.posicoes,
    required this.comentarios,
  });

  final String nome;
  final int posicoes;
  final int comentarios;

  @override
  State<_JanelaDeExportar> createState() => _EstadoDaJanela();
}

class _EstadoDaJanela extends State<_JanelaDeExportar> {
  bool _incluir = true;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final secundario = Theme.of(context).colorScheme.onSurfaceVariant;
    return AlertDialog(
      title: Text(textos.exportarPgn),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            textos.explicacaoDoExportar(
              widget.nome,
              textos.contagemDePosicoes(widget.posicoes),
            ),
            style: TextStyle(fontSize: 14, color: secundario),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            key: const Key('exportar-comentarios'),
            contentPadding: EdgeInsets.zero,
            title: Text(textos.incluirComentarios),
            subtitle: Text(textos.contagemDeComentarios(widget.comentarios)),
            value: _incluir,
            onChanged: (valor) => setState(() => _incluir = valor),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('exportar-cancelar'),
          onPressed: () => fecharRota<bool>(context),
          child: Text(textos.cancelar),
        ),
        TextButton(
          key: const Key('exportar-confirmar'),
          onPressed: () => fecharRota(context, _incluir),
          child: Text(textos.exportar),
        ),
      ],
    );
  }
}
