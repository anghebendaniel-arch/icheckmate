// Árvores com planos (R08a): linhas em SAN em que "—" é a espera do
// adversário ("… a6 — Ba7 — h6"). O leitor de PGN e o `gravarLinha` não
// aceitam a espera. Em memória, para os testes de domínio e de tela; pelo
// repositório, como o app grava, para os do app inteiro e os cenários.
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/espera.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';

/// A 1ª linha de `defesasContraE4` e, dali, o plano dos cenários: 4 passos.
const linhaAntesDoPlano = 'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d3 d6 O-O O-O Re1 a6';
const linhaComPlano = '$linhaAntesDoPlano — Ba7 — h6 — Re8 — Be6';

ArvoreDoRepertorio arvoreComPlanos(
  List<String> linhas, {
  Map<String, String> comentarios = const {},
}) {
  final ids = <String, int>{chaveInicial: 1};
  final lances = <LanceDaArvore>[];
  for (final linha in linhas) {
    var chave = chaveInicial;
    for (final san in linha.split(' ')) {
      final de = ids[chave]!;
      final String uci;
      if (san == sanDaEspera) {
        uci = uciDaEspera;
        chave = chaveDepoisDaEspera(chave)!;
      } else {
        // Como o app grava: o roque com o rei na casa final.
        final jogada = ArvoreDoRepertorio.vazia.oQueAconteceAoJogar(
          chave,
          posicaoDaChave(chave).parseSan(san)!,
        );
        uci = jogada.uci!;
        chave = jogada.chaveDeDestino!;
      }
      final para = ids.putIfAbsent(chave, () => ids.length + 1);
      if (lances.any((l) => l.dePosicaoId == de && l.uci == uci)) continue;
      lances.add(
        LanceDaArvore(
          id: lances.length + 1,
          dePosicaoId: de,
          paraPosicaoId: para,
          uci: uci,
          san: san,
          ordem: lances.where((l) => l.dePosicaoId == de).length + 1,
          comentario: comentarios[san],
        ),
      );
    }
  }
  return ArvoreDoRepertorio([
    for (final MapEntry(:key, :value) in ids.entries)
      PosicaoDaArvore(id: value, chave: key),
  ], lances);
}

/// A linha [sans] na [arvore]; "—" é a espera.
LinhaDoEstudo linhaDe(ArvoreDoRepertorio arvore, String sans) {
  var linha = LinhaDoEstudo.inicial;
  for (final san in sans.split(' ')) {
    linha = linha.com(
      linha.lancesDaPosicao(arvore).singleWhere((l) => l.san == san),
    );
  }
  return linha;
}

/// Grava a linha [sans] pelo repositório; "— Ba7" é um passo de plano.
Future<void> gravarLinhaComPlano(
  RepositorioDaArvore arvores,
  int repertorioId,
  String sans,
) async {
  var chave = chaveInicial;
  var espera = false;
  for (final san in sans.split(' ')) {
    if (san == sanDaEspera) {
      espera = true;
      continue;
    }
    final daVez = espera ? chaveDepoisDaEspera(chave)! : chave;
    final posicao = posicaoDaChave(daVez);
    final lance = posicao.parseSan(san);
    if (lance == null) throw StateError('lance ilegal: $san em $daVez');
    final tipo = espera
        ? (await arvores.gravarPasso(repertorioId, chave, lance.uci)).tipo
        : (await arvores.gravarLance(repertorioId, chave, lance.uci)).tipo;
    if (tipo != TipoDeJogada.novo && tipo != TipoDeJogada.jaExiste) {
      throw StateError('$san não gravou: $tipo');
    }
    espera = false;
    chave = chaveDaPosicao(posicao.play(lance));
  }
}
