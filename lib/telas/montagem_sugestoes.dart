import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/repertorio.dart';
import '../dominio/saida_do_motor.dart';
import '../dominio/sugestoes_da_montagem.dart';
import '../dominio/variante_do_lance.dart';
import '../l10n/app_localizations.dart';
import 'montagem_controle.dart';
import 'montagem_textos.dart';
import 'motor_bloco.dart';

/// Os três ícones de um lance: iguais nos dois temas.
enum IconeDaSugestao {
  teoria(Icons.menu_book, Color(0xFFFBE3CF), Color(0xFF8A4B12)),
  maisJogado(Icons.group, Color(0xFFD7EFD8), Color(0xFF1B5E20)),
  maquina(Icons.memory, Color(0xFFD6E6FA), Color(0xFF0D47A1));

  const IconeDaSugestao(this.icone, this.fundo, this.cor);

  final IconData icone;
  final Color fundo;
  final Color cor;

  String nome(AppLocalizations textos) => switch (this) {
    teoria => textos.legendaTeoria,
    maisJogado => textos.legendaMaisJogado,
    maquina => textos.legendaMaquina,
  };
}

class EtiquetaDaSugestao extends StatelessWidget {
  const EtiquetaDaSugestao(this.tipo, {super.key});

  final IconeDaSugestao tipo;

  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 20,
    decoration: BoxDecoration(
      color: tipo.fundo,
      borderRadius: const BorderRadius.all(Radius.circular(6)),
    ),
    child: Icon(
      tipo.icone,
      size: 15,
      color: tipo.cor,
      semanticLabel: tipo.nome(AppLocalizations.of(context)),
    ),
  );
}

/// A avaliação de um lance, ou "…" enquanto ela não chega.
class CaixaDaAvaliacao extends StatelessWidget {
  const CaixaDaAvaliacao(this.avaliacao, {super.key});

  final Avaliacao? avaliacao;

