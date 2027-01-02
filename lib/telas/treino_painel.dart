import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dominio/proxima_linha.dart';
import '../dominio/tipo_de_treino.dart';
import '../l10n/app_localizations.dart';
import 'efeito_do_resultado.dart';
import 'estudo_comentario.dart';
import 'fichas_da_linha.dart';
import 'icone_do_treino.dart' show corDeCertos;
import 'motor_bloco.dart';
import 'motor_painel.dart';
import 'treino_altura.dart';
import 'treino_aviso.dart';
import 'treino_controle.dart';
import 'treino_faixa.dart';
import 'treino_mensagem.dart';

/// O painel do treino: as fichas da linha com o ícone do motor, o comentário do
/// lance acertado, o bloco do motor e a mensagem com o botão. Em pé, o ícone e a
/// mensagem ficam sempre na tela: se faltar altura, rolam primeiro as fichas e
/// o comentário, mostrando o fim, e depois o bloco. Deitado, tudo rola junto.
class PainelDoTreino extends StatefulWidget {
  const PainelDoTreino({super.key, required this.controle});

  final ControleDoTreino controle;

  @override
  State<PainelDoTreino> createState() => _PainelDoTreinoState();
}

class _PainelDoTreinoState extends State<PainelDoTreino> {
  final _rolagem = ScrollController();
  ControleDoTreino get _controle => widget.controle;
  int _fichas = 0;
  bool _revia = false;

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  /// A linha mudou, ou o "Rever a linha" acabou: volta ao fim dela.
  @override
  void didUpdateWidget(PainelDoTreino anterior) {
    super.didUpdateWidget(anterior);
    final ControleDoTreino(:fichas, :revendo) = widget.controle;
    final mudou = fichas.length != _fichas || (_revia && !revendo);
    _fichas = fichas.length;
    _revia = revendo;
    if (!mudou || !_rolagem.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _rolagem.hasClients) _rolagem.jumpTo(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: MediaQuery.orientationOf(context) == Orientation.portrait
            ? _emPe()
            : _deitado(),
      ),
    );
  }

  Widget _emPe() => CustomMultiChildLayout(
    delegate: _DivisaoDoPainel(alturaDoIcone: fimDoIconeDoPainel(context)),
    children: [
      LayoutId(
        id: _Parte.fichas,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _rolagem,
                // Ao contrário: parada, mostra o fim da linha.
                reverse: true,
                padding: const EdgeInsets.only(top: respiroDoPainel),
                child: _fichasEComentario(),
              ),
            ),
            _icone(),
          ],
        ),
      ),
      LayoutId(
        id: _Parte.motor,
        child: SingleChildScrollView(child: _bloco()),
      ),
      LayoutId(
        id: _Parte.mensagem,
        child: SingleChildScrollView(child: _Mensagem(controle: _controle)),
      ),
    ],
  );

  /// Mal sobra a altura da mensagem: ela vai na mesma rolagem, que parada
  /// mostra o fim, e o ícone e o bloco se alcançam rolando.
  Widget _deitado() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Flexible(
        child: SingleChildScrollView(
          controller: _rolagem,
          reverse: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AltoDoPainel(fichas: _fichasEComentario(), icones: [_icone()]),
              _bloco(),
              _Mensagem(controle: _controle),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _fichasEComentario() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FichasDaLinha(
        fichas: _controle.fichas,
        esperas: _controle.esperas,
        atual: _controle.fichaAtual,
        aoTocar: null,
        seguirAtual: _controle.revendo,
      ),
      if (_controle.comentario case final texto?)
        QuadroDoComentario(texto: texto, aoTocar: null),
    ],
  );

  Widget _icone() => IconeDoMotor(
    motor: _controle.motor,
    aoTocar: _controle.ligarOuDesligarOMotor,
    ligavel: _controle.motorNoTreino,
  );

  /// Tocar numa linha não joga: a resposta é da pessoa.
  Widget _bloco() => BlocoDoMotor(motor: _controle.motor, aoTocar: null);
}

enum _Parte { fichas, motor, mensagem }

/// De cima para baixo, cada parte com a altura dela. Se não cabem, a mensagem
/// fica inteira, as fichas encolhem até a altura do ícone e só então o bloco do
/// motor encolhe.
class _DivisaoDoPainel extends MultiChildLayoutDelegate {
  _DivisaoDoPainel({required this.alturaDoIcone});

  final double alturaDoIcone;

  @override
  void performLayout(Size size) {
    var livre = size.height;
    Size medir(_Parte parte, double maximo) => layoutChild(
      parte,
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        maxHeight: math.max(0, maximo),
      ),
    );
    livre -= medir(_Parte.mensagem, livre).height;
    final motor = medir(_Parte.motor, livre - alturaDoIcone).height;
    final fichas = medir(_Parte.fichas, livre - motor).height;
    positionChild(_Parte.fichas, Offset.zero);
    positionChild(_Parte.motor, Offset(0, fichas));
    positionChild(_Parte.mensagem, Offset(0, fichas + motor));
  }

  @override
  bool shouldRelayout(_DivisaoDoPainel antes) =>
      antes.alturaDoIcone != alturaDoIcone;
}

class _Mensagem extends StatelessWidget {
  const _Mensagem({required this.controle});

