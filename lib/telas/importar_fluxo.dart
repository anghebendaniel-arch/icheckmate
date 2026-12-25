// O caminho de "Importar arquivo PGN" até a tela de importar (P01b):
// escolher, ler fora da tela e, se não der, o aviso do que houve. Do toque ao
// fim da leitura, a tela fica coberta (P01c).
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../app/arquivos_do_aparelho.dart';
import '../app/relatar_erro.dart';
import '../dados/importacao_de_repertorio.dart';
import '../dominio/diagnostico.dart';
import '../dominio/esperas_do_rei.dart';
import '../dominio/leitor_de_pgn.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'importar_repertorio.dart';
import 'tela_bloqueada.dart';

/// Devolve o id do repertório importado; nulo se a pessoa voltou, cancelou ou
/// o arquivo não serve (com o aviso já mostrado). [ler]: outra leitura, para os
/// testes; roda num isolate.
Future<int?> importarArquivoPgn(
  BuildContext context, {
  required EscolherArquivo escolher,
  required ImportacaoDeRepertorio importacao,
  ArquivoLido Function(Uint8List) ler = lerPgnComPlanos,
}) async {
  final navegador = Navigator.of(context);
  final ({String nome, ArquivoLido arquivo})? aberto;
  try {
    aberto = await comTelaBloqueada(context, (contar) async {
      final arquivo = await escolher();
      if (arquivo == null) return null;
      contar();
      return (nome: arquivo.nome, arquivo: await compute(ler, arquivo.bytes));
    }, textoDaDemora: AppLocalizations.of(context).lendoOArquivo);
  } catch (erro, pilha) {
    // Arquivo que não serve não é falha do app: só o resto vai ao Diagnóstico.
    if (erro is! ErroDePgn) relatarErro(erro, pilha, AcaoDoApp.abrirArquivo);
    if (!context.mounted) return null;
    await showDialog<void>(
      context: context,
      builder: (_) => _NaoImportou(erro is ErroDePgn ? erro : null),
    );
    return null;
  }
  if (aberto == null || !navegador.mounted) return null;
  final (:nome, arquivo: (:lido, :comPlanos, :falha)) = aberto;
  if (falha case (final erro, final pilha)) {
    // O arquivo continua importável, com os lances do rei como estão nele.
    relatarErro(erro, pilha, AcaoDoApp.importarRepertorio);
  }
  return navegador.push(
    MaterialPageRoute<int>(
      builder: (_) => TelaDeImportar(
        nomeDoArquivo: nome,
        lido: lido,
        comPlanos: comPlanos,
        importacao: importacao,
      ),
    ),
  );
}

/// "Não foi possível importar". [erro] nulo: o sistema não entregou o arquivo.
class _NaoImportou extends StatelessWidget {
  const _NaoImportou(this.erro);

  final ErroDePgn? erro;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final motivo = switch (erro) {
      null => textos.erroAoAbrirArquivo,
      ErroDePgn(tipo: TipoDeErroDePgn.semLances) => textos.erroSemLances,
      ErroDePgn(tipo: TipoDeErroDePgn.arquivoGrande) =>
        textos.erroArquivoGrande,
      ErroDePgn(tipo: TipoDeErroDePgn.muitosLances) => textos.erroMuitosLances,
      ErroDePgn(tipo: TipoDeErroDePgn.lanceIlegal, :final jogo, :final lance) =>
        textos.erroLanceIlegal(jogo ?? 1, lance ?? ''),
    };
    return AlertDialog(
      title: Text(textos.naoFoiPossivelImportar),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(motivo), Text(textos.nadaFoiImportado)],
      ),
      scrollable: true,
      actions: [
        TextButton(
          onPressed: () => fecharRota<void>(context),
          child: Text(textos.ok),
        ),
      ],
    );
  }
}