  @override
  Widget build(BuildContext context) {
    if (avaliacao case final avaliacao?) return EtiquetaDaAvaliacao(avaliacao);
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return Container(
      constraints: BoxConstraints(minWidth: comAFonte(context, 42)),
      height: comAFonte(context, 20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cores.surfaceContainerHigh,
        borderRadius: const BorderRadius.all(Radius.circular(5)),
      ),
      child: Text(
        textos.avaliacaoPendente,
        semanticsLabel: textos.aindaConferindo,
        style: TextStyle(
          fontSize: 12.5,
          height: 1.2,
          color: cores.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Embaixo do tabuleiro: o lance do adversário, as sugestões, a legenda e o
/// "Mais N". Rola.
class SugestoesDaMontagem extends StatelessWidget {
  const SugestoesDaMontagem({
    super.key,
    required this.controle,
    required this.base,
    required this.comTodas,
    required this.aoVerMais,
  });

  final ControleDaMontagem controle;

  /// Nula: sem o nome das variantes.
  final BaseDeAberturas? base;

  /// O "Mais N" está aberto nesta pergunta.
  final bool comTodas;
  final VoidCallback aoVerMais;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final (:aVista, :mais) = controle.sugestoes;
    return ListView(
      key: ValueKey(controle.aqui.chave),
      padding: const EdgeInsets.only(bottom: 4),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
          child: _OAdversarioJogou(controle),
        ),
        if (controle.semStockfish)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
            child: Text(
              textos.semOStockfishAgora,
              key: const Key('montagem-sem-stockfish'),
              style: TextStyle(fontSize: 13, color: cores.error),
            ),
          ),
        for (final s in [...aVista, if (comTodas) ...mais])
          _Linha(s, controle: controle, base: base),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 6, 0),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  children: [
                    for (final tipo in IconeDaSugestao.values) _Legenda(tipo),
                  ],
                ),
              ),
              if (mais.isNotEmpty && !comTodas)
                TextButton(
                  key: const Key('montagem-mais'),
                  onPressed: aoVerMais,
                  child: Text(textos.maisSugestoes(mais.length)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "As brancas jogaram 3. e5 (45% das partidas). …", com o lance em negrito.
class _OAdversarioJogou extends StatelessWidget {
  const _OAdversarioJogou(this.controle);

  final ControleDaMontagem controle;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final lance = controle.lanceDoAdversario;
    if (lance == null) return const SizedBox.shrink();
    final parte = textoDaParte(textos, lance.parte);
    final frase = controle.abertura.cor == CorDoRepertorio.pretas
        ? textos.asBrancasJogaram(lance.numerado, parte)
        : textos.asPretasJogaram(lance.numerado, parte);
    final onde = frase.indexOf(lance.numerado);
    return Text.rich(
      key: const Key('montagem-pergunta'),
      TextSpan(
        style: TextStyle(
          fontSize: 13.5,
          color: Theme.of(context).colorScheme.onSurface,
        ),
        children: [
          TextSpan(text: frase.substring(0, onde)),
          TextSpan(
            text: lance.numerado,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: frase.substring(onde + lance.numerado.length)),
        ],
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda(this.tipo);

  final IconeDaSugestao tipo;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExcludeSemantics(child: EtiquetaDaSugestao(tipo)),
      const SizedBox(width: 4),
      Text(
        tipo.nome(AppLocalizations.of(context)),
        style: TextStyle(
          fontSize: 11.5,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}

class _Linha extends StatelessWidget {
  _Linha(this.sugestao, {required this.controle, required this.base})
    : super(key: Key('sugestao-${sugestao.lance.uci}'));

  final Sugestao sugestao;
  final ControleDaMontagem controle;
  final BaseDeAberturas? base;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final lance = sugestao.lance;
    final numerado = controle.numerado(lance);
    final guardado = controle.estaGuardado(lance);
    final livre = !controle.ocupado && controle.jogado == null;
    final variante = _variante(textos, lance);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: comAFonte(context, 47)),
      child: Padding(
        padding: const EdgeInsets.only(left: 14, right: 4),
        child: Row(
          children: [
            // Com a falha do motor não há o que esperar: fica sem a caixa.
            if (!controle.semStockfish) ...[
              CaixaDaAvaliacao(controle.avaliacaoDe(lance)),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        numerado,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: cores.onSurface,
                        ),
                      ),
                      const SizedBox(width: 2),
                      if (sugestao.ehTeoria)
                        const EtiquetaDaSugestao(IconeDaSugestao.teoria),
                      if (sugestao.ehMaisJogado)
                        const EtiquetaDaSugestao(IconeDaSugestao.maisJogado),
                      if (sugestao.ehDaMaquina)
                        const EtiquetaDaSugestao(IconeDaSugestao.maquina),
                    ],
                  ),
                  if (variante != null)
                    Text(
                      variante,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: cores.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              textoDaParte(textos, sugestao.parte),
              style: TextStyle(fontSize: 13, color: cores.onSurfaceVariant),
            ),
            IconButton(
              key: Key('guardar-${lance.uci}'),
              visualDensity: VisualDensity.compact,
              tooltip: guardado
                  ? textos.lanceJaGuardado(numerado)
                  : textos.guardarOLance(numerado),
              color: guardado ? const Color(0xFF15781B) : cores.primary,
              onPressed: livre && (guardado || controle.podeGuardar(lance))
                  ? () => controle.escolher(lance)
                  : null,
              icon: Icon(guardado ? Icons.check : Icons.add),
            ),
          ],
        ),
      ),
    );
  }

  String? _variante(AppLocalizations textos, LanceDaMontagem lance) {
    final base = this.base;
    if (base == null) return null;
    return switch (varianteDoLance(base, controle.aqui.chaves, lance.destino)) {
      null => null,
      (:final nome, segue: true) => textos.segueNaVariante(nome),
      (:final nome, segue: false) => nome,
    };
  }
}
