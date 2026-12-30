import 'package:material_ui/material_ui.dart';

/// Os tempos do efeito de todo resultado do app (R14b): a parada com o ✓, o
/// resultado que sobe, o anel que enche e os quadrinhos.
class RitmoDoResultado {
  const RitmoDoResultado({
    this.parada = const Duration(milliseconds: 900),
    this.movimento = const Duration(milliseconds: 1000),
  });

  /// Sem parada nem movimento, para os testes e cenários que não são do efeito.
  static const semEspera = RitmoDoResultado(
    parada: Duration.zero,
    movimento: Duration.zero,
  );

  /// O dos resultados abertos daqui em diante. O app nunca o troca; testes e
  /// cenários podem encurtar ou segurar.
  static RitmoDoResultado atual = const RitmoDoResultado();

  /// O tabuleiro parado, com o último lance e o ✓.
  final Duration parada;

  /// Do resultado aparecer até o anel encher.
  final Duration movimento;
}

/// Quanto do efeito um resultado tem.
enum EfeitoDoFim {
  /// Um resultado que a pessoa já viu: tudo pronto.
  nenhum,

  /// A saída no meio: só o aparecer e o anel.
  semQuadros,
  inteiro,
}

/// O resultado aparece subindo. O que está dentro lê o andamento por
/// [EfeitoDoResultado.anel] e [EfeitoDoResultado.quadro]. Cada resultado novo
/// precisa de outra [key]. Com "Remover animações" do Android, tudo pronto.
class EfeitoDoResultado extends StatefulWidget {
  const EfeitoDoResultado({
    super.key,
    this.efeito = EfeitoDoFim.inteiro,
    required this.child,
  });

  final EfeitoDoFim efeito;
  final Widget child;

  /// De 0 a 1, desacelerando; parado em 1 fora de um efeito.
  static Animation<double> anel(BuildContext context) =>
      _parte(context, 200, 1000, Curves.easeOutCubic);

  /// O resultado aparecendo.
  static Animation<double> entrada(BuildContext context) =>
      _parte(context, 0, 300, Curves.easeOut);

  /// O quadrinho [i], um depois do outro.
  static Animation<double> quadro(BuildContext context, int i) {
    final onde = _Andamento.de(context);
    return onde == null || onde.efeito != EfeitoDoFim.inteiro
        ? kAlwaysCompleteAnimation
        : _parte(context, 350 + 90 * i, 550 + 90 * i, Curves.easeOut);
  }

  /// De [de] a [ate], em milésimos do movimento, que dura 1 s.
  static Animation<double> _parte(
    BuildContext context,
    int de,
    int ate,
    Curve curva,
  ) => switch (_Andamento.de(context)) {
    null => kAlwaysCompleteAnimation,
    final onde => onde.relogio.drive(
      CurveTween(curve: Interval(de / 1000, ate / 1000, curve: curva)),
    ),
  };

  @override
  State<EfeitoDoResultado> createState() => _EfeitoDoResultadoState();
}

class _EfeitoDoResultadoState extends State<EfeitoDoResultado>
    with SingleTickerProviderStateMixin {
  late final AnimationController _relogio = AnimationController(
    vsync: this,
    duration: RitmoDoResultado.atual.movimento,
  );
  bool _comecou = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pronto =
        widget.efeito == EfeitoDoFim.nenhum ||
        _relogio.duration == Duration.zero ||
        MediaQuery.disableAnimationsOf(context);
    if (pronto) {
      _relogio.value = 1;
    } else if (!_comecou) {
      _relogio.forward();
    }
    _comecou = true;
  }

  @override
  void dispose() {
    _relogio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Andamento(
    relogio: _relogio,
    efeito: widget.efeito,
    child: Builder(
      builder: (context) => Subindo(
        EfeitoDoResultado.entrada(context),
        de: 28,
        child: widget.child,
      ),
    ),
  );
}

class _Andamento extends InheritedWidget {
  const _Andamento({
    required this.relogio,
    required this.efeito,
    required super.child,
  });

  final AnimationController relogio;
  final EfeitoDoFim efeito;

  static _Andamento? de(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Andamento>();

  @override
  bool updateShouldNotify(_Andamento antes) =>
      antes.relogio != relogio || antes.efeito != efeito;
}

/// Aparece enquanto sobe [de] dp.
class Subindo extends StatelessWidget {
  const Subindo(
    this.quanto, {
    super.key,
    required this.de,
    required this.child,
  });

  final Animation<double> quanto;
  final double de;
  final Widget child;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: quanto,
    child: AnimatedBuilder(
      animation: quanto,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, de * (1 - quanto.value)),
        child: child,
      ),
      child: child,
    ),
  );
}

/// No lugar da frase, na parada: o ✓ e "Treino completo".
class FraseDaParada extends StatelessWidget {
  const FraseDaParada(this.texto, {super.key, required this.cor});

  final String texto;

  /// O verde.
  final Color cor;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(shape: BoxShape.circle, color: cor),
        child: Icon(
          Icons.check,
          size: 18,
          color: Theme.of(context).colorScheme.surface,
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Semantics(
          liveRegion: true,
          child: Text(
            texto,
            key: const Key('parada-frase'),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: cor,
            ),
          ),
        ),
      ),
    ],
  );
}
