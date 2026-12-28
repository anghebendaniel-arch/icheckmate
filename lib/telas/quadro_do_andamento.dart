// O quadro do alto da conferência (E06) e da análise completa (C02b2): o de
// antes de começar e o do andamento. [prefixo] vai nas chaves dos textos.
import 'package:material_ui/material_ui.dart';

const margemDoQuadro = EdgeInsets.fromLTRB(14, 4, 14, 8);

class FundoDoQuadro extends StatelessWidget {
  const FundoDoQuadro({
    super.key,
    this.margem = margemDoQuadro,
    required this.child,
  });

  final EdgeInsets margem;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: margem,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: const BorderRadius.all(Radius.circular(14)),
    ),
    child: child,
  );
}

/// Antes da 1ª vez: o número grande, o que vai acontecer e as linhas com ícone.
class QuadroDeApresentacao extends StatelessWidget {
  const QuadroDeApresentacao({
    super.key,
    required this.prefixo,
    required this.titulo,
    required this.resumo,
    required this.tempo,
    required this.linhas,
    this.margem = margemDoQuadro,
  });

  final String prefixo;
  final String titulo;
  final String resumo;

  /// A 1ª das linhas, com o relógio.
  final String tempo;
  final List<(IconData, String)> linhas;
  final EdgeInsets margem;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final comum = TextStyle(
      fontSize: 13.5,
      height: 1.35,
      color: cores.onSurfaceVariant,
    );
    Widget linha(IconData icone, String texto, {Key? chave}) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 20, color: cores.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(texto, key: chave, style: comum),
          ),
        ],
      ),
    );
    return FundoDoQuadro(
      margem: margem,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            key: Key('$prefixo-titulo'),
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w500,
              color: cores.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(resumo, style: comum),
          const SizedBox(height: 4),
          linha(Icons.schedule, tempo, chave: Key('$prefixo-tempo')),
          for (final (icone, texto) in linhas) linha(icone, texto),
        ],
      ),
    );
  }
}

/// O andamento, o que falta ou o resultado, com o botão à direita.
class QuadroDoAndamento extends StatelessWidget {
  const QuadroDoAndamento({
    super.key,
    required this.prefixo,
    required this.titulo,
    this.embaixo,
    this.botao,
    this.parte,
    this.erro = false,
    this.margem = margemDoQuadro,
  });

  final String prefixo;
  final String titulo;
  final String? embaixo;
  final Widget? botao;

  /// A da barra, de 0 a 1; nula, sem barra.
  final double? parte;
  final bool erro;
  final EdgeInsets margem;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return FundoDoQuadro(
      margem: margem,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      key: Key('$prefixo-titulo'),
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                        color: erro ? cores.error : cores.onSurface,
                      ),
                    ),
                    if (embaixo case final embaixo?)
                      Text(
                        embaixo,
                        key: Key('$prefixo-tempo'),
                        style: TextStyle(
                          fontSize: 12.5,
                          color: cores.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (botao case final botao?) ...[
                const SizedBox(width: 12),
                botao,
              ],
            ],
          ),
          if (parte case final parte?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: BarraDoAndamento(parte, chave: Key('$prefixo-barra')),
            ),
        ],
      ),
    );
  }
}

class BarraDoAndamento extends StatelessWidget {
  const BarraDoAndamento(this.parte, {super.key, required this.chave});

  final double parte;

  /// A do indicador, de onde os testes leem o valor.
  final Key chave;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return LinearProgressIndicator(
      key: chave,
      value: parte,
      minHeight: 6,
      color: cores.primary,
      backgroundColor: cores.secondaryContainer,
      borderRadius: const BorderRadius.all(Radius.circular(3)),
    );
  }
}
