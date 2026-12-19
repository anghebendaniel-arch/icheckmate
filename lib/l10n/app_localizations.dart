import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('pt')];

  /// Nome do app na lista de tarefas e na tela de licenças.
  ///
  /// In pt, this message translates to:
  /// **'iCheckmate'**
  String get tituloDoApp;

  /// Texto abaixo do tabuleiro antes de a linha jogada ter um nome de abertura.
  ///
  /// In pt, this message translates to:
  /// **'Posição inicial'**
  String get posicaoInicial;

  /// Botão que volta o tabuleiro à posição inicial.
  ///
  /// In pt, this message translates to:
  /// **'Recomeçar'**
  String get recomecar;

  /// Título da tela do tabuleiro livre e rótulo do botão dela na barra de baixo.
  ///
  /// In pt, this message translates to:
  /// **'Tabuleiro livre'**
  String get tabuleiroLivre;

  /// Título da tela dos repertórios e rótulo do botão dela na barra de baixo.
  ///
  /// In pt, this message translates to:
  /// **'Meus treinos'**
  String get meusTreinos;

  /// Título da tela de configurações e rótulo do botão dela na barra de baixo.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get configuracoes;

  /// Botão da barra de Meus treinos e botão de confirmar do diálogo Novo repertório.
  ///
  /// In pt, this message translates to:
  /// **'Criar'**
  String get criar;

  /// Dica do campo de pesquisa de Meus treinos.
  ///
  /// In pt, this message translates to:
  /// **'Pesquisar'**
  String get pesquisar;

  /// Chip do filtro de cor: todos os repertórios.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get filtroTodos;

  /// Chip do filtro, botão de cor do diálogo e linha da cor do cartão.
  ///
  /// In pt, this message translates to:
  /// **'Brancas'**
  String get brancas;

  /// Chip do filtro, botão de cor do diálogo e linha da cor do cartão.
  ///
  /// In pt, this message translates to:
  /// **'Pretas'**
  String get pretas;

  /// Título da tela vazia de Meus treinos.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum repertório ainda'**
  String get nenhumRepertorioAinda;

  /// Texto da tela vazia de Meus treinos.
  ///
  /// In pt, this message translates to:
  /// **'Toque em “Criar” para montar um repertório de brancas ou de pretas.'**
  String get toqueEmCriar;

  /// Meus treinos com repertórios, mas nenhum passa na pesquisa ou no filtro.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum repertório encontrado.'**
  String get nenhumRepertorioEncontrado;

  /// Título do diálogo de criar repertório.
  ///
  /// In pt, this message translates to:
  /// **'Novo repertório'**
  String get novoRepertorio;

  /// Título do diálogo de editar repertório.
  ///
  /// In pt, this message translates to:
  /// **'Editar repertório'**
  String get editarRepertorio;

  /// Rótulo do campo do nome do repertório.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get nome;

  /// Rótulo do campo da descrição do repertório.
  ///
  /// In pt, this message translates to:
  /// **'Descrição (opcional)'**
  String get descricaoOpcional;

  /// Ajuda abaixo do campo da descrição.
  ///
  /// In pt, this message translates to:
  /// **'Até 200 caracteres'**
  String get ateDuzentosCaracteres;

  /// Botão que fecha o diálogo sem gravar.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancelar;

  /// Botão de confirmar do diálogo Editar repertório.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get salvar;

  /// Dica do botão ⋮ do cartão.
  ///
  /// In pt, this message translates to:
  /// **'Mais opções'**
  String get maisOpcoes;

  /// Item do menu ⋮ do cartão.
  ///
  /// In pt, this message translates to:
  /// **'Editar nome e descrição'**
  String get editarNomeEDescricao;

  /// Item do menu ⋮ do cartão.
  ///
  /// In pt, this message translates to:
  /// **'Mover para a lixeira'**
  String get moverParaALixeira;

  /// Ação do aviso de lixeira.
  ///
  /// In pt, this message translates to:
  /// **'DESFAZER'**
  String get desfazer;

  /// Aviso provisório ao tocar num cartão (a R02 troca pelo estudo).
  ///
  /// In pt, this message translates to:
  /// **'O estudo do repertório chega na próxima versão.'**
  String get estudoNaProximaVersao;

  /// Meus treinos quando o banco não abre.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir os repertórios.'**
  String get naoFoiPossivelAbrir;

  /// Aviso quando uma gravação no banco falha.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar. Tente de novo.'**
  String get naoFoiPossivelSalvar;

  /// Título de seção em Configurações.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get sobre;

  /// Item de Configurações que abre a tela de licenças.
  ///
  /// In pt, this message translates to:
  /// **'Licenças'**
  String get licencas;

  /// Subtítulo do item Licenças.
  ///
  /// In pt, this message translates to:
  /// **'Código aberto (GPL-3) e licenças de terceiros'**
  String get licencasSubtitulo;

  /// Item de Configurações com a versão do app.
  ///
  /// In pt, this message translates to:
  /// **'Versão'**
  String get versao;

  /// Texto no topo da tela de licenças.
  ///
  /// In pt, this message translates to:
  /// **'Código aberto sob a licença GPL-3. Código-fonte: github.com/anghebendaniel-arch/icheckmate'**
  String get textoDaGpl;

  /// Nome da base de aberturas na lista da tela de licenças.
  ///
  /// In pt, this message translates to:
  /// **'Base de aberturas do Lichess (lichess-org/chess-openings, commit 48a8c0e)'**
  String get baseDeAberturasNome;

  /// Licença da base de aberturas na tela de licenças.
  ///
  /// In pt, this message translates to:
  /// **'CC0 1.0 Universal: dedicada ao domínio público. https://creativecommons.org/publicdomain/zero/1.0/'**
  String get baseDeAberturasLicenca;

  /// Aviso depois de mover um repertório para a lixeira.
  ///
  /// In pt, this message translates to:
  /// **'“{nome}” foi para a lixeira'**
  String foiParaALixeira(String nome);

  /// Versão do app instalado, em Configurações e na tela de licenças.
  ///
  /// In pt, this message translates to:
  /// **'{versao} (build {build})'**
  String versaoEBuild(String versao, String build);

  /// Linha da cor no cartão: cor e contagem de posições.
  ///
  /// In pt, this message translates to:
  /// **'{cor} · {posicoes}'**
  String linhaDaCor(String cor, String posicoes);

  /// Quantas posições o repertório tem (na R01, sempre 0).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{nenhum lance ainda} =1{1 posição} other{{quantidade} posições}}'**
  String contagemDePosicoes(int quantidade);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
