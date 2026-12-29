// Os textos e as cores da análise completa (C02b2). Cor, etiqueta e frase saem
// todas da comparação com o normal do rating.
import 'package:material_ui/material_ui.dart';

import '../dominio/leitura_da_analise.dart';
import '../dominio/medidas_da_partida.dart';
import '../dominio/tabela_de_niveis.dart';
import '../l10n/app_localizations.dart';

Color _doTema(BuildContext context, int claro, int escuro) =>
    Color(Theme.of(context).brightness == Brightness.light ? claro : escuro);

/// A do normal também para o que não tem comparação.
Color corDaComparacao(BuildContext context, ComparacaoComORating? comparacao) =>
    switch (comparacao) {
      ComparacaoComORating.melhor => _doTema(context, 0xFF2E7D32, 0xFF81C784),
      ComparacaoComORating.pior => _doTema(context, 0xFFB26A00, 0xFFFFB866),
      _ => _doTema(context, 0xFF6F6A78, 0xFF9A94A3),
    };

/// O fundo de uma das três partes da régua (C02b5).
Color corDaParte(BuildContext context, ComparacaoComORating parte) =>
    switch (parte) {
      ComparacaoComORating.melhor => _doTema(context, 0xFFCFE6D0, 0xFF234427),
      ComparacaoComORating.pior => _doTema(context, 0xFFF3DCB8, 0xFF4A3413),
      _ => _doTema(context, 0xFFDCD8E0, 0xFF3D3A43),
    };

IconData iconeDaComparacao(ComparacaoComORating comparacao) =>
    switch (comparacao) {
      ComparacaoComORating.melhor => Icons.trending_up,
      ComparacaoComORating.igual => Icons.check,
      ComparacaoComORating.pior => Icons.trending_down,
      ComparacaoComORating.poucas => Icons.hourglass_empty,
    };

/// O bloco de uma frase: o fundo, o círculo, o ícone nele e o trecho em negrito.
({Color fundo, Color circulo, Color icone, Color trecho}) coresDaFrase(
  BuildContext context,
  ComparacaoComORating tom,
) {
  Color cor(int claro, int escuro) => _doTema(context, claro, escuro);
  final circulo = corDaComparacao(context, tom);
  return switch (tom) {
    ComparacaoComORating.melhor => (
      fundo: cor(0xFFE2F1E3, 0xFF1F3522),
      circulo: circulo,
      icone: cor(0xFFFFFFFF, 0xFF10240F),
      trecho: cor(0xFF1B5E20, 0xFFA5D6A7),
    ),
    ComparacaoComORating.pior => (
      fundo: cor(0xFFFBEBD3, 0xFF3B2A12),
      circulo: circulo,
      icone: cor(0xFFFFFFFF, 0xFF2B1B00),
      trecho: cor(0xFF8A5000, 0xFFFFCC91),
    ),
    _ => (
      fundo: cor(0xFFECE9F0, 0xFF2B2930),
      circulo: circulo,
      icone: cor(0xFFFFFFFF, 0xFF1D1B20),
      trecho: cor(0xFF49454F, 0xFFCAC4D0),
    ),
  };
}

Color corNaEtiqueta(BuildContext context) =>
    _doTema(context, 0xFFFFFFFF, 0xFF141218);

String nomeDaMedida(AppLocalizations textos, MedidaDaPartida medida) =>
    switch (medida) {
      MedidaDaPartida.abertura => textos.medidaAbertura,
      MedidaDaPartida.errosGraves => textos.medidaErrosGraves,
      MedidaDaPartida.meioJogo => textos.medidaMeioJogo,
      MedidaDaPartida.finalDaPartida => textos.medidaFinal,
      MedidaDaPartida.punir => textos.medidaPunir,
      MedidaDaPartida.converter => textos.medidaConverter,
      MedidaDaPartida.salvar => textos.medidaSalvar,
      MedidaDaPartida.relogio => textos.medidaRelogio,
    };

String unidadeDaMedida(AppLocalizations textos, MedidaDaPartida medida) =>
    switch (medida) {
      MedidaDaPartida.abertura ||
      MedidaDaPartida.meioJogo ||
      MedidaDaPartida.finalDaPartida => textos.unidadeErros,
      MedidaDaPartida.errosGraves => textos.unidadeErrosGraves,
      MedidaDaPartida.punir => textos.unidadePunir,
      MedidaDaPartida.converter => textos.unidadeConverter,
      MedidaDaPartida.salvar => textos.unidadeSalvar,
      MedidaDaPartida.relogio => textos.unidadeRelogio,
    };

/// "3,9"; "–" sem nenhum caso.
String soONumero(
  AppLocalizations textos,
  MedidaDaPartida medida,
  double? taxa,
) => taxa == null ? textos.semPontos : numeroEm100(medida, taxa);

/// "3,9 erros em 100 lances"; "–" sem nenhum caso.
String numeroDaMedida(AppLocalizations textos, MedidaLida lida) =>
    _comUnidade(textos, lida, unidadeDaMedida(textos, lida.medida));

