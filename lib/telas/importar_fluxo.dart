// O caminho de "Importar arquivo PGN" até a tela de importar (P01b):
// escolher, ler fora da tela e, se não der, o aviso do que houve.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../app/escolher_arquivo.dart';
import '../app/relatar_erro.dart';
import '../dados/importacao_de_repertorio.dart';
import '../dominio/diagnostico.dart';
import '../dominio/leitor_de_pgn.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'importar_repertorio.dart';

/// Devolve o id do repertório importado; nulo se a pessoa voltou, cancelou ou
/// o arquivo não serve (com o aviso já mostrado).
Future<int?> importarArquivoPgn(
  BuildContext context, {
  required EscolherArquivo escolher,
  required ImportacaoDeRepertorio importacao,
}) async {
  final navegador = Navigator.of(context);
  final String nome;
  final PgnLido lido;
  try {
    final arquivo = await escolher();
    if (arquivo == null || !context.mounted) return null;
    nome = arquivo.nome;
    lido = await _lendo(context, arquivo.bytes);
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
  if (!navegador.mounted) return null;
  return navegador.push(
    MaterialPageRoute<int>(
      builder: (_) => TelaDeImportar(
        nomeDoArquivo: nome,
        lido: lido,
        importacao: importacao,
      ),
    ),
  );
}

/// Lê [bytes] num isolate, com a tela coberta: ninguém abre outra coisa no
/// meio. O "Lendo o arquivo…" só aparece depois de 1 s.
Future<PgnLido> _lendo(BuildContext context, Uint8List bytes) async {
  final navegador = Navigator.of(context);
  final rota = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    builder: (_) => const _Lendo(),
  );
  unawaited(navegador.push(rota));
  try {
    return await compute(lerPgnDosBytes, bytes);
  } finally {
    if (rota.isActive) navegador.removeRoute(rota);
  }
}

class _Lendo extends StatefulWidget {
  const _Lendo();

  @override
  State<_Lendo> createState() => _EstadoDaLeitura();
}

class _EstadoDaLeitura extends State<_Lendo> {
  bool _demorou = false;
  late final Timer _relogio;

  @override
  void initState() {
    super.initState();
    _relogio = Timer(
      const Duration(seconds: 1),
      () => setState(() => _demorou = true),
    );
  }

  @override
  void dispose() {
    _relogio.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: !_demorou
        ? const SizedBox.shrink()
        : ColoredBox(
            color: Colors.black54,
            child: AlertDialog(
              content: Row(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Text(AppLocalizations.of(context).lendoOArquivo),
                  ),
                ],
              ),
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
