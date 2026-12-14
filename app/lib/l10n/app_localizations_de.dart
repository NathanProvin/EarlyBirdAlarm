// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get noAlarms => 'Keine Wecker';

  @override
  String get guessTheBird => 'Welcher Vogel singt?';

  @override
  String get snooze => 'Schlummern';

  @override
  String snoozeMinutes(int minutes) {
    return 'Schlummern: $minutes min';
  }

  @override
  String streak(int count) {
    return 'Serie: $count';
  }

  @override
  String get once => 'Einmal';

  @override
  String get label => 'Bezeichnung';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get done => 'Fertig';

  @override
  String get settings => 'Einstellungen';

  @override
  String get difficulty => 'Schwierigkeit';

  @override
  String get easy => 'Leicht';

  @override
  String get medium => 'Mittel';

  @override
  String get hard => 'Schwer';

  @override
  String get allBirds => 'Alle Vögel';

  @override
  String get language => 'Sprache';

  @override
  String get systemLanguage => 'Telefon';

  @override
  String get region => 'Region';

  @override
  String get alarms => 'Wecker';

  @override
  String get collection => 'Sammlung';

  @override
  String get common => 'Häufig';

  @override
  String get uncommon => 'Ungewöhnlich';

  @override
  String get rare => 'Selten';

  @override
  String get epic => 'Episch';

  @override
  String get legendary => 'Legendär';

  @override
  String get heard => 'Gehört';

  @override
  String get weight => 'Gewicht';

  @override
  String get birdRarity => 'Seltenheit';

  @override
  String get familyLabel => 'Familie';

  @override
  String get habitatLabel => 'Lebensraum';

  @override
  String get dietLabel => 'Nahrung';

  @override
  String habitatName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'forest': 'Wald',
      'woodland': 'Lichter Wald',
      'shrubland': 'Buschland',
      'grassland': 'Grasland',
      'wetland': 'Feuchtgebiet',
      'riverine': 'Flüsse',
      'coastal': 'Küste',
      'marine': 'Meer',
      'desert': 'Wüste',
      'rock': 'Felsen',
      'human_modified': 'Stadt & Feld',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String dietName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'frugivore': 'Früchte',
      'granivore': 'Samen',
      'nectarivore': 'Nektar',
      'herbivore_aquatic': 'Wasserpflanzen',
      'herbivore_terrestrial': 'Pflanzen',
      'invertivore': 'Wirbellose',
      'vertivore': 'Wirbeltiere',
      'aquatic_predator': 'Fische & Wassertiere',
      'scavenger': 'Aas',
      'omnivore': 'Allesfresser',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String get wikipedia => 'Wikipedia';

  @override
  String get expert => 'Experte';

  @override
  String get expertInfo => 'Alle Vögel, alle Laute, keine Auswahl';

  @override
  String get typeTheBird => 'Vogelnamen eintippen';

  @override
  String get wingspan => 'Spannweite';

  @override
  String get length => 'Länge';

  @override
  String get flightDistance => 'Zug';

  @override
  String get share => 'Teilen';

  @override
  String progress(int owned, int total) {
    return '$owned / $total Karten';
  }

  @override
  String get useMyLocation => 'Meinen Standort verwenden';

  @override
  String get searchRegion => 'Land oder Region suchen';

  @override
  String get offline =>
      'Keine Verbindung. Verbinde dich mit dem Internet, um die Vögel deiner Region zu laden.';

  @override
  String get comingSoon => 'Kommt bald';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String nearCell(String lat, String lon) {
    return 'Um $lat $lon';
  }

  @override
  String get locationDenied =>
      'Standort nicht verfügbar. Suche deine Region oder tippe sie auf der Karte an.';

  @override
  String get song => 'Gesang';

  @override
  String get call => 'Ruf';

  @override
  String get alarmCall => 'Warnruf';

  @override
  String get seasonalBirds => 'Vögel der Saison';

  @override
  String get credits => 'Quellen';

  @override
  String get creditsBody =>
      'Logo: Fanny Crepin.\n\nVorkommen und Jahreszeiten der Vögel: Beobachtungsdaten von GBIF.org.\n\nNamen und Fotos: Wikidata und Wikimedia Commons (CC0, gemeinfrei, CC BY, CC BY-SA); Urheber und Lizenz jedes Fotos stehen auf seiner Karte (ⓘ).\n\nGesänge und Rufe: Aufnahmen von xeno-canto.org und iNaturalist (CC0, CC BY, CC BY-SA); Urheber und Lizenz stehen auf der Karte (ⓘ). Hahn des Notfallweckers: Kalvin Chan, iNaturalist (CC0).\n\nKartenwerte: AVONET (Tobias et al. 2022, Ecology Letters, CC BY 4.0), Wikipedia und Wikidata.';

  @override
  String get tryNextTime => 'Beim nächsten Mal klappt\'s!';

  @override
  String speciesCollected(String ordinal) {
    return '$ordinal Art gesammelt!';
  }

  @override
  String get streakLost => 'Serie verloren';

  @override
  String get viewSpecies => 'Arten';

  @override
  String get viewDuplicates => 'Doppelte';

  @override
  String get viewAll => 'Gesammelt';

  @override
  String get viewRegion => 'Region';

  @override
  String get allRarities => 'Alle Seltenheiten';

  @override
  String get theme => 'Design';

  @override
  String get resident => 'Standvogel';

  @override
  String get themeBlackbird => 'Amsel';

  @override
  String get themeSerin => 'Girlitz';

  @override
  String get themeBlueTit => 'Blaumeise';

  @override
  String get themeGull => 'Möwe';

  @override
  String get play => 'Anhören';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get easyInfo => 'Häufige Vögel, nur Gesang';

  @override
  String get mediumInfo => 'Weniger häufige Vögel, Gesang und Rufe';

  @override
  String get hardInfo => 'Alle Vögel, alle Laute';

  @override
  String get seasonalInfo => 'Nur Vögel, die diesen Monat da sind';

  @override
  String get allBirdsInfo => 'Alle Vögel der Region';

  @override
  String get creditsSubtitle => 'Quellen, Lizenzen und Datenschutz';

  @override
  String get twitch => 'Training';

  @override
  String get twitchZone => 'Training';

  @override
  String get openBooster => 'Booster öffnen';

  @override
  String get listenAgain => 'Nochmal hören';

  @override
  String get series => 'Serien';

  @override
  String get legendaryHunter => 'Legendenjäger';

  @override
  String get fullSet => 'Komplettset';

  @override
  String get collector => 'Sammler';

  @override
  String get localExpert => 'Lokale Expertin';

  @override
  String get rareFinds => 'Seltene Funde';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String ringsInDays(int days, int hours) {
    return 'Klingelt in $days T $hours h';
  }

  @override
  String ringsInHours(int hours, String minutes) {
    return 'Klingelt in $hours h $minutes';
  }

  @override
  String ringsInMinutes(int minutes) {
    return 'Klingelt in $minutes min';
  }

  @override
  String get trade => 'Tauschen';

  @override
  String get viewMenu => 'Ansicht wählen';

  @override
  String get rarityMenu => 'Seltenheit';

  @override
  String get lookingForBirder => 'Suche nach Vogelbeobachtern in der Nähe…';

  @override
  String get lookingHint =>
      'Bitte die andere Person, auch Tauschen zu öffnen, Telefone nah beieinander.';

  @override
  String get checkCode => 'Seht ihr beide diese zwei Vögel?';

  @override
  String get itMatches => 'Stimmt';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get youGive => 'Geben';

  @override
  String get youGet => 'Erhalten';

  @override
  String get nothingYet => 'Leer';

  @override
  String get addCards => 'Hinzufügen';

  @override
  String get validate => 'Zustimmen';

  @override
  String get youValidated => 'Zugestimmt';

  @override
  String get theyValidated => 'Zustimmung erhalten';

  @override
  String get waitingForThem => 'Warte auf Zustimmung';

  @override
  String get tradeDone => 'Tausch abgeschlossen!';

  @override
  String get tradeCancelled => 'Tausch abgebrochen.';

  @override
  String get updateToTrade =>
      'Aktualisiere die App, um mit dieser Person zu tauschen.';

  @override
  String get tradeInvalid => 'Ungültige Karten. Tausch abgebrochen.';

  @override
  String get openSettings => 'Einstellungen';

  @override
  String tradedOn(String date) {
    return 'Getauscht am $date';
  }

  @override
  String get globetrotter => 'Globetrotter';

  @override
  String get fullHouse => 'Volles Haus';

  @override
  String get perfectSpecimen => 'Perfektes Exemplar';

  @override
  String goalLegendaryHunter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count legendäre Karten',
      one: '1 legendäre Karte',
    );
    return '$_temp0';
  }

  @override
  String goalFullSet(int count) {
    return 'Karten in $count Seltenheiten (die 6.: Shiny)';
  }

  @override
  String goalCollector(int count) {
    return '$count Karten';
  }

  @override
  String goalLocalExpert(int count) {
    return '$count Arten deiner Region';
  }

  @override
  String goalRareFinds(int count) {
    return '$count Karten Selten oder besser';
  }

  @override
  String goalGlobetrotter(int count) {
    return 'Karten aus $count Regionen';
  }

  @override
  String goalFullHouse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Serien komplett',
      one: '1 Serie komplett',
    );
    return '$_temp0';
  }

  @override
  String goalPerfectSpecimen(int count) {
    return 'Eine Karte mit $count % Qualität oder mehr';
  }

  @override
  String get seriesComplete => 'Serie abgeschlossen!';

  @override
  String get achievementUnlocked => 'Erfolg freigeschaltet!';

  @override
  String rewardRarity(String rarity) {
    return 'Belohnung: $rarity';
  }

  @override
  String get tapToCollect => 'Tippen zum Abholen';

  @override
  String get searchCollection => 'Sammlung durchsuchen';

  @override
  String get noSpeciesFound => 'Keine Art gefunden';

  @override
  String get introWelcome =>
      'Jeden Morgen ein neuer Vogel: errate ihn, gewinne seine Karte, lerne seinen Gesang.';

  @override
  String get introRegionTitle => 'Region wählen';

  @override
  String get introRegion => 'Wähle deine Region, um heimische Vögel zu hören.';

  @override
  String get introGameTitle => 'Spielweise';

  @override
  String get introLater => 'Schwerer heißt bessere Belohnungen.';

  @override
  String get introCollectionTitle => 'Karten sammeln';

  @override
  String get introTwitch => 'Training: alle 15 Min. ein Gratis-Booster';

  @override
  String get introSeries => 'Serien und Erfolge: garantierte seltene Karten';

  @override
  String get introTrade => 'Tauschen: persönlich oder aus der Ferne';

  @override
  String get introExamineTitle => 'Karten betrachten';

  @override
  String get introExamine => 'Halte die Karte gedrückt, um sie zu untersuchen!';

  @override
  String get next => 'Weiter';

  @override
  String get skip => 'Überspringen';

  @override
  String get introAgain => 'Einführung erneut ansehen';

  @override
  String get introRarityTitle => 'Seltenheit und Werte';

  @override
  String get introRarity =>
      'Fünf Seltenheiten und echte Artdaten: ziel auf 100 %!';

  @override
  String get start => 'Starten';

  @override
  String get support => 'Early Bird unterstützen';

  @override
  String get tipsTile => 'Spendier mir einen Kaffee';

  @override
  String get tipsNote =>
      'Early Bird ist ohne Werbung, ohne Tracker und wird von einem Solo-Entwickler gepflegt. Wenn dir die App nützt, bedank dich mit einem Kaffee!';

  @override
  String get tipEspresso => 'Espresso';

  @override
  String get tipCappuccino => 'Cappuccino';

  @override
  String get tipBreakfast => 'Frühstück';

  @override
  String get tipBinoculars => 'Stabilisiertes Fernglas';

  @override
  String get tipsPayments =>
      'Bezahlung über Google Play. Im Spiel ändert sich nichts.';

  @override
  String get thankYou => 'Danke!';

  @override
  String get thankYouBody =>
      'Jeder Kaffee hilft einem Solo-Entwickler, Early Bird ohne Werbung und Tracker zu halten und dir neue Vögel und Regionen zu bringen. Danke, dass du dabei bist!';

  @override
  String get thankYouPlus =>
      'Early Bird Plus ist aktiv: jede Minute ein Booster, das Radar, die Schmiede und der Lockruf. Danke, dass du Early Bird werbefrei hältst und wachsen lässt!';

  @override
  String get purchasesUnavailable =>
      'Käufe sind auf diesem Telefon nicht verfügbar.';

  @override
  String get twitchPlus => 'Early Bird Plus';

  @override
  String get twitchPlusPitch =>
      'Schnellere Booster, Radar, Schmiede und Lockruf. 1 Monat, 6 Monate oder für immer: nichts verlängert sich.';

  @override
  String get plusMonth => '1 Monat';

  @override
  String get plusSixMonths => '6 Monate';

  @override
  String get plusPigeon => 'Taube';

  @override
  String get plusDuck => 'Ente';

  @override
  String get plusEagle => 'Adler';

  @override
  String get plusLife => 'Für immer';

  @override
  String get paymentsGoogle => 'Bezahlung über Google Play.';

  @override
  String shareTitle(String rarity) {
    return 'Karte „$rarity“!';
  }

  @override
  String get shareTagline =>
      'Der Wecker für Vogelfreunde · Gratis bei Google Play';

  @override
  String shareText(String bird, String rarity, String link) {
    return 'Ich hab den Gesang erkannt: $bird! Karte „$rarity“ gewonnen. $link';
  }

  @override
  String get shareCopied =>
      'Link kopiert: füge ihn in deine Nachricht ein, falls die App ihn weglässt';

  @override
  String get gyro => 'Gyro';

  @override
  String get gyroHint => 'Karten neigen sich, wenn du das Handy bewegst';

  @override
  String backupMinutes(int minutes) {
    return 'Notfallwecker nach $minutes Min.';
  }

  @override
  String get backupOff => 'Kein Notfallwecker';

  @override
  String get wakeNotifications => 'Benachrichtigungen';

  @override
  String get wakeFullScreen => 'Quiz auf dem Sperrbildschirm';

  @override
  String get wakeBattery => 'Akku: nicht eingeschränkt';

  @override
  String get wakeFix => 'Beheben';

  @override
  String get wakeMissing =>
      'Ohne das kann ein Alarm klingeln, ohne das Quiz zu zeigen.';

  @override
  String get wakeOk => 'OK';

  @override
  String get wakeNotOk => 'Fehlt';

  @override
  String get alarmPermissions => 'Weck-Berechtigungen';

  @override
  String get addAlarm => 'Wecker hinzufügen';

  @override
  String get supportNudge =>
      'Gefällt dir Early Bird? Spendier mir einen Kaffee';

  @override
  String get viewWorld => 'Welt';

  @override
  String get sortMenu => 'Sortieren';

  @override
  String get sortNumber => 'Nummer';

  @override
  String get sortRarity => 'Seltenheit';

  @override
  String get sortName => 'Name';

  @override
  String get sortNewest => 'Neueste';

  @override
  String get sortQuality => 'Qualität %';

  @override
  String get coveredArea => 'Rot: abgedeckter Bereich';

  @override
  String get confirmRegion => 'Bestätigen';

  @override
  String get notCovered => 'Noch nicht abgedeckt';

  @override
  String get supportShort => 'Kostenlos, ohne Werbung, ohne Tracker';

  @override
  String get account => 'Konto';

  @override
  String get accountPitch =>
      'Melde dich mit Google an, um deine Sammlung auf jedem Handy zu behalten.';

  @override
  String get signInGoogle => 'Mit Google anmelden';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get switchAccount => 'Konto wechseln';

  @override
  String get switchAccountBody =>
      'Deine Sammlung wird in diesem Konto gesichert und dann von diesem Telefon entfernt. Melde dich bei einem anderen Konto an, um dessen Sammlung zu laden; melde dich hier wieder an, um deine zurückzubekommen. Verbindung nötig.';

  @override
  String theirCollection(String name) {
    return 'Sammlung von $name';
  }

  @override
  String get deleteAccountBody =>
      'Dein Konto und seine Online-Sicherung werden gelöscht. Deine Karten bleiben auf diesem Handy.';

  @override
  String get accountDeleted => 'Konto gelöscht';

  @override
  String get accountError =>
      'Etwas ist schiefgelaufen. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get orEmail => 'oder mit E-Mail';

  @override
  String get email => 'E-Mail';

  @override
  String get password => 'Passwort';

  @override
  String get signIn => 'Anmelden';

  @override
  String get createAccount => 'Konto erstellen';

  @override
  String get forgotPassword => 'Passwort vergessen?';

  @override
  String get resetSent => 'Link gesendet, schau in dein Postfach.';

  @override
  String get wrongPassword => 'E-Mail oder Passwort falsch.';

  @override
  String get emailInUse => 'Diese E-Mail hat schon ein Konto: melde dich an.';

  @override
  String get weakPassword => 'Passwort: mindestens 6 Zeichen.';

  @override
  String get invalidEmail => 'Prüfe die E-Mail-Adresse.';

  @override
  String get introAccountTitle => 'Behalte deine Sammlung';

  @override
  String get introSocialTitle => 'Spiel mit Freunden';

  @override
  String get introProfile => 'Profil: dein @Name, Avatar und beste Karten';

  @override
  String get introFriends =>
      'Freunde: lade sie ein, sie bekommen eine Willkommenskarte';

  @override
  String get introRankings =>
      'Ranglisten: die Top 10 des Monats gewinnen eine Karte';

  @override
  String get introAccount => 'Sichert deine Karten, Freunde und deinen Rang.';

  @override
  String get introPlusBoosters => 'Jede Minute ein Booster';

  @override
  String get introPlusRadar => 'Radar: wo deine fehlenden Vögel leben';

  @override
  String get introPlusForge => 'Schmiede: verschmelze Doppelte';

  @override
  String get introPlusLure => 'Lockruf: rufe den Vogel deiner Wahl';

  @override
  String get introPlusOnce => '1 Monat, 6 Monate oder für immer. Kein Abo.';

  @override
  String get introPlusOwned => 'Danke! Alles ist freigeschaltet.';

  @override
  String get introPlusSee => 'Plus ansehen';

  @override
  String get shiny => 'Shiny';

  @override
  String get leucistic => 'Leuzistisch';

  @override
  String get melanistic => 'Melanistisch';

  @override
  String get inviteFriends => 'Freunde einladen';

  @override
  String inviteText(String link) {
    return 'Ich wache mit Vogelgesang auf und sammle ihre Karten in Early Bird 🐦 Erkennst du sie? Kostenlos: $link';
  }

  @override
  String friendsJoined(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Freunde sind dabei',
      one: '1 Freund ist dabei',
      zero: 'Noch keine Freunde dabei',
    );
    return '$_temp0';
  }

  @override
  String get enterCode => 'Code eingeben';

  @override
  String get redeem => 'Einlösen';

  @override
  String get codeUnknown => 'Diesen Code gibt es nicht.';

  @override
  String get codeExpired => 'Dieser Code ist abgelaufen.';

  @override
  String get codeUsed => 'Du hast diesen Code schon benutzt.';

  @override
  String get codeDone => 'Code eingelöst!';

  @override
  String get codeGift => 'Ein Geschenk für dich!';

  @override
  String get welcomeGift => 'Willkommen! Ein Geschenk von deinem Freund';

  @override
  String get achievements => 'Erfolge';

  @override
  String get twitcher => 'Twitcher';

  @override
  String get duplicates => 'Doppelte';

  @override
  String get epicFinds => 'Raritäten';

  @override
  String get sharpEar => 'Feines Gehör';

  @override
  String get wakeUpStreak => 'Weckserie';

  @override
  String get dailyBirder => 'Täglich unterwegs';

  @override
  String get fidelity => 'Treue';

  @override
  String get trader => 'Händler';

  @override
  String get influencer => 'Influencer';

  @override
  String goalTwitcher(int count) {
    return '$count Arten insgesamt';
  }

  @override
  String goalDuplicates(int count) {
    return '$count Exemplare einer Art';
  }

  @override
  String goalEpicFinds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Karten Episch oder besser',
      one: '1 Karte Episch oder besser',
    );
    return '$_temp0';
  }

  @override
  String goalSharpEar(int count) {
    return '$count richtige Antworten in Folge';
  }

  @override
  String goalWakeUpStreak(int count) {
    return 'Eine Weckserie von $count Tagen';
  }

  @override
  String goalDailyBirder(int count) {
    return 'Karten an $count verschiedenen Tagen';
  }

  @override
  String goalFidelity(int count) {
    return 'Karten in $count verschiedenen Monaten';
  }

  @override
  String goalTrader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Karten getauscht',
      one: '1 Karte getauscht',
    );
    return '$_temp0';
  }

  @override
  String goalInfluencer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Freunde über deinen Link',
      one: '1 Freund über deinen Link',
    );
    return '$_temp0';
  }

  @override
  String get songOffline =>
      'Keine Verbindung: Dieser Gesang ist nicht auf dem Handy';

  @override
  String get hallOfFame => 'Ruhmeshalle';

  @override
  String get friends => 'Freunde';

  @override
  String get chooseCard => 'Karte wählen';

  @override
  String get frameAvatar => 'Bild zuschneiden';

  @override
  String get changeAvatar => 'Bild ändern';

  @override
  String get signInToKeep => 'Melde dich an, um deine Sammlung zu behalten';

  @override
  String get renameTitle => 'Dein @Name';

  @override
  String get nameRules =>
      '3 bis 20 Buchstaben, Ziffern oder _, einmal pro Woche. Bleib respektvoll: beleidigende Namen werden entfernt.';

  @override
  String get nameLength => '3 bis 20 Zeichen.';

  @override
  String get nameCharacters => 'Nur Buchstaben, Ziffern und _.';

  @override
  String get nameBanned => 'Dieser Name ist nicht erlaubt.';

  @override
  String get nameTaken => 'Dieser Name ist vergeben.';

  @override
  String renameTooSoon(String date) {
    return 'Nächste Änderung am $date möglich.';
  }

  @override
  String get addFriend => 'Freund hinzufügen';

  @override
  String get friendNameHint => 'sein Name';

  @override
  String get sendRequest => 'Senden';

  @override
  String get requestSent => 'Anfrage gesendet!';

  @override
  String get friendNotFound => 'Kein Spieler mit diesem Namen.';

  @override
  String get friendSelf => 'Das bist du!';

  @override
  String get friendAlready => 'Schon dein Freund.';

  @override
  String get accept => 'Annehmen';

  @override
  String get decline => 'Ablehnen';

  @override
  String get noFriendsYet =>
      'Noch keine Freunde: füge einen mit seinem @Namen hinzu.';

  @override
  String get removeFriend => 'Aus Freunden entfernen';

  @override
  String get blockPlayer => 'Blockieren';

  @override
  String get reportPlayer => 'Melden';

  @override
  String get challenge => 'Herausfordern';

  @override
  String get bonusCodes => 'Bonuscodes';

  @override
  String get statCards => 'Karten';

  @override
  String get statSpecies => 'Arten';

  @override
  String get statRegions => 'Regionen';

  @override
  String seeAllFriends(int count) {
    return 'Alle anzeigen ($count)';
  }

  @override
  String get tradeWith => 'Tauschen mit…';

  @override
  String get tradeOpen => 'Läuft';

  @override
  String get tradeBothOffer => 'Mindestens 1 Karte pro Person';

  @override
  String get cancelTrade => 'Abbrechen';

  @override
  String get missingSpecies => 'Fehlende Arten';

  @override
  String cellCollected(int have, int total, int missing) {
    return '$have / $total gesammelt · $missing fehlen';
  }

  @override
  String get reminders => 'Erinnerungen';

  @override
  String get remindersInfo =>
      'Ein kleiner Hinweis nach ein paar Tagen Pause, höchstens zweimal, und einer vor dem Ende der Monatsrangliste.';

  @override
  String get sharePhotos => 'Teile deine Fotos';

  @override
  String get sharePhotosInfo => 'oder schick dem Entwickler Feedback';

  @override
  String get sharePhotosSubject => 'Early Bird: Fotos und Feedback';

  @override
  String get sharePhotosBody =>
      'Vogel:\nOrt:\nDatum:\n\nIch habe die angehängten Fotos selbst aufgenommen und erlaube Early Bird, sie in der App unter der Lizenz CC BY 4.0 zu verwenden, mit der Nennung:\n\nFeedback:\n';

  @override
  String get reminderTradeTitle => 'Ein Freund wartet auf dich';

  @override
  String get reminderTradeBody =>
      'Dein Kartentausch ist noch offen. Schau vorbei, bevor er abläuft!';

  @override
  String get reminderSeriesTitle => 'Fast komplett!';

  @override
  String reminderSeriesBody(int missing, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: 'Nur noch $missing Vögel, dann ist $name komplett.',
      one: 'Nur noch 1 Vogel, dann ist $name komplett.',
    );
    return '$_temp0';
  }

  @override
  String get reminderMonthTitle => 'Neuer Monat, neue Vögel';

  @override
  String get reminderMonthBody =>
      'Die Jahreszeit wechselt: Neue Vögel singen in deiner Gegend. Wer ist angekommen?';

  @override
  String get reminderPileTitle => 'Deine Booster sind bereit';

  @override
  String reminderPileBody(int count) {
    return '$count Booster warten auf dich. Welche Vögel wirst du finden?';
  }

  @override
  String get reminderRankingTitle => 'Nur noch 2 Tage Rangliste';

  @override
  String get reminderRankingBody =>
      'Die Weltrangliste des Monats endet bald: Jede gewonnene Karte zählt noch. Klettere ein paar Plätze für eine bessere Belohnung!';

  @override
  String get reminderMissingTitle => 'Vögel zu entdecken';

  @override
  String reminderMissingBody(int count, String region) {
    return '$count Arten aus $region fehlen noch in deiner Sammlung.';
  }

  @override
  String get craftTitle => 'Schmiede';

  @override
  String get craftPitch => 'Karten verschmelzen, aufsteigen.';

  @override
  String get craftAction => 'Schmieden';

  @override
  String get craftRecipes => 'Rezepte';

  @override
  String get craftLocked => 'Eine gewählte Karte steckt in einem Tausch.';

  @override
  String get craftBooster => '+2 Booster';

  @override
  String get statPoints => 'Punkte';

  @override
  String rankTitle(String month) {
    return 'Rangliste $month';
  }

  @override
  String rankEnds(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Endet in $days Tagen',
      one: 'Letzter Tag',
    );
    return '$_temp0';
  }

  @override
  String rankReward(String month) {
    return 'Deine Belohnung für $month';
  }

  @override
  String get rankEnter =>
      'Gewinne diesen Monat eine Karte, um in die Rangliste zu kommen.';

  @override
  String get lureInfo => 'Locke die Art an, die du willst.';

  @override
  String get rankRewardColumn => 'Belohnung';

  @override
  String rankDaysLeft(int days) {
    return '-$days T';
  }

  @override
  String get rankWorld => 'Weltrangliste';

  @override
  String get lure => 'Lockruf';

  @override
  String get lureSearch => 'Welchen Vogel rufst du?';

  @override
  String lurePlayed(String bird) {
    return 'Lockruf: $bird. Kommt er? Öffne deine nächste Karte, um es zu sehen.';
  }

  @override
  String get lureNone => 'Heute keine Lockrufe mehr. Bis morgen!';

  @override
  String get lureOffline =>
      'Keine Verbindung: Der Ruf kann nicht abgespielt werden.';

  @override
  String get rankAllTime => 'Allzeit';

  @override
  String get rankAllTimeTitle => 'Allzeit-Rangliste';

  @override
  String rankFinished(String rank, String month) {
    return 'Du bist im $month auf Platz $rank gelandet!';
  }

  @override
  String get craftPlusOnly => 'Karten kombinieren';

  @override
  String get ornithologist => 'Ornithologe';

  @override
  String get gallery => 'Galerist';

  @override
  String get crafter => 'Schmied';

  @override
  String get explorer => 'Entdecker';

  @override
  String get score => 'Punktestand';

  @override
  String get podium => 'Podium';

  @override
  String goalOrnithologist(int count) {
    return '$count Vogelfamilien';
  }

  @override
  String goalGallery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle Fotos von $count Arten',
      one: 'Alle Fotos von 1 Art',
    );
    return '$_temp0';
  }

  @override
  String goalCrafter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count geschmiedete Karten',
      one: '1 geschmiedete Karte',
    );
    return '$_temp0';
  }

  @override
  String get birdCaller => 'Vogelrufer';

  @override
  String goalBirdCaller(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vögel mit dem Lockruf gerufen',
      one: '1 Vogel mit dem Lockruf gerufen',
    );
    return '$_temp0';
  }

  @override
  String goalExplorer(int count) {
    return 'Karten aus $count Weltgegenden';
  }

  @override
  String goalScore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString Punkte';
  }

  @override
  String goalPodium(String top) {
    return 'Die besten $top % der monatlichen Weltrangliste erreichen';
  }

  @override
  String get challengeMinRarity => 'Mindestseltenheit';

  @override
  String get challengeSend => 'Herausforderung senden';

  @override
  String get challengeYourBet => 'Dein Einsatz';

  @override
  String get challengeTheirBet => 'Einsatz des Gegenübers';

  @override
  String challengeBetRule(String rarity) {
    return 'Mindestens eine Karte $rarity oder besser';
  }

  @override
  String get challengeCancelled => 'Herausforderung abgebrochen.';

  @override
  String duelRound(int n, int total) {
    return 'Runde $n/$total';
  }

  @override
  String get duelSuddenDeath => 'Sudden Death';

  @override
  String get duelWon => 'Du hast gewonnen!';

  @override
  String get duelLost => 'Du hast verloren';

  @override
  String get duelDraw => 'Unentschieden: Einsätze zurück';

  @override
  String get duelGiveUp => 'Aufgeben (dein Einsatz ist verloren)';

  @override
  String duelWaiting(String name) {
    return 'Warten auf $name…';
  }

  @override
  String get duelBack => 'Zurück zum Duell';

  @override
  String get duelist => '1v1';

  @override
  String goalDuelist(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Duelle gewonnen',
      one: '1 Duell gewonnen',
    );
    return '$_temp0';
  }

  @override
  String get cardStealer => 'Kartendieb';

  @override
  String goalCardStealer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Karten in Duellen gewonnen',
      one: '1 Karte in Duellen gewonnen',
    );
    return '$_temp0';
  }

  @override
  String get grandChelem => 'Grand Slam';

  @override
  String goalGrandChelem(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Karten durch Erfolge gewonnen',
      one: '1 Karte durch Erfolge gewonnen',
    );
    return '$_temp0';
  }

  @override
  String get duelVictory => 'Sieg!';

  @override
  String get duelDefeat => 'Niederlage';

  @override
  String get duelTie => 'Unentschieden';

  @override
  String duelCardsWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Karten gewonnen',
      one: '1 Karte gewonnen',
    );
    return '$_temp0';
  }

  @override
  String duelBetLost(String name) {
    return '$name gewinnt deinen Einsatz';
  }

  @override
  String get duelYou => 'Du';

  @override
  String get duelTooLate => 'Zu spät';

  @override
  String inviteChallenge(String name) {
    return '$name fordert dich zum Duell heraus!';
  }

  @override
  String inviteTrade(String name) {
    return '$name möchte Karten mit dir tauschen';
  }

  @override
  String get inviteView => 'Ansehen';

  @override
  String get inviteLater => 'Später';

  @override
  String get inviteChannel => 'Freunde';

  @override
  String get rankingTitle => 'Rangliste';

  @override
  String get whatsNew => 'Neuigkeiten';

  @override
  String get notesCraft =>
      'Fehlerbehebung: Kartenverdopplung in der Schmiede und bei Serien.';

  @override
  String get notesRanking => 'Neue Rangliste: Wer hat die meisten Arten?';

  @override
  String get notesChallenge =>
      'Fordere Freunde heraus: setze deine Karten und tritt 1v1 an!';

  @override
  String get notesUi => 'Zahlreiche Verbesserungen der Oberfläche.';

  @override
  String get notesAchievements =>
      'Neue Erfolge: Grand Slam (alle Erfolge abschließen) und Kartendieb (in Duellen gewonnene Karten): fordere deine Freunde heraus!';

  @override
  String get notesTry => 'Ausprobieren!';

  @override
  String get challengeWith => 'Herausfordern…';

  @override
  String duelSpoils(String name) {
    return 'Gewonnen gegen $name';
  }

  @override
  String duelReveal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Karten aufdecken',
      one: 'Karte aufdecken',
    );
    return '$_temp0';
  }

  @override
  String get viewSelected => 'Gewählt';

  @override
  String get stackReveal => 'Zieh die Karte, um sie aufzudecken';

  @override
  String get stackNext => 'Wisch sie weg für die nächste Karte';

  @override
  String get stackAll => 'Wisch sie weg, um alle Karten zu sehen';

  @override
  String get wakeAlarms => 'Wecker erlaubt';

  @override
  String get signInApple => 'Mit Apple anmelden';

  @override
  String get accountPitchApple =>
      'Melde dich an, um deine Sammlung auf jedem Handy zu behalten.';

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String get paymentsApple => 'Bezahlung über den App Store.';

  @override
  String get tipsPaymentsApple =>
      'Bezahlung über den App Store. Im Spiel ändert sich nichts.';

  @override
  String get shareTaglineApple =>
      'Der Wecker für Vogelfreunde · Gratis im App Store';
}
