import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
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
/// import 'generated/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'Maps · protótipo IHC'**
  String get appTitle;

  /// No description provided for @activeProfileSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Perfil ativo: {name}. Toque para editar.'**
  String activeProfileSemantics(String name);

  /// No description provided for @arrivedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você chegou!'**
  String get arrivedTitle;

  /// No description provided for @arrivedBody.
  ///
  /// In pt, this message translates to:
  /// **'{place}. Bom proveito!'**
  String arrivedBody(String place);

  /// No description provided for @attrBusy.
  ///
  /// In pt, this message translates to:
  /// **'Movimento {level}'**
  String attrBusy(String level);

  /// No description provided for @attrLit.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% iluminada'**
  String attrLit(int percent);

  /// No description provided for @attrSlope.
  ///
  /// In pt, this message translates to:
  /// **'Inclinação até {percent}%'**
  String attrSlope(int percent);

  /// No description provided for @attrStairs.
  ///
  /// In pt, this message translates to:
  /// **'Tem escadas'**
  String get attrStairs;

  /// No description provided for @attrNoStairs.
  ///
  /// In pt, this message translates to:
  /// **'Sem escadas'**
  String get attrNoStairs;

  /// No description provided for @audioToggle.
  ///
  /// In pt, this message translates to:
  /// **'Áudio'**
  String get audioToggle;

  /// No description provided for @hapticsToggle.
  ///
  /// In pt, this message translates to:
  /// **'Vibração'**
  String get hapticsToggle;

  /// No description provided for @endNavigation.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar'**
  String get endNavigation;

  /// No description provided for @automationTitle.
  ///
  /// In pt, this message translates to:
  /// **'Automação'**
  String get automationTitle;

  /// No description provided for @back.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get back;

  /// No description provided for @close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @send.
  ///
  /// In pt, this message translates to:
  /// **'Enviar'**
  String get send;

  /// No description provided for @done.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get done;

  /// No description provided for @busTitle.
  ///
  /// In pt, this message translates to:
  /// **'A pé + transporte público · {minutes} min'**
  String busTitle(int minutes);

  /// No description provided for @busStopLine.
  ///
  /// In pt, this message translates to:
  /// **'Ponto perto de {place} · 3 min a pé'**
  String busStopLine(String place);

  /// No description provided for @busAlert.
  ///
  /// In pt, this message translates to:
  /// **'Avisar quando estiver chegando'**
  String get busAlert;

  /// No description provided for @busAlertSet.
  ///
  /// In pt, this message translates to:
  /// **'Vamos avisar quando o {line} estiver chegando'**
  String busAlertSet(String line);

  /// No description provided for @busAlertSpeech.
  ///
  /// In pt, this message translates to:
  /// **'O ônibus {line}, {description}, chega em {minutes} minutos.'**
  String busAlertSpeech(String line, String description, int minutes);

  /// No description provided for @busColorWhiteRedBlue.
  ///
  /// In pt, this message translates to:
  /// **'branco com faixas vermelha e azul'**
  String get busColorWhiteRedBlue;

  /// No description provided for @busColorGreenWhite.
  ///
  /// In pt, this message translates to:
  /// **'branco com verde, articulado, com hastes no teto'**
  String get busColorGreenWhite;

  /// No description provided for @busColorBlueSilver.
  ///
  /// In pt, this message translates to:
  /// **'azul com prata, articulado'**
  String get busColorBlueSilver;

  /// No description provided for @busIllustrativeNote.
  ///
  /// In pt, this message translates to:
  /// **'Linhas e horários ilustrativos para o protótipo. Fotos reais do Wikimedia Commons.'**
  String get busIllustrativeNote;

  /// No description provided for @changeProfile.
  ///
  /// In pt, this message translates to:
  /// **'Trocar perfil'**
  String get changeProfile;

  /// No description provided for @continueRoute.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get continueRoute;

  /// No description provided for @seeAlternative.
  ///
  /// In pt, this message translates to:
  /// **'Ver alternativa'**
  String get seeAlternative;

  /// No description provided for @criteriaTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que importa para você'**
  String get criteriaTitle;

  /// No description provided for @criteriaLit.
  ///
  /// In pt, this message translates to:
  /// **'Priorizar ruas iluminadas'**
  String get criteriaLit;

  /// No description provided for @criteriaLitSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Usa dados de iluminação pública quando existem'**
  String get criteriaLitSubtitle;

  /// No description provided for @criteriaBusy.
  ///
  /// In pt, this message translates to:
  /// **'Preferir ruas movimentadas'**
  String get criteriaBusy;

  /// No description provided for @criteriaBusySubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Comércio aberto e mais pessoas por perto'**
  String get criteriaBusySubtitle;

  /// No description provided for @criteriaStairs.
  ///
  /// In pt, this message translates to:
  /// **'Evitar escadas'**
  String get criteriaStairs;

  /// No description provided for @criteriaStairsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Para cadeira de rodas, carrinho ou mala'**
  String get criteriaStairsSubtitle;

  /// No description provided for @criteriaSlope.
  ///
  /// In pt, this message translates to:
  /// **'Inclinação máxima'**
  String get criteriaSlope;

  /// No description provided for @criteriaExtraTime.
  ///
  /// In pt, this message translates to:
  /// **'Tempo extra aceitável'**
  String get criteriaExtraTime;

  /// No description provided for @demoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Menu do apresentador'**
  String get demoTitle;

  /// No description provided for @demoHome.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get demoHome;

  /// No description provided for @demoRoutes.
  ///
  /// In pt, this message translates to:
  /// **'Rotas'**
  String get demoRoutes;

  /// No description provided for @demoProfile.
  ///
  /// In pt, this message translates to:
  /// **'Editor de perfil'**
  String get demoProfile;

  /// No description provided for @demoOrientation.
  ///
  /// In pt, this message translates to:
  /// **'Orientação inicial'**
  String get demoOrientation;

  /// No description provided for @demoNavigation.
  ///
  /// In pt, this message translates to:
  /// **'Navegação'**
  String get demoNavigation;

  /// No description provided for @demoWarning.
  ///
  /// In pt, this message translates to:
  /// **'Aviso sem dados'**
  String get demoWarning;

  /// No description provided for @demoBus.
  ///
  /// In pt, this message translates to:
  /// **'Ônibus'**
  String get demoBus;

  /// No description provided for @demoClockNight.
  ///
  /// In pt, this message translates to:
  /// **'Simular 21:40'**
  String get demoClockNight;

  /// No description provided for @demoClockDay.
  ///
  /// In pt, this message translates to:
  /// **'Simular 14:10'**
  String get demoClockDay;

  /// No description provided for @destinationUfabc.
  ///
  /// In pt, this message translates to:
  /// **'UFABC – Campus Santo André'**
  String get destinationUfabc;

  /// No description provided for @distanceKm.
  ///
  /// In pt, this message translates to:
  /// **'{value} km'**
  String distanceKm(String value);

  /// No description provided for @distanceMeters.
  ///
  /// In pt, this message translates to:
  /// **'{meters} m'**
  String distanceMeters(int meters);

  /// No description provided for @etaLine.
  ///
  /// In pt, this message translates to:
  /// **'{distance} · chegada {time}'**
  String etaLine(String distance, String time);

  /// No description provided for @gapNotice.
  ///
  /// In pt, this message translates to:
  /// **'Sem dados de iluminação e calçada em {meters} m deste trajeto'**
  String gapNotice(int meters);

  /// No description provided for @goStraightToStart.
  ///
  /// In pt, this message translates to:
  /// **'Siga em frente'**
  String get goStraightToStart;

  /// No description provided for @turnLeftToStart.
  ///
  /// In pt, this message translates to:
  /// **'Vire à esquerda'**
  String get turnLeftToStart;

  /// No description provided for @turnRightToStart.
  ///
  /// In pt, this message translates to:
  /// **'Vire à direita'**
  String get turnRightToStart;

  /// No description provided for @instructionOnStreet.
  ///
  /// In pt, this message translates to:
  /// **'{maneuver} na {street}'**
  String instructionOnStreet(String maneuver, String street);

  /// No description provided for @levelLow.
  ///
  /// In pt, this message translates to:
  /// **'baixo'**
  String get levelLow;

  /// No description provided for @levelMedium.
  ///
  /// In pt, this message translates to:
  /// **'médio'**
  String get levelMedium;

  /// No description provided for @levelHigh.
  ///
  /// In pt, this message translates to:
  /// **'alto'**
  String get levelHigh;

  /// No description provided for @lookFor.
  ///
  /// In pt, this message translates to:
  /// **'Procure: {description}'**
  String lookFor(String description);

  /// No description provided for @lookForTitle.
  ///
  /// In pt, this message translates to:
  /// **'Procure o ônibus'**
  String get lookForTitle;

  /// No description provided for @lowFloor.
  ///
  /// In pt, this message translates to:
  /// **'Piso baixo e rampa'**
  String get lowFloor;

  /// No description provided for @maneuverDepart.
  ///
  /// In pt, this message translates to:
  /// **'Comece'**
  String get maneuverDepart;

  /// No description provided for @maneuverLeft.
  ///
  /// In pt, this message translates to:
  /// **'Vire à esquerda'**
  String get maneuverLeft;

  /// No description provided for @maneuverRight.
  ///
  /// In pt, this message translates to:
  /// **'Vire à direita'**
  String get maneuverRight;

  /// No description provided for @maneuverSlightLeft.
  ///
  /// In pt, this message translates to:
  /// **'Mantenha-se à esquerda'**
  String get maneuverSlightLeft;

  /// No description provided for @maneuverSlightRight.
  ///
  /// In pt, this message translates to:
  /// **'Mantenha-se à direita'**
  String get maneuverSlightRight;

  /// No description provided for @maneuverSharpLeft.
  ///
  /// In pt, this message translates to:
  /// **'Vire totalmente à esquerda'**
  String get maneuverSharpLeft;

  /// No description provided for @maneuverSharpRight.
  ///
  /// In pt, this message translates to:
  /// **'Vire totalmente à direita'**
  String get maneuverSharpRight;

  /// No description provided for @maneuverStraight.
  ///
  /// In pt, this message translates to:
  /// **'Siga em frente'**
  String get maneuverStraight;

  /// No description provided for @maneuverArrive.
  ///
  /// In pt, this message translates to:
  /// **'Você chegou ao destino'**
  String get maneuverArrive;

  /// No description provided for @micSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Comando de voz. Toque para falar, toque longo para digitar.'**
  String get micSemantics;

  /// No description provided for @minutesShort.
  ///
  /// In pt, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @modeWalk.
  ///
  /// In pt, this message translates to:
  /// **'A pé'**
  String get modeWalk;

  /// No description provided for @modeBus.
  ///
  /// In pt, this message translates to:
  /// **'Transporte público'**
  String get modeBus;

  /// No description provided for @navStartSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Vamos lá. {instruction}.'**
  String navStartSpeech(String instruction);

  /// No description provided for @navCueSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Em {meters} metros, {instruction}.'**
  String navCueSpeech(int meters, String instruction);

  /// No description provided for @navWarningSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Atenção: os próximos {meters} metros não têm dados de iluminação. Você quer ver uma alternativa ou continuar?'**
  String navWarningSpeech(int meters);

  /// No description provided for @navContinueSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Certo, seguindo pela rota atual.'**
  String get navContinueSpeech;

  /// No description provided for @navAlternativeSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Mostrando uma rota com dados completos.'**
  String get navAlternativeSpeech;

  /// No description provided for @navArrivedSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Você chegou: {place}.'**
  String navArrivedSpeech(String place);

  /// No description provided for @orientationAligned.
  ///
  /// In pt, this message translates to:
  /// **'Isso! Siga em frente'**
  String get orientationAligned;

  /// No description provided for @orientationAlignedSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Isso! Agora é só seguir em frente.'**
  String get orientationAlignedSpeech;

  /// No description provided for @orientationHint.
  ///
  /// In pt, this message translates to:
  /// **'Gire o corpo até a seta apontar para cima. O celular vibra quando estiver certo.'**
  String get orientationHint;

  /// No description provided for @orientationSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Para começar, {turn}.'**
  String orientationSpeech(String turn);

  /// No description provided for @orientationSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'e siga pela {street} por {distance}'**
  String orientationSubtitle(String street, String distance);

  /// No description provided for @originStation.
  ///
  /// In pt, this message translates to:
  /// **'Estação Prefeito Celso Daniel – Santo André'**
  String get originStation;

  /// No description provided for @percentValue.
  ///
  /// In pt, this message translates to:
  /// **'{value}%'**
  String percentValue(int value);

  /// No description provided for @plusMinutes.
  ///
  /// In pt, this message translates to:
  /// **'+{minutes} min'**
  String plusMinutes(int minutes);

  /// No description provided for @photoCredit.
  ///
  /// In pt, this message translates to:
  /// **'Foto: {credit}'**
  String photoCredit(String credit);

  /// No description provided for @profileSafeNight.
  ///
  /// In pt, this message translates to:
  /// **'Noturno Seguro'**
  String get profileSafeNight;

  /// No description provided for @profileAccessible.
  ///
  /// In pt, this message translates to:
  /// **'Sem rampa íngreme'**
  String get profileAccessible;

  /// No description provided for @profileBalanced.
  ///
  /// In pt, this message translates to:
  /// **'Equilibrado'**
  String get profileBalanced;

  /// No description provided for @profileFast.
  ///
  /// In pt, this message translates to:
  /// **'Mais rápido'**
  String get profileFast;

  /// No description provided for @profileSafeNightDescription.
  ///
  /// In pt, this message translates to:
  /// **'Ruas iluminadas e movimentadas, mesmo que leve alguns minutos a mais.'**
  String get profileSafeNightDescription;

  /// No description provided for @profileAccessibleDescription.
  ///
  /// In pt, this message translates to:
  /// **'Sem escadas e com inclinação suave. Bom para cadeira, carrinho ou mala.'**
  String get profileAccessibleDescription;

  /// No description provided for @profileBalancedDescription.
  ///
  /// In pt, this message translates to:
  /// **'Equilíbrio entre tempo, iluminação e conforto.'**
  String get profileBalancedDescription;

  /// No description provided for @profileFastDescription.
  ///
  /// In pt, this message translates to:
  /// **'O menor tempo possível, como hoje.'**
  String get profileFastDescription;

  /// No description provided for @profileActive.
  ///
  /// In pt, this message translates to:
  /// **'Perfil {profile}'**
  String profileActive(String profile);

  /// No description provided for @profileConfirmed.
  ///
  /// In pt, this message translates to:
  /// **'Perfil confirmado'**
  String get profileConfirmed;

  /// No description provided for @useProfile.
  ///
  /// In pt, this message translates to:
  /// **'Usar'**
  String get useProfile;

  /// No description provided for @profileEditorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Perfil de caminhada'**
  String get profileEditorTitle;

  /// No description provided for @profilesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Perfis de caminhada'**
  String get profilesTitle;

  /// No description provided for @recentTitle.
  ///
  /// In pt, this message translates to:
  /// **'Recentes'**
  String get recentTitle;

  /// No description provided for @recommendedForProfile.
  ///
  /// In pt, this message translates to:
  /// **'Melhor para seu perfil'**
  String get recommendedForProfile;

  /// No description provided for @routeSafeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mais segura segundo os dados disponíveis'**
  String get routeSafeTitle;

  /// No description provided for @routeAccessibleTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mais plana e sem escadas'**
  String get routeAccessibleTitle;

  /// No description provided for @routeFastTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mais rápida'**
  String get routeFastTitle;

  /// No description provided for @routeSafeExplanation.
  ///
  /// In pt, this message translates to:
  /// **'+{extra} min, por {street}: iluminada e com comércio aberto.'**
  String routeSafeExplanation(int extra, String street);

  /// No description provided for @routeAccessibleExplanation.
  ///
  /// In pt, this message translates to:
  /// **'+{extra} min, por {street}: rampas suaves e nenhuma escada.'**
  String routeAccessibleExplanation(int extra, String street);

  /// No description provided for @routeFastExplanation.
  ///
  /// In pt, this message translates to:
  /// **'Caminho mais curto, mas com ruas residenciais escuras e uma escadaria.'**
  String get routeFastExplanation;

  /// No description provided for @routesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rotas a pé para você'**
  String get routesTitle;

  /// No description provided for @saveProfile.
  ///
  /// In pt, this message translates to:
  /// **'Salvar · {profile}'**
  String saveProfile(String profile);

  /// No description provided for @searchHint.
  ///
  /// In pt, this message translates to:
  /// **'Para onde vamos?'**
  String get searchHint;

  /// No description provided for @startNavigation.
  ///
  /// In pt, this message translates to:
  /// **'Começar navegação'**
  String get startNavigation;

  /// No description provided for @startRoute.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar · {minutes} min'**
  String startRoute(int minutes);

  /// No description provided for @tapForDetails.
  ///
  /// In pt, this message translates to:
  /// **'Toque de novo para ver detalhes'**
  String get tapForDetails;

  /// No description provided for @timelineWalkToStop.
  ///
  /// In pt, this message translates to:
  /// **'Caminhe até o ponto perto de {place}'**
  String timelineWalkToStop(String place);

  /// No description provided for @timelineWait.
  ///
  /// In pt, this message translates to:
  /// **'Espere no ponto'**
  String get timelineWait;

  /// No description provided for @timelineRide.
  ///
  /// In pt, this message translates to:
  /// **'Linha {line} até perto de {place}'**
  String timelineRide(String line, String place);

  /// No description provided for @timelineWalkToUfabc.
  ///
  /// In pt, this message translates to:
  /// **'Caminhe até {place}'**
  String timelineWalkToUfabc(String place);

  /// No description provided for @typeCommandTitle.
  ///
  /// In pt, this message translates to:
  /// **'Digite um comando'**
  String get typeCommandTitle;

  /// No description provided for @typeCommandHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: rota mais iluminada'**
  String get typeCommandHint;

  /// No description provided for @unnamedPath.
  ///
  /// In pt, this message translates to:
  /// **'caminho de pedestres'**
  String get unnamedPath;

  /// No description provided for @voiceListening.
  ///
  /// In pt, this message translates to:
  /// **'Estou ouvindo…'**
  String get voiceListening;

  /// No description provided for @voiceHint.
  ///
  /// In pt, this message translates to:
  /// **'Tente: “rota mais iluminada”, “sem rampa”, “ônibus”'**
  String get voiceHint;

  /// No description provided for @voiceNotUnderstood.
  ///
  /// In pt, this message translates to:
  /// **'Não entendi. Tente “rota mais segura” ou “iniciar”.'**
  String get voiceNotUnderstood;

  /// No description provided for @voiceUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'O reconhecimento de voz não está disponível. Toque e segure o microfone para digitar.'**
  String get voiceUnavailable;

  /// No description provided for @voiceYouSaid.
  ///
  /// In pt, this message translates to:
  /// **'Você disse: {text}'**
  String voiceYouSaid(String text);

  /// No description provided for @voiceReplyDestination.
  ///
  /// In pt, this message translates to:
  /// **'Indo para {place}. Ordenei as rotas pelo seu perfil.'**
  String voiceReplyDestination(String place);

  /// No description provided for @voiceReplySafest.
  ///
  /// In pt, this message translates to:
  /// **'Mostrando a rota mais iluminada e movimentada.'**
  String get voiceReplySafest;

  /// No description provided for @voiceReplyAccessible.
  ///
  /// In pt, this message translates to:
  /// **'Mostrando a rota sem escadas e com rampas suaves.'**
  String get voiceReplyAccessible;

  /// No description provided for @voiceReplyFastest.
  ///
  /// In pt, this message translates to:
  /// **'Mostrando a rota mais rápida.'**
  String get voiceReplyFastest;

  /// No description provided for @voiceReplyStart.
  ///
  /// In pt, this message translates to:
  /// **'Vamos começar. Primeiro, veja para que lado virar.'**
  String get voiceReplyStart;

  /// No description provided for @voiceReplyAlternative.
  ///
  /// In pt, this message translates to:
  /// **'Aqui está uma alternativa com dados completos.'**
  String get voiceReplyAlternative;

  /// No description provided for @voiceReplyContinue.
  ///
  /// In pt, this message translates to:
  /// **'Ok, continuando pela rota atual.'**
  String get voiceReplyContinue;

  /// No description provided for @voiceReplyBus.
  ///
  /// In pt, this message translates to:
  /// **'Estes são os ônibus que chegam agora, com foto e cor.'**
  String get voiceReplyBus;

  /// No description provided for @voiceReplyStop.
  ///
  /// In pt, this message translates to:
  /// **'Navegação encerrada.'**
  String get voiceReplyStop;

  /// No description provided for @voiceReplyTheme.
  ///
  /// In pt, this message translates to:
  /// **'Tema alterado.'**
  String get voiceReplyTheme;

  /// No description provided for @voiceReplyHelp.
  ///
  /// In pt, this message translates to:
  /// **'Você pode dizer: ir para a Sé, São Mateus, Itaquera, Tatuapé ou UFABC, rota mais segura, sem rampa, mais rápida, iniciar, ônibus, quero ir sentado ou encerrar.'**
  String get voiceReplyHelp;

  /// No description provided for @warningTitle.
  ///
  /// In pt, this message translates to:
  /// **'Trecho sem dados de iluminação'**
  String get warningTitle;

  /// No description provided for @warningBody.
  ///
  /// In pt, this message translates to:
  /// **'Os próximos {meters} m não têm informação de iluminação nem de calçada. Isso não quer dizer que sejam inseguros, só que não sabemos.'**
  String warningBody(int meters);

  /// No description provided for @warningAlternativeInfo.
  ///
  /// In pt, this message translates to:
  /// **'A outra rota evita este trecho e tem dados completos.'**
  String get warningAlternativeInfo;

  /// No description provided for @occupancyLow.
  ///
  /// In pt, this message translates to:
  /// **'Vazio · dá para ir sentado'**
  String get occupancyLow;

  /// No description provided for @occupancyMedium.
  ///
  /// In pt, this message translates to:
  /// **'Moderado · poucos lugares'**
  String get occupancyMedium;

  /// No description provided for @occupancyHigh.
  ///
  /// In pt, this message translates to:
  /// **'Lotado · provavelmente em pé'**
  String get occupancyHigh;

  /// No description provided for @occupancyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lotação agora'**
  String get occupancyTitle;

  /// No description provided for @fareTitle.
  ///
  /// In pt, this message translates to:
  /// **'Passagem e cartões aceitos'**
  String get fareTitle;

  /// No description provided for @cardBom.
  ///
  /// In pt, this message translates to:
  /// **'Cartão BOM'**
  String get cardBom;

  /// No description provided for @cardSaMunicipal.
  ///
  /// In pt, this message translates to:
  /// **'Cartão municipal SA'**
  String get cardSaMunicipal;

  /// No description provided for @cardContactless.
  ///
  /// In pt, this message translates to:
  /// **'Aproximação (crédito/débito)'**
  String get cardContactless;

  /// No description provided for @cardCash.
  ///
  /// In pt, this message translates to:
  /// **'Dinheiro'**
  String get cardCash;

  /// No description provided for @seatWarning.
  ///
  /// In pt, this message translates to:
  /// **'Lotado agora: ordenamos primeiro os ônibus com lugar livre'**
  String get seatWarning;

  /// No description provided for @criteriaSeat.
  ///
  /// In pt, this message translates to:
  /// **'Prefiro ir sentado no transporte'**
  String get criteriaSeat;

  /// No description provided for @criteriaSeatSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Prioriza ônibus mais vazios, mesmo que cheguem um pouco depois'**
  String get criteriaSeatSubtitle;

  /// No description provided for @voiceReplySeat.
  ///
  /// In pt, this message translates to:
  /// **'Mostrando primeiro os ônibus com lugar para sentar.'**
  String get voiceReplySeat;

  /// No description provided for @routesSourceLine.
  ///
  /// In pt, this message translates to:
  /// **'Rotas: {source} · {attributes}'**
  String routesSourceLine(String source, String attributes);

  /// No description provided for @dataSimulated.
  ///
  /// In pt, this message translates to:
  /// **'iluminação simulada'**
  String get dataSimulated;

  /// No description provided for @dataMissing.
  ///
  /// In pt, this message translates to:
  /// **'sem dados de iluminação'**
  String get dataMissing;

  /// No description provided for @routeNoAttributes.
  ///
  /// In pt, this message translates to:
  /// **'A fonte desta rota não tem dados de iluminação, movimento nem inclinação. Compare só pelo tempo.'**
  String get routeNoAttributes;

  /// No description provided for @busColorYellowSilver.
  ///
  /// In pt, this message translates to:
  /// **'amarelo com prata, piso baixo'**
  String get busColorYellowSilver;

  /// No description provided for @busColorWhiteBlue.
  ///
  /// In pt, this message translates to:
  /// **'branco com faixa azul, elétrico'**
  String get busColorWhiteBlue;

  /// No description provided for @cardBilheteUnico.
  ///
  /// In pt, this message translates to:
  /// **'Bilhete Único'**
  String get cardBilheteUnico;

  /// No description provided for @cardTop.
  ///
  /// In pt, this message translates to:
  /// **'Cartão TOP'**
  String get cardTop;

  /// No description provided for @occupancyEstimated.
  ///
  /// In pt, this message translates to:
  /// **'Estimativa por horário, não é contagem em tempo real'**
  String get occupancyEstimated;

  /// No description provided for @searchPlacesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Para onde vamos?'**
  String get searchPlacesTitle;

  /// No description provided for @searchPlacesHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar lugar'**
  String get searchPlacesHint;

  /// No description provided for @searchSourceLive.
  ///
  /// In pt, this message translates to:
  /// **'Busca ao vivo: {source}'**
  String searchSourceLive(String source);

  /// No description provided for @searchSourceSaved.
  ///
  /// In pt, this message translates to:
  /// **'Locais salvos no protótipo'**
  String get searchSourceSaved;

  /// No description provided for @searchNoResults.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lugar encontrado'**
  String get searchNoResults;

  /// No description provided for @searchFailed.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão com {source}. Use um dos locais salvos.'**
  String searchFailed(String source);

  /// No description provided for @scenarioSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'{area} · {distance}'**
  String scenarioSubtitle(String area, String distance);

  /// No description provided for @demoScenario.
  ///
  /// In pt, this message translates to:
  /// **'Trajeto'**
  String get demoScenario;

  /// No description provided for @profileCustom.
  ///
  /// In pt, this message translates to:
  /// **'Personalizado'**
  String get profileCustom;

  /// No description provided for @profileCustomDescription.
  ///
  /// In pt, this message translates to:
  /// **'Criado por você'**
  String get profileCustomDescription;

  /// No description provided for @profileNoSchedule.
  ///
  /// In pt, this message translates to:
  /// **'Sem horário automático'**
  String get profileNoSchedule;

  /// No description provided for @scheduleRange.
  ///
  /// In pt, this message translates to:
  /// **'{days} {start}–{end}'**
  String scheduleRange(String days, String start, String end);

  /// No description provided for @newProfile.
  ///
  /// In pt, this message translates to:
  /// **'Novo perfil'**
  String get newProfile;

  /// No description provided for @newProfileName.
  ///
  /// In pt, this message translates to:
  /// **'Meu perfil {number}'**
  String newProfileName(int number);

  /// No description provided for @saveAsCustom.
  ///
  /// In pt, this message translates to:
  /// **'Criar perfil com estes critérios'**
  String get saveAsCustom;

  /// No description provided for @saveAsCustomSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Fica salvo como opção e pode ter dias e horários automáticos'**
  String get saveAsCustomSubtitle;

  /// No description provided for @criteriaWeightsNote.
  ///
  /// In pt, this message translates to:
  /// **'Os critérios dão pesos às rotas: todas continuam na lista, só muda a ordem.'**
  String get criteriaWeightsNote;

  /// No description provided for @profileNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome do perfil'**
  String get profileNameLabel;

  /// No description provided for @scheduleTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quando usar automaticamente'**
  String get scheduleTitle;

  /// No description provided for @scheduleSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Nesses dias e horários o app usa este perfil sozinho. Horários de perfis seus não podem se sobrepor.'**
  String get scheduleSubtitle;

  /// No description provided for @scheduleAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar horário'**
  String get scheduleAdd;

  /// No description provided for @scheduleRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover horário'**
  String get scheduleRemove;

  /// No description provided for @scheduleFrom.
  ///
  /// In pt, this message translates to:
  /// **'De'**
  String get scheduleFrom;

  /// No description provided for @scheduleTo.
  ///
  /// In pt, this message translates to:
  /// **'Até'**
  String get scheduleTo;

  /// No description provided for @scheduleOvernight.
  ///
  /// In pt, this message translates to:
  /// **'Termina no dia seguinte.'**
  String get scheduleOvernight;

  /// No description provided for @scheduleConflict.
  ///
  /// In pt, this message translates to:
  /// **'Conflita com o horário de “{profile}”. Escolha outro intervalo.'**
  String scheduleConflict(String profile);

  /// No description provided for @scheduleSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar horário'**
  String get scheduleSave;

  /// No description provided for @profileDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir perfil'**
  String get profileDelete;

  /// No description provided for @measuredSlope.
  ///
  /// In pt, this message translates to:
  /// **'Inclinação medida {value}'**
  String measuredSlope(String value);

  /// No description provided for @measuredSlopeUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Inclinação: sem dados de altitude'**
  String get measuredSlopeUnknown;

  /// No description provided for @slopeFlat.
  ///
  /// In pt, this message translates to:
  /// **'plano'**
  String get slopeFlat;

  /// No description provided for @walkingSpeed.
  ///
  /// In pt, this message translates to:
  /// **'{speed} km/h'**
  String walkingSpeed(String speed);

  /// No description provided for @arrivedPace.
  ///
  /// In pt, this message translates to:
  /// **'Você levou {taken} min · indicado {indicated} min'**
  String arrivedPace(int taken, int indicated);

  /// No description provided for @arrivedPaceLearned.
  ///
  /// In pt, this message translates to:
  /// **'As próximas estimativas vão usar o seu ritmo.'**
  String get arrivedPaceLearned;

  /// No description provided for @paceSlower.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% mais lento que a média'**
  String paceSlower(int percent);

  /// No description provided for @paceFaster.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% mais rápido que a média'**
  String paceFaster(int percent);

  /// No description provided for @paceAverage.
  ///
  /// In pt, this message translates to:
  /// **'igual à média'**
  String get paceAverage;

  /// No description provided for @paceNoteDefault.
  ///
  /// In pt, this message translates to:
  /// **'Tempo médio de caminhada. Ele se ajusta ao seu ritmo depois da primeira caminhada.'**
  String get paceNoteDefault;

  /// No description provided for @paceNotePersonal.
  ///
  /// In pt, this message translates to:
  /// **'Tempos no seu ritmo'**
  String get paceNotePersonal;

  /// No description provided for @paceAdjustedTag.
  ///
  /// In pt, this message translates to:
  /// **'no seu ritmo'**
  String get paceAdjustedTag;

  /// No description provided for @presetReadOnly.
  ///
  /// In pt, this message translates to:
  /// **'Perfil padrão: não pode ser alterado. Toque para criar um perfil seu com estes critérios.'**
  String get presetReadOnly;

  /// No description provided for @useProfileNamed.
  ///
  /// In pt, this message translates to:
  /// **'Usar · {profile}'**
  String useProfileNamed(String profile);

  /// No description provided for @demoResetPace.
  ///
  /// In pt, this message translates to:
  /// **'Zerar ritmo e medições'**
  String get demoResetPace;

  /// No description provided for @paceNoteStandard.
  ///
  /// In pt, this message translates to:
  /// **'Tempo médio, sem ajuste'**
  String get paceNoteStandard;

  /// No description provided for @paceShowStandard.
  ///
  /// In pt, this message translates to:
  /// **'Ver tempo médio'**
  String get paceShowStandard;

  /// No description provided for @paceShowPersonal.
  ///
  /// In pt, this message translates to:
  /// **'Ver no meu ritmo'**
  String get paceShowPersonal;

  /// No description provided for @unsavedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Salvar o perfil?'**
  String get unsavedTitle;

  /// No description provided for @unsavedBody.
  ///
  /// In pt, this message translates to:
  /// **'As alterações em “{profile}” ainda não foram salvas. Se sair agora, elas serão perdidas.'**
  String unsavedBody(String profile);

  /// No description provided for @unsavedDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get unsavedDiscard;

  /// No description provided for @unsavedKeep.
  ///
  /// In pt, this message translates to:
  /// **'Continuar editando'**
  String get unsavedKeep;

  /// No description provided for @unsavedSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get unsavedSave;

  /// No description provided for @profileSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurar perfis'**
  String get profileSettings;

  /// No description provided for @transitSuggested.
  ///
  /// In pt, this message translates to:
  /// **'Mais de {distance} a pé: começamos pelo transporte público. Para ir a pé, correndo ou de bicicleta, use o botão abaixo.'**
  String transitSuggested(String distance);

  /// No description provided for @automationByTime.
  ///
  /// In pt, this message translates to:
  /// **'Definir perfil pelo horário'**
  String get automationByTime;

  /// No description provided for @automationByTimeOn.
  ///
  /// In pt, this message translates to:
  /// **'Agora: {profile}. Perfis seus com horário têm preferência.'**
  String automationByTimeOn(String profile);

  /// No description provided for @automationByTimeOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligado: fica o último perfil que você usou.'**
  String get automationByTimeOff;

  /// No description provided for @scheduledNow.
  ///
  /// In pt, this message translates to:
  /// **'Ativo pelo horário'**
  String get scheduledNow;

  /// No description provided for @youAreHere.
  ///
  /// In pt, this message translates to:
  /// **'Você está em'**
  String get youAreHere;

  /// No description provided for @busOutside.
  ///
  /// In pt, this message translates to:
  /// **'Por fora'**
  String get busOutside;

  /// No description provided for @busInside.
  ///
  /// In pt, this message translates to:
  /// **'Por dentro'**
  String get busInside;

  /// No description provided for @onBoardTitle.
  ///
  /// In pt, this message translates to:
  /// **'No ônibus'**
  String get onBoardTitle;

  /// No description provided for @busAirOn.
  ///
  /// In pt, this message translates to:
  /// **'Ar-condicionado'**
  String get busAirOn;

  /// No description provided for @busAirOff.
  ///
  /// In pt, this message translates to:
  /// **'Sem ar-condicionado'**
  String get busAirOff;

  /// No description provided for @chargerNone.
  ///
  /// In pt, this message translates to:
  /// **'Sem carregador'**
  String get chargerNone;

  /// No description provided for @chargerUsbA.
  ///
  /// In pt, this message translates to:
  /// **'Carregador USB-A'**
  String get chargerUsbA;

  /// No description provided for @chargerUsbC.
  ///
  /// In pt, this message translates to:
  /// **'Carregador USB-C'**
  String get chargerUsbC;

  /// No description provided for @chargerUsbAandC.
  ///
  /// In pt, this message translates to:
  /// **'Carregador USB-A e USB-C'**
  String get chargerUsbAandC;

  /// No description provided for @busTransfers.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Direto, sem baldeação} =1{1 baldeação} other{{count} baldeações}}'**
  String busTransfers(int count);

  /// No description provided for @criteriaTransfers.
  ///
  /// In pt, this message translates to:
  /// **'Menos baldeações'**
  String get criteriaTransfers;

  /// No description provided for @criteriaTransfersSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'No transporte público, opções diretas ganham peso'**
  String get criteriaTransfersSubtitle;

  /// No description provided for @profileGreen.
  ///
  /// In pt, this message translates to:
  /// **'Arborizado'**
  String get profileGreen;

  /// No description provided for @profileGreenDescription.
  ///
  /// In pt, this message translates to:
  /// **'Ruas com árvores e parques, mesmo que leve alguns minutos a mais.'**
  String get profileGreenDescription;

  /// No description provided for @criteriaGreen.
  ///
  /// In pt, this message translates to:
  /// **'Preferir ruas arborizadas'**
  String get criteriaGreen;

  /// No description provided for @criteriaGreenSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Sombra, árvores e parques no caminho'**
  String get criteriaGreenSubtitle;

  /// No description provided for @attrTrees.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% arborizada'**
  String attrTrees(int percent);

  /// No description provided for @welcomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Boas-vindas ao Caminhar'**
  String get welcomeTitle;

  /// No description provided for @termsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Termos de uso e privacidade'**
  String get termsTitle;

  /// No description provided for @termsLocation.
  ///
  /// In pt, this message translates to:
  /// **'Usamos sua localização só para traçar rotas a partir de onde você está.'**
  String get termsLocation;

  /// No description provided for @termsDevice.
  ///
  /// In pt, this message translates to:
  /// **'Perfis, ritmo de caminhada e inclinação medida ficam salvos só no seu celular.'**
  String get termsDevice;

  /// No description provided for @termsData.
  ///
  /// In pt, this message translates to:
  /// **'Iluminação, movimento e lotação podem ser estimados; o app avisa quando faltam dados.'**
  String get termsData;

  /// No description provided for @termsVoice.
  ///
  /// In pt, this message translates to:
  /// **'O microfone só é usado quando você toca no botão de voz.'**
  String get termsVoice;

  /// No description provided for @termsAccept.
  ///
  /// In pt, this message translates to:
  /// **'Li e aceito os termos de uso'**
  String get termsAccept;

  /// No description provided for @allowLocation.
  ///
  /// In pt, this message translates to:
  /// **'Aceitar e permitir localização'**
  String get allowLocation;

  /// No description provided for @modeBike.
  ///
  /// In pt, this message translates to:
  /// **'Bicicleta'**
  String get modeBike;

  /// No description provided for @paceNoteBike.
  ///
  /// In pt, this message translates to:
  /// **'Tempos de bicicleta (cerca de 15 km/h), nas mesmas rotas e critérios do a pé.'**
  String get paceNoteBike;

  /// No description provided for @hazardLowLight.
  ///
  /// In pt, this message translates to:
  /// **'Trecho pouco iluminado ({meters} m)'**
  String hazardLowLight(int meters);

  /// No description provided for @hazardDanger.
  ///
  /// In pt, this message translates to:
  /// **'Trecho marcado como perigoso ({meters} m)'**
  String hazardDanger(int meters);

  /// No description provided for @hazardKeepGoing.
  ///
  /// In pt, this message translates to:
  /// **'Só um aviso: a rota continua normalmente.'**
  String get hazardKeepGoing;

  /// No description provided for @navLowLightSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Atenção: logo à frente, trecho pouco iluminado de {meters} metros.'**
  String navLowLightSpeech(int meters);

  /// No description provided for @navDangerSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Atenção: logo à frente, trecho marcado como perigoso, {meters} metros. Fique atento.'**
  String navDangerSpeech(int meters);

  /// No description provided for @routesTitleBike.
  ///
  /// In pt, this message translates to:
  /// **'Rotas de bicicleta para você'**
  String get routesTitleBike;

  /// No description provided for @modeRun.
  ///
  /// In pt, this message translates to:
  /// **'Corrida'**
  String get modeRun;

  /// No description provided for @modeSelect.
  ///
  /// In pt, this message translates to:
  /// **'Como você vai'**
  String get modeSelect;

  /// No description provided for @routesTitleRun.
  ///
  /// In pt, this message translates to:
  /// **'Rotas de corrida para você'**
  String get routesTitleRun;

  /// No description provided for @paceNoteRun.
  ///
  /// In pt, this message translates to:
  /// **'Tempos de corrida (cerca de 10 km/h), nas mesmas rotas e critérios do a pé.'**
  String get paceNoteRun;

  /// No description provided for @showMore.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar mais'**
  String get showMore;

  /// No description provided for @showLess.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar menos'**
  String get showLess;

  /// No description provided for @hazardLowLightShort.
  ///
  /// In pt, this message translates to:
  /// **'Trecho pouco iluminado'**
  String get hazardLowLightShort;

  /// No description provided for @hazardDangerShort.
  ///
  /// In pt, this message translates to:
  /// **'Trecho perigoso'**
  String get hazardDangerShort;

  /// No description provided for @chargerUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Carregador: sem informação da operadora'**
  String get chargerUnknown;

  /// No description provided for @busAirUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Ar-condicionado: sem informação da operadora'**
  String get busAirUnknown;

  /// No description provided for @busNoSunday.
  ///
  /// In pt, this message translates to:
  /// **'Não circula aos domingos e feriados'**
  String get busNoSunday;

  /// No description provided for @trolleybusLabel.
  ///
  /// In pt, this message translates to:
  /// **'Trólebus · elétrico, preso aos fios'**
  String get trolleybusLabel;

  /// No description provided for @trolleybusFleetNote.
  ///
  /// In pt, this message translates to:
  /// **'O corredor usa trólebus e ônibus a diesel: pode chegar um ou outro. Os trólebus estão sendo repintados de verde-claro desde 2026. Foto ilustrativa da frota; não há foto livre do interior.'**
  String get trolleybusFleetNote;

  /// No description provided for @navProfileTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rota ajustada ao perfil {profile}'**
  String navProfileTitle(Object profile);

  /// No description provided for @navProfileBody.
  ///
  /// In pt, this message translates to:
  /// **'Prioriza {prefs}.'**
  String navProfileBody(Object prefs);

  /// No description provided for @navProfileSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Rota ajustada ao seu perfil {profile}: prioriza {prefs}.'**
  String navProfileSpeech(Object profile, Object prefs);

  /// No description provided for @prefLit.
  ///
  /// In pt, this message translates to:
  /// **'ruas iluminadas'**
  String get prefLit;

  /// No description provided for @prefBusy.
  ///
  /// In pt, this message translates to:
  /// **'ruas movimentadas'**
  String get prefBusy;

  /// No description provided for @prefTrees.
  ///
  /// In pt, this message translates to:
  /// **'ruas arborizadas'**
  String get prefTrees;

  /// No description provided for @prefNoStairs.
  ///
  /// In pt, this message translates to:
  /// **'caminhos sem escada'**
  String get prefNoStairs;

  /// No description provided for @prefGentle.
  ///
  /// In pt, this message translates to:
  /// **'subidas leves'**
  String get prefGentle;

  /// No description provided for @prefShortest.
  ///
  /// In pt, this message translates to:
  /// **'o caminho mais curto'**
  String get prefShortest;

  /// No description provided for @listAnd.
  ///
  /// In pt, this message translates to:
  /// **'{head} e {last}'**
  String listAnd(Object head, Object last);

  /// No description provided for @highlightLit.
  ///
  /// In pt, this message translates to:
  /// **'Trecho bem iluminado · {meters} m'**
  String highlightLit(int meters);

  /// No description provided for @highlightBusy.
  ///
  /// In pt, this message translates to:
  /// **'Rua movimentada, com comércio · {meters} m'**
  String highlightBusy(int meters);

  /// No description provided for @highlightTrees.
  ///
  /// In pt, this message translates to:
  /// **'Trecho arborizado · {meters} m'**
  String highlightTrees(int meters);

  /// No description provided for @highlightNoStairs.
  ///
  /// In pt, this message translates to:
  /// **'Rampa no lugar da escada · {meters} m'**
  String highlightNoStairs(int meters);

  /// No description provided for @highlightGentle.
  ///
  /// In pt, this message translates to:
  /// **'Trecho plano · {meters} m'**
  String highlightGentle(int meters);

  /// No description provided for @highlightLitSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Agora, {meters} metros de ruas bem iluminadas'**
  String highlightLitSpeech(int meters);

  /// No description provided for @highlightBusySpeech.
  ///
  /// In pt, this message translates to:
  /// **'Agora, {meters} metros de rua movimentada, com comércio aberto'**
  String highlightBusySpeech(int meters);

  /// No description provided for @highlightTreesSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Agora, {meters} metros de rua arborizada, com sombra'**
  String highlightTreesSpeech(int meters);

  /// No description provided for @highlightNoStairsSpeech.
  ///
  /// In pt, this message translates to:
  /// **'À frente, uma rampa evita a escada'**
  String get highlightNoStairsSpeech;

  /// No description provided for @highlightGentleSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Agora, {meters} metros de trecho plano'**
  String highlightGentleSpeech(int meters);

  /// No description provided for @navHighlightBody.
  ///
  /// In pt, this message translates to:
  /// **'Escolhido pelo seu perfil {profile}.'**
  String navHighlightBody(Object profile);

  /// No description provided for @navOffRouteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu do caminho'**
  String get navOffRouteTitle;

  /// No description provided for @navOffRouteBody.
  ///
  /// In pt, this message translates to:
  /// **'Recalculando a rota a partir de onde você está.'**
  String get navOffRouteBody;

  /// No description provided for @navOffRouteSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu do caminho. Recalculando a rota.'**
  String get navOffRouteSpeech;

  /// No description provided for @navReroutedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rota alterada'**
  String get navReroutedTitle;

  /// No description provided for @navReroutedBody.
  ///
  /// In pt, this message translates to:
  /// **'Agora pela rota “{route}”, via {street}.'**
  String navReroutedBody(Object route, Object street);

  /// No description provided for @navReroutedSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Mudei sua rota para: {route}. {instruction}.'**
  String navReroutedSpeech(Object route, Object instruction);

  /// No description provided for @navRejoinTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rota recalculada'**
  String get navRejoinTitle;

  /// No description provided for @navRejoinBody.
  ///
  /// In pt, this message translates to:
  /// **'Voltando ao caminho via {street}.'**
  String navRejoinBody(Object street);

  /// No description provided for @navRejoinSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Rota recalculada para voltar ao caminho. {instruction}.'**
  String navRejoinSpeech(Object instruction);

  /// No description provided for @demoDeviate.
  ///
  /// In pt, this message translates to:
  /// **'Simular desvio da rota'**
  String get demoDeviate;

  /// No description provided for @appearanceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aparência'**
  String get appearanceTitle;

  /// No description provided for @themeSystem.
  ///
  /// In pt, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get themeDark;

  /// No description provided for @walkOnlyDestination.
  ///
  /// In pt, this message translates to:
  /// **'Para este destino perto da UFABC, a demo só tem rotas a pé, de corrida ou de bicicleta.'**
  String get walkOnlyDestination;

  /// No description provided for @seeWalkingRoutes.
  ///
  /// In pt, this message translates to:
  /// **'Ver rotas a pé'**
  String get seeWalkingRoutes;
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
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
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
