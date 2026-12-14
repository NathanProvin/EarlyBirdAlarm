import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
  ];

  /// No description provided for @noAlarms.
  ///
  /// In en, this message translates to:
  /// **'No alarms'**
  String get noAlarms;

  /// No description provided for @guessTheBird.
  ///
  /// In en, this message translates to:
  /// **'Guess the bird!'**
  String get guessTheBird;

  /// No description provided for @snooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get snooze;

  /// No description provided for @snoozeMinutes.
  ///
  /// In en, this message translates to:
  /// **'Snooze {minutes} min'**
  String snoozeMinutes(int minutes);

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak: {count}'**
  String streak(int count);

  /// No description provided for @once.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get once;

  /// No description provided for @label.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get label;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @difficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficulty;

  /// No description provided for @easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easy;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @hard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hard;

  /// No description provided for @allBirds.
  ///
  /// In en, this message translates to:
  /// **'All birds'**
  String get allBirds;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get systemLanguage;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @alarms.
  ///
  /// In en, this message translates to:
  /// **'Alarms'**
  String get alarms;

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collection;

  /// No description provided for @common.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get common;

  /// No description provided for @uncommon.
  ///
  /// In en, this message translates to:
  /// **'Uncommon'**
  String get uncommon;

  /// No description provided for @rare.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get rare;

  /// No description provided for @epic.
  ///
  /// In en, this message translates to:
  /// **'Epic'**
  String get epic;

  /// No description provided for @legendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get legendary;

  /// No description provided for @heard.
  ///
  /// In en, this message translates to:
  /// **'Heard'**
  String get heard;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @birdRarity.
  ///
  /// In en, this message translates to:
  /// **'Bird rarity'**
  String get birdRarity;

  /// No description provided for @familyLabel.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get familyLabel;

  /// No description provided for @habitatLabel.
  ///
  /// In en, this message translates to:
  /// **'Habitat'**
  String get habitatLabel;

  /// No description provided for @dietLabel.
  ///
  /// In en, this message translates to:
  /// **'Diet'**
  String get dietLabel;

  /// AVONET value, lowercase with underscores
  ///
  /// In en, this message translates to:
  /// **'{value, select, forest{Forest} woodland{Woodland} shrubland{Shrubland} grassland{Grassland} wetland{Wetland} riverine{Rivers} coastal{Coast} marine{Sea} desert{Desert} rock{Rocks} human_modified{Towns & farmland} other{{value}}}'**
  String habitatName(String value);

  /// AVONET value, lowercase with underscores
  ///
  /// In en, this message translates to:
  /// **'{value, select, frugivore{Fruit} granivore{Seeds} nectarivore{Nectar} herbivore_aquatic{Water plants} herbivore_terrestrial{Plants} invertivore{Invertebrates} vertivore{Vertebrates} aquatic_predator{Fish & water prey} scavenger{Carrion} omnivore{Omnivore} other{{value}}}'**
  String dietName(String value);

  /// No description provided for @wikipedia.
  ///
  /// In en, this message translates to:
  /// **'Wikipedia'**
  String get wikipedia;

  /// No description provided for @expert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get expert;

  /// No description provided for @expertInfo.
  ///
  /// In en, this message translates to:
  /// **'All birds, all vocalizations, no choices'**
  String get expertInfo;

  /// No description provided for @typeTheBird.
  ///
  /// In en, this message translates to:
  /// **'Type the bird\'s name'**
  String get typeTheBird;

  /// No description provided for @wingspan.
  ///
  /// In en, this message translates to:
  /// **'Wingspan'**
  String get wingspan;

  /// No description provided for @length.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get length;

  /// No description provided for @flightDistance.
  ///
  /// In en, this message translates to:
  /// **'Flight'**
  String get flightDistance;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'{owned} / {total} cards'**
  String progress(int owned, int total);

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @searchRegion.
  ///
  /// In en, this message translates to:
  /// **'Search a country or region'**
  String get searchRegion;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Connect to the internet to download your region\'s birds.'**
  String get offline;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'To be added'**
  String get comingSoon;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @nearCell.
  ///
  /// In en, this message translates to:
  /// **'Around {lat} {lon}'**
  String nearCell(String lat, String lon);

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location not available. Search your region or tap it on the map.'**
  String get locationDenied;

  /// No description provided for @song.
  ///
  /// In en, this message translates to:
  /// **'song'**
  String get song;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'call'**
  String get call;

  /// No description provided for @alarmCall.
  ///
  /// In en, this message translates to:
  /// **'alarm call'**
  String get alarmCall;

  /// No description provided for @seasonalBirds.
  ///
  /// In en, this message translates to:
  /// **'Seasonal birds'**
  String get seasonalBirds;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get credits;

  /// No description provided for @creditsBody.
  ///
  /// In en, this message translates to:
  /// **'Logo: Fanny Crepin.\n\nBird presence and seasons: GBIF.org occurrence data.\n\nNames and photos: Wikidata and Wikimedia Commons (CC0, public domain, CC BY, CC BY-SA); each photo\'s author and license are on its card (ⓘ).\n\nSongs and calls: xeno-canto.org and iNaturalist recordings (CC0, CC BY, CC BY-SA); each recordist and license are on the card (ⓘ). Backup alarm rooster: Kalvin Chan, iNaturalist (CC0).\n\nCard stats: AVONET (Tobias et al. 2022, Ecology Letters, CC BY 4.0), Wikipedia and Wikidata.'**
  String get creditsBody;

  /// No description provided for @tryNextTime.
  ///
  /// In en, this message translates to:
  /// **'Try next time!'**
  String get tryNextTime;

  /// No description provided for @speciesCollected.
  ///
  /// In en, this message translates to:
  /// **'{ordinal} species collected!'**
  String speciesCollected(String ordinal);

  /// No description provided for @streakLost.
  ///
  /// In en, this message translates to:
  /// **'Streak lost'**
  String get streakLost;

  /// No description provided for @viewSpecies.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get viewSpecies;

  /// No description provided for @viewDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get viewDuplicates;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get viewAll;

  /// No description provided for @viewRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get viewRegion;

  /// No description provided for @allRarities.
  ///
  /// In en, this message translates to:
  /// **'All rarities'**
  String get allRarities;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @resident.
  ///
  /// In en, this message translates to:
  /// **'Resident'**
  String get resident;

  /// No description provided for @themeBlackbird.
  ///
  /// In en, this message translates to:
  /// **'Blackbird'**
  String get themeBlackbird;

  /// No description provided for @themeSerin.
  ///
  /// In en, this message translates to:
  /// **'Serin'**
  String get themeSerin;

  /// No description provided for @themeBlueTit.
  ///
  /// In en, this message translates to:
  /// **'Blue Tit'**
  String get themeBlueTit;

  /// No description provided for @themeGull.
  ///
  /// In en, this message translates to:
  /// **'Gull'**
  String get themeGull;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @easyInfo.
  ///
  /// In en, this message translates to:
  /// **'Common birds, songs only'**
  String get easyInfo;

  /// No description provided for @mediumInfo.
  ///
  /// In en, this message translates to:
  /// **'Less common birds, songs & calls'**
  String get mediumInfo;

  /// No description provided for @hardInfo.
  ///
  /// In en, this message translates to:
  /// **'All birds, all vocalizations'**
  String get hardInfo;

  /// No description provided for @seasonalInfo.
  ///
  /// In en, this message translates to:
  /// **'Only birds present this month'**
  String get seasonalInfo;

  /// No description provided for @allBirdsInfo.
  ///
  /// In en, this message translates to:
  /// **'All birds in the region'**
  String get allBirdsInfo;

  /// No description provided for @creditsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sources, licenses and privacy'**
  String get creditsSubtitle;

  /// No description provided for @twitch.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get twitch;

  /// No description provided for @twitchZone.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get twitchZone;

  /// No description provided for @openBooster.
  ///
  /// In en, this message translates to:
  /// **'Open a booster'**
  String get openBooster;

  /// No description provided for @listenAgain.
  ///
  /// In en, this message translates to:
  /// **'Listen again'**
  String get listenAgain;

  /// No description provided for @series.
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get series;

  /// No description provided for @legendaryHunter.
  ///
  /// In en, this message translates to:
  /// **'Legendary hunter'**
  String get legendaryHunter;

  /// No description provided for @fullSet.
  ///
  /// In en, this message translates to:
  /// **'Full set'**
  String get fullSet;

  /// No description provided for @collector.
  ///
  /// In en, this message translates to:
  /// **'Collector'**
  String get collector;

  /// No description provided for @localExpert.
  ///
  /// In en, this message translates to:
  /// **'Local expert'**
  String get localExpert;

  /// No description provided for @rareFinds.
  ///
  /// In en, this message translates to:
  /// **'Rare finds'**
  String get rareFinds;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @ringsInDays.
  ///
  /// In en, this message translates to:
  /// **'Rings in {days} d {hours} h'**
  String ringsInDays(int days, int hours);

  /// No description provided for @ringsInHours.
  ///
  /// In en, this message translates to:
  /// **'Rings in {hours} h {minutes}'**
  String ringsInHours(int hours, String minutes);

  /// No description provided for @ringsInMinutes.
  ///
  /// In en, this message translates to:
  /// **'Rings in {minutes} min'**
  String ringsInMinutes(int minutes);

  /// No description provided for @trade.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get trade;

  /// No description provided for @viewMenu.
  ///
  /// In en, this message translates to:
  /// **'Choose the view'**
  String get viewMenu;

  /// No description provided for @rarityMenu.
  ///
  /// In en, this message translates to:
  /// **'Rarity'**
  String get rarityMenu;

  /// No description provided for @lookingForBirder.
  ///
  /// In en, this message translates to:
  /// **'Looking for a birder nearby…'**
  String get lookingForBirder;

  /// No description provided for @lookingHint.
  ///
  /// In en, this message translates to:
  /// **'Ask them to open Trade too, phones close together.'**
  String get lookingHint;

  /// No description provided for @checkCode.
  ///
  /// In en, this message translates to:
  /// **'Do you both see these two birds?'**
  String get checkCode;

  /// No description provided for @itMatches.
  ///
  /// In en, this message translates to:
  /// **'It matches'**
  String get itMatches;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @youGive.
  ///
  /// In en, this message translates to:
  /// **'Give'**
  String get youGive;

  /// No description provided for @youGet.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get youGet;

  /// No description provided for @nothingYet.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get nothingYet;

  /// No description provided for @addCards.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addCards;

  /// No description provided for @validate.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get validate;

  /// No description provided for @youValidated.
  ///
  /// In en, this message translates to:
  /// **'Agreed'**
  String get youValidated;

  /// No description provided for @theyValidated.
  ///
  /// In en, this message translates to:
  /// **'They agreed'**
  String get theyValidated;

  /// No description provided for @waitingForThem.
  ///
  /// In en, this message translates to:
  /// **'Waiting validation'**
  String get waitingForThem;

  /// No description provided for @tradeDone.
  ///
  /// In en, this message translates to:
  /// **'Trade done!'**
  String get tradeDone;

  /// No description provided for @tradeCancelled.
  ///
  /// In en, this message translates to:
  /// **'Trade cancelled.'**
  String get tradeCancelled;

  /// No description provided for @updateToTrade.
  ///
  /// In en, this message translates to:
  /// **'Update the app to trade with this birder.'**
  String get updateToTrade;

  /// No description provided for @tradeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid cards. Trade cancelled.'**
  String get tradeInvalid;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get openSettings;

  /// No description provided for @tradedOn.
  ///
  /// In en, this message translates to:
  /// **'Traded on {date}'**
  String tradedOn(String date);

  /// No description provided for @globetrotter.
  ///
  /// In en, this message translates to:
  /// **'Globetrotter'**
  String get globetrotter;

  /// No description provided for @fullHouse.
  ///
  /// In en, this message translates to:
  /// **'Full house'**
  String get fullHouse;

  /// No description provided for @perfectSpecimen.
  ///
  /// In en, this message translates to:
  /// **'Perfect specimen'**
  String get perfectSpecimen;

  /// No description provided for @goalLegendaryHunter.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Legendary card} other{{count} Legendary cards}}'**
  String goalLegendaryHunter(int count);

  /// No description provided for @goalFullSet.
  ///
  /// In en, this message translates to:
  /// **'Cards of {count} rarities (the 6th: Shiny)'**
  String goalFullSet(int count);

  /// No description provided for @goalCollector.
  ///
  /// In en, this message translates to:
  /// **'{count} cards'**
  String goalCollector(int count);

  /// No description provided for @goalLocalExpert.
  ///
  /// In en, this message translates to:
  /// **'{count} species of your region'**
  String goalLocalExpert(int count);

  /// No description provided for @goalRareFinds.
  ///
  /// In en, this message translates to:
  /// **'{count} cards Rare or better'**
  String goalRareFinds(int count);

  /// No description provided for @goalGlobetrotter.
  ///
  /// In en, this message translates to:
  /// **'Cards from {count} regions'**
  String goalGlobetrotter(int count);

  /// No description provided for @goalFullHouse.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 series completed} other{{count} series completed}}'**
  String goalFullHouse(int count);

  /// No description provided for @goalPerfectSpecimen.
  ///
  /// In en, this message translates to:
  /// **'A card of {count} % quality or more'**
  String goalPerfectSpecimen(int count);

  /// No description provided for @seriesComplete.
  ///
  /// In en, this message translates to:
  /// **'Series complete!'**
  String get seriesComplete;

  /// No description provided for @achievementUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Achievement unlocked!'**
  String get achievementUnlocked;

  /// No description provided for @rewardRarity.
  ///
  /// In en, this message translates to:
  /// **'{rarity} reward'**
  String rewardRarity(String rarity);

  /// No description provided for @tapToCollect.
  ///
  /// In en, this message translates to:
  /// **'Tap to collect'**
  String get tapToCollect;

  /// No description provided for @searchCollection.
  ///
  /// In en, this message translates to:
  /// **'Search your collection'**
  String get searchCollection;

  /// No description provided for @noSpeciesFound.
  ///
  /// In en, this message translates to:
  /// **'No species found'**
  String get noSpeciesFound;

  /// No description provided for @introWelcome.
  ///
  /// In en, this message translates to:
  /// **'Wake up to a new bird each morning: guess it, win its card, learn its song.'**
  String get introWelcome;

  /// No description provided for @introRegionTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a region'**
  String get introRegionTitle;

  /// No description provided for @introRegion.
  ///
  /// In en, this message translates to:
  /// **'Pick your region to hear local birds.'**
  String get introRegion;

  /// No description provided for @introGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Gameplay'**
  String get introGameTitle;

  /// No description provided for @introLater.
  ///
  /// In en, this message translates to:
  /// **'Harder settings, better rewards.'**
  String get introLater;

  /// No description provided for @introCollectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Collect cards'**
  String get introCollectionTitle;

  /// No description provided for @introTwitch.
  ///
  /// In en, this message translates to:
  /// **'Training: a free booster every 15 min'**
  String get introTwitch;

  /// No description provided for @introSeries.
  ///
  /// In en, this message translates to:
  /// **'Series and achievements: guaranteed rare cards'**
  String get introSeries;

  /// No description provided for @introTrade.
  ///
  /// In en, this message translates to:
  /// **'Trade cards, face to face or from afar'**
  String get introTrade;

  /// No description provided for @introExamineTitle.
  ///
  /// In en, this message translates to:
  /// **'Examine cards'**
  String get introExamineTitle;

  /// No description provided for @introExamine.
  ///
  /// In en, this message translates to:
  /// **'Hold the card to examine it!'**
  String get introExamine;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @introAgain.
  ///
  /// In en, this message translates to:
  /// **'See the introduction again'**
  String get introAgain;

  /// No description provided for @introRarityTitle.
  ///
  /// In en, this message translates to:
  /// **'Rarity and stats'**
  String get introRarityTitle;

  /// No description provided for @introRarity.
  ///
  /// In en, this message translates to:
  /// **'Five rarities and real species stats: aim for 100%!'**
  String get introRarity;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support Early Bird'**
  String get support;

  /// No description provided for @tipsTile.
  ///
  /// In en, this message translates to:
  /// **'Buy me a coffee'**
  String get tipsTile;

  /// No description provided for @tipsNote.
  ///
  /// In en, this message translates to:
  /// **'Early Bird has no ads, no trackers, and is kept going by a solo dev. If the app is useful to you, thank me with a coffee!'**
  String get tipsNote;

  /// No description provided for @tipEspresso.
  ///
  /// In en, this message translates to:
  /// **'Espresso'**
  String get tipEspresso;

  /// No description provided for @tipCappuccino.
  ///
  /// In en, this message translates to:
  /// **'Cappuccino'**
  String get tipCappuccino;

  /// No description provided for @tipBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get tipBreakfast;

  /// No description provided for @tipBinoculars.
  ///
  /// In en, this message translates to:
  /// **'Stabilized binoculars'**
  String get tipBinoculars;

  /// No description provided for @tipsPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments by Google Play. Nothing changes in the game.'**
  String get tipsPayments;

  /// No description provided for @thankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get thankYou;

  /// No description provided for @thankYouBody.
  ///
  /// In en, this message translates to:
  /// **'Every coffee helps a solo dev keep Early Bird free of ads and trackers, and bring you new birds and regions. Thank you for being part of it!'**
  String get thankYouBody;

  /// No description provided for @thankYouPlus.
  ///
  /// In en, this message translates to:
  /// **'Early Bird Plus is on: a booster every minute, the radar, the forge and the Lure. Thank you for helping Early Bird stay ad-free and keep growing!'**
  String get thankYouPlus;

  /// No description provided for @purchasesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Purchases are not available on this phone.'**
  String get purchasesUnavailable;

  /// No description provided for @twitchPlus.
  ///
  /// In en, this message translates to:
  /// **'Early Bird Plus'**
  String get twitchPlus;

  /// No description provided for @twitchPlusPitch.
  ///
  /// In en, this message translates to:
  /// **'Faster boosters, radar, card forge and Lure. 1 month, 6 months or for life: nothing renews.'**
  String get twitchPlusPitch;

  /// No description provided for @plusMonth.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get plusMonth;

  /// No description provided for @plusSixMonths.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get plusSixMonths;

  /// No description provided for @plusPigeon.
  ///
  /// In en, this message translates to:
  /// **'Pigeon'**
  String get plusPigeon;

  /// No description provided for @plusDuck.
  ///
  /// In en, this message translates to:
  /// **'Duck'**
  String get plusDuck;

  /// No description provided for @plusEagle.
  ///
  /// In en, this message translates to:
  /// **'Eagle'**
  String get plusEagle;

  /// No description provided for @plusLife.
  ///
  /// In en, this message translates to:
  /// **'For life'**
  String get plusLife;

  /// No description provided for @paymentsGoogle.
  ///
  /// In en, this message translates to:
  /// **'Payments by Google Play.'**
  String get paymentsGoogle;

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'{rarity} card!'**
  String shareTitle(String rarity);

  /// No description provided for @shareTagline.
  ///
  /// In en, this message translates to:
  /// **'The birders’ alarm · Free on Google Play'**
  String get shareTagline;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'I knew that song: {bird}! {rarity} card won. {link}'**
  String shareText(String bird, String rarity, String link);

  /// No description provided for @shareCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied: paste it in your message if the app leaves it out'**
  String get shareCopied;

  /// No description provided for @gyro.
  ///
  /// In en, this message translates to:
  /// **'Gyro'**
  String get gyro;

  /// No description provided for @gyroHint.
  ///
  /// In en, this message translates to:
  /// **'Cards tilt as you move the phone'**
  String get gyroHint;

  /// No description provided for @backupMinutes.
  ///
  /// In en, this message translates to:
  /// **'Backup alarm after {minutes} min'**
  String backupMinutes(int minutes);

  /// No description provided for @backupOff.
  ///
  /// In en, this message translates to:
  /// **'No backup alarm'**
  String get backupOff;

  /// No description provided for @wakeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get wakeNotifications;

  /// No description provided for @wakeFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Quiz over the lock screen'**
  String get wakeFullScreen;

  /// No description provided for @wakeBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery: unrestricted'**
  String get wakeBattery;

  /// No description provided for @wakeFix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get wakeFix;

  /// No description provided for @wakeMissing.
  ///
  /// In en, this message translates to:
  /// **'Without these, an alarm can ring without showing the quiz.'**
  String get wakeMissing;

  /// No description provided for @wakeOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get wakeOk;

  /// No description provided for @wakeNotOk.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get wakeNotOk;

  /// No description provided for @alarmPermissions.
  ///
  /// In en, this message translates to:
  /// **'Alarm permissions'**
  String get alarmPermissions;

  /// No description provided for @addAlarm.
  ///
  /// In en, this message translates to:
  /// **'Add an alarm'**
  String get addAlarm;

  /// No description provided for @supportNudge.
  ///
  /// In en, this message translates to:
  /// **'Enjoying Early Bird? Buy me a coffee'**
  String get supportNudge;

  /// No description provided for @viewWorld.
  ///
  /// In en, this message translates to:
  /// **'World'**
  String get viewWorld;

  /// No description provided for @sortMenu.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortMenu;

  /// No description provided for @sortNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get sortNumber;

  /// No description provided for @sortRarity.
  ///
  /// In en, this message translates to:
  /// **'Rarity'**
  String get sortRarity;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality %'**
  String get sortQuality;

  /// No description provided for @coveredArea.
  ///
  /// In en, this message translates to:
  /// **'Red: covered area'**
  String get coveredArea;

  /// No description provided for @confirmRegion.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmRegion;

  /// No description provided for @notCovered.
  ///
  /// In en, this message translates to:
  /// **'Not covered yet'**
  String get notCovered;

  /// No description provided for @supportShort.
  ///
  /// In en, this message translates to:
  /// **'Free, no ads, no trackers'**
  String get supportShort;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountPitch.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google to keep your collection on every phone.'**
  String get accountPitch;

  /// No description provided for @signInGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInGoogle;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @switchAccount.
  ///
  /// In en, this message translates to:
  /// **'Switch account'**
  String get switchAccount;

  /// No description provided for @switchAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your collection is saved to this account, then removed from this phone. Sign in to another account to load its collection; sign in here again to get yours back. Needs a connection.'**
  String get switchAccountBody;

  /// No description provided for @theirCollection.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s collection'**
  String theirCollection(String name);

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes your account and its cloud backup. Your cards stay on this phone.'**
  String get deleteAccountBody;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get accountDeleted;

  /// No description provided for @accountError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Check your connection and try again.'**
  String get accountError;

  /// No description provided for @orEmail.
  ///
  /// In en, this message translates to:
  /// **'or with an email'**
  String get orEmail;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetSent.
  ///
  /// In en, this message translates to:
  /// **'Reset link sent, check your inbox.'**
  String get resetSent;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get wrongPassword;

  /// No description provided for @emailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account: sign in.'**
  String get emailInUse;

  /// No description provided for @weakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password: at least 6 characters.'**
  String get weakPassword;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Check the email address.'**
  String get invalidEmail;

  /// No description provided for @introAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your collection'**
  String get introAccountTitle;

  /// No description provided for @introSocialTitle.
  ///
  /// In en, this message translates to:
  /// **'Play with friends'**
  String get introSocialTitle;

  /// No description provided for @introProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile: your @name, avatar and best cards'**
  String get introProfile;

  /// No description provided for @introFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends: invite them, they get a welcome card'**
  String get introFriends;

  /// No description provided for @introRankings.
  ///
  /// In en, this message translates to:
  /// **'Rankings: the month\'s top 10 win a card'**
  String get introRankings;

  /// No description provided for @introAccount.
  ///
  /// In en, this message translates to:
  /// **'Keeps your cards, friends and rank safe.'**
  String get introAccount;

  /// No description provided for @introPlusBoosters.
  ///
  /// In en, this message translates to:
  /// **'A booster every minute'**
  String get introPlusBoosters;

  /// No description provided for @introPlusRadar.
  ///
  /// In en, this message translates to:
  /// **'Radar: where your missing birds live'**
  String get introPlusRadar;

  /// No description provided for @introPlusForge.
  ///
  /// In en, this message translates to:
  /// **'Forge: fuse duplicates into rarer cards'**
  String get introPlusForge;

  /// No description provided for @introPlusLure.
  ///
  /// In en, this message translates to:
  /// **'Lure: call the bird you want'**
  String get introPlusLure;

  /// No description provided for @introPlusOnce.
  ///
  /// In en, this message translates to:
  /// **'1 month, 6 months or for life. No subscription.'**
  String get introPlusOnce;

  /// No description provided for @introPlusOwned.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Everything is unlocked.'**
  String get introPlusOwned;

  /// No description provided for @introPlusSee.
  ///
  /// In en, this message translates to:
  /// **'See Plus'**
  String get introPlusSee;

  /// No description provided for @shiny.
  ///
  /// In en, this message translates to:
  /// **'Shiny'**
  String get shiny;

  /// No description provided for @leucistic.
  ///
  /// In en, this message translates to:
  /// **'Leucistic'**
  String get leucistic;

  /// No description provided for @melanistic.
  ///
  /// In en, this message translates to:
  /// **'Melanistic'**
  String get melanistic;

  /// No description provided for @inviteFriends.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get inviteFriends;

  /// No description provided for @inviteText.
  ///
  /// In en, this message translates to:
  /// **'I wake up to bird songs and collect their cards on Early Bird 🐦 Can you guess them? It\'s free: {link}'**
  String inviteText(String link);

  /// No description provided for @friendsJoined.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No friend joined yet} =1{1 friend joined} other{{count} friends joined}}'**
  String friendsJoined(int count);

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter a code'**
  String get enterCode;

  /// No description provided for @redeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get redeem;

  /// No description provided for @codeUnknown.
  ///
  /// In en, this message translates to:
  /// **'This code doesn\'t exist.'**
  String get codeUnknown;

  /// No description provided for @codeExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired.'**
  String get codeExpired;

  /// No description provided for @codeUsed.
  ///
  /// In en, this message translates to:
  /// **'You already used this code.'**
  String get codeUsed;

  /// No description provided for @codeDone.
  ///
  /// In en, this message translates to:
  /// **'Code redeemed!'**
  String get codeDone;

  /// No description provided for @codeGift.
  ///
  /// In en, this message translates to:
  /// **'A gift for you!'**
  String get codeGift;

  /// No description provided for @welcomeGift.
  ///
  /// In en, this message translates to:
  /// **'Welcome! A gift from your friend'**
  String get welcomeGift;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @twitcher.
  ///
  /// In en, this message translates to:
  /// **'Twitcher'**
  String get twitcher;

  /// No description provided for @duplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get duplicates;

  /// No description provided for @epicFinds.
  ///
  /// In en, this message translates to:
  /// **'Rarities'**
  String get epicFinds;

  /// No description provided for @sharpEar.
  ///
  /// In en, this message translates to:
  /// **'Sharp ear'**
  String get sharpEar;

  /// No description provided for @wakeUpStreak.
  ///
  /// In en, this message translates to:
  /// **'Wake-up streak'**
  String get wakeUpStreak;

  /// No description provided for @dailyBirder.
  ///
  /// In en, this message translates to:
  /// **'Daily birder'**
  String get dailyBirder;

  /// No description provided for @fidelity.
  ///
  /// In en, this message translates to:
  /// **'Loyalty'**
  String get fidelity;

  /// No description provided for @trader.
  ///
  /// In en, this message translates to:
  /// **'Trader'**
  String get trader;

  /// No description provided for @influencer.
  ///
  /// In en, this message translates to:
  /// **'Influencer'**
  String get influencer;

  /// No description provided for @goalTwitcher.
  ///
  /// In en, this message translates to:
  /// **'{count} species in all'**
  String goalTwitcher(int count);

  /// No description provided for @goalDuplicates.
  ///
  /// In en, this message translates to:
  /// **'{count} copies of one species'**
  String goalDuplicates(int count);

  /// No description provided for @goalEpicFinds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card Epic or better} other{{count} cards Epic or better}}'**
  String goalEpicFinds(int count);

  /// No description provided for @goalSharpEar.
  ///
  /// In en, this message translates to:
  /// **'{count} right answers in a row'**
  String goalSharpEar(int count);

  /// No description provided for @goalWakeUpStreak.
  ///
  /// In en, this message translates to:
  /// **'A {count}-day wake-up streak'**
  String goalWakeUpStreak(int count);

  /// No description provided for @goalDailyBirder.
  ///
  /// In en, this message translates to:
  /// **'Cards won on {count} different days'**
  String goalDailyBirder(int count);

  /// No description provided for @goalFidelity.
  ///
  /// In en, this message translates to:
  /// **'Cards won in {count} different months'**
  String goalFidelity(int count);

  /// No description provided for @goalTrader.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card traded away} other{{count} cards traded away}}'**
  String goalTrader(int count);

  /// No description provided for @goalInfluencer.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 friend joined through your link} other{{count} friends joined through your link}}'**
  String goalInfluencer(int count);

  /// No description provided for @songOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection: this song isn\'t on the phone'**
  String get songOffline;

  /// No description provided for @hallOfFame.
  ///
  /// In en, this message translates to:
  /// **'Hall of fame'**
  String get hallOfFame;

  /// No description provided for @friends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friends;

  /// No description provided for @chooseCard.
  ///
  /// In en, this message translates to:
  /// **'Choose a card'**
  String get chooseCard;

  /// No description provided for @frameAvatar.
  ///
  /// In en, this message translates to:
  /// **'Frame your picture'**
  String get frameAvatar;

  /// No description provided for @changeAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change your picture'**
  String get changeAvatar;

  /// No description provided for @signInToKeep.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep your collection'**
  String get signInToKeep;

  /// No description provided for @renameTitle.
  ///
  /// In en, this message translates to:
  /// **'Your @name'**
  String get renameTitle;

  /// No description provided for @nameRules.
  ///
  /// In en, this message translates to:
  /// **'3 to 20 letters, digits or _, once a week. Be respectful: offensive names are removed.'**
  String get nameRules;

  /// No description provided for @nameLength.
  ///
  /// In en, this message translates to:
  /// **'3 to 20 characters.'**
  String get nameLength;

  /// No description provided for @nameCharacters.
  ///
  /// In en, this message translates to:
  /// **'Letters, digits and _ only.'**
  String get nameCharacters;

  /// No description provided for @nameBanned.
  ///
  /// In en, this message translates to:
  /// **'This name isn\'t allowed.'**
  String get nameBanned;

  /// No description provided for @nameTaken.
  ///
  /// In en, this message translates to:
  /// **'This name is taken.'**
  String get nameTaken;

  /// No description provided for @renameTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Next change possible on {date}.'**
  String renameTooSoon(String date);

  /// No description provided for @addFriend.
  ///
  /// In en, this message translates to:
  /// **'Add a friend'**
  String get addFriend;

  /// No description provided for @friendNameHint.
  ///
  /// In en, this message translates to:
  /// **'their name'**
  String get friendNameHint;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendRequest;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent!'**
  String get requestSent;

  /// No description provided for @friendNotFound.
  ///
  /// In en, this message translates to:
  /// **'No player with this name.'**
  String get friendNotFound;

  /// No description provided for @friendSelf.
  ///
  /// In en, this message translates to:
  /// **'That\'s you!'**
  String get friendSelf;

  /// No description provided for @friendAlready.
  ///
  /// In en, this message translates to:
  /// **'Already your friend.'**
  String get friendAlready;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @noFriendsYet.
  ///
  /// In en, this message translates to:
  /// **'No friends yet: add one by their @name.'**
  String get noFriendsYet;

  /// No description provided for @removeFriend.
  ///
  /// In en, this message translates to:
  /// **'Remove from friends'**
  String get removeFriend;

  /// No description provided for @blockPlayer.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockPlayer;

  /// No description provided for @reportPlayer.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportPlayer;

  /// No description provided for @challenge.
  ///
  /// In en, this message translates to:
  /// **'Challenge'**
  String get challenge;

  /// No description provided for @bonusCodes.
  ///
  /// In en, this message translates to:
  /// **'Bonus codes'**
  String get bonusCodes;

  /// No description provided for @statCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get statCards;

  /// No description provided for @statSpecies.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get statSpecies;

  /// No description provided for @statRegions.
  ///
  /// In en, this message translates to:
  /// **'Regions'**
  String get statRegions;

  /// No description provided for @seeAllFriends.
  ///
  /// In en, this message translates to:
  /// **'See all ({count})'**
  String seeAllFriends(int count);

  /// No description provided for @tradeWith.
  ///
  /// In en, this message translates to:
  /// **'Trade with…'**
  String get tradeWith;

  /// No description provided for @tradeOpen.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get tradeOpen;

  /// No description provided for @tradeBothOffer.
  ///
  /// In en, this message translates to:
  /// **'1 card each minimum'**
  String get tradeBothOffer;

  /// No description provided for @cancelTrade.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelTrade;

  /// No description provided for @missingSpecies.
  ///
  /// In en, this message translates to:
  /// **'Missing species'**
  String get missingSpecies;

  /// No description provided for @cellCollected.
  ///
  /// In en, this message translates to:
  /// **'{have} / {total} collected · {missing} missing'**
  String cellCollected(int have, int total, int missing);

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @remindersInfo.
  ///
  /// In en, this message translates to:
  /// **'A nudge after a few days away, twice at most, and one before the month\'s ranking closes.'**
  String get remindersInfo;

  /// No description provided for @sharePhotos.
  ///
  /// In en, this message translates to:
  /// **'Share your photos'**
  String get sharePhotos;

  /// No description provided for @sharePhotosInfo.
  ///
  /// In en, this message translates to:
  /// **'or send feedback to the developer'**
  String get sharePhotosInfo;

  /// No description provided for @sharePhotosSubject.
  ///
  /// In en, this message translates to:
  /// **'Early Bird: photos and feedback'**
  String get sharePhotosSubject;

  /// No description provided for @sharePhotosBody.
  ///
  /// In en, this message translates to:
  /// **'Bird:\nPlace:\nDate:\n\nI took the attached photos myself and allow Early Bird to use them in the app under the CC BY 4.0 licence, credited as:\n\nFeedback:\n'**
  String get sharePhotosBody;

  /// No description provided for @reminderTradeTitle.
  ///
  /// In en, this message translates to:
  /// **'A friend is waiting for you'**
  String get reminderTradeTitle;

  /// No description provided for @reminderTradeBody.
  ///
  /// In en, this message translates to:
  /// **'Your card trade is still open. Have a look before it expires!'**
  String get reminderTradeBody;

  /// No description provided for @reminderSeriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Almost complete!'**
  String get reminderSeriesTitle;

  /// No description provided for @reminderSeriesBody.
  ///
  /// In en, this message translates to:
  /// **'{missing, plural, =1{Just 1 bird left to complete {name}.} other{Just {missing} birds left to complete {name}.}}'**
  String reminderSeriesBody(int missing, String name);

  /// No description provided for @reminderMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'New month, new birds'**
  String get reminderMonthTitle;

  /// No description provided for @reminderMonthBody.
  ///
  /// In en, this message translates to:
  /// **'The season is turning: new birds are singing in your area. Who has arrived?'**
  String get reminderMonthBody;

  /// No description provided for @reminderPileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your boosters are ready'**
  String get reminderPileTitle;

  /// No description provided for @reminderPileBody.
  ///
  /// In en, this message translates to:
  /// **'{count} boosters are waiting for you. Which birds will you find?'**
  String reminderPileBody(int count);

  /// No description provided for @reminderRankingTitle.
  ///
  /// In en, this message translates to:
  /// **'Only 2 days left in the ranking'**
  String get reminderRankingTitle;

  /// No description provided for @reminderRankingBody.
  ///
  /// In en, this message translates to:
  /// **'The month\'s world ranking closes soon: every card you win still counts. Climb a few places for a better reward!'**
  String get reminderRankingBody;

  /// No description provided for @reminderMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Birds to discover'**
  String get reminderMissingTitle;

  /// No description provided for @reminderMissingBody.
  ///
  /// In en, this message translates to:
  /// **'{count} species of {region} are still missing from your collection.'**
  String reminderMissingBody(int count, String region);

  /// No description provided for @craftTitle.
  ///
  /// In en, this message translates to:
  /// **'Forge'**
  String get craftTitle;

  /// No description provided for @craftPitch.
  ///
  /// In en, this message translates to:
  /// **'Fuse cards, rank up.'**
  String get craftPitch;

  /// No description provided for @craftAction.
  ///
  /// In en, this message translates to:
  /// **'Forge'**
  String get craftAction;

  /// No description provided for @craftRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get craftRecipes;

  /// No description provided for @craftLocked.
  ///
  /// In en, this message translates to:
  /// **'A selected card is offered in a trade.'**
  String get craftLocked;

  /// No description provided for @craftBooster.
  ///
  /// In en, this message translates to:
  /// **'+2 boosters'**
  String get craftBooster;

  /// No description provided for @statPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get statPoints;

  /// No description provided for @rankTitle.
  ///
  /// In en, this message translates to:
  /// **'{month} ranking'**
  String rankTitle(String month);

  /// No description provided for @rankEnds.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Last day} other{Ends in {days} days}}'**
  String rankEnds(int days);

  /// No description provided for @rankReward.
  ///
  /// In en, this message translates to:
  /// **'Your {month} reward'**
  String rankReward(String month);

  /// No description provided for @rankEnter.
  ///
  /// In en, this message translates to:
  /// **'Win a card this month to enter the ranking.'**
  String get rankEnter;

  /// No description provided for @lureInfo.
  ///
  /// In en, this message translates to:
  /// **'Attract the species you want.'**
  String get lureInfo;

  /// No description provided for @rankRewardColumn.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get rankRewardColumn;

  /// No description provided for @rankDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'-{days} d'**
  String rankDaysLeft(int days);

  /// No description provided for @rankWorld.
  ///
  /// In en, this message translates to:
  /// **'World ranking'**
  String get rankWorld;

  /// No description provided for @lure.
  ///
  /// In en, this message translates to:
  /// **'Lure'**
  String get lure;

  /// No description provided for @lureSearch.
  ///
  /// In en, this message translates to:
  /// **'Which bird do you call?'**
  String get lureSearch;

  /// No description provided for @lurePlayed.
  ///
  /// In en, this message translates to:
  /// **'You played the {bird}\'s call. Will it come? Open your next card to find out.'**
  String lurePlayed(String bird);

  /// No description provided for @lureNone.
  ///
  /// In en, this message translates to:
  /// **'No lures left today. Back tomorrow!'**
  String get lureNone;

  /// No description provided for @lureOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection: the call can\'t play.'**
  String get lureOffline;

  /// No description provided for @rankAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get rankAllTime;

  /// No description provided for @rankAllTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'All-time ranking'**
  String get rankAllTimeTitle;

  /// No description provided for @rankFinished.
  ///
  /// In en, this message translates to:
  /// **'You finished {rank} in {month}!'**
  String rankFinished(String rank, String month);

  /// No description provided for @craftPlusOnly.
  ///
  /// In en, this message translates to:
  /// **'Combine cards'**
  String get craftPlusOnly;

  /// No description provided for @ornithologist.
  ///
  /// In en, this message translates to:
  /// **'Ornithologist'**
  String get ornithologist;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @crafter.
  ///
  /// In en, this message translates to:
  /// **'Crafter'**
  String get crafter;

  /// No description provided for @explorer.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get explorer;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @podium.
  ///
  /// In en, this message translates to:
  /// **'Podium'**
  String get podium;

  /// No description provided for @goalOrnithologist.
  ///
  /// In en, this message translates to:
  /// **'{count} bird families'**
  String goalOrnithologist(int count);

  /// No description provided for @goalGallery.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every photo of 1 species} other{Every photo of {count} species}}'**
  String goalGallery(int count);

  /// No description provided for @goalCrafter.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card forged} other{{count} cards forged}}'**
  String goalCrafter(int count);

  /// No description provided for @birdCaller.
  ///
  /// In en, this message translates to:
  /// **'Bird Caller'**
  String get birdCaller;

  /// No description provided for @goalBirdCaller.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bird called with the Lure} other{{count} birds called with the Lure}}'**
  String goalBirdCaller(int count);

  /// No description provided for @goalExplorer.
  ///
  /// In en, this message translates to:
  /// **'Cards from {count} zones of the world'**
  String goalExplorer(int count);

  /// No description provided for @goalScore.
  ///
  /// In en, this message translates to:
  /// **'{count} points'**
  String goalScore(int count);

  /// No description provided for @goalPodium.
  ///
  /// In en, this message translates to:
  /// **'Reach the top {top} % of a month\'s world ranking'**
  String goalPodium(String top);

  /// No description provided for @challengeMinRarity.
  ///
  /// In en, this message translates to:
  /// **'Minimum rarity'**
  String get challengeMinRarity;

  /// No description provided for @challengeSend.
  ///
  /// In en, this message translates to:
  /// **'Send challenge'**
  String get challengeSend;

  /// No description provided for @challengeYourBet.
  ///
  /// In en, this message translates to:
  /// **'Your bet'**
  String get challengeYourBet;

  /// No description provided for @challengeTheirBet.
  ///
  /// In en, this message translates to:
  /// **'Their bet'**
  String get challengeTheirBet;

  /// No description provided for @challengeBetRule.
  ///
  /// In en, this message translates to:
  /// **'At least one {rarity} card or better'**
  String challengeBetRule(String rarity);

  /// No description provided for @challengeCancelled.
  ///
  /// In en, this message translates to:
  /// **'Challenge cancelled.'**
  String get challengeCancelled;

  /// No description provided for @duelRound.
  ///
  /// In en, this message translates to:
  /// **'Round {n}/{total}'**
  String duelRound(int n, int total);

  /// No description provided for @duelSuddenDeath.
  ///
  /// In en, this message translates to:
  /// **'Sudden death'**
  String get duelSuddenDeath;

  /// No description provided for @duelWon.
  ///
  /// In en, this message translates to:
  /// **'You won!'**
  String get duelWon;

  /// No description provided for @duelLost.
  ///
  /// In en, this message translates to:
  /// **'You lost'**
  String get duelLost;

  /// No description provided for @duelDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw: bets returned'**
  String get duelDraw;

  /// No description provided for @duelGiveUp.
  ///
  /// In en, this message translates to:
  /// **'Give up (you lose your bet)'**
  String get duelGiveUp;

  /// No description provided for @duelWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}…'**
  String duelWaiting(String name);

  /// No description provided for @duelBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the duel'**
  String get duelBack;

  /// No description provided for @duelist.
  ///
  /// In en, this message translates to:
  /// **'1v1'**
  String get duelist;

  /// No description provided for @goalDuelist.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 duel won} other{{count} duels won}}'**
  String goalDuelist(int count);

  /// No description provided for @cardStealer.
  ///
  /// In en, this message translates to:
  /// **'Card stealer'**
  String get cardStealer;

  /// No description provided for @goalCardStealer.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card won in duels} other{{count} cards won in duels}}'**
  String goalCardStealer(int count);

  /// No description provided for @grandChelem.
  ///
  /// In en, this message translates to:
  /// **'Grand Slam'**
  String get grandChelem;

  /// No description provided for @goalGrandChelem.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 achievement card won} other{{count} achievement cards won}}'**
  String goalGrandChelem(int count);

  /// No description provided for @duelVictory.
  ///
  /// In en, this message translates to:
  /// **'Victory!'**
  String get duelVictory;

  /// No description provided for @duelDefeat.
  ///
  /// In en, this message translates to:
  /// **'Defeat'**
  String get duelDefeat;

  /// No description provided for @duelTie.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get duelTie;

  /// No description provided for @duelCardsWon.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card won} other{{count} cards won}}'**
  String duelCardsWon(int count);

  /// No description provided for @duelBetLost.
  ///
  /// In en, this message translates to:
  /// **'{name} takes your bet'**
  String duelBetLost(String name);

  /// No description provided for @duelYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get duelYou;

  /// No description provided for @duelTooLate.
  ///
  /// In en, this message translates to:
  /// **'Too late'**
  String get duelTooLate;

  /// No description provided for @inviteChallenge.
  ///
  /// In en, this message translates to:
  /// **'{name} challenges you to a duel!'**
  String inviteChallenge(String name);

  /// No description provided for @inviteTrade.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to trade cards with you'**
  String inviteTrade(String name);

  /// No description provided for @inviteView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get inviteView;

  /// No description provided for @inviteLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get inviteLater;

  /// No description provided for @inviteChannel.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get inviteChannel;

  /// No description provided for @rankingTitle.
  ///
  /// In en, this message translates to:
  /// **'Ranking'**
  String get rankingTitle;

  /// No description provided for @whatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNew;

  /// No description provided for @notesCraft.
  ///
  /// In en, this message translates to:
  /// **'Bug fix: card duplication in the forge and series.'**
  String get notesCraft;

  /// No description provided for @notesRanking.
  ///
  /// In en, this message translates to:
  /// **'Updated ranking page: check who got the most species!'**
  String get notesRanking;

  /// No description provided for @notesChallenge.
  ///
  /// In en, this message translates to:
  /// **'Challenge a friend: bet your cards, then 1v1 your friends!'**
  String get notesChallenge;

  /// No description provided for @notesUi.
  ///
  /// In en, this message translates to:
  /// **'Multiple UI improvements.'**
  String get notesUi;

  /// No description provided for @notesAchievements.
  ///
  /// In en, this message translates to:
  /// **'New achievements: Grand Slam (complete all achievements) and Card Stealer (cards won in duels): go challenge your friends!'**
  String get notesAchievements;

  /// No description provided for @notesTry.
  ///
  /// In en, this message translates to:
  /// **'Test it!'**
  String get notesTry;

  /// No description provided for @challengeWith.
  ///
  /// In en, this message translates to:
  /// **'Challenge…'**
  String get challengeWith;

  /// No description provided for @duelSpoils.
  ///
  /// In en, this message translates to:
  /// **'Won from {name}'**
  String duelSpoils(String name);

  /// No description provided for @duelReveal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Reveal the card} other{Reveal the {count} cards}}'**
  String duelReveal(int count);

  /// No description provided for @viewSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get viewSelected;

  /// No description provided for @stackReveal.
  ///
  /// In en, this message translates to:
  /// **'Pull the card to reveal it'**
  String get stackReveal;

  /// No description provided for @stackNext.
  ///
  /// In en, this message translates to:
  /// **'Swipe it away for the next card'**
  String get stackNext;

  /// No description provided for @stackAll.
  ///
  /// In en, this message translates to:
  /// **'Swipe it away to see all your cards'**
  String get stackAll;

  /// No description provided for @wakeAlarms.
  ///
  /// In en, this message translates to:
  /// **'Alarms allowed'**
  String get wakeAlarms;

  /// No description provided for @signInApple.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get signInApple;

  /// No description provided for @accountPitchApple.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep your collection on every phone.'**
  String get accountPitchApple;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @paymentsApple.
  ///
  /// In en, this message translates to:
  /// **'Payments by the App Store.'**
  String get paymentsApple;

  /// No description provided for @tipsPaymentsApple.
  ///
  /// In en, this message translates to:
  /// **'Payments by the App Store. Nothing changes in the game.'**
  String get tipsPaymentsApple;

  /// No description provided for @shareTaglineApple.
  ///
  /// In en, this message translates to:
  /// **'The birders’ alarm · Free on the App Store'**
  String get shareTaglineApple;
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
      <String>['de', 'en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
