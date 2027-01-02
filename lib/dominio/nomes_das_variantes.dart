/// De que variante é cada posição da pessoa e como as variantes se chamam na
/// tela: as regras que as medalhas (R14) e o Livro (R17) dividem.
library;

import 'aberturas.dart';
import 'montagem_do_repertorio.dart';
import 'niveis_da_abertura.dart';
import 'nome_da_variante.dart';
import 'nome_dado_pelo_app.dart';

/// A variante de uma posição. [doTronco]: ela não tem nome próprio, e é da
/// variante por estar no caminho dela.
typedef DonaDaPosicao = ({NomeDaVariante nome, bool doTronco});

/// As donas das posições [minhas], da maior chance para a menor: pelo nome
/// próprio; sem ele, a variante mais provável que passa por ela; sem nenhuma, o
/// lance do adversário.
Map<String, DonaDaPosicao> donasDasPosicoes(
  List<PosicaoDaMontagem> minhas,
  MontagemDoRepertorio montagem,
  BaseDeAberturas aberturas,
) {
  final proprios = _nomesProprios(minhas, montagem, aberturas);
  final doTronco = _donosDoTronco(minhas, proprios);
  final daPartida = montagem.comeco.caminho.length;
  return {
    for (final p in minhas)
      p.chave: switch ((proprios[p.chave], doTronco[p.chave])) {
        (final nome?, _) => (nome: nome, doTronco: false),
        (null, final nome?) => (nome: nome, doTronco: true),
        _ => (
          nome: nomePeloLance(p.caminho, daPartida, montagem.cor),
          doTronco: false,
        ),
      },
  };
}

Map<String, NomeDaVariante> _nomesProprios(
  List<PosicaoDaMontagem> minhas,
  MontagemDoRepertorio montagem,
  BaseDeAberturas aberturas,
) {
  final partida = aberturas.daLinhaDeChaves(montagem.comeco.chaves);
  final daLista = nomeNaListaDeAberturas(montagem.comeco.caminho, montagem.cor);
  return {
    for (final p in minhas)
      p.chave: ?nomeProprio(
        aberturas.daLinhaDeChaves(p.chaves),
        partida,
        daLista: daLista,
      ),
  };
}

/// Para cada posição sem nome, a variante mais provável que passa por ela no mesmo
/// corte dos níveis; abaixo do último, que só o Livro alcança, é mais um corte.
Map<String, NomeDaVariante> _donosDoTronco(
  List<PosicaoDaMontagem> minhas,
  Map<String, NomeDaVariante> proprios,
) {
  final donos = <String, NomeDaVariante>{};
  for (final p in minhas) {
    final nome = proprios[p.chave];
    if (nome == null) continue;
    final nivel = NivelDaAbertura.daChance(p.chance);
    for (var antes = p.anterior; antes != null; antes = antes.anterior) {
      if (proprios.containsKey(antes.chave)) continue;
      // A conta anda para trás: dali em diante, só cortes mais comuns.
      if (NivelDaAbertura.daChance(antes.chance) != nivel) break;
      donos.putIfAbsent(antes.chave, () => nome);
    }
  }
  return donos;
}

/// Os textos das variantes [todas] de uma abertura: os curtos que se repetem levam
/// a família, e as sem nome próprio, o que o app dá pelo caminho dos [comecos].
class NomesNaTela {
  NomesNaTela(
    Iterable<NomeDaVariante> todas, {
    required Map<NomeDaVariante, PosicaoDaMontagem> comecos,
    required MontagemDoRepertorio montagem,
  }) : _repetidos = curtosRepetidos(todas),
       doApp = nomesDadosPeloApp(
         {
           for (final MapEntry(key: nome, value: comeco) in comecos.entries)
             if (nome.familia.isEmpty) nome: comeco.caminho,
         },
         montagem.comeco.caminho.length,
         montagem.cor,
       );

  final Set<String> _repetidos;
  final Map<NomeDaVariante, NomeDadoPeloApp> doApp;

  String de(NomeDaVariante nome) => nomeNaTela(nome, _repetidos);
}
