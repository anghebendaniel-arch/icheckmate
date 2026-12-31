import '../app/versao.dart';
import '../dominio/diagnostico.dart';
import '../l10n/app_localizations.dart';

/// Nome da área na tela e no texto copiado.
String nomeDaArea(AppLocalizations textos, AreaDoDiagnostico area) =>
    switch (area) {
      AreaDoDiagnostico.repertorios => textos.areaRepertorios,
      AreaDoDiagnostico.copia => textos.areaCopia,
      AreaDoDiagnostico.aberturas => textos.areaAberturas,
      AreaDoDiagnostico.stockfish => textos.stockfish,
      AreaDoDiagnostico.partidas => textos.areaPartidas,
      AreaDoDiagnostico.outros => textos.areaOutros,
    };

/// O que o app fazia: "Ao gravar um repertório".
String nomeDaAcao(AppLocalizations textos, AcaoDoApp acao) => switch (acao) {
  AcaoDoApp.abrirRepertorios => textos.acaoAbrirRepertorios,
  AcaoDoApp.abrirResumos => textos.acaoAbrirResumos,
  AcaoDoApp.gravarRepertorio => textos.acaoGravarRepertorio,
  AcaoDoApp.abrirRepertorio => textos.acaoAbrirRepertorio,
  AcaoDoApp.gravarLance => textos.acaoGravarLance,
  AcaoDoApp.desfazerLance => textos.acaoDesfazerLance,
  AcaoDoApp.apagarLance => textos.acaoApagarLance,
  AcaoDoApp.desfazerApagar => textos.acaoDesfazerApagar,
  AcaoDoApp.escolherCapa => textos.acaoEscolherCapa,
  AcaoDoApp.gravarComentario => textos.acaoGravarComentario,
  AcaoDoApp.importarRepertorio => textos.acaoImportarRepertorio,
  AcaoDoApp.abrirProntos => textos.acaoAbrirProntos,
  AcaoDoApp.adicionarPronto => textos.acaoAdicionarPronto,
  AcaoDoApp.gravarTreino => textos.acaoGravarTreino,
  AcaoDoApp.abrirTreinos => textos.acaoAbrirTreinos,
  AcaoDoApp.copiarBanco => textos.acaoCopiarBanco,
  AcaoDoApp.carregarAberturas => textos.acaoCarregarAberturas,
  AcaoDoApp.abrirBaseDeLances => textos.acaoAbrirBaseDeLances,
  AcaoDoApp.analisarPosicao => textos.acaoAnalisarPosicao,
  AcaoDoApp.buscarPartidas => textos.acaoBuscarPartidas,
  AcaoDoApp.lerPartidas => textos.acaoLerPartidas,
  AcaoDoApp.gravarPartidas => textos.acaoGravarPartidas,
  AcaoDoApp.apagarPartidas => textos.acaoApagarPartidas,
  AcaoDoApp.abrirArquivo => textos.acaoAbrirArquivo,
  AcaoDoApp.exportarPgn => textos.acaoExportarPgn,
  AcaoDoApp.lerAreaDeTransferencia => textos.acaoLerAreaDeTransferencia,
  AcaoDoApp.lerVersao => textos.acaoLerVersao,
  AcaoDoApp.lerPreferencias => textos.acaoLerPreferencias,
  AcaoDoApp.gravarPreferencias => textos.acaoGravarPreferencias,
  AcaoDoApp.compararComRepertorio => textos.acaoCompararComRepertorio,
  AcaoDoApp.abrirPartida => textos.acaoAbrirPartida,
  AcaoDoApp.lerAnalise => textos.acaoLerAnalise,
  AcaoDoApp.gravarAnalise => textos.acaoGravarAnalise,
  AcaoDoApp.apagarAnalise => textos.acaoApagarAnalise,
  AcaoDoApp.abrirTabelaDeNiveis => textos.acaoAbrirTabelaDeNiveis,
  AcaoDoApp.analisarEmSegundoPlano => textos.acaoAnalisarEmSegundoPlano,
  AcaoDoApp.abrirPolitica => textos.acaoAbrirPolitica,
  AcaoDoApp.lerConferencia => textos.acaoLerConferencia,
  AcaoDoApp.gravarConferencia => textos.acaoGravarConferencia,
  AcaoDoApp.manterTelaAcesa => textos.acaoManterTelaAcesa,
  AcaoDoApp.medirProcessador => textos.acaoMedirProcessador,
  AcaoDoApp.usoDoApp => textos.acaoUsoDoApp,
};

/// "22/12/2026 às 14:05".
String quandoDoErro(AppLocalizations textos, DateTime quando) {
  final (:data, :hora) = dataEHoraDoErro(quando);
  return textos.dataEHora(data, hora);
}

/// O texto de "Copiar tudo": versão do app ([versao] nula = não lida), versão
/// do banco, o uso do processador ([uso]: linhasDoUso) e as 6 áreas na ordem da tela, com erro ou sem.
String textoDoDiagnostico(
  AppLocalizations textos, {
  required VersaoDoApp? versao,
  required int versaoDoBanco,
  required List<String> uso,
  required ErrosPorArea erros,
}) {
  final linhas = [
    textos.textoCopiadoTitulo,
    textos.textoCopiadoVersaoDoApp(
      versao == null
          ? textos.versaoNaoLida
          : textos.versaoEBuild(versao.versao, versao.build),
    ),
    textos.textoCopiadoVersaoDoBanco(versaoDoBanco),
    '',
    ...uso,
  ];
  for (final area in AreaDoDiagnostico.values) {
    linhas
      ..add('')
      ..add(nomeDaArea(textos, area));
    final erro = erros[area];
    if (erro == null) {
      linhas.add(textos.nenhumErroRegistrado);
    } else {
      linhas
        ..add(quandoDoErro(textos, erro.quando))
        ..add(nomeDaAcao(textos, erro.acao))
        ..add(erro.mensagem);
    }
  }
  return linhas.join('\n');
}
