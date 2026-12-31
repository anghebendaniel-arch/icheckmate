import 'package:flutter/widgets.dart';

/// A tela de [context] está na aba escolhida e sem outra tela cheia por cima;
/// diálogo, menu ou folha não a cobrem. Para o didChangeDependencies, que roda
/// de novo quando muda.
///
/// O Overlay desliga o TickerMode da rota que uma tela cheia cobre; o
/// IndexedStack das abas, o Visibility.
bool telaAVista(BuildContext context) =>
    Visibility.of(context) && TickerMode.valuesOf(context).enabled;
