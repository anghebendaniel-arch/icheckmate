/// Uma partida do Chess.com ou do Lichess (C02a), só com o que o app guarda: o
/// nome do adversário não entra em lugar nenhum. E o que fica no arquivo.
library;

import 'dart:convert';

import 'repertorio.dart';

/// Os sites de onde as partidas vêm. [texto] vai no arquivo: nunca renomear.
enum SiteDePartidas {
  chessCom('chess_com'),
  lichess('lichess');

  const SiteDePartidas(this.texto);

  final String texto;
}

enum ResultadoDaPartida { vitoria, empate, derrota }

/// Como a partida acabou: o motivo de quem perdeu.
enum FimDaPartida { desistencia, mate, tempo, saiu, outro, empate }

enum RitmoDaPartida { blitz, rapida, classica }

/// Quantas partidas o app guarda de cada site, e quantas as telas usam dos dois
/// juntos.
const limiteDePartidas = 300;

/// Pelo menos 2 lances de cada lado.
const minimoDeMeiosLances = 4;

class PartidaOnline {
  const PartidaOnline({
    required this.site,
    required this.endereco,
    required this.data,
    required this.cor,
    required this.resultado,
    required this.fim,
    required this.ritmo,
    required this.segundosIniciais,
    required this.acrescimo,
    required this.meuRating,
    required this.ratingDele,
    required this.meuBerserk,
    required this.berserkDele,
    required this.sans,
    required this.relogios,
  });

  final SiteDePartidas site;

  /// O da partida no site: é o que a distingue das outras.
  final String endereco;

  /// Em UTC. No Lichess, quando ela começou; no Chess.com, quando acabou.
  final DateTime data;

  /// A cor da pessoa.
  final CorDoRepertorio cor;
  final ResultadoDaPartida resultado;
  final FimDaPartida fim;
  final RitmoDaPartida ritmo;
  final int segundosIniciais;

  /// Em segundos.
  final int acrescimo;
  final int meuRating;
  final int ratingDele;
  final bool meuBerserk;
  final bool berserkDele;
  final List<String> sans;

  /// O relógio de quem jogou, depois de cada lance, em centésimos de segundo.
  /// Vazia sem relógio.
  final List<int> relogios;

  Map<String, Object> paraJson() => {
    'site': site.texto,
    'endereco': endereco,
    'data': data.millisecondsSinceEpoch,
    'cor': cor.name,
    'resultado': resultado.name,
    'fim': fim.name,
    'ritmo': ritmo.name,
    'inicial': segundosIniciais,
    'acrescimo': acrescimo,
    'meu_rating': meuRating,
    'rating_dele': ratingDele,
    'meu_berserk': meuBerserk,
    'berserk_dele': berserkDele,
    'lances': sans.join(' '),
    'relogios': relogios,
  };

  /// Lança se algum campo falta ou é de outro tipo.
  factory PartidaOnline.doJson(Map<Object?, Object?> json) => PartidaOnline(
    site: SiteDePartidas.values.firstWhere((s) => s.texto == json['site']),
    endereco: json['endereco']! as String,
    data: DateTime.fromMillisecondsSinceEpoch(
      json['data']! as int,
      isUtc: true,
    ),
    cor: CorDoRepertorio.values.byName(json['cor']! as String),
    resultado: ResultadoDaPartida.values.byName(json['resultado']! as String),
    fim: FimDaPartida.values.byName(json['fim']! as String),
    ritmo: RitmoDaPartida.values.byName(json['ritmo']! as String),
    segundosIniciais: json['inicial']! as int,
    acrescimo: json['acrescimo']! as int,
    meuRating: json['meu_rating']! as int,
    ratingDele: json['rating_dele']! as int,
    meuBerserk: json['meu_berserk']! as bool,
    berserkDele: json['berserk_dele']! as bool,
    sans: (json['lances']! as String).split(' '),
    relogios: (json['relogios']! as List).cast<int>().toList(),
  );
}

/// As partidas de uma conta, da mais nova para a mais velha.
class PartidasDaConta {
  const PartidasDaConta({required this.nome, required this.partidas});

  /// O nome de usuário, como a pessoa escreveu.
  final String nome;
  final List<PartidaOnline> partidas;
}

/// O que o app tem guardado, por site.
typedef PartidasGuardadas = Map<SiteDePartidas, PartidasDaConta>;

const _versaoDoArquivo = 1;

String jsonDasPartidas(PartidasGuardadas guardadas) => jsonEncode({
  'versao': _versaoDoArquivo,
  'contas': {
    for (final MapEntry(key: site, value: conta) in guardadas.entries)
      site.texto: {
        'nome': conta.nome,
        'partidas': [for (final p in conta.partidas) p.paraJson()],
      },
  },
});

/// O conteúdo do arquivo. Outra versão: vazio. Estragado: lança
/// [FormatException].
PartidasGuardadas partidasDoJson(String texto) {
  final dados = jsonDecode(texto);
  if (dados is! Map) throw const FormatException('Partidas sem o objeto');
  if (dados['versao'] != _versaoDoArquivo) return {};
  final contas = dados['contas'];
  if (contas is! Map) throw const FormatException('Partidas sem as contas');
  try {
    return {
      for (final site in SiteDePartidas.values)
        if (contas[site.texto] case final Map<Object?, Object?> conta)
          site: PartidasDaConta(
            nome: conta['nome']! as String,
            partidas: [
              for (final p in conta['partidas']! as List)
                PartidaOnline.doJson(p as Map<Object?, Object?>),
            ],
          ),
    };
  } catch (_) {
    // Qualquer campo de outro tipo: a mensagem do erro poderia trazer o valor.
    throw const FormatException('Partidas com um campo errado');
  }
}

/// Da mais nova para a mais velha; na mesma hora, pelo endereço.
int daMaisNova(PartidaOnline a, PartidaOnline b) {
  final porData = b.data.compareTo(a.data);
  return porData != 0 ? porData : a.endereco.compareTo(b.endereco);
}

/// As [limiteDePartidas] mais novas de [partidas], sem repetir o endereço.
List<PartidaOnline> asMaisNovas(Iterable<PartidaOnline> partidas) {
  final porEndereco = {for (final p in partidas) p.endereco: p};
  return (porEndereco.values.toList()..sort(daMaisNova))
      .take(limiteDePartidas)
      .toList();
}

/// O nome de usuário como o app o usa: sem espaços nas pontas nem o "@".
String limparConta(String nome) {
  final limpo = nome.trim();
  return limpo.startsWith('@') ? limpo.substring(1).trim() : limpo;
}

final _conta = RegExp(r'^[A-Za-z0-9_-]{2,30}$');

bool contaValida(String nome) => _conta.hasMatch(nome);

/// Os sites não diferenciam maiúsculas.
bool mesmaConta(String a, String b) => a.toLowerCase() == b.toLowerCase();
