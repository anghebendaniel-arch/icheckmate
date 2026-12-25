import 'package:material_ui/material_ui.dart';

import '../dominio/proxima_linha.dart';
import '../l10n/app_localizations.dart';
import 'estudo_comentario.dart';
import 'fichas_da_linha.dart';
import 'treino_controle.dart';
import 'treino_mensagem.dart';

/// O painel do treino: as fichas da linha, o comentário do lance acertado e a
/// mensagem com o botão. A mensagem fica sempre na tela: se faltar altura,
/// rolam as fichas e o comentário, mostrando o fim.
class PainelDoTreino extends StatefulWidget {
  const PainelDoTreino({super.key, required this.controle});

  final ControleDoTreino controle;

  @override
  State<PainelDoTreino> createState() => _PainelDoTreinoState();
}

class _PainelDoTreinoState extends State<PainelDoTreino> {
  final _rolagem = ScrollController();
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
    final controle = widget.controle;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, limites) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  controller: _rolagem,
                  // Ao contrário: parada, mostra o fim da linha.
                  reverse: true,
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FichasDaLinha(
                        fichas: controle.fichas,
                        esperas: controle.esperas,
                        atual: controle.fichaAtual,
                        aoTocar: null,
                        seguirAtual: controle.revendo,
                      ),
                      if (controle.comentario case final texto?)
                        QuadroDoComentario(texto: texto, aoTocar: null),
                    ],
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: limites.maxHeight),
                child: SingleChildScrollView(
                  child: _Mensagem(controle: controle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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
    final partes = _partes(textos, cores);
    if (partes.isEmpty && botao == null) return const SizedBox.shrink();
    final proxima = controle.proximaLinhaSai;
    final mensagem = Padding(
      padding: EdgeInsets.fromLTRB(14, 6, 14, proxima == null ? 10 : 4),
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
              style: TextStyle(fontSize: 14.5, color: cores.onSurface),
            ),
          ),
          if (botao case (final texto, final aoTocar)) ...[
            const SizedBox(width: 12),
            FilledButton(
              key: const Key('treino-seguir'),
              onPressed: livre ? aoTocar : null,
              child: Text(texto),
            ),
          ],
        ],
      ),
    );
    if (proxima == null) return mensagem;
    final paraOComeco = proxima == ProximaLinha.bifurcacao;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        mensagem,
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
          child: TextButton.icon(
            key: const Key('treino-mudar-proxima'),
            onPressed: livre ? controle.mudarAProximaLinha : null,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 36),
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
      SemMensagem() => const [],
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
      RespostaVista(:final lance) => [
        forte(textos.respostaRotulo),
        TextSpan(text: textos.respostaTexto(lance)),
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
