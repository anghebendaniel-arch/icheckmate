/// A conta dos níveis de uma abertura em Aprender (R14, R14b).
library;

import 'aberturas.dart';
import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'consulta_da_base.dart';
import 'descida_das_variantes.dart';
import 'montagem_do_repertorio.dart';
import 'niveis_da_abertura.dart';
import 'nome_da_variante.dart';
import 'nome_dado_pelo_app.dart';
import 'plano.dart' show vezDaCor;
import 'sugestoes_da_montagem.dart';

/// A conta do [mapa], uma posição por [passo]: a tela para no meio dela para não
/// travar. Primeiro, o que entra pela chance; depois, a descida de cada variante
/// até o lance mínimo do nível (R14b). [ate]: o último nível que interessa. Nas [puladas], a conta não segue.
class ContaDosNiveis {
  ContaDosNiveis(
    this.montagem,
    this.arvore, {
    required this.aberturas,
    this.ate = NivelDaAbertura.diamante,
    Set<String> puladas = const {},
  }) : _puladas = puladas {
    _andar = montagem.andar(
      arvore,
      corte: ate.corte,
      responder: (pergunta) {
        if (puladas.contains(pergunta.chave)) return null;
        final lance = primeiraSugestao(
          montagem.consulta,
          pergunta,
          arvore,
        )?.lance;
        if (lance != null) _sugeridos[pergunta.chave] = lance;
        return lance;
      },
    );
  }

  final MontagemDoRepertorio montagem;
  final ArvoreDoRepertorio arvore;
  final BaseDeAberturas aberturas;
  final NivelDaAbertura ate;
  final Set<String> _puladas;
  late final AndarDaMontagem _andar;
  final Map<String, LanceDaMontagem> _sugeridos = {};

  /// As variantes na ordem em que descem, que decide o que cada nível ensina. A do
  /// [mapa] é outra: as do livro primeiro (R14e).
  late final DescidaDasVariantes descida = DescidaDasVariantes(
    _pelaChance(),
    consulta: montagem.consulta,
    arvore: arvore,
    ate: ate,
    puladas: _puladas,
  );

  /// Falso: acabou, e o [mapa] está pronto.
  bool passo() => _andar.passo() || descida.passo();

  MapaDosNiveis deUmaVez() {
    while (passo()) {}
    return mapa;
  }

  late final MapaDosNiveis mapa = _montar();

  MapaDosNiveis _montar() {
    final repetidos = curtosRepetidos(
      descida.pelaChance.values.expand((v) => v.keys),
    );
    final nomes = nomesDadosPeloApp(
      {
        for (final v in descida.variantes.values.expand((v) => v))
          if (v.nome.familia.isEmpty) v.nome: v.comeco.caminho,
      },
      montagem.comeco.caminho.length,
      montagem.cor,
    );
    final variantes = <NivelDaAbertura, List<VarianteDoNivel>>{};
    for (final MapEntry(key: nivel, value: doNivel)
        in descida.variantes.entries) {
      variantes[nivel] = List.unmodifiable([
        for (final v in [
          ...doNivel.where((v) => v.noLivro),
          ...doNivel.where((v) => !v.noLivro),
        ])
          VarianteDoNivel(
            nivel: nivel,
            cor: montagem.cor,
            nome: v.nome,
            nomeNaTela: nomeNaTela(v.nome, repetidos),
            nomeDoApp: nomes[v.nome],
            noLivro: v.noLivro,
            posicoes: List.unmodifiable(v.posicoes),
            chance: v.comeco.chance,
            antes: List.unmodifiable([
              for (final outras in variantes.values)
                ...outras.where((o) => o.nome == v.nome),
            ]),
          ),
      ]);
    }
    return MapaDosNiveis(montagem, arvore, Map.unmodifiable(variantes));
  }

  /// As posições de cada nível, da maior chance para a menor.
  PosicoesPorNivel _pelaChance() {
    final minhas = [
      for (final p in _andar.percurso.posicoes)
        if (vezDaCor(p.chave, montagem.cor) && _continua(p.chave)) p,
    ];
    final proprios = _nomesProprios(minhas);
    final doTronco = _donosDoTronco(minhas, proprios);
    final daPartida = montagem.comeco.caminho.length;
    final PosicoesPorNivel porNivel = {
      for (final n in NivelDaAbertura.values) n: {},
    };
    for (final p in minhas) {
      final nivel = NivelDaAbertura.daChance(p.chance)!;
      final proprio = proprios[p.chave];
      final dono = proprio == null ? doTronco[p.chave] : null;
      final nome =
          proprio ?? dono ?? nomePeloLance(p.caminho, daPartida, montagem.cor);
      (porNivel[nivel]![nome] ??= []).add(
        PosicaoDaVariante(
          p,
          guardados: arvore.guardadosEm(p.chave),
          sugerido: _sugeridos[p.chave],
          doTronco: dono != null,
        ),
      );
    }
    return porNivel;
  }

  bool _continua(String chave) => montagem.consulta.segue(chave);
  Map<String, NomeDaVariante> _nomesProprios(List<PosicaoDaMontagem> minhas) {
    final partida = aberturas.daLinhaDeChaves(montagem.comeco.chaves);
    final daLista = nomeNaListaDeAberturas(
      montagem.comeco.caminho,
      montagem.cor,
    );
    return {
      for (final p in minhas)
        p.chave: ?nomeProprio(
          aberturas.daLinhaDeChaves(p.chaves),
          partida,
          daLista: daLista,
        ),
    };
  }

  /// Para cada posição sem nome, a variante mais provável que passa por ela, do
  /// mesmo nível ou de um anterior.
  Map<String, NomeDaVariante> _donosDoTronco(
    List<PosicaoDaMontagem> minhas,
    Map<String, NomeDaVariante> proprios,
  ) {
    final donos = <String, NomeDaVariante>{};
    for (final p in minhas) {
      final nome = proprios[p.chave];
      if (nome == null) continue;
      final nivel = NivelDaAbertura.daChance(p.chance)!;
      for (var antes = p.anterior; antes != null; antes = antes.anterior) {
        if (proprios.containsKey(antes.chave)) continue;
        // A conta anda para trás: dali em diante, só níveis de antes do dela.
        if (NivelDaAbertura.daChance(antes.chance)! != nivel) break;
        donos.putIfAbsent(antes.chave, () => nome);
      }
    }
    return donos;
  }
}
