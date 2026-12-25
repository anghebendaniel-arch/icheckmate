// Monta árvores de repertório pelo RepositorioDaArvore, como o app grava:
// para testes de tela e para os cenários do emulador (sem toques).
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';

/// Grava os lances em SAN ("e4 e5 Nf3") a partir da posição inicial; os que
/// já existem só andam. Lance ilegal ou que não grava: StateError.
Future<void> gravarLinha(
  RepositorioDaArvore arvores,
  int repertorioId,
  String sans,
) async {
  var chave = chaveInicial;
  for (final san in sans.split(' ')) {
    final posicao = posicaoDaChave(chave);
    final lance = posicao.parseSan(san);
    if (lance == null) throw StateError('lance ilegal: $san em $chave');
    final resultado = await arvores.gravarLance(repertorioId, chave, lance.uci);
    if (resultado.tipo != TipoDeJogada.novo &&
        resultado.tipo != TipoDeJogada.jaExiste) {
      throw StateError('$san não gravou: ${resultado.tipo}');
    }
    chave = chaveDaPosicao(posicao.play(lance));
  }
}

/// A chave da posição depois dos lances em SAN, a partir da inicial.
String chaveDepoisDe(String sans) {
  var posicao = posicaoDaChave(chaveInicial);
  for (final san in sans.split(' ')) {
    posicao = posicao.play(posicao.parseSan(san)!);
  }
  return chaveDaPosicao(posicao);
}
