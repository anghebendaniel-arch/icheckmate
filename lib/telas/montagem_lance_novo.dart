// O que muda na tela da montagem quando ela está presa a uma variante (R14b): a
// passagem do lance 1 até a pergunta, relembrando ou ensinando (R14e), e a faixa
// do lance novo.
import 'package:material_ui/material_ui.dart';

import '../dominio/consulta_da_base.dart';

import '../dominio/etapas_da_sessao.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'aprender_pecas.dart' show corDoFeito;
import 'barra_de_pedacos.dart';
import 'etapas_pecas.dart';
import 'fichas_da_linha.dart';

import 'montagem_moldura.dart' show BotaoDoRodape, RodapeDeBotoes;
import 'montagem_textos.dart';
import 'relembrar_controle.dart';

/// Embaixo do tabuleiro, antes da 1ª pergunta (R14c): a faixa da etapa, um pedaço
/// por lance da pessoa na linha até a pergunta, com o novo no fim, os números deles
/// e a linha até ali.
class PainelDoRelembrar extends StatelessWidget {
  const PainelDoRelembrar(
    this.relembrar, {
    super.key,
    required this.novo,
    required this.abertura,
  });

  final ControleDoRelembrar relembrar;

  /// O número da primeira pergunta.
  final int novo;

  /// O nome dela na lista de aberturas; nulo fora da lista.
  final String? abertura;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final passagem = relembrar.passagem;
    final fichas = passagem.fichas;
    final letra = TextStyle(
      fontSize: 13.2,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return ListView(
      padding: const EdgeInsets.only(top: 2, bottom: 8),
      children: [
        FaixaDaEtapa(
          passagem.ensinando ? EtapaDaSessao.aprender : EtapaDaSessao.relembrar,
          comeco: passagem.ensinando ? textos.lanceNovo : textos.relembre,
          resto: _frases(textos),
          chaveDoTexto: const Key('relembrar-frase'),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 5),
          child: BarraDePedacos(_pedacos(context), altura: 6),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Text(
                textos.lanceNDeM(passagem.jogados ~/ 2 + 1, novo),
                key: const Key('relembrar-lance'),
                style: letra,
              ),
              Text(
                passagem.ensinando
                    ? textos.oLanceQueEscolhe(novo)
                    : textos.oNovoEO(novo),
                key: const Key('relembrar-novo'),
                style: letra,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        FichasDaLinha(fichas: fichas, atual: fichas.length - 1, aoTocar: null),
      ],
    );
  }

  List<Color> _pedacos(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final claro = cores.brightness == Brightness.light;
    final passagem = relembrar.passagem;
    return [
      for (var i = 0; i < passagem.total; i++)
        i < passagem.feitos
            ? corDoFeito(context)
            : i == passagem.feitos
            ? cores.primary
            : claro
            ? const Color(0xFFD9CFEA)
            : cores.outlineVariant,
      claro ? const Color(0xFFF1C48A) : const Color(0xFF8A5A1E),
    ];
  }

  List<String> _frases(AppLocalizations textos) {
    final passagem = relembrar.passagem;
    final daPessoaBrancas = passagem.cor == CorDoRepertorio.brancas;
    if (!relembrar.suaVez) {
      return [daPessoaBrancas ? textos.asPretasJogam : textos.asBrancasJogam];
    }
    if (relembrar.mostrando) {
      return [
        if (relembrar.tambemGuardado) textos.tambemNoSeuRepertorio,
        textos.nestaLinhaJogue(passagem.daVezNumerado),
      ];
    }
    final outro = daPessoaBrancas
        ? CorDoRepertorio.pretas
        : CorDoRepertorio.brancas;
    return [
      if (passagem.ultimoNumerado case final ultimo?)
        textos.jogaramOLance(outro.name, ultimo),
      if (passagem.ensinando) ...[
        if (abertura case final nome? when passagem.feitos == 0)
          textos.comecaAssim(nome),
        textos.jogueOLance(passagem.daVezNumerado),
      ] else
        textos.jogueOLanceQueSabe,
    ];
  }
}

/// Só "Mostrar o lance", à direita. Ensinando, a seta já o mostra: fica o lugar do
/// botão, para o tabuleiro não mudar de tamanho (R14e).
class RodapeDoRelembrar extends StatelessWidget {
  const RodapeDoRelembrar(this.relembrar, {super.key});

  final ControleDoRelembrar relembrar;

  @override
  Widget build(BuildContext context) {
    final ensinando = relembrar.passagem.ensinando;
    return RodapeDeBotoes([
      const SizedBox.shrink(),
      Visibility(
        visible: !ensinando,
        maintainState: true,
        maintainAnimation: true,
        maintainSize: true,
        child: BotaoDoRodape(
          ensinando ? 'relembrar-lugar' : 'relembrar-mostrar',
          AppLocalizations.of(context).mostrarOLance,
          relembrar.suaVez && !relembrar.mostrando
              ? relembrar.mostrarOLance
              : null,
        ),
      ),
    ]);
  }
}

/// "Lance novo. As brancas jogaram 7. c3 (43%).", no lugar da frase da pergunta.
class FaixaDoLanceNovo extends StatelessWidget {
  const FaixaDoLanceNovo(this.texto, {super.key});

  final TextSpan texto;

  /// O que a faixa soma à altura e à largura do texto.
  static const _dentro = EdgeInsets.fromLTRB(8, 5, 10, 5);
  static const _icone = 18.0;
  static const _entre = 6.0;
  static double get _aMais => _dentro.horizontal + _icone + _entre;

  /// Quanto ela ocupa em [cabe], com o [medir] do texto.
  static Size tamanho(double cabe, Size Function(double cabe) medir) {
    final texto = medir(cabe - _aMais);
    return Size(texto.width + _aMais, texto.height + _dentro.vertical);
  }

  static TextStyle letra(BuildContext context) => TextStyle(
    fontSize: 13,
    height: 1.35,
    color: coresDaEtapa(context, EtapaDaSessao.aprender).texto,
  );

  static TextSpan textoDe(
    BuildContext context, {
    required CorDoRepertorio adversario,
    required ({String numerado, double? parte})? lance,
    bool deMestres = false,
  }) {
    final textos = AppLocalizations.of(context);
    final resto = switch (lance) {
      null => textos.escolhaOSeu,
      (:final numerado, parte: null) => textos.jogaramOLance(
        adversario.name,
        numerado,
      ),
      (:final numerado, :final parte?) =>
        (deMestres ? textos.jogaramComParteDosMestres : textos.jogaramComParte)(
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
      color: coresDaEtapa(context, EtapaDaSessao.aprender).fundo,
      borderRadius: const BorderRadius.all(Radius.circular(11)),
    ),
    child: Padding(
      padding: _dentro,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            iconeDaEtapa(EtapaDaSessao.aprender),
            size: _icone,
            color: letra(context).color,
          ),
          const SizedBox(width: _entre),
          Flexible(
            child: Text.rich(texto, key: const Key('montagem-pergunta')),
          ),
        ],
      ),
    ),
  );
}

/// A seta verde do lance da vez: sempre, ao ensinar.
LanceDaMontagem? setaDoRelembrar(ControleDoRelembrar relembrar) =>
    relembrar.suaVez && (relembrar.mostrando || relembrar.passagem.ensinando)
    ? relembrar.passagem.linha[relembrar.passagem.jogados]
    : null;