/// O das linhas do cartão (C02b5): "6,6 em 100 lances", "58 de 100".
String numeroCurto(AppLocalizations textos, MedidaLida lida) =>
    _comUnidade(textos, lida, switch (lida.medida) {
      MedidaDaPartida.errosGraves => textos.unidadeCurtaDosErrosGraves,
      MedidaDaPartida.punir ||
      MedidaDaPartida.converter ||
      MedidaDaPartida.salvar => textos.unidadeCurtaDe100,
      final outra => unidadeDaMedida(textos, outra),
    });

String _comUnidade(AppLocalizations textos, MedidaLida lida, String unidade) =>
    switch (lida.total.taxa) {
      null => textos.semPontos,
      final taxa => textos.numeroEUnidade(
        numeroEm100(lida.medida, taxa),
        unidade,
      ),
    };

/// "1800 a 2000", "1400 ou menos" ou "1900 ou mais".
String faixaNaTela(AppLocalizations textos, FaixaDoNivel faixa, int rating) =>
    switch (emCentenas(faixa, rating)) {
      (de: final de?, ate: final ate?) => textos.faixaDeRatings(de, ate),
      (de: _, ate: final ate?) => textos.faixaOuMenos(ate),
      (de: final de, ate: _) => textos.faixaOuMais(de!),
    };

/// "melhor que o normal"; nulo sem comparação.
String? comoEstaDoNormal(
  AppLocalizations textos,
  ComparacaoComORating? comparacao,
) => switch (comparacao) {
  ComparacaoComORating.melhor => textos.melhorQueONormal,
  ComparacaoComORating.igual => textos.noNormal,
  ComparacaoComORating.pior => textos.piorQueONormal,
  ComparacaoComORating.poucas || null => null,
};

/// A etiqueta do detalhe; nula sem comparação.
String? etiquetaDaMedida(
  AppLocalizations textos,
  ComparacaoComORating? comparacao,
) => switch (comparacao) {
  ComparacaoComORating.melhor => textos.etiquetaMelhor,
  ComparacaoComORating.igual => textos.etiquetaNormal,
  ComparacaoComORating.pior => textos.etiquetaPior,
  ComparacaoComORating.poucas || null => null,
};

/// "Abertura, 3,9 erros em 100 lances, melhor que o normal, nível de 1800 a
/// 2000".
String linhaParaOLeitor(AppLocalizations textos, MedidaLida lida, int rating) {
  final nome = nomeDaMedida(textos, lida.medida);
  final numero = numeroDaMedida(textos, lida);
  final como = lida.poucas
      ? textos.poucasPartidas
      : comoEstaDoNormal(textos, lida.comparacao);
  if (como == null) return textos.linhaLidaSemComo(nome, numero);
  final faixa = lida.faixa;
  return textos.linhaLida(
    nome,
    numero,
    faixa == null
        ? como
        : textos.comoComNivel(como, faixaNaTela(textos, faixa, rating)),
  );
}

/// O que a tela diz em palavras; o que está entre ** vai em negrito.
typedef FraseDaAnalise = ({
  ComparacaoComORating tom,
  IconData icone,
  String texto,
});

/// As medidas que fogem do normal, ou uma frase só. Vazia sem a tabela.
List<FraseDaAnalise> frasesDaAnalise(
  AppLocalizations textos,
  LeituraDaAnalise leitura,
) {
  if (leitura.tabela == null) return const [];
  if (leitura.soPoucas) {
    return [
      (
        tom: ComparacaoComORating.igual,
        icone: iconeDaComparacao(ComparacaoComORating.poucas),
        texto: textos.frasePoucas,
      ),
    ];
  }
  if (leitura.asQueFogem.isEmpty) {
    return [
      (
        tom: ComparacaoComORating.igual,
        icone: iconeDaComparacao(ComparacaoComORating.igual),
        texto: textos.fraseNoNivel,
      ),
    ];
  }
  return [
    for (final lida in leitura.asQueFogem)
      (
        tom: lida.comparacao!,
        icone: iconeDaComparacao(lida.comparacao!),
        texto: _frase(textos, lida, leitura.rating.valor),
      ),
  ];
}

String _frase(AppLocalizations textos, MedidaLida lida, int rating) {
  final como = comoEstaDoNormal(textos, lida.comparacao)!;
  final faixa = switch (lida.faixa) {
    null => null,
    final faixa => faixaNaTela(textos, faixa, rating),
  };
  return switch (lida.medida) {
    MedidaDaPartida.abertura =>
      faixa == null
          ? textos.fraseDaAberturaSemNivel(como)
          : textos.fraseDaAbertura(faixa),
    MedidaDaPartida.errosGraves =>
      faixa == null
          ? textos.fraseDosErrosGravesSemNivel(como)
          : textos.fraseDosErrosGraves(faixa),
    MedidaDaPartida.meioJogo => textos.fraseDoMeioJogo(como),
    MedidaDaPartida.punir => textos.fraseDePunir(como),
    MedidaDaPartida.finalDaPartida => textos.fraseDoFinal(como),
    MedidaDaPartida.converter => textos.fraseDeConverter(como),
    MedidaDaPartida.salvar => textos.fraseDeSalvar(como),
    MedidaDaPartida.relogio => textos.fraseDoRelogio(como),
  };
}

