import 'package:dartchess/dartchess.dart' show Side;
import 'package:material_ui/material_ui.dart';

import '../dominio/posicao_montada.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'medida_do_texto.dart';
import 'montar_faixa.dart';
import 'relevo_do_botao.dart';

const _lados = 14.0;
const _alturaDoRoque = 32.0;
const _alturaDosBotoes = 38.0;
const _espacos = (alto: 6.0, secao: 10.0, titulo: 6.0, rodape: 8.0);

const _titulo = TextStyle(fontSize: 14, fontWeight: FontWeight.w500);
const _embaixoDoRoque = TextStyle(fontSize: 11.5);
const _ajuda = TextStyle(fontSize: 12);

/// O que [OpcoesDeMontar] precisa de altura numa tela de [largura], sem a linha
/// do motivo: o tabuleiro não muda de tamanho quando ela aparece ou some.
double alturaDasOpcoesDeMontar(BuildContext context, double largura) {
  final textos = AppLocalizations.of(context);
  double altura(String texto, TextStyle estilo) => medirTexto(
    context,
    TextSpan(text: texto, style: estilo),
    largura: largura - 2 * _lados,
  ).height;
  return _espacos.alto +
      kMinInteractiveDimension +
      _espacos.titulo +
      altura(textos.roque, _titulo) +
      _espacos.titulo +
      _alturaDoRoque +
      altura(textos.roquesDasBrancas, _embaixoDoRoque) +
      _espacos.secao +
      _alturaDosBotoes +
      _espacos.titulo +
      altura(textos.ajudaDeMontar, _ajuda) +
      _espacos.rodape;
}

/// O que fica embaixo das faixas em "Montar posição" (E03): por que a posição
/// não vale, quem joga, os roques, os três botões e a ajuda.
class OpcoesDeMontar extends StatelessWidget {
  const OpcoesDeMontar({
    super.key,
    required this.montada,
    required this.motivo,
    required this.semMotor,
    required this.aoMudar,
    required this.aoVirar,
  });

  final PosicaoMontada montada;
  final MotivoDaPosicao? motivo;