  final ControleDoTreino controle;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final livre = !controle.revendo;
    final botao = switch (controle.fase) {
      FaseDoTreino.comentario => (textos.seguir, controle.seguir),
      FaseDoTreino.fimDaLinha => (textos.proximaLinha, controle.proximaLinha),
      _ => null,
    };
    if (faixaDoTreino(textos, controle) case final faixa?) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: respiroDaFaixa),
        child: faixa,
      );
    }
    if (controle.mensagem is TreinoAcabou) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          ladosDaMensagem,
          respiroDaMensagem.cima,
          ladosDaMensagem,
          respiroDaMensagem.baixo,
        ),
        child: FraseDaParada(switch (controle.rodada.tipo) {
          TipoDeTreino.variante when !(controle.deAprender?.doLivro ?? false) =>
            textos.varianteCompleta,
          TipoDeTreino.revisaoDoDia => textos.revisaoCompleta,
          _ => textos.treinoCompleto,
        }, cor: corDeCertos(context)),
      );
    }
    final partes = _partes(textos, cores);
    if (partes.isEmpty && botao == null) return const SizedBox.shrink();
    final proxima = controle.proximaLinhaSai;
    final mensagem = Padding(
      padding: EdgeInsets.fromLTRB(
        ladosDaMensagem,
        respiroDaMensagem.cima,
        ladosDaMensagem,
        proxima == null
            ? respiroDaMensagem.baixo
            : respiroDaMensagem.baixoComBotao,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  for (final (i, p) in partes.indexed) ...[
                    if (i > 0) const TextSpan(text: ' '),
                    p,
                  ],
                ],
              ),
              key: const Key('treino-mensagem'),
              style: TextStyle(
                fontSize: tamanhoDaMensagem,
                color: cores.onSurface,
              ),
            ),
          ),
          if (botao case (final texto, final aoTocar)) ...[
            const SizedBox(width: antesDoBotaoDaMensagem),
            FilledButton(
              key: const Key('treino-seguir'),
              onPressed: livre ? aoTocar : null,
              child: Text(texto),
            ),
          ],
        ],
      ),
    );
    if (controle.mensagem case NaoEstaNoRepertorio(:final avaliado?)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          mensagem,
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ladosDaMensagem,
              0,
              ladosDaMensagem,
              embaixoDaAvaliacao,
            ),
            child: LinhaDoAviso(controle: controle, avaliado: avaliado),
          ),
        ],
      );
    }
    if (proxima == null) return mensagem;
    final paraOComeco = proxima == ProximaLinha.bifurcacao;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        mensagem,
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, embaixoDoBotaoDeMudar),
          child: TextButton.icon(
            key: const Key('treino-mudar-proxima'),
            onPressed: livre ? controle.mudarAProximaLinha : null,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, alturaDoBotaoDeMudar),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: Icon(
              paraOComeco ? Icons.first_page : Icons.fork_right,
              size: 18,
            ),
            label: Text(
              paraOComeco
                  ? textos.mudarParaOComeco
                  : textos.mudarParaABifurcacao,
            ),
          ),
        ),
      ],
    );
  }

  List<InlineSpan> _partes(AppLocalizations textos, ColorScheme cores) {
    TextSpan forte(String texto, [Color? cor]) => TextSpan(
      text: texto,
      style: TextStyle(fontWeight: FontWeight.w700, color: cor),
    );
    return switch (controle.mensagem) {
      SemMensagem() || TreinoAcabou() => const [],
      Pergunta(:final anterior, :final quemJogou) => [
        if (anterior != null)
          TextSpan(text: textos.jogaramOLance(quemJogou.name, anterior)),
        forte(textos.qualEOSeuLance),
      ],
      PerguntaDoPlano(:final passo, :final total, :final quemEspera) => [
        TextSpan(
          children: [
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(
                  Icons.flag_outlined,
                  size: 16,
                  color: cores.primary,
                ),
              ),
            ),
            forte(textos.planoPasso(passo, total), cores.primary),
          ],
        ),
        TextSpan(text: textos.esperamNoTreino(quemEspera.name)),
        forte(textos.qualEOSeuLance),
      ],
      NaoEstaNoRepertorio(:final lance) => [
        forte(textos.naoEstaNesteRepertorio(lance), cores.error),
        TextSpan(text: textos.tenteDeNovo),
      ],
      TambemEsta(:final lance) => [
        TextSpan(text: textos.tambemEstaNoRepertorio(lance)),
      ],
      DicaPedida() => [
        forte(textos.dicaRotulo),
        TextSpan(text: textos.dicaTexto),
      ],
      ComOMotorAberto() => [
        forte(textos.comOMotorAberto),
        TextSpan(text: textos.contaComoComDica),
        forte(textos.qualEOSeuLance),
      ],
      RespostaVista(:final lance) => [
        forte(textos.respostaRotulo),
        TextSpan(text: textos.respostaTexto(lance)),
      ],
      IndoAteAPergunta() => [
        forte(textos.indoAteAPergunta, cores.primary),
        TextSpan(text: textos.toqueParaPular),
      ],
      Repetindo(:final ate) => [forte(textos.repetindoAte(ate), cores.primary)],
      LinhaCompleta(:final saiDe, :final doComeco) => [
        forte(textos.linhaCompleta),
        TextSpan(
          text: doComeco
              ? textos.aProximaSaiDoComeco
              : saiDe == null
              ? textos.aProximaSaiDaInicial
              : textos.aProximaSaiDe(saiDe),
        ),
      ],
    };
  }
}