/// Embaixo do número, no detalhe. Sem a tabela, só a conta da pessoa; nula se
/// não há o que dizer.
String? explicacaoDaMedida(
  AppLocalizations textos,
  MedidaLida lida,
  RatingDaPessoa rating,
) {
  if (lida.poucas) return textos.frasePoucas;
  final normal = lida.normal == null
      ? null
      : numeroEm100(lida.medida, lida.normal!);
  final ContagemDaMedida(somaX: x, somaN: n) = lida.total;
  if (lida.medida.temNivel) {
    if (normal == null) return null;
    final faixa = lida.faixa;
    if (lida.foge && faixa != null) {
      return textos.jogandoComo(faixaNaTela(textos, faixa, rating.valor));
    }
    final (doNormal, comoEles) = lida.medida == MedidaDaPartida.abertura
        ? (textos.normalDaAbertura(normal), textos.aberturaComoEles)
        : (textos.normalDosErrosGraves(normal), textos.errosGravesComoEles);
    return lida.foge ? doNormal : textos.duasFrases(doNormal, comoEles);
  }
  if (n == 0) return null;
  final (conta, doNormal) = switch (lida.medida) {
    MedidaDaPartida.meioJogo => (
      textos.contaDoMeioJogo(x, n),
      textos.normalDeErrar,
    ),
    MedidaDaPartida.punir => (textos.contaDePunir(x, n), textos.normalDePunir),
    MedidaDaPartida.converter => (
      textos.contaDeConverter(x, n),
      textos.normalDeConverter,
    ),
    MedidaDaPartida.salvar => (
      textos.contaDeSalvar(x, n),
      textos.normalDeSalvar,
    ),
    MedidaDaPartida.relogio => (
      textos.contaDoRelogio(x, n),
      textos.normalDoRelogio,
    ),
    _ => (textos.contaDoFinal(x, n), textos.normalDeErrar),
  };
  return normal == null ? conta : textos.duasFrases(conta, doNormal(normal));
}

/// "Com 170 partidas, a margem é de 7. A diferença de 2 pode ser sorte."
String margemNaTela(AppLocalizations textos, MedidaLida lida) {
  final (:margem, :diferenca, :menorQue, :podeSerSorte) = diferencaNaTela(lida);
  final n = lida.total.somaN;
  return textos.duasFrases(
    switch (lida.medida) {
      MedidaDaPartida.converter ||
      MedidaDaPartida.salvar => textos.margemDePartidas(n, margem),
      MedidaDaPartida.punir => textos.margemDeErrosGraves(n, margem),
      _ => textos.margemDeLances(n, margem),
    },
    switch (diferenca) {
      null when podeSerSorte => textos.diferencaMenorQue(menorQue),
      final d? when podeSerSorte => textos.diferencaPodeSerSorte(d),
      final d? when d != margem => textos.diferencaMaior(d),
      _ => textos.diferencaPoucoMaior,
    },
  );
}

/// O título do 2º cartão do detalhe.
String tituloDaComparacao(AppLocalizations textos, MedidaDaPartida medida) =>
    switch (medida) {
      MedidaDaPartida.abertura => textos.errosPorRating,
      MedidaDaPartida.errosGraves => textos.errosGravesPorRating,
      MedidaDaPartida.meioJogo ||
      MedidaDaPartida.finalDaPartida => textos.em100Lances,
      MedidaDaPartida.punir => textos.em100Punidos,
      MedidaDaPartida.converter => textos.em100ComVantagem,
      MedidaDaPartida.salvar => textos.em100Perdidas,
      MedidaDaPartida.relogio => textos.em100ComPoucoTempo,
    };

/// O 3º cartão do detalhe.
String oQueContaNaMedida(AppLocalizations textos, MedidaLida lida) {
  final n = lida.total.somaN;
  String comErro(String conta) => textos.duasFrases(conta, textos.oQueEErro);
  return switch (lida.medida) {
    MedidaDaPartida.abertura => comErro(
      textos.contaNaAbertura(textos.lancesContados(n)),
    ),
    MedidaDaPartida.meioJogo => comErro(
      textos.contaNoMeioJogo(textos.lancesContados(n)),
    ),
    MedidaDaPartida.finalDaPartida => comErro(
      textos.contaNoFinal(textos.lancesContados(n)),
    ),
    MedidaDaPartida.errosGraves => textos.contaNosErrosGraves(n),
    MedidaDaPartida.punir => textos.contaEmPunir(textos.vezesContadas(n)),
    MedidaDaPartida.converter => textos.contaEmConverter,
    MedidaDaPartida.salvar => textos.contaEmSalvar,
    MedidaDaPartida.relogio => textos.contaNoRelogio,
  };
}
