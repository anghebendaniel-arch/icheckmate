import 'package:material_ui/material_ui.dart';

import '../app/analise_completa.dart';
import '../app/medidor.dart';
import '../app/minhas_partidas.dart';
import '../app/motor_de_analise.dart';
import '../app/pagina_no_navegador.dart';
import '../app/preferencias.dart';
import '../app/registro_de_erros.dart';
import '../app/relatar_erro.dart';
import '../app/versao.dart';
import '../dominio/diagnostico.dart';
import '../l10n/app_localizations.dart';
import 'configuracoes_aparencia.dart';
import 'configuracoes_montagem.dart';
import 'configuracoes_motor.dart';
import 'configuracoes_partidas.dart';
import 'diagnostico.dart';

/// Configurações (POL-01): seções "Aparência" (TEC-07), "Stockfish" (E05),
/// "Montar com ajuda" (R09b), "Minhas partidas" (C02a), "Ajuda", com o
/// Diagnóstico (TEC-03), e "Sobre", com Política de privacidade (POL-04),
/// Licenças e Versão.
class TelaConfiguracoes extends StatefulWidget {
  const TelaConfiguracoes({
    super.key,
    required this.lerVersao,
    required this.abrirPagina,
    required this.registro,
    required this.preferencias,
    required this.partidas,
    required this.analise,
    required this.medidor,
    required this.motor,
  });

  final LeitorDeVersao lerVersao;
  final AbrirPagina abrirPagina;
  final RegistroDeErros registro;
  final Preferencias preferencias;
  final MinhasPartidas partidas;
  final AnaliseCompleta analise;
  final Medidor medidor;
  final MotorDeAnalise motor;

  @override
  State<TelaConfiguracoes> createState() => _TelaConfiguracoesState();
}

class _TelaConfiguracoesState extends State<TelaConfiguracoes> {
  /// `null` enquanto lê ou se a leitura falhou.
  VersaoDoApp? _versao;

  /// O pedido de abrir a política ainda não respondeu: outro toque não vale.
  bool _abrindoPolitica = false;

  @override
  void initState() {
    super.initState();
    widget.lerVersao().then(
      (versao) {
        if (mounted) setState(() => _versao = versao);
      },
      onError: (Object erro, StackTrace pilha) {
        // Sem a versão, o item "Versão" fica sem subtítulo.
        relatarErro(erro, pilha, AcaoDoApp.lerVersao);
      },
    );
  }

  Future<void> _abrirPolitica() async {
    if (_abrindoPolitica) return;
    _abrindoPolitica = true;
    try {
      await widget.abrirPagina(enderecoDaPolitica);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirPolitica);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).naoFoiPossivelAbrirAPagina,
            ),
          ),
        );
    } finally {
      _abrindoPolitica = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final versao = _versao;
    final textoDaVersao = versao == null
        ? null
        : textos.versaoEBuild(versao.versao, versao.build);
    return Scaffold(
      appBar: AppBar(title: Text(textos.configuracoes)),
      body: ListView(
        children: [
          TituloDaSecao(textos.aparencia),
          ConfiguracoesDaAparencia(preferencias: widget.preferencias),
          TituloDaSecao(textos.stockfish),
          ConfiguracoesDoMotor(preferencias: widget.preferencias),
          TituloDaSecao(textos.montarComAjuda),
          ConfiguracoesDaMontagem(
            preferencias: widget.preferencias,
            partidas: widget.partidas,
          ),
          TituloDaSecao(textos.minhasPartidas),
          ConfiguracoesDasPartidas(
            partidas: widget.partidas,
            analise: widget.analise,
          ),
          TituloDaSecao(textos.ajuda),
          ListenableBuilder(
            listenable: Listenable.merge([
              widget.registro,
              widget.medidor.semMotivo,
            ]),
            builder: (context, _) => ListTile(
              key: const Key('diagnostico'),
              leading: const Icon(Icons.troubleshoot),
              title: Text(textos.diagnostico),
              subtitle: Text(
                textos.errosRegistrados(
                  widget.registro.quantidade +
                      (widget.medidor.semMotivo.value == null ? 0 : 1),
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TelaDiagnostico(
                    registro: widget.registro,
                    medidor: widget.medidor,
                    motor: widget.motor,
                    versao: _versao,
                  ),
                ),
              ),
            ),
          ),
          TituloDaSecao(textos.sobre),
          ListTile(
            key: const Key('politica'),
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(textos.politicaDePrivacidade),
            subtitle: Text(textos.politicaSubtitulo),
            // Não é a setinha dos vizinhos: sai do app.
            trailing: const Icon(Icons.open_in_new),
            onTap: _abrirPolitica,
          ),
          ListTile(
            key: const Key('licencas'),
            leading: const Icon(Icons.copyright),
            title: Text(textos.licencas),
            subtitle: Text(textos.licencasSubtitulo),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: textos.tituloDoApp,
              applicationVersion: textoDaVersao,
              applicationLegalese: textos.textoDaGpl,
            ),
          ),
          ListTile(
            key: const Key('versao'),
            leading: const Icon(Icons.info_outline),
            title: Text(textos.versao),
            subtitle: textoDaVersao == null ? null : Text(textoDaVersao),
          ),
        ],
      ),
    );
  }
}

/// Título de seção de Configurações e do Diagnóstico ("Ajuda", "Sobre").
class TituloDaSecao extends StatelessWidget {
  const TituloDaSecao(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        texto,
        style: tema.textTheme.titleSmall?.copyWith(
          color: tema.colorScheme.primary,
        ),
      ),
    );
  }
}