  /// Vale, mas o Stockfish não a analisa.
  final bool semMotor;
  final ValueChanged<PosicaoMontada> aoMudar;
  final VoidCallback aoVirar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        _lados,
        _espacos.alto,
        _lados,
        _espacos.rodape,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (motivo case final motivo?)
            _Aviso(
              key: const Key('montar-motivo'),
              icone: Icons.error,
              texto: textoDoMotivo(textos, motivo),
              cor: cores.error,
            )
          else if (semMotor)
            _Aviso(
              key: const Key('montar-aviso'),
              icone: Icons.info_outline,
              texto: textos.motorPosicaoRecusada,
              cor: cores.onSurfaceVariant,
            ),
          SizedBox(
            height: kMinInteractiveDimension,
            child: Row(
              children: [
                Text(textos.quemJoga, style: _titulo),
                const SizedBox(width: 12),
                Expanded(
                  child: EscolhaDeCor(
                    key: const Key('montar-vez'),
                    cor: montada.vez == Side.white
                        ? CorDoRepertorio.brancas
                        : CorDoRepertorio.pretas,
                    aoEscolher: (cor) => aoMudar(
                      montada.comAVez(
                        cor == CorDoRepertorio.brancas
                            ? Side.white
                            : Side.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: _espacos.titulo),
          Text(textos.roque, style: _titulo),
          SizedBox(height: _espacos.titulo),
          Row(
            children: [
              _roques(context, Side.white, textos.roquesDasBrancas),
              const SizedBox(width: 16),
              _roques(context, Side.black, textos.roquesDasPretas),
            ],
          ),
          SizedBox(height: _espacos.secao),
          Row(
            children: [
              _botao(
                context,
                'montar-virar',
                Icons.swap_vert,
                textos.virar,
                aoVirar,
              ),
              const SizedBox(width: 8),
              _botao(
                context,
                'montar-inicial',
                Icons.restart_alt,
                textos.posicaoInicial,
                () => aoMudar(PosicaoMontada.inicial),
                partes: 3,
              ),
              const SizedBox(width: 8),
              _botao(
                context,
                'montar-limpar',
                Icons.delete_sweep_outlined,
                textos.limpar,
                () => aoMudar(PosicaoMontada.vazia),
              ),
            ],
          ),
          SizedBox(height: _espacos.titulo),
          Text(
            textos.ajudaDeMontar,
            key: const Key('montar-ajuda'),
            style: _ajuda.copyWith(color: cores.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  /// Os dois botões de roque de [cor], com [embaixo] no meio deles.
  Widget _roques(BuildContext context, Side cor, String embaixo) => Column(
    children: [
      Row(
        children: [
          for (final roque in RoqueDaPosicao.values)
            if (roque.cor == cor) ...[
              if (!roque.curto) const SizedBox(width: 6),
              _Roque(
                roque: roque,
                ligado: montada.roques.contains(roque),
                aoTocar: montada.podeTer(roque)
                    ? () => aoMudar(montada.trocarRoque(roque))
                    : null,
              ),
            ],
        ],
      ),
      Text(
        embaixo,
        style: _embaixoDoRoque.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );

  Widget _botao(
    BuildContext context,
    String chave,
    IconData icone,
    String texto,
    VoidCallback aoTocar, {
    int partes = 2,
  }) {
    final cores = Theme.of(context).colorScheme;
    return Expanded(
      flex: partes,
      child: TextButton(
        key: Key(chave),
        onPressed: aoTocar,
        style: TextButton.styleFrom(
          fixedSize: const Size.fromHeight(_alturaDosBotoes),
          minimumSize: const Size(0, _alturaDosBotoes),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          backgroundColor: cores.surfaceContainer,
          foregroundColor: cores.onSurfaceVariant,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ).copyWith(shape: _forma(context)),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icone, size: 20),
              const SizedBox(width: 6),
              Text(texto),
            ],
          ),
        ),
      ),
    );
  }
}

WidgetStateProperty<OutlinedBorder> _forma(BuildContext context) =>
    formaDoBotao(
      Theme.of(context).brightness,
      const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    );

/// Um roque: ligado, com fundo; desligado, só o contorno; impossível, apagado.
class _Roque extends StatelessWidget {
  const _Roque({
    required this.roque,
    required this.ligado,
    required this.aoTocar,
  });

  final RoqueDaPosicao roque;
  final bool ligado;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    return SizedBox(
      width: 64,
      height: _alturaDoRoque,
      child: BotaoDeMontar(
        key: Key('montar-roque-${roque.sigla}'),
        rotulo: textos.nomeDoRoque(
          roque.curto ? 'curto' : 'longo',
          roque.cor.name,
        ),
        escolhido: ligado,
        aoTocar: aoTocar,
        raio: 8,
        decoracao: BoxDecoration(
          color: ligado ? cores.secondaryContainer : null,
          border: ligado
              ? null
              : Border.all(
                  color: aoTocar == null ? tema.disabledColor : cores.outline,
                ),
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            roque.curto ? textos.roqueCurto : textos.roqueLongo,
            style: _titulo.copyWith(
              color: aoTocar == null
                  ? tema.disabledColor
                  : ligado
                  ? cores.onSecondaryContainer
                  : cores.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({
    super.key,
    required this.icone,
    required this.texto,
    required this.cor,
  });

  final IconData icone;
  final String texto;
  final Color cor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      children: [
        Icon(icone, size: 18, color: cor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(texto, style: _titulo.copyWith(color: cor)),
        ),
      ],
    ),
  );
}

String textoDoMotivo(AppLocalizations textos, MotivoDaPosicao motivo) =>
    switch (motivo) {
      MotivoDaPosicao.faltaOReiDasBrancas => textos.faltaOReiDasBrancas,
      MotivoDaPosicao.faltaOReiDasPretas => textos.faltaOReiDasPretas,
      MotivoDaPosicao.faltamOsDoisReis => textos.faltamOsDoisReis,
      MotivoDaPosicao.reisLadoALado => textos.reisLadoALado,
      MotivoDaPosicao.peaoNaPrimeiraOuNaOitava => textos.peaoNaPonta,
      MotivoDaPosicao.brancasEmXeque => textos.brancasEmXeque,
      MotivoDaPosicao.pretasEmXeque => textos.pretasEmXeque,
      MotivoDaPosicao.xequeImpossivel => textos.xequeImpossivel,
    };
