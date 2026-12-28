/// O arquivo da análise completa (C02b2): o que o Stockfish viu em cada partida.
/// Nada das medidas fica nele: elas se calculam daqui, por [medidasDaPartida].
library;

import 'dart:convert';

import 'medidas_da_partida.dart';
import 'partida_online.dart';
import 'regua_da_perda.dart';
import 'saida_do_motor.dart';

/// Uma posição que o Stockfish viu: a avaliação e a melhor linha, em UCI, vazia
/// quando o jogo acabou. A linha fica guardada para reconhecer motivos táticos
/// sem analisar de novo; aqui só o 1º lance conta.
typedef PosicaoVista = ({Avaliacao avaliacao, List<String> linha});

/// Quantos meios-lances da melhor linha ficam guardados.
const lancesDaLinhaGuardada = 5;

/// Uma partida no arquivo: as posições em ordem, separadas por "|", cada uma
/// "35 e2e4 e7e5" (centipeões, das brancas) ou "#-3 d8h4" (mate). Fica em texto
/// na memória também: gravar não monta tudo de novo.
typedef TextoDaVista = String;

/// A partida que o Stockfish não aceita: conta como vista, e não nas medidas.
const TextoDaVista deFora = '';

TextoDaVista textoDaVista(List<PosicaoVista> posicoes) => [
  for (final (:avaliacao, :linha) in posicoes)
    [
      if (avaliacao.mateEm case final mate?)
        '#$mate'
      else
        '${avaliacao.centipeoes}',
      ...linha,
    ].join(' '),
].join('|');

/// Texto estragado lança [FormatException].
List<PosicaoVista> posicoesDoTexto(TextoDaVista texto) => [
  for (final posicao in texto.split('|')) _posicao(posicao.split(' ')),
];

PosicaoVista _posicao(List<String> partes) {
  final numero = partes.first;
  return (
    avaliacao: numero.startsWith('#')
        ? Avaliacao.mate(int.parse(numero.substring(1)))
        : Avaliacao.centipeoes(int.parse(numero)),
    linha: partes.sublist(1),
  );
}

/// As medidas de [partida], pelo que o arquivo diz dela. Nulas se o texto não é
/// dela (outro número de posições) ou não se lê: a partida é refeita.
ContagemDasMedidas? medidasDaVista(PartidaOnline partida, TextoDaVista texto) {
  if (texto == deFora) return nenhumaMedida;
  try {
    final posicoes = posicoesDoTexto(texto);
    if (posicoes.length != partida.sans.length + 1) return null;
    return medidasDaPartida(partida, [
      for (final (:avaliacao, :linha) in posicoes)
        (avaliacao: avaliacao, melhorLance: linha.firstOrNull),
    ]);
  } on FormatException {
    return null;
  }
}

/// O conteúdo do arquivo. [vistas]: pelo endereço da partida.
typedef AnaliseGuardada = ({
  Map<String, TextoDaVista> vistas,
  DateTime? terminouEm,
});

const AnaliseGuardada nenhumaAnalise = (vistas: {}, terminouEm: null);

const _versaoDoArquivo = 1;

String jsonDaAnalise(AnaliseGuardada analise) => jsonEncode({
  'versao': _versaoDoArquivo,
  'nos': nosPorPosicao,
  'terminou': analise.terminouEm?.millisecondsSinceEpoch,
  'partidas': analise.vistas,
});

/// Outra versão ou outro número de nós: do zero. Cortado ou com um campo errado
/// lança [FormatException].
AnaliseGuardada analiseDoJson(String texto) {
  final dados = jsonDecode(texto);
  if (dados is! Map) throw const FormatException('Análise sem o objeto');
  if (dados['versao'] != _versaoDoArquivo || dados['nos'] != nosPorPosicao) {
    return nenhumaAnalise;
  }
  final terminou = dados['terminou'];
  final partidas = dados['partidas'];
  if (partidas is! Map ||
      partidas.values.any((v) => v is! String) ||
      (terminou != null && terminou is! int)) {
    throw const FormatException('Análise com um campo errado');
  }
  return (
    vistas: partidas.cast<String, String>(),
    terminouEm: terminou == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(terminou as int),
  );
}

/// Fora da tela: as medidas das partidas já vistas, pelo endereço. A que não
/// serve fica de fora da resposta.
Map<String, ContagemDasMedidas> medirVistas(
  ({List<PartidaOnline> partidas, Map<String, TextoDaVista> vistas}) pedido,
) => {
  for (final partida in pedido.partidas)
    if (pedido.vistas[partida.endereco] case final texto?)
      partida.endereco: ?medidasDaVista(partida, texto),
};
