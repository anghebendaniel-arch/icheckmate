/// Como se chama uma variante em Aprender (R14).
library;

import 'aberturas.dart';
import 'aberturas_para_montar.dart';
import 'consulta_da_base.dart';
import 'linha_do_estudo.dart';
import 'plano.dart' show vezDaCor;
import 'repertorio.dart';

/// Quem é a variante: duas famílias nunca dividem uma, mesmo com o nome [curto]
/// igual ("Advance Variation", da French e da Caro-Kann). Sem família, é a do
/// lance do adversário ("2. Nf3").
typedef NomeDaVariante = ({String familia, String curto});

/// A da própria posição de partida. O texto é da tela.
const NomeDaVariante primeiroLance = (familia: '', curto: '');

/// O nome próprio de uma posição, pela [abertura] dela e a [partida]: a 1ª parte
/// da ramificação ou, se ela é a de partida, a 2ª; sem ramificação, a família.
/// Nulo se não diz nada de novo, como o nome [daLista] da própria abertura.
NomeDaVariante? nomeProprio(
  Abertura? abertura,
  Abertura? partida, {
  String? daLista,
}) {
  if (abertura == null) return null;
  final familia = abertura.familia;
  final (primeira, segunda) = _partes(abertura.ramificacao);
  final (primeiraDaPartida, segundaDaPartida) = _partes(
    partida?.ramificacao ?? '',
  );
  final String curto;
  if (familia != partida?.familia || primeira != primeiraDaPartida) {
    curto = primeira.isEmpty ? familia : primeira;
  } else {
    if (segunda.isEmpty || segunda == segundaDaPartida) return null;
    curto = segunda;
  }
  return curto == daLista ? null : (familia: familia, curto: curto);
}

(String, String) _partes(String ramificacao) {
  final i = ramificacao.indexOf(',');
  return i < 0
      ? (ramificacao, '')
      : (
          ramificacao.substring(0, i).trim(),
          ramificacao.substring(i + 1).trim(),
        );
}

/// O nome, em "Montar com ajuda", da abertura que parte desta [linha]; nulo se
/// ela não está na lista.
String? nomeNaListaDeAberturas(
  Iterable<LanceDaMontagem> linha,
  CorDoRepertorio cor,
) {
  final ucis = [for (final l in linha) l.uci].join(' ');
  return aberturasParaMontar
      .where(
        (a) => a.cor == cor && a.lances.map((l) => l.uci).join(' ') == ucis,
      )
      .firstOrNull
      ?.nome;
}

/// A variante sem nome próprio: o 1º lance do adversário depois dos [daPartida]
/// primeiros lances do [caminho].
NomeDaVariante nomePeloLance(
  List<LanceDaMontagem> caminho,
  int daPartida,
  CorDoRepertorio cor,
) {
  for (var i = daPartida; i < caminho.length; i++) {
    if (vezDaCor(caminho[i].origem, cor)) continue;
    return (familia: '', curto: lanceNumerado(i, caminho[i].san));
  }
  return primeiroLance;
}

/// Os nomes curtos que vêm de mais de uma família entre os [nomes]: na tela,
/// levam a família.
Set<String> curtosRepetidos(Iterable<NomeDaVariante> nomes) {
  final familias = <String, String>{};
  return {
    for (final n in nomes)
      if (familias.putIfAbsent(n.curto, () => n.familia) != n.familia) n.curto,
  };
}

/// "Advance Variation" ou, com o curto entre os [repetidos], "French Defense:
/// Advance Variation".
String nomeNaTela(NomeDaVariante nome, Set<String> repetidos) =>
    nome.curto == nome.familia ||
        nome.familia.isEmpty ||
        !repetidos.contains(nome.curto)
    ? nome.curto
    : '${nome.familia}: ${nome.curto}';
