import 'package:material_ui/material_ui.dart';

/// O nome do repertório e, embaixo, o que esta tela faz com ele: a montagem
/// (R09c) e o treino (T03b). Cabe em 48 de altura também com a letra grande: a
/// AppBar não deixa o título passar de 1,34 vez.
class TituloDaBarra extends StatelessWidget {
  const TituloDaBarra(
    this.nome, {
    super.key,
    required this.embaixo,
    required this.chaveDeBaixo,
  });

  final String nome;
  final String? embaixo;
  final Key chaveDeBaixo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        nome,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 17, height: 1.2),
      ),
      if (embaixo case final embaixo?)
        Text(
          embaixo,
          key: chaveDeBaixo,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            height: 1.2,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
    ],
  );
}

/// O título de uma das abas (R14c): inteiro. Se não cabe ao lado dos botões,
/// diminui.
class TituloDaAba extends StatelessWidget {
  const TituloDaAba(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(texto),
  );
}
