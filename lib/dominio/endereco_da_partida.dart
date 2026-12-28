/// A página de uma partida no site (C03).
library;

import 'partida_online.dart';

const _sites = {'chess.com', 'www.chess.com', 'lichess.org'};

/// Nulo se o endereço guardado não é um https de um dos dois sites: a tela não
/// o abre.
Uri? paginaDaPartida(PartidaOnline partida) {
  final uri = Uri.tryParse(partida.endereco);
  return uri != null &&
          uri.scheme == 'https' &&
          uri.userInfo.isEmpty &&
          _sites.contains(uri.host)
      ? uri
      : null;
}
