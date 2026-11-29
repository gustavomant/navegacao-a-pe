// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Maps · HCI prototype';

  @override
  String activeProfileSemantics(String name) {
    return 'Active profile: $name. Tap to edit.';
  }

  @override
  String get arrivedTitle => 'You have arrived!';

  @override
  String arrivedBody(String place) {
    return '$place. Enjoy!';
  }

  @override
  String attrBusy(String level) {
    return '$level activity';
  }

  @override
  String attrLit(int percent) {
    return '$percent% lit';
  }

  @override
  String attrSlope(int percent) {
    return 'Slope up to $percent%';
  }

  @override
  String get attrStairs => 'Has stairs';

  @override
  String get attrNoStairs => 'No stairs';

  @override
  String get audioToggle => 'Audio';

  @override
  String get hapticsToggle => 'Vibration';

  @override
  String get endNavigation => 'End';

  @override
  String get automationTitle => 'Automation';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get send => 'Send';

  @override
  String get done => 'Done';

  @override
  String busTitle(int minutes) {
    return 'Walk + public transport · $minutes min';
  }

  @override
  String busStopLine(String place) {
    return 'Stop near $place · 3 min walk';
  }

  @override
  String get busAlert => 'Notify me when it is arriving';

  @override
  String busAlertSet(String line) {
    return 'We will let you know when $line is arriving';
  }

  @override
  String busAlertSpeech(String line, String description, int minutes) {
    return 'Bus $line, $description, arrives in $minutes minutes.';
  }

  @override
  String get busColorWhiteRedBlue => 'white with red and blue stripes';

  @override
  String get busColorGreenWhite =>
      'white with green, articulated, with roof poles';

  @override
  String get busColorBlueSilver => 'blue and silver, articulated';

  @override
  String get busIllustrativeNote =>
      'Lines and times are illustrative. Real photos from Wikimedia Commons.';

  @override
  String get changeProfile => 'Change profile';

  @override
  String get continueRoute => 'Continue';

  @override
  String get seeAlternative => 'See alternative';

  @override
  String get criteriaTitle => 'What matters to you';

  @override
  String get criteriaLit => 'Prefer lit streets';

  @override
  String get criteriaLitSubtitle => 'Uses street lighting data when available';

  @override
  String get criteriaBusy => 'Prefer busy streets';

  @override
  String get criteriaBusySubtitle => 'Open shops and more people around';

  @override
  String get criteriaStairs => 'Avoid stairs';

  @override
  String get criteriaStairsSubtitle => 'For wheelchairs, strollers or luggage';

  @override
  String get criteriaSlope => 'Maximum slope';

  @override
  String get criteriaExtraTime => 'Acceptable extra time';

  @override
  String get demoTitle => 'Presenter menu';

  @override
  String get demoHome => 'Home';

  @override
  String get demoRoutes => 'Routes';

  @override
  String get demoProfile => 'Profile editor';

  @override
  String get demoOrientation => 'Initial orientation';

  @override
  String get demoNavigation => 'Navigation';

  @override
  String get demoWarning => 'Missing data warning';

  @override
  String get demoBus => 'Bus';

  @override
  String get demoClockNight => 'Simulate 9:40 pm';

  @override
  String get demoClockDay => 'Simulate 2:10 pm';

  @override
  String get destinationUfabc => 'UFABC – Santo André campus';

  @override
  String distanceKm(String value) {
    return '$value km';
  }

  @override
  String distanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String etaLine(String distance, String time) {
    return '$distance · arrive $time';
  }

  @override
  String gapNotice(int meters) {
    return 'No lighting or sidewalk data for $meters m of this route';
  }

  @override
  String get goStraightToStart => 'Go straight';

  @override
  String get turnLeftToStart => 'Turn left';

  @override
  String get turnRightToStart => 'Turn right';

  @override
  String instructionOnStreet(String maneuver, String street) {
    return '$maneuver onto $street';
  }

  @override
  String get levelLow => 'Low';

  @override
  String get levelMedium => 'Medium';

  @override
  String get levelHigh => 'High';

  @override
  String lookFor(String description) {
    return 'Look for: $description';
  }

  @override
  String get lookForTitle => 'Look for the bus';

  @override
  String get lowFloor => 'Low floor and ramp';

  @override
  String get maneuverDepart => 'Start';

  @override
  String get maneuverLeft => 'Turn left';

  @override
  String get maneuverRight => 'Turn right';

  @override
  String get maneuverSlightLeft => 'Keep left';

  @override
  String get maneuverSlightRight => 'Keep right';

  @override
  String get maneuverSharpLeft => 'Sharp left';

  @override
  String get maneuverSharpRight => 'Sharp right';

  @override
  String get maneuverStraight => 'Go straight';

  @override
  String get maneuverArrive => 'You have arrived';

  @override
  String get micSemantics => 'Voice command. Tap to speak, long press to type.';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get modeWalk => 'Walk';

  @override
  String get modeBus => 'Public transport';

  @override
  String navStartSpeech(String instruction) {
    return 'Let\'s go. $instruction.';
  }

  @override
  String navCueSpeech(int meters, String instruction) {
    return 'In $meters meters, $instruction.';
  }

  @override
  String navWarningSpeech(int meters) {
    return 'Heads up: the next $meters meters have no lighting data. See an alternative or continue?';
  }

  @override
  String get navContinueSpeech => 'Okay, keeping the current route.';

  @override
  String get navAlternativeSpeech => 'Showing a route with complete data.';

  @override
  String navArrivedSpeech(String place) {
    return 'You have arrived: $place.';
  }

  @override
  String get orientationAligned => 'That\'s it! Go straight';

  @override
  String get orientationAlignedSpeech => 'That\'s it! Now just go straight.';

  @override
  String get orientationHint =>
      'Turn your body until the arrow points up. The phone vibrates when you are aligned.';

  @override
  String orientationSpeech(String turn) {
    return 'To start, $turn.';
  }

  @override
  String orientationSubtitle(String street, String distance) {
    return 'and follow $street for $distance';
  }

  @override
  String get originStation => 'Prefeito Celso Daniel station – Santo André';

  @override
  String percentValue(int value) {
    return '$value%';
  }

  @override
  String plusMinutes(int minutes) {
    return '+$minutes min';
  }

  @override
  String photoCredit(String credit) {
    return 'Photo: $credit';
  }

  @override
  String get profileSafeNight => 'Safe Night';

  @override
  String get profileAccessible => 'No steep ramps';

  @override
  String get profileBalanced => 'Balanced';

  @override
  String get profileFast => 'Fastest';

  @override
  String get profileSafeNightDescription =>
      'Lit, busy streets, even if it takes a few more minutes.';

  @override
  String get profileAccessibleDescription =>
      'No stairs and gentle slopes. Good for wheelchairs, strollers or luggage.';

  @override
  String get profileBalancedDescription =>
      'Balance between time, lighting and comfort.';

  @override
  String get profileFastDescription => 'The shortest time, as today.';

  @override
  String profileActive(String profile) {
    return '$profile profile';
  }

  @override
  String get profileConfirmed => 'Profile confirmed';

  @override
  String get useProfile => 'Use';

  @override
  String get profileEditorTitle => 'Walking profile';

  @override
  String get profilesTitle => 'Walking profiles';

  @override
  String get recentTitle => 'Recent';

  @override
  String get recommendedForProfile => 'Best for your profile';

  @override
  String get routeSafeTitle => 'Safest according to available data';

  @override
  String get routeAccessibleTitle => 'Flattest, no stairs';

  @override
  String get routeFastTitle => 'Fastest';

  @override
  String routeSafeExplanation(int extra, String street) {
    return '+$extra min, via $street: well lit with open shops.';
  }

  @override
  String routeAccessibleExplanation(int extra, String street) {
    return '+$extra min, via $street: gentle ramps and no stairs.';
  }

  @override
  String get routeFastExplanation =>
      'Shortest path, but with dark residential streets and a staircase.';

  @override
  String get routesTitle => 'Walking routes for you';

  @override
  String saveProfile(String profile) {
    return 'Save · $profile';
  }

  @override
  String get searchHint => 'Where to?';

  @override
  String get startNavigation => 'Start navigation';

  @override
  String startRoute(int minutes) {
    return 'Start · $minutes min';
  }

  @override
  String get tapForDetails => 'Tap again for details';

  @override
  String timelineWalkToStop(String place) {
    return 'Walk to the stop near $place';
  }

  @override
  String get timelineWait => 'Wait at the stop';

  @override
  String timelineRide(String line, String place) {
    return 'Line $line to near $place';
  }

  @override
  String timelineWalkToUfabc(String place) {
    return 'Walk to $place';
  }

  @override
  String get typeCommandTitle => 'Type a command';

  @override
  String get typeCommandHint => 'E.g.: best lit route';

  @override
  String get unnamedPath => 'footpath';

  @override
  String get voiceListening => 'Listening…';

  @override
  String get voiceHint => 'Try: “best lit route”, “no ramps”, “bus”';

  @override
  String get voiceNotUnderstood =>
      'I did not get that. Try “safest route” or “start”.';

  @override
  String get voiceUnavailable =>
      'Speech recognition is unavailable. Long press the mic to type.';

  @override
  String voiceYouSaid(String text) {
    return 'You said: $text';
  }

  @override
  String voiceReplyDestination(String place) {
    return 'Going to $place. Routes are sorted by your profile.';
  }

  @override
  String get voiceReplySafest => 'Showing the best lit and busiest route.';

  @override
  String get voiceReplyAccessible =>
      'Showing the route without stairs and with gentle ramps.';

  @override
  String get voiceReplyFastest => 'Showing the fastest route.';

  @override
  String get voiceReplyStart => 'Let\'s start. First, see which way to turn.';

  @override
  String get voiceReplyAlternative =>
      'Here is an alternative with complete data.';

  @override
  String get voiceReplyContinue => 'Okay, continuing on the current route.';

  @override
  String get voiceReplyBus =>
      'These are the buses arriving now, with photo and color.';

  @override
  String get voiceReplyStop => 'Navigation ended.';

  @override
  String get voiceReplyTheme => 'Theme changed.';

  @override
  String get voiceReplyHelp =>
      'You can say: go to Sé, São Mateus, Itaquera, Tatuapé or UFABC, safest route, no ramps, fastest, start, bus, I want to sit or stop.';

  @override
  String get warningTitle => 'Stretch without lighting data';

  @override
  String warningBody(int meters) {
    return 'The next $meters m have no lighting or sidewalk information. That does not mean they are unsafe, only that we do not know.';
  }

  @override
  String get warningAlternativeInfo =>
      'The other route avoids this stretch and has complete data.';

  @override
  String get occupancyLow => 'Empty · you can sit';

  @override
  String get occupancyMedium => 'Moderate · few seats';

  @override
  String get occupancyHigh => 'Crowded · likely standing';

  @override
  String get occupancyTitle => 'Crowding now';

  @override
  String get fareTitle => 'Fare and accepted cards';

  @override
  String get cardBom => 'BOM card';

  @override
  String get cardSaMunicipal => 'Santo André city card';

  @override
  String get cardContactless => 'Contactless (credit/debit)';

  @override
  String get cardCash => 'Cash';

  @override
  String get seatWarning =>
      'Crowded now: buses with free seats are listed first';

  @override
  String get criteriaSeat => 'Prefer a seat on public transport';

  @override
  String get criteriaSeatSubtitle =>
      'Ranks emptier buses first, even if they arrive a bit later';

  @override
  String get voiceReplySeat => 'Showing buses with free seats first.';

  @override
  String routesSourceLine(String source, String attributes) {
    return 'Routes: $source · $attributes';
  }

  @override
  String get dataSimulated => 'simulated lighting';

  @override
  String get dataMissing => 'no lighting data';

  @override
  String get routeNoAttributes =>
      'This route source has no lighting, activity or slope data. Compare by time only.';

  @override
  String get busColorYellowSilver => 'yellow and silver, low floor';

  @override
  String get busColorWhiteBlue => 'white with a blue stripe, electric';

  @override
  String get cardBilheteUnico => 'Bilhete Único';

  @override
  String get cardTop => 'TOP card';

  @override
  String get occupancyEstimated => 'Estimated by time of day, not a live count';

  @override
  String get searchPlacesTitle => 'Where to?';

  @override
  String get searchPlacesHint => 'Search a place';

  @override
  String searchSourceLive(String source) {
    return 'Live search: $source';
  }

  @override
  String get searchSourceSaved => 'Places saved in the prototype';

  @override
  String get searchNoResults => 'No places found';

  @override
  String searchFailed(String source) {
    return 'Could not reach $source. Use a saved place.';
  }

  @override
  String scenarioSubtitle(String area, String distance) {
    return '$area · $distance';
  }

  @override
  String get demoScenario => 'Trip';

  @override
  String get profileCustom => 'Custom';

  @override
  String get profileCustomDescription => 'Created by you';

  @override
  String get profileNoSchedule => 'No automatic schedule';

  @override
  String scheduleRange(String days, String start, String end) {
    return '$days $start–$end';
  }

  @override
  String get newProfile => 'New profile';

  @override
  String newProfileName(int number) {
    return 'My profile $number';
  }

  @override
  String get saveAsCustom => 'Create a profile with these criteria';

  @override
  String get saveAsCustomSubtitle =>
      'Saved as an option, with optional automatic days and times';

  @override
  String get criteriaWeightsNote =>
      'Criteria weight the routes: all stay in the list, only the order changes.';

  @override
  String get profileNameLabel => 'Profile name';

  @override
  String get scheduleTitle => 'When to use automatically';

  @override
  String get scheduleSubtitle =>
      'On these days and times the app uses this profile by itself. Times of your profiles cannot overlap.';

  @override
  String get scheduleAdd => 'Add schedule';

  @override
  String get scheduleRemove => 'Remove schedule';

  @override
  String get scheduleFrom => 'From';

  @override
  String get scheduleTo => 'To';

  @override
  String get scheduleOvernight => 'Ends the next day.';

  @override
  String scheduleConflict(String profile) {
    return 'Overlaps with “$profile”. Pick another time.';
  }

  @override
  String get scheduleSave => 'Save schedule';

  @override
  String get profileDelete => 'Delete profile';

  @override
  String measuredSlope(String value) {
    return 'Measured slope $value';
  }

  @override
  String get measuredSlopeUnknown => 'Slope: no elevation data';

  @override
  String get slopeFlat => 'flat';

  @override
  String walkingSpeed(String speed) {
    return '$speed km/h';
  }

  @override
  String arrivedPace(int taken, int indicated) {
    return 'You took $taken min · estimated $indicated min';
  }

  @override
  String get arrivedPaceLearned => 'Next estimates will use your pace.';

  @override
  String paceSlower(int percent) {
    return '$percent% slower than average';
  }

  @override
  String paceFaster(int percent) {
    return '$percent% faster than average';
  }

  @override
  String get paceAverage => 'same as average';

  @override
  String get paceNoteDefault =>
      'Average walking time. It adapts to your pace after your first walk.';

  @override
  String get paceNotePersonal => 'Times at your pace';

  @override
  String get paceAdjustedTag => 'at your pace';

  @override
  String get presetReadOnly =>
      'Default profile: read-only. Tap to create your own profile with these criteria.';

  @override
  String useProfileNamed(String profile) {
    return 'Use · $profile';
  }

  @override
  String get demoResetPace => 'Reset pace and measurements';

  @override
  String get paceNoteStandard => 'Average time, not adjusted';

  @override
  String get paceShowStandard => 'Show average time';

  @override
  String get paceShowPersonal => 'Show my pace';

  @override
  String get unsavedTitle => 'Save the profile?';

  @override
  String unsavedBody(String profile) {
    return 'Changes to “$profile” are not saved yet. If you leave now they will be lost.';
  }

  @override
  String get unsavedDiscard => 'Discard';

  @override
  String get unsavedKeep => 'Keep editing';

  @override
  String get unsavedSave => 'Save';

  @override
  String get profileSettings => 'Profile settings';

  @override
  String transitSuggested(String distance) {
    return 'Over $distance on foot: we start with public transport. To walk, run or cycle, use the button below.';
  }

  @override
  String get automationByTime => 'Set profile by time of day';

  @override
  String automationByTimeOn(String profile) {
    return 'Now: $profile. Your scheduled profiles take precedence.';
  }

  @override
  String get automationByTimeOff =>
      'Off: the last profile you used stays active.';

  @override
  String get scheduledNow => 'Active by time';

  @override
  String get youAreHere => 'You are at';

  @override
  String get busOutside => 'Outside';

  @override
  String get busInside => 'Inside';

  @override
  String get onBoardTitle => 'On board';

  @override
  String get busAirOn => 'Air conditioning';

  @override
  String get busAirOff => 'No air conditioning';

  @override
  String get chargerNone => 'No charger';

  @override
  String get chargerUsbA => 'USB-A charger';

  @override
  String get chargerUsbC => 'USB-C charger';

  @override
  String get chargerUsbAandC => 'USB-A and USB-C charger';

  @override
  String busTransfers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transfers',
      one: '1 transfer',
      zero: 'Direct, no transfer',
    );
    return '$_temp0';
  }

  @override
  String get criteriaTransfers => 'Fewer transfers';

  @override
  String get criteriaTransfersSubtitle =>
      'In public transport, direct options weigh more';

  @override
  String get profileGreen => 'Tree-lined';

  @override
  String get profileGreenDescription =>
      'Streets with trees and parks, even if it takes a few more minutes.';

  @override
  String get criteriaGreen => 'Prefer tree-lined streets';

  @override
  String get criteriaGreenSubtitle => 'Shade, trees and parks along the way';

  @override
  String attrTrees(int percent) {
    return '$percent% tree-lined';
  }

  @override
  String get welcomeTitle => 'Welcome to Caminhar';

  @override
  String get termsTitle => 'Terms of use and privacy';

  @override
  String get termsLocation =>
      'We use your location only to plan routes from where you are.';

  @override
  String get termsDevice =>
      'Profiles, walking pace and measured slope stay only on your phone.';

  @override
  String get termsData =>
      'Lighting, activity and crowding may be estimates; the app tells you when data is missing.';

  @override
  String get termsVoice =>
      'The microphone is used only when you tap the voice button.';

  @override
  String get termsAccept => 'I have read and accept the terms of use';

  @override
  String get allowLocation => 'Accept and allow location';

  @override
  String get modeBike => 'Bicycle';

  @override
  String get paceNoteBike =>
      'Bicycle times (about 15 km/h), on the same routes and criteria as walking.';

  @override
  String hazardLowLight(int meters) {
    return 'Poorly lit stretch ($meters m)';
  }

  @override
  String hazardDanger(int meters) {
    return 'Stretch marked as dangerous ($meters m)';
  }

  @override
  String get hazardKeepGoing => 'Just a heads-up: the route goes on as usual.';

  @override
  String navLowLightSpeech(int meters) {
    return 'Heads-up: a poorly lit stretch of $meters meters is coming up.';
  }

  @override
  String navDangerSpeech(int meters) {
    return 'Heads-up: a stretch marked as dangerous, $meters meters, is coming up. Stay alert.';
  }

  @override
  String get routesTitleBike => 'Bicycle routes for you';

  @override
  String get modeRun => 'Running';

  @override
  String get modeSelect => 'How you go';

  @override
  String get routesTitleRun => 'Running routes for you';

  @override
  String get paceNoteRun =>
      'Running times (about 10 km/h), on the same routes and criteria as walking.';

  @override
  String get showMore => 'Show more';

  @override
  String get showLess => 'Show less';

  @override
  String get hazardLowLightShort => 'Poorly lit stretch';

  @override
  String get hazardDangerShort => 'Dangerous stretch';

  @override
  String get chargerUnknown => 'Charger: not informed by the operator';

  @override
  String get busAirUnknown => 'Air conditioning: not informed by the operator';

  @override
  String get busNoSunday => 'No service on Sundays and holidays';

  @override
  String get trolleybusLabel => 'Trolleybus · electric, on overhead wires';

  @override
  String get trolleybusFleetNote =>
      'The corridor runs trolleybuses and diesel buses: either may arrive. Trolleybuses are being repainted light green since 2026. Illustrative fleet photo; no free photo of the interior.';

  @override
  String navProfileTitle(Object profile) {
    return 'Route tuned to the $profile profile';
  }

  @override
  String navProfileBody(Object prefs) {
    return 'Prioritizes $prefs.';
  }

  @override
  String navProfileSpeech(Object profile, Object prefs) {
    return 'Route tuned to your $profile profile: it prioritizes $prefs.';
  }

  @override
  String get prefLit => 'well-lit streets';

  @override
  String get prefBusy => 'busy streets';

  @override
  String get prefTrees => 'tree-lined streets';

  @override
  String get prefNoStairs => 'paths without stairs';

  @override
  String get prefGentle => 'gentle slopes';

  @override
  String get prefShortest => 'the shortest way';

  @override
  String listAnd(Object head, Object last) {
    return '$head and $last';
  }

  @override
  String highlightLit(int meters) {
    return 'Well-lit stretch · $meters m';
  }

  @override
  String highlightBusy(int meters) {
    return 'Busy street with shops · $meters m';
  }

  @override
  String highlightTrees(int meters) {
    return 'Tree-lined stretch · $meters m';
  }

  @override
  String highlightNoStairs(int meters) {
    return 'Ramp instead of stairs · $meters m';
  }

  @override
  String highlightGentle(int meters) {
    return 'Flat stretch · $meters m';
  }

  @override
  String highlightLitSpeech(int meters) {
    return 'Now, $meters meters of well-lit streets';
  }

  @override
  String highlightBusySpeech(int meters) {
    return 'Now, $meters meters of busy street with open shops';
  }

  @override
  String highlightTreesSpeech(int meters) {
    return 'Now, $meters meters of tree-lined street with shade';
  }

  @override
  String get highlightNoStairsSpeech => 'Ahead, a ramp avoids the stairs';

  @override
  String highlightGentleSpeech(int meters) {
    return 'Now, $meters meters of flat path';
  }

  @override
  String navHighlightBody(Object profile) {
    return 'Chosen for your $profile profile.';
  }

  @override
  String get navOffRouteTitle => 'You left the path';

  @override
  String get navOffRouteBody => 'Recalculating the route from where you are.';

  @override
  String get navOffRouteSpeech => 'You left the path. Recalculating the route.';

  @override
  String get navReroutedTitle => 'Route changed';

  @override
  String navReroutedBody(Object route, Object street) {
    return 'Now on the “$route” route, via $street.';
  }

  @override
  String navReroutedSpeech(Object route, Object instruction) {
    return 'I changed your route to: $route. $instruction.';
  }

  @override
  String get navRejoinTitle => 'Route recalculated';

  @override
  String navRejoinBody(Object street) {
    return 'Back to the path via $street.';
  }

  @override
  String navRejoinSpeech(Object instruction) {
    return 'Route recalculated to get you back on the path. $instruction.';
  }

  @override
  String get demoDeviate => 'Simulate leaving the route';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get walkOnlyDestination =>
      'For this destination near UFABC, the demo only has walking, running or cycling routes.';

  @override
  String get seeWalkingRoutes => 'See walking routes';
}
