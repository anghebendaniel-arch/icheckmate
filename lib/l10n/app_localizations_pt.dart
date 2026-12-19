// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get tituloDoApp => 'iCheckmate';

  @override
  String get posicaoInicial => 'Posição inicial';

  @override
  String get recomecar => 'Recomeçar';

  @override
  String get tabuleiroLivre => 'Tabuleiro livre';

  @override
  String get meusTreinos => 'Meus treinos';

  @override
  String get configuracoes => 'Configurações';

  @override
  String get criar => 'Criar';

  @override
  String get pesquisar => 'Pesquisar';

  @override
  String get filtroTodos => 'Todos';

  @override
  String get brancas => 'Brancas';

  @override
  String get pretas => 'Pretas';

  @override
  String get nenhumRepertorioAinda => 'Nenhum repertório ainda';

  @override
  String get toqueEmCriar =>
      'Toque em “Criar” para montar um repertório de brancas ou de pretas.';

  @override
  String get nenhumRepertorioEncontrado => 'Nenhum repertório encontrado.';

  @override
  String get novoRepertorio => 'Novo repertório';

  @override
  String get editarRepertorio => 'Editar repertório';

  @override
  String get nome => 'Nome';

  @override
  String get descricaoOpcional => 'Descrição (opcional)';

  @override
  String get ateDuzentosCaracteres => 'Até 200 caracteres';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get salvar => 'Salvar';

  @override
  String get maisOpcoes => 'Mais opções';

  @override
  String get editarNomeEDescricao => 'Editar nome e descrição';

  @override
  String get moverParaALixeira => 'Mover para a lixeira';

  @override
  String get desfazer => 'DESFAZER';

  @override
  String get estudoNaProximaVersao =>
      'O estudo do repertório chega na próxima versão.';

  @override
  String get naoFoiPossivelAbrir => 'Não foi possível abrir os repertórios.';

  @override
  String get naoFoiPossivelSalvar => 'Não foi possível salvar. Tente de novo.';

  @override
  String get sobre => 'Sobre';

  @override
  String get licencas => 'Licenças';

  @override
  String get licencasSubtitulo =>
      'Código aberto (GPL-3) e licenças de terceiros';

  @override
  String get versao => 'Versão';

  @override
  String get textoDaGpl =>
      'Código aberto sob a licença GPL-3. Código-fonte: github.com/anghebendaniel-arch/icheckmate';

  @override
  String get baseDeAberturasNome =>
      'Base de aberturas do Lichess (lichess-org/chess-openings, commit 48a8c0e)';

  @override
  String get baseDeAberturasLicenca =>
      'CC0 1.0 Universal: dedicada ao domínio público. https://creativecommons.org/publicdomain/zero/1.0/';

  @override
  String foiParaALixeira(String nome) {
    return '“$nome” foi para a lixeira';
  }

  @override
  String versaoEBuild(String versao, String build) {
    return '$versao (build $build)';
  }

  @override
  String linhaDaCor(String cor, String posicoes) {
    return '$cor · $posicoes';
  }

  @override
  String contagemDePosicoes(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade posições',
      one: '1 posição',
      zero: 'nenhum lance ainda',
    );
    return '$_temp0';
  }
}
