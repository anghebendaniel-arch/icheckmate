// Regras do Diagnóstico (TEC-03): as áreas, o que o app fazia quando o erro
// aconteceu e o registro com o último erro de cada área, gravado em JSON
// fora do banco. A mensagem técnica chega pronta (lib/dados/mensagem_tecnica
// .dart): aqui nada lê o erro original.

import 'dart:convert';

/// Área do Diagnóstico, na ordem da tela. A chave é a do JSON gravado:
/// nunca renomear.
enum AreaDoDiagnostico {
  repertorios('repertorios_ultimo_erro'),
  copia('copia_ultimo_erro'),
  aberturas('aberturas_ultimo_erro'),
  stockfish('stockfish_ultimo_erro'),
  partidas('partidas_ultimo_erro'),
  outros('outros_ultimo_erro');

  const AreaDoDiagnostico(this.chave);

  final String chave;
}

/// O que o app fazia quando o erro aconteceu. Gravada pelo nome: nunca
/// renomear (um nome desconhecido, de outra versão do app, é ignorado).
enum AcaoDoApp {
  abrirRepertorios(AreaDoDiagnostico.repertorios),
  abrirResumos(AreaDoDiagnostico.repertorios),
  gravarRepertorio(AreaDoDiagnostico.repertorios),
  abrirRepertorio(AreaDoDiagnostico.repertorios),
  gravarLance(AreaDoDiagnostico.repertorios),
  desfazerLance(AreaDoDiagnostico.repertorios),
  apagarLance(AreaDoDiagnostico.repertorios),
  desfazerApagar(AreaDoDiagnostico.repertorios),
  escolherCapa(AreaDoDiagnostico.repertorios),
  gravarComentario(AreaDoDiagnostico.repertorios),
  importarRepertorio(AreaDoDiagnostico.repertorios),
  abrirProntos(AreaDoDiagnostico.repertorios),
  adicionarPronto(AreaDoDiagnostico.repertorios),
  gravarTreino(AreaDoDiagnostico.repertorios),
  abrirTreinos(AreaDoDiagnostico.repertorios),
  copiarBanco(AreaDoDiagnostico.copia),
  carregarAberturas(AreaDoDiagnostico.aberturas),
  abrirBaseDeLances(AreaDoDiagnostico.aberturas),
  analisarPosicao(AreaDoDiagnostico.stockfish),
  buscarPartidas(AreaDoDiagnostico.partidas),
  lerPartidas(AreaDoDiagnostico.partidas),
  gravarPartidas(AreaDoDiagnostico.partidas),
  apagarPartidas(AreaDoDiagnostico.partidas),
  compararComRepertorio(AreaDoDiagnostico.partidas),
  abrirPartida(AreaDoDiagnostico.partidas),
  lerAnalise(AreaDoDiagnostico.partidas),
  gravarAnalise(AreaDoDiagnostico.partidas),
  apagarAnalise(AreaDoDiagnostico.partidas),
  abrirTabelaDeNiveis(AreaDoDiagnostico.partidas),
  analisarEmSegundoPlano(AreaDoDiagnostico.partidas),
  abrirArquivo(AreaDoDiagnostico.outros),
  exportarPgn(AreaDoDiagnostico.outros),
  lerAreaDeTransferencia(AreaDoDiagnostico.outros),
  lerVersao(AreaDoDiagnostico.outros),
  lerPreferencias(AreaDoDiagnostico.outros),
  gravarPreferencias(AreaDoDiagnostico.outros),
  abrirPolitica(AreaDoDiagnostico.outros),
  lerConferencia(AreaDoDiagnostico.outros),
  gravarConferencia(AreaDoDiagnostico.outros),
  manterTelaAcesa(AreaDoDiagnostico.outros),
  medirProcessador(AreaDoDiagnostico.outros),

  /// Erro não previsto, que chegou ao capturador sem ação.
  usoDoApp(AreaDoDiagnostico.outros);

  const AcaoDoApp(this.area);

  final AreaDoDiagnostico area;
}

/// O último erro de uma área: data e hora do aparelho, a ação e a mensagem
/// técnica já sem dados da pessoa.
class ErroRegistrado {
  const ErroRegistrado({
    required this.quando,
    required this.acao,
    required this.mensagem,
  });

  final DateTime quando;
  final AcaoDoApp acao;
  final String mensagem;

  Map<String, Object> paraJson() => {
    'quando': quando.toIso8601String(),
    'acao': acao.name,
    'mensagem': mensagem,
  };

  /// `null` se o item não for entendido (ação de outra versão, campo
  /// faltando ou de outro tipo).
  static ErroRegistrado? deJson(Object? item) {
    if (item is! Map) return null;
    final quando = DateTime.tryParse('${item['quando']}');
    final acao = AcaoDoApp.values.asNameMap()[item['acao']];
    final mensagem = item['mensagem'];
    if (quando == null || acao == null || mensagem is! String) return null;
    return ErroRegistrado(quando: quando, acao: acao, mensagem: mensagem);
  }

  @override
  bool operator ==(Object other) =>
      other is ErroRegistrado &&
      other.quando == quando &&
      other.acao == acao &&
      other.mensagem == mensagem;

  @override
  int get hashCode => Object.hash(quando, acao, mensagem);
}

/// Último erro de cada área (área ausente = sem erro).
typedef ErrosPorArea = Map<AreaDoDiagnostico, ErroRegistrado>;

/// Lê o JSON do registro. Corrompido: sem erros. Área ou ação desconhecida:
/// só aquele item é ignorado.
ErrosPorArea errosDoJson(String texto) {
  final Object? dados;
  try {
    dados = jsonDecode(texto);
  } on FormatException {
    return {};
  }
  if (dados is! Map) return {};
  return {
    for (final area in AreaDoDiagnostico.values)
      area: ?ErroRegistrado.deJson(dados[area.chave]),
  };
}

/// JSON gravado no arquivo do registro, na ordem das áreas.
String jsonDosErros(ErrosPorArea erros) => jsonEncode({
  for (final area in AreaDoDiagnostico.values)
    area.chave: ?erros[area]?.paraJson(),
});

/// Data e hora do aparelho como o Diagnóstico as mostra: 22/12/2026 e 14:05.
({String data, String hora}) dataEHoraDoErro(DateTime quando) {
  String doisDigitos(int n) => n.toString().padLeft(2, '0');
  return (
    data:
        '${doisDigitos(quando.day)}/${doisDigitos(quando.month)}/'
        '${quando.year}',
    hora: '${doisDigitos(quando.hour)}:${doisDigitos(quando.minute)}',
  );
}
