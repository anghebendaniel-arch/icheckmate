import 'package:material_ui/material_ui.dart';

import '../app/analise_completa.dart';

/// Diz à análise que esta tela dela está na frente (C02b2): com ela rodando, a
/// tela do aparelho não apaga.
class AnaliseNaFrente extends StatefulWidget {
  const AnaliseNaFrente({
    super.key,
    required this.analise,
    required this.child,
  });

  final AnaliseCompleta analise;
  final Widget child;

  @override
  State<AnaliseNaFrente> createState() => _AnaliseNaFrenteState();
}

class _AnaliseNaFrenteState extends State<AnaliseNaFrente> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // De novo quando outra tela entra por cima ou sai dela.
    widget.analise.telaNaFrente(
      this,
      naFrente: ModalRoute.isCurrentOf(context) ?? false,
    );
  }

  @override
  void dispose() {
    widget.analise.telaNaFrente(this, naFrente: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
