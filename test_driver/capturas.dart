// A viagem das capturas do emulador para o driver (R14d), em Dart puro: o
// `capturar` dos cenários guarda cada uma em base64, pelo nome, nos dados que o
// integration_test manda no fim, e o driver a grava em PNG. A lista de números
// do integration_test dava uns 140 milhões de letras, e uma falha num cenário
// estourava a memória do app e perdia todas.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Onde as capturas ficam nos dados da resposta: {nome: base64}.
const chaveDasCapturas = 'capturas';

/// A captura como viaja no JSON.
String capturaParaViagem(List<int> bytes) => base64Encode(bytes);

/// Os bytes de volta. Texto que não é base64 lança FormatException.
Uint8List capturaDaViagem(String texto) => base64Decode(texto);

/// Põe a captura em [dados] (o reportData do binding) e tira dele a lista de
/// bytes que o takeScreenshot acabou de aumentar.
void guardarCaptura(Map<String, dynamic> dados, String nome, List<int> bytes) {
  dados.remove('screenshots');
  final capturas =
      (dados[chaveDasCapturas] ??= <String, dynamic>{}) as Map<String, dynamic>;
  capturas[nome] = capturaParaViagem(bytes);
}

/// Grava em [pasta]/`nome`.png cada captura de [dados]. A que não decodifica ou
/// não grava não impede as outras: no fim, um erro diz o nome de cada uma.
Future<void> gravarCapturas(
  Map<String, dynamic>? dados, {
  String pasta = 'capturas',
}) async {
  final capturas = dados?[chaveDasCapturas] as Map<String, dynamic>?;
  if (capturas == null) return;
  final problemas = <String>[];
  for (final MapEntry(key: nome, value: texto) in capturas.entries) {
    try {
      final bytes = capturaDaViagem(texto as String);
      final arquivo = File('$pasta/$nome.png');
      await arquivo.create(recursive: true);
      await arquivo.writeAsBytes(bytes);
    } on Object catch (erro) {
      // Só o tipo: a mensagem do FormatException traz pedaços do base64.
      problemas.add('$nome (${erro.runtimeType})');
    }
  }
  if (problemas.isNotEmpty) {
    throw StateError(
      'Capturas que não foram gravadas: ${problemas.join(', ')}',
    );
  }
}
