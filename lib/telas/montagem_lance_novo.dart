// O que muda na tela da montagem quando ela está presa a uma variante (R14b): a
// barra de pedaços, a passagem do lance 1 até a pergunta e a faixa do lance novo.
import 'package:material_ui/material_ui.dart';

import '../dominio/consulta_da_base.dart';
import '../dominio/niveis_da_abertura.dart';
import '../dominio/plano.dart' show vezDaCor;
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'aprender_pecas.dart' show corDoFeito;
import 'barra_de_pedacos.dart';
import 'fichas_da_linha.dart';
import 'montagem_controle.dart';
import 'montagem_moldura.dart' show BotaoDoRodape, RodapeDeBotoes;
import 'montagem_textos.dart';
import 'relembrar_controle.dart';

/// Um pedaço por lance da pessoa na linha até a pergunta, com o novo no fim.
/// [relembrar]: a passagem em curso; nula, a pergunta na tela é o lance novo.
class BarraDoLanceNovo extends StatelessWidget {
  const BarraDoLanceNovo(this.controle, {super.key, this.relembrar});

  final ControleDaMontagem controle;
  final ControleDoRelembrar? relembrar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final claro = cores.brightness == Brightness.light;
    final passagem = relembrar?.passagem;
    final sabidos =
        passagem?.total ??
        controle.aqui.caminho
            .where((l) => vezDaCor(l.origem, controle.comeco.cor))
            .length;
    final feitos = passagem?.feitos ?? sabidos;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
      child: BarraDePedacos(
        altura: 6,
        // Antes da conta, ainda não se sabe quantos são.
        controle.calculando
            ? const []
            : [
                for (var i = 0; i < sabidos; i++)
                  i < feitos
                      ? corDoFeito(context)
                      : i == feitos
                      ? cores.primary
                      : claro
                      ? const Color(0xFFD9CFEA)
                      : cores.outlineVariant,
                feitos == sabidos && relembrar == null
                    ? cores.primary
                    : claro
                    ? const Color(0xFFF1C48A)
                    : const Color(0xFF8A5A1E),
              ],
      ),
    );
  }
}

/// Embaixo do tabuleiro, no relembrar: a linha até ali, a frase e até onde a
/// pessoa já sabe.
class PainelDoRelembrar extends StatelessWidget {
  const PainelDoRelembrar(
    this.relembrar, {
    super.key,
    required this.variante,
    required this.novo,
  });

  final ControleDoRelembrar relembrar;
  final VarianteDoNivel variante;

  /// O número da primeira pergunta.
  final int novo;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final passagem = relembrar.passagem;
    final fichas = passagem.fichas;
    final antes = variante.jaApareceu ? variante.ultimoDeAntes : novo;
    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      children: [
        FichasDaLinha(fichas: fichas, atual: fichas.length - 1, aoTocar: null),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text.rich(
            _frase(textos),
            key: const Key('relembrar-frase'),
            style: TextStyle(fontSize: 15, color: cores.onSurface),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
          child: Text(
            novo > antes
                ? textos.jaSabeENovo(antes, novo)
                : textos.lanceNovoE(novo),
            key: const Key('relembrar-novo'),
            style: TextStyle(fontSize: 13.2, color: cores.onSurfaceVariant),
          ),
        ),
      ],
    );
  }

  TextSpan _frase(AppLocalizations textos) {
    final passagem = relembrar.passagem;
    final daPessoaBrancas = passagem.cor == CorDoRepertorio.brancas;
    if (!relembrar.suaVez) {
      return TextSpan(
        text: daPessoaBrancas ? textos.asPretasJogam : textos.asBrancasJogam,
      );
    }
    const forte = TextStyle(fontWeight: FontWeight.w600);
    if (relembrar.mostrando) {
      final daVez = passagem.daVezNumerado;
      return TextSpan(
        children: [
          if (relembrar.tambemGuardado)
            TextSpan(text: '${textos.tambemNoSeuRepertorio} '),
          comNegrito(textos.nestaLinhaJogue(daVez), daVez, const TextStyle()),
        ],
      );
    }
    final outro = daPessoaBrancas
        ? CorDoRepertorio.pretas
        : CorDoRepertorio.brancas;
    return TextSpan(
      children: [
        if (passagem.ultimoNumerado case final ultimo?)
          TextSpan(text: '${textos.jogaramOLance(outro.name, ultimo)} '),
        TextSpan(text: textos.jogueOSeuLance, style: forte),
      ],
    );
  }
}

/// Só "Mostrar o lance", à direita.
class RodapeDoRelembrar extends StatelessWidget {
  const RodapeDoRelembrar(this.relembrar, {super.key});

  final ControleDoRelembrar relembrar;

  @override
  Widget build(BuildContext context) => RodapeDeBotoes([
    const SizedBox.shrink(),
    BotaoDoRodape(
      'relembrar-mostrar',
      AppLocalizations.of(context).mostrarOLance,
      relembrar.suaVez && !relembrar.mostrando ? relembrar.mostrarOLance : null,
    ),
  ]);
}

/// "Lance novo. As brancas jogaram 7. c3 (43%).", no lugar da frase da pergunta.
class FaixaDoLanceNovo extends StatelessWidget {
  const FaixaDoLanceNovo(this.texto, {super.key});

  final TextSpan texto;

  /// O que a faixa soma à altura e à largura do texto.
  static const _dentro = EdgeInsets.fromLTRB(8, 5, 10, 5);
  static const _seta = 18.0;
  static const _entre = 6.0;
  static double get _aMais => _dentro.horizontal + _seta + _entre;

  /// Quanto ela ocupa em [cabe], com o [medir] do texto.
  static Size tamanho(double cabe, Size Function(double cabe) medir) {
    final texto = medir(cabe - _aMais);
    return Size(texto.width + _aMais, texto.height + _dentro.vertical);
  }

  static TextStyle letra(BuildContext context) => TextStyle(
    fontSize: 13,
    height: 1.35,
    color: Theme.of(context).brightness == Brightness.light
        ? const Color(0xFF4A2B00)
        : const Color(0xFFFFDDB5),
  );

  static TextSpan textoDe(
    BuildContext context, {
    required CorDoRepertorio adversario,
    required ({String numerado, double? parte})? lance,
  }) {
    final textos = AppLocalizations.of(context);
    final resto = switch (lance) {
      null => textos.escolhaOSeu,
      (:final numerado, parte: null) => textos.jogaramOLance(
        adversario.name,
        numerado,
      ),
      (:final numerado, :final parte?) => textos.jogaramComParte(
        adversario.name,
        numerado,
        textoDaParte(textos, parte),
      ),
    };
    return TextSpan(
      style: letra(context),
      children: [
        TextSpan(
          text: textos.lanceNovo,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        TextSpan(text: ' $resto'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    key: const Key('montagem-lance-novo'),
    decoration: BoxDecoration(
      color: Theme.of(context).brightness == Brightness.light
          ? const Color(0xFFFFE3C2)
          : const Color(0xFF4A3520),
      borderRadius: const BorderRadius.all(Radius.circular(11)),
    ),
    child: Padding(
      padding: _dentro,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.arrow_downward, size: _seta, color: letra(context).color),
          const SizedBox(width: _entre),
          Flexible(
            child: Text.rich(texto, key: const Key('montagem-pergunta')),
          ),
        ],
      ),
    ),
  );
}

/// A seta verde do lance da vez.
LanceDaMontagem? setaDoRelembrar(ControleDoRelembrar relembrar) =>
    relembrar.mostrando && relembrar.suaVez
    ? relembrar.passagem.linha[relembrar.passagem.jogados]
    : null;
