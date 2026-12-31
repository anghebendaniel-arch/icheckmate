import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/medidor.dart';
import '../app/motor_de_analise.dart';
import '../app/registro_de_erros.dart';
import '../app/versao.dart';
import '../dados/banco.dart';
import '../dominio/diagnostico.dart';
import '../l10n/app_localizations.dart';
import 'configuracoes.dart';
import 'diagnostico_textos.dart';
import 'diagnostico_uso.dart';

/// Diagnóstico (TEC-03): o uso do processador (TEC-10), o último erro de cada
/// área, a versão do app e a do banco, "Copiar tudo" e "Limpar". Atualiza-se
/// sozinha quando chega erro.
class TelaDiagnostico extends StatefulWidget {
  const TelaDiagnostico({
    super.key,
    required this.registro,
    required this.medidor,
    required this.motor,
    required this.versao,
  });

  final RegistroDeErros registro;
  final Medidor medidor;
  final MotorDeAnalise motor;

  /// `null` se a leitura falhou (ou ainda não terminou): "Versão" sem
  /// subtítulo e "não lida" no texto copiado.
  final VersaoDoApp? versao;

  @override
  State<TelaDiagnostico> createState() => _TelaDiagnosticoState();
}

class _TelaDiagnosticoState extends State<TelaDiagnostico> {
  RegistroDeErros get _registro => widget.registro;
  Medidor get _medidor => widget.medidor;

  /// "App inteiro agora" só mede com esta tela à vista.
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    _medidor.olhando = true;
    _ciclo = AppLifecycleListener(
      onHide: () => _medidor.olhando = false,
      onShow: () => _medidor.olhando = true,
    );
  }

  @override
  void dispose() {
    _ciclo.dispose();
    _medidor.olhando = false;
    super.dispose();
  }

  void _limpar() {
    _registro.limpar();
    _medidor.limpar();
  }

  Future<void> _copiar(BuildContext context) async {
    final textos = AppLocalizations.of(context);
    final mensageiro = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(
        text: textoDoDiagnostico(
          textos,
          versao: widget.versao,
          versaoDoBanco: BancoDoApp.versaoDoEsquema,
          uso: linhasDoUso(
            textos,
            medidor: _medidor,
            motor: widget.motor.estado.value,
          ),
          erros: _registro.erros,
        ),
      ),
    );
    mensageiro
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(textos.copiado)));
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final versao = widget.versao;
    return Scaffold(
      appBar: AppBar(title: Text(textos.diagnostico)),
      body: ListenableBuilder(
        listenable: Listenable.merge([_registro, _medidor.semMotivo]),
        builder: (context, _) {
          final erros = _registro.erros;
          final semMotivo = _medidor.semMotivo.value;
          return ListView(
            // Acima da barra do sistema (Android 15 ou mais novo).
            padding: EdgeInsets.only(
              bottom: 24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              TituloDaSecao(textos.usoDoProcessador),
              LinhaDoUso(
                key: const Key('uso-stockfish-agora'),
                icone: Icons.memory,
                titulo: textos.stockfishAgora,
                valor: widget.motor.estado,
                texto: (estado) => stockfishAgora(textos, estado),
                erro: (estado) => estado.processo == ProcessoAgora.naoFechou,
              ),
              LinhaDoUso(
                key: const Key('uso-stockfish-hoje'),
                icone: Icons.schedule,
                titulo: textos.stockfishHoje,
                valor: _medidor.hoje,
                texto: (hoje) => stockfishHoje(textos, hoje),
              ),
              LinhaDoUso(
                key: const Key('uso-app-agora'),
                icone: Icons.speed,
                titulo: textos.appInteiroAgora,
                valor: _medidor.agora,
                texto: (agora) => appAgora(textos, agora),
              ),
              LinhaDoUso(
                key: const Key('uso-calor'),
                icone: Icons.device_thermostat,
                titulo: textos.calorDoCelular,
                valor: _medidor.calor,
                texto: (calor) => calorDoCelular(textos, calor),
              ),
              if (semMotivo != null)
                _CartaoDeErro(
                  key: const Key('uso-sem-motivo'),
                  titulo: textos.trabalhoSemMotivo,
                  quando: semMotivo.quando,
                  mensagem: trabalhoSemMotivo(textos, semMotivo),
                )
              else
                _Nenhum(
                  key: const Key('uso-sem-motivo'),
                  titulo: textos.trabalhoSemMotivo,
                  texto: textos.nenhumaVez,
                ),
              TituloDaSecao(textos.ultimoErroDeCadaArea),
              for (final area in AreaDoDiagnostico.values)
                if (erros[area] case final erro?)
                  _CartaoDeErro(
                    key: Key('area-${area.name}'),
                    titulo: nomeDaArea(textos, area),
                    quando: erro.quando,
                    acao: nomeDaAcao(textos, erro.acao),
                    mensagem: erro.mensagem,
                  )
                else
                  _Nenhum(
                    key: Key('area-${area.name}'),
                    titulo: nomeDaArea(textos, area),
                    texto: textos.nenhumErroRegistrado,
                  ),
              TituloDaSecao(textos.esteApp),
              ListTile(
                key: const Key('diagnostico-versao'),
                leading: const Icon(Icons.info_outline),
                title: Text(textos.versao),
                subtitle: versao == null
                    ? null
                    : Text(textos.versaoEBuild(versao.versao, versao.build)),
              ),
              ListTile(
                leading: const Icon(Icons.storage),
                title: Text(textos.bancoDeDados),
                subtitle: Text(
                  textos.versaoDoBanco(BancoDoApp.versaoDoEsquema),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('copiar-tudo'),
                      onPressed: () => unawaited(_copiar(context)),
                      icon: const Icon(Icons.content_copy),
                      label: Text(textos.copiarTudo),
                    ),
                    OutlinedButton.icon(
                      key: const Key('limpar-diagnostico'),
                      onPressed: erros.isEmpty && semMotivo == null
                          ? null
                          : _limpar,
                      icon: const Icon(Icons.delete_outline),
                      label: Text(textos.limpar),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Área sem erro.
class _Nenhum extends StatelessWidget {
  const _Nenhum({super.key, required this.titulo, required this.texto});

  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(
      Icons.check_circle_outline,
      color: Theme.of(context).colorScheme.primary,
    ),
    title: Text(titulo),
    subtitle: Text(texto),
  );
}

/// Área com erro, ou o trabalho sem motivo, que não tem [acao]: cartão
/// errorContainer com a data, a ação e a mensagem inteira (quebra linha, nunca é
/// cortada).
class _CartaoDeErro extends StatelessWidget {
  const _CartaoDeErro({
    super.key,
    required this.titulo,
    required this.quando,
    this.acao,
    required this.mensagem,
  });

  final String titulo;
  final DateTime quando;
  final String? acao;
  final String mensagem;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    TextStyle estilo(double tamanho) =>
        TextStyle(fontSize: tamanho, color: cores.onErrorContainer);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cores.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error, color: cores.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: estilo(16)),
                    Text(quandoDoErro(textos, quando), style: estilo(14)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (acao case final acao?) ...[
            Text(acao, style: estilo(14)),
            const SizedBox(height: 4),
          ],
          Text(mensagem, style: estilo(13)),
        ],
      ),
    );
  }
}
