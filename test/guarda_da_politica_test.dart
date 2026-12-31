// Guarda da política de privacidade (POL-04): a página existe no endereço que
// o app abre, e o que ela promete continua verdade (sem cookies nem contagem
// de visitas; o app só com as permissões que ela cita; a internet usada num
// arquivo só, que pede só ao Chess.com e ao Lichess: C02a; e um serviço só, o da
// análise em segundo plano: C02b3).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/pagina_no_navegador.dart';

import 'apoio_das_guardas.dart';

const _pagina = 'site/privacidade.html';

/// O que faria a página carregar algo de fora ou rodar código.
final _deFora = RegExp(
  r'<script|<iframe|@import|url\(|\bsrc\s*=\s*["'
  "'"
  r']?\s*(?:https?:)?//|<link\b[^>]*(?:https?:)?//',
  caseSensitive: false,
);

final _permissao = RegExp(r'<uses-permission[^>]*>');
final _comentario = RegExp('<!--.*?-->', dotAll: true);

/// As tags uses-permission (também a -sdk-23) do manifesto de [tipo].
List<String> _permissoes(String tipo) => [
  for (final m in _permissao.allMatches(
    File('android/app/src/$tipo/AndroidManifest.xml')
        .readAsStringSync()
        .replaceAll(_comentario, ''),
  ))
    m.group(0)!,
];

void main() {
  test('a página e o ícone existem, e o app abre este arquivo', () {
    expect(File(_pagina).existsSync(), isTrue);
    expect(File('site/icone.png').existsSync(), isTrue);
    expect(enderecoDaPolitica.scheme, 'https');
    expect('site/${enderecoDaPolitica.pathSegments.last}', _pagina);
  });

  test('a página tem título, nome do app, data e contato', () {
    final html = File(_pagina).readAsStringSync();
    final titulo = RegExp('<title>(.*?)</title>').firstMatch(html)?.group(1);
    expect(titulo, contains('Política de privacidade'));
    expect(html, contains('iCheckmate'));
    expect(html, matches(RegExp(r'Atualizada em \d{2}/\d{2}/\d{4}\.')));
    expect(html, contains('mailto:ican.app.contato@gmail.com'));
  });

  test('a página não carrega nada de fora nem roda código', () {
    final html = File(_pagina).readAsStringSync();
    final problemas = [
      for (final m in _deFora.allMatches(html))
        '$_pagina:${linhaDe(html, m.start)}: tem "${m.group(0)}". A política '
            'diz que a página não usa cookies nem conta visitas: tire, ou '
            'atualize o texto antes.',
    ];
    expect(problemas, isEmpty, reason: problemas.join('\n'));
  });

  test('o app pede só estas cinco permissões, e a página diz para quê', () {
    const motivo =
        'A política (site/privacidade.html) diz que permissões o app, também o '
        'de teste, pede. Atualize a página, com a data, antes de mudar o '
        'manifesto.';
    const internet = '"android.permission.INTERNET"';
    expect(_permissoes('main'), [
      for (final nome in [
        'INTERNET',
        // A análise das partidas com o app fora da tela.
        'FOREGROUND_SERVICE',
        'FOREGROUND_SERVICE_DATA_SYNC',
        'POST_NOTIFICATIONS',
        'WAKE_LOCK',
      ])
        contains('"android.permission.$nome"'),
    ], reason: motivo);
    for (final tipo in ['debug', 'profile']) {
      expect(
        _permissoes(tipo),
        everyElement(contains(internet)),
        reason: '$tipo: $motivo',
      );
    }
    final html = File(_pagina).readAsStringSync();
    for (final citado in [
      'Chess.com',
      'Lichess',
      'nome de usuário',
      // A análise completa (C02b2): fica no aparelho, fora do backup, e sai com
      // "Apagar contas e partidas".
      'o que o Stockfish achou de cada posição',
      'as partidas baixadas, a análise delas e o uso do processador, não',
      // O medidor (TEC-10): fica no aparelho, fora do backup.
      'quantos minutos o Stockfish trabalhou no dia',
      'O calor do celular é lido na hora',
      'Apaga também o trabalho sem motivo',
      'As contas, as partidas e a análise delas:',
      // A análise em segundo plano (C02b3).
      'o app pede a permissão de notificações',
      'com o app fora da tela',
      'nada é enviado',
      'Negar não impede a análise',
    ]) {
      expect(html, contains(citado));
    }
    expect(html, isNot(contains('pede só a permissão de internet')));
  });

  test('um serviço só, o da análise, que outros apps não ligam', () {
    final servicos = [
      for (final tipo in ['main', 'debug', 'profile'])
        for (final m in RegExp(r'<service\b[^>]*>').allMatches(
          File('android/app/src/$tipo/AndroidManifest.xml').readAsStringSync(),
        ))
          m.group(0)!,
    ];
    expect(servicos, hasLength(1));
    expect(servicos.single, contains('android:name=".ServicoDaAnalise"'));
    expect(servicos.single, contains('android:exported="false"'));
    expect(
      servicos.single,
      contains('android:foregroundServiceType="dataSync"'),
    );
  });

  test('nada sem https no manifesto', () {
    for (final tipo in ['main', 'debug', 'profile']) {
      expect(
        File('android/app/src/$tipo/AndroidManifest.xml').readAsStringSync(),
        isNot(
          matches(RegExp('usesCleartextTraffic="true"|networkSecurityConfig')),
        ),
        reason: tipo,
      );
    }
  });

  test('só um arquivo usa a internet, e só pede ao Chess.com e ao Lichess', () {
    const rede = 'lib/app/rede_das_partidas.dart';
    final usa = RegExp(
      r'\bHttpClient\b|\b(?:Raw|Secure)?(?:Secure)?Socket\.connect|'
      r'\bWebSocket\b|NetworkImage|Image\.network|package:http/',
    );
    expect(
      [
        for (final caminho in arquivosDart('lib'))
          if (usa.hasMatch(File(caminho).readAsStringSync())) caminho,
      ],
      [rede],
      reason: 'A política diz que só "Minhas partidas" usa a internet.',
    );
    final enderecos = {
      for (final m in RegExp(
        r'https?://([\w.-]+)',
      ).allMatches(File(rede).readAsStringSync()))
        m.group(1)!,
    };
    // O do GitHub vai no User-Agent, para os sites saberem quem pede.
    expect(enderecos, {'api.chess.com', 'lichess.org', 'github.com'});
  });
}
