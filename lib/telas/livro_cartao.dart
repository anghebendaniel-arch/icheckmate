// Os dois cartões da aba Livro (R17): o do alto, com o quanto dela já foi, e o de
// baixo, com a variante escolhida e o botão.
import 'dart:math' show min;

import 'package:material_ui/material_ui.dart';

import '../dominio/livro_da_abertura.dart';
import '../dominio/sessao_da_variante.dart' show perguntasPorVez;
import '../dominio/sessao_do_livro.dart';
import '../l10n/app_localizations.dart';
import 'aprender_moldura.dart';
import 'aprender_variante.dart' show CorpoDaVariante;
import 'relevo.dart';

/// "Um lance seu sai do livro: 5. h4."; nulo se nenhum sai.
String? livroQueSai(AppLocalizations textos, LivroDaAbertura livro) =>
    livro.saem.isEmpty
    ? null
    : textos.livroLancesQueSaem(livro.saem.length, livro.saem.first);

/// "12 de 157 lances", a parte, a barra e quantos lances a pessoa fica no livro.
class AltoDoLivro extends StatelessWidget {
  const AltoDoLivro(this.livro, {super.key, required this.treinados});

  final LivroDaAbertura livro;
  final Set<int> treinados;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final feitos = livro.treinadas(treinados);
    final andamento = textos.livroAndamento(feitos, livro.total);
    return DecoratedBox(
      key: const Key('livro-alto'),
      decoration: relevoDoCartao(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '$feitos',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: andamento.substring('$feitos'.length)),
                      ],
                    ),
                    key: const Key('livro-andamento'),
                    style: const TextStyle(fontSize: 14.5),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  textos.porCento(livro.porCento(treinados)),
                  key: const Key('livro-por-cento'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: cores.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              minHeight: 8,
              borderRadius: const BorderRadius.all(Radius.circular(4)),
              value: feitos / livro.total,
            ),
            const SizedBox(height: 10),
            Text.rich(
              _frases(textos),
              key: const Key('livro-frases'),
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: cores.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextSpan _frases(AppLocalizations textos) {
    final completas = livro.completas(treinados);
    final comTudo = unsLances(livro.comTudo);
    final agora = unsLances(livro.deAgora(treinados));
    final negrito = textos.quantosLancesDoLivro(agora);
    final sai = livroQueSai(textos, livro);
    return TextSpan(
      children: [
        if (completas == livro.variantes.length)
          _forte(textos.livroCompleto(comTudo))
        else ...[
          _forte(
            textos.livroVariantesCompletas(completas, livro.variantes.length),
          ),
          const TextSpan(text: ' '),
          if (agora > 0)
            ..._comForte(textos.livroFicaAgora(agora, comTudo), negrito)
          else
            TextSpan(
              // Um lance treinado mais adiante não o deixa no livro, se o
              // primeiro ainda não foi.
              text: livro.treinadas(treinados) == 0
                  ? textos.livroNenhumTreinado(comTudo)
                  : textos.livroSoComTudo(comTudo),
            ),
        ],
        if (sai != null) TextSpan(text: ' $sai'),
      ],
    );
  }

  static TextSpan _forte(String texto) => TextSpan(
    text: texto,
    style: const TextStyle(fontWeight: FontWeight.w700),
  );

  static List<TextSpan> _comForte(String frase, String negrito) {
    final onde = frase.indexOf(negrito);
    return [
      TextSpan(text: frase.substring(0, onde)),
      _forte(negrito),
      TextSpan(text: frase.substring(onde + negrito.length)),
    ];
  }
}

/// A variante escolhida: quantos lances faltam e o botão, que escolhe e treina os
/// próximos, treina os já escolhidos ou, completa, a treina de novo.
class CartaoDoLivro extends StatelessWidget {
  const CartaoDoLivro(
    this.variante, {
    super.key,
    required this.livro,
    required this.treinados,
    required this.aoAprender,
  });

  final VarianteDoLivro variante;
  final LivroDaAbertura livro;
  final Set<int> treinados;
  final VoidCallback aoAprender;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final faltam = variante.faltam(treinados);
    final aEscolher = porMontarNoLivro(livro, variante);
    final botao = faltam == 0 ? FilledButton.tonal : FilledButton.new;
    return MolduraDeBaixo(
      chave: ('livro', variante.nome),
      corpo: CorpoDaVariante(
        variante,
        children: [
          Text(
            faltam == 0
                ? textos.jaTreinouAVariante
                : faltam > lancesPorTreino
                ? textos.livroFaltamPorVez(faltam, lancesPorTreino)
                : textos.livroFaltam(faltam),
            key: const Key('livro-faltam'),
          ),
        ],
      ),
      botao: botao(
        key: const Key('livro-aprender'),
        onPressed: aoAprender,
        child: Text(
          aEscolher > 0
              ? textos.aprenderMaisLances(min(aEscolher, perguntasPorVez))
              : faltam > 0
              ? textos.treinar
              : textos.treinarDeNovo,
        ),
      ),
    );
  }
}
