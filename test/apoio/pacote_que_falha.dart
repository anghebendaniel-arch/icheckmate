// Os assets do app, com falha nos arquivos escolhidos (R05).
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class PacoteQueFalha extends PlatformAssetBundle {
  /// O fim do caminho dos arquivos que não abrem.
  final falham = <String>{};

  @override
  Future<ByteData> load(String key) async {
    if (falham.any(key.endsWith)) throw FlutterError('sem o arquivo $key');
    return super.load(key);
  }
}
