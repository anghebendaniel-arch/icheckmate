// As peças que as telas de "Minhas partidas" dividem (C02a).
import 'package:material_ui/material_ui.dart';

import '../dominio/placar.dart';
import 'partidas_textos.dart';
import 'relevo.dart';

/// A margem das listas destas telas. O app desenha até a borda (Android 15 ou
/// mais novo): o fim fica acima da barra do sistema.
EdgeInsets margemDasListas(BuildContext context) =>
    EdgeInsets.fromLTRB(12, 4, 12, 16 + MediaQuery.paddingOf(context).bottom);

/// O cartão com o título em maiúsculas.
class CartaoDasPartidas extends StatelessWidget {
  const CartaoDasPartidas({
    super.key,
    this.titulo,
    this.aoTocar,
    required this.children,
  });

  final String? titulo;

  /// O cartão inteiro é um botão.
  final VoidCallback? aoTocar;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final conteudo = Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (titulo case final titulo?)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                titulo,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: cores.primary,
                ),
              ),
            ),
          ...children,
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DecoratedBox(
        decoration: relevoDoCartao(context),
        // A onda do toque fica por cima do fundo e dentro dos cantos.
        child: Material(
          type: MaterialType.transparency,
          child: aoTocar == null
              ? conteudo
              : InkWell(
                  onTap: aoTocar,
                  borderRadius: cantosDoCartao,
                  child: conteudo,
                ),
        ),
      ),
    );
  }
}

/// Uma cor da pessoa: o nome, o número e, se há, uma linha embaixo.
class CaixaDaCor extends StatelessWidget {
  const CaixaDaCor({
    super.key,
    required this.nome,
    required this.numero,
    this.embaixo,
  });

  final String nome;
  final String numero;
  final String? embaixo;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: relevoDoQuadro(context),
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(nome, style: estiloMiudo(context)),
          Text(
            numero,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          if (embaixo case final embaixo?)
            Text(embaixo, style: estiloMiudo(context)),
        ],
      ),
    ),
  );
}

/// O texto miúdo das telas.
TextStyle estiloMiudo(BuildContext context) => TextStyle(
  fontSize: 13,
  color: Theme.of(context).colorScheme.onSurfaceVariant,
);

/// Uma barra com [parte], de 0 a 1, cheia; [marca]: um traço numa parte dela.
class BarraDeParte extends StatelessWidget {
  const BarraDeParte({
    super.key,
    required this.parte,
    required this.altura,
    this.cor,
    this.marca,
  });

  final double parte;
  final double altura;

  /// Nula: a primária.
  final Color? cor;
  final double? marca;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    const larguraDaMarca = 2.0;
    return LayoutBuilder(
      builder: (context, espaco) => SizedBox(
        // O traço passa um pouco da barra, para aparecer nela cheia.
        height: marca == null ? altura : altura + 6,
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Container(
              height: altura,
              decoration: BoxDecoration(
                color: cores.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(altura / 2),
              ),
            ),
            Container(
              height: altura,
              width: espaco.maxWidth * parte.clamp(0, 1),
              decoration: BoxDecoration(
                color: cor ?? cores.primary,
                borderRadius: BorderRadius.circular(altura / 2),
              ),
            ),
            if (marca case final marca?)
              Positioned(
                left: (espaco.maxWidth - larguraDaMarca) * marca.clamp(0, 1),
                top: 0,
                bottom: 0,
                child: ColoredBox(
                  color: cores.onSurface,
                  child: const SizedBox(width: larguraDaMarca),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Vitórias, empates e derrotas lado a lado.
class BarraDoPlacar extends StatelessWidget {
  const BarraDoPlacar(this.placar, {super.key});

  final Placar placar;

  @override
  Widget build(BuildContext context) => BarraDePartes([
    (placar.vitorias, corDaVitoria(context)),
    (placar.empates, corDoEmpate(context)),
    (placar.derrotas, corDaDerrota(context)),
  ]);
}

/// As partes lado a lado, cada uma do tamanho do número dela.
class BarraDePartes extends StatelessWidget {
  const BarraDePartes(this.partes, {super.key});

  final List<(int, Color)> partes;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.all(Radius.circular(5)),
    child: SizedBox(
      height: 10,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (quantas, cor) in partes)
            if (quantas > 0)
              Expanded(
                flex: quantas,
                child: ColoredBox(color: cor),
              ),
        ],
      ),
    ),
  );
}

/// O da legenda de uma barra.
class QuadradinhoDaCor extends StatelessWidget {
  const QuadradinhoDaCor(this.cor, {super.key});

  final Color cor;

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(
      color: cor,
      borderRadius: const BorderRadius.all(Radius.circular(2)),
    ),
  );
}

/// Rótulo, barra e número, alinhados com os das outras linhas.
class LinhaComBarra extends StatelessWidget {
  const LinhaComBarra({
    super.key,
    required this.rotulo,
    required this.larguraDoRotulo,
    required this.parte,
    required this.numero,
    this.cor,
  });

  final String rotulo;

  /// Cresce com a fonte.
  final double larguraDoRotulo;
  final double parte;
  final String numero;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    final fonte = MediaQuery.textScalerOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: fonte.scale(larguraDoRotulo),
            child: Text(rotulo, style: estiloMiudo(context)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: BarraDeParte(parte: parte, altura: 7, cor: cor),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: fonte.scale(44),
            child: Text(
              numero,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
