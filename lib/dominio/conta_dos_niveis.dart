/// A conta dos níveis de uma abertura em Aprender (R14, R14b).
library;

import 'aberturas.dart';
import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'consulta_da_base.dart';
import 'descida_das_variantes.dart';
import 'montagem_do_repertorio.dart';
import 'niveis_da_abertura.dart';
import 'nomes_das_variantes.dart';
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
    final nomes = NomesNaTela(
      descida.pelaChance.values.expand((v) => v.keys),
      comecos: {
        for (final v in descida.variantes.values.expand((v) => v))
          v.nome: v.comeco,
      },
      montagem: montagem,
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
            nomeNaTela: nomes.de(v.nome),
            nomeDoApp: nomes.doApp[v.nome],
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
        if (vezDaCor(p.chave, montagem.cor) && montagem.consulta.segue(p.chave))
          p,
    ];
    final donas = donasDasPosicoes(minhas, montagem, aberturas);
    final PosicoesPorNivel porNivel = {
      for (final n in NivelDaAbertura.values) n: {},
    };
    for (final p in minhas) {
      final (:nome, :doTronco) = donas[p.chave]!;
      (porNivel[NivelDaAbertura.daChance(p.chance)!]![nome] ??= []).add(
        PosicaoDaVariante(
          p,
          guardados: arvore.guardadosEm(p.chave),
          sugerido: _sugeridos[p.chave],
          doTronco: doTronco,
        ),
      );
    }
    return porNivel;
  }
}
