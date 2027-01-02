import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/andamento_da_abertura.dart';
import '../l10n/app_localizations.dart';
import 'livro_contas.dart';
import 'montagem_etiquetas.dart';
import 'relevo.dart';

/// "O Livro abriu", no resultado da prova que dá a 1ª medalha da abertura (R17). A
/// conta dele começa aqui, e não durante a prova.
class CartaoOLivroAbriu extends StatefulWidget {
  const CartaoOLivroAbriu({
    super.key,
    required this.contas,
    required this.id,
    required this.andamento,
    required this.aberturas,
    required this.aoAbrir,
  });

  final ContasDoLivro contas;
  final int id;
  final AndamentoDaAbertura andamento;
  final BaseDeAberturas aberturas;
  final VoidCallback aoAbrir;

  @override
  State<CartaoOLivroAbriu> createState() => _CartaoOLivroAbriuState();
}

class _CartaoOLivroAbriuState extends State<CartaoOLivroAbriu> {
  @override
  void initState() {
    super.initState();
    widget.contas
      ..addListener(_aoMudar)
      ..pedir(this, widget.id, widget.andamento.mapa, widget.aberturas);
  }

  @override
  void dispose() {
    widget.contas
      ..removeListener(_aoMudar)
      ..largar(this);
    super.dispose();
  }

  void _aoMudar() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final claro = cores.brightness == Brightness.light;
    final livro = widget.contas.livro(widget.id);
    final pronto = livro != null && livro.total > 0;
    const letra = TextStyle(fontSize: 13, height: 1.35);
    return Material(
      color: claro ? const Color(0xFFFFF6EC) : const Color(0xFF33271A),
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: claro ? const Color(0xFFC28B55) : const Color(0xFFA9784A),
        ),
        borderRadius: cantosDoCartao,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('prova-livro-abriu'),
        onTap: widget.aoAbrir,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              Icon(
                IconeDaSugestao.teoria.icone,
                size: 28,
                color: corDeTeoria(context),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      textos.livroAbriu,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    // Os dois ocupam o lugar: a tela não pode pular quando a
                    // conta chega.
                    Stack(
                      children: [
                        _SeVisivel(
                          !pronto,
                          Text(textos.livroNoSeuRitmo, style: letra),
                        ),
                        _SeVisivel(
                          pronto,
                          Text(
                            pronto
                                ? textos.livroJaComecaCom(
                                    livro.treinadas(widget.andamento.treinados),
                                    livro.total,
                                  )
                                : textos.livroJaComecaCom(99, 999),
                            key: const Key('prova-livro-comeca'),
                            style: letra,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, color: cores.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// [child], ou só o lugar dele, sem nada para o leitor de tela.
class _SeVisivel extends StatelessWidget {
  const _SeVisivel(this.visivel, this.child);

  final bool visivel;
  final Widget child;

  @override
  Widget build(BuildContext context) => Visibility(
    visible: visivel,
    maintainState: true,
    maintainAnimation: true,
    maintainSize: true,
    child: child,
  );
}
