// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get noAlarms => 'No alarms';

  @override
  String get guessTheBird => 'Guess the bird!';

  @override
  String get snooze => 'Snooze';

  @override
  String snoozeMinutes(int minutes) {
    return 'Snooze $minutes min';
  }

  @override
  String streak(int count) {
    return 'Streak: $count';
  }

  @override
  String get once => 'Once';

  @override
  String get label => 'Label';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get done => 'Done';

  @override
  String get settings => 'Settings';

  @override
  String get difficulty => 'Difficulty';

  @override
  String get easy => 'Easy';

  @override
  String get medium => 'Medium';

  @override
  String get hard => 'Hard';

  @override
  String get allBirds => 'All birds';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'Phone';

  @override
  String get region => 'Region';

  @override
  String get alarms => 'Alarms';

  @override
  String get collection => 'Collection';

  @override
  String get common => 'Common';

  @override
  String get uncommon => 'Uncommon';

  @override
  String get rare => 'Rare';

  @override
  String get epic => 'Epic';

  @override
  String get legendary => 'Legendary';

  @override
  String get heard => 'Heard';

  @override
  String get weight => 'Weight';

  @override
  String get birdRarity => 'Bird rarity';

  @override
  String get familyLabel => 'Family';

  @override
  String get habitatLabel => 'Habitat';

  @override
  String get dietLabel => 'Diet';

  @override
  String habitatName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'forest': 'Forest',
      'woodland': 'Woodland',
      'shrubland': 'Shrubland',
      'grassland': 'Grassland',
      'wetland': 'Wetland',
      'riverine': 'Rivers',
      'coastal': 'Coast',
      'marine': 'Sea',
      'desert': 'Desert',
      'rock': 'Rocks',
      'human_modified': 'Towns & farmland',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String dietName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'frugivore': 'Fruit',
      'granivore': 'Seeds',
      'nectarivore': 'Nectar',
      'herbivore_aquatic': 'Water plants',
      'herbivore_terrestrial': 'Plants',
      'invertivore': 'Invertebrates',
      'vertivore': 'Vertebrates',
      'aquatic_predator': 'Fish & water prey',
      'scavenger': 'Carrion',
      'omnivore': 'Omnivore',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String get wikipedia => 'Wikipedia';

  @override
  String get expert => 'Expert';

  @override
  String get expertInfo => 'All birds, all vocalizations, no choices';

  @override
  String get typeTheBird => 'Type the bird\'s name';

  @override
  String get wingspan => 'Wingspan';

  @override
  String get length => 'Length';

  @override
  String get flightDistance => 'Flight';

  @override
  String get share => 'Share';

  @override
  String progress(int owned, int total) {
    return '$owned / $total cards';
  }

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get searchRegion => 'Search a country or region';

  @override
  String get offline =>
      'No connection. Connect to the internet to download your region\'s birds.';

  @override
  String get comingSoon => 'To be added';

  @override
  String get retry => 'Retry';

  @override
  String nearCell(String lat, String lon) {
    return 'Around $lat $lon';
  }

  @override
  String get locationDenied =>
      'Location not available. Search your region or tap it on the map.';

  @override
  String get song => 'song';

  @override
  String get call => 'call';

  @override
  String get alarmCall => 'alarm call';

  @override
  String get seasonalBirds => 'Seasonal birds';

  @override
  String get credits => 'Credits';

  @override
  String get creditsBody =>
      'Logo: Fanny Crepin.\n\nBird presence and seasons: GBIF.org occurrence data.\n\nNames and photos: Wikidata and Wikimedia Commons (CC0, public domain, CC BY, CC BY-SA); each photo\'s author and license are on its card (ⓘ).\n\nSongs and calls: xeno-canto.org and iNaturalist recordings (CC0, CC BY, CC BY-SA); each recordist and license are on the card (ⓘ). Backup alarm rooster: Kalvin Chan, iNaturalist (CC0).\n\nCard stats: AVONET (Tobias et al. 2022, Ecology Letters, CC BY 4.0), Wikipedia and Wikidata.';

  @override
  String get tryNextTime => 'Try next time!';

  @override
  String speciesCollected(String ordinal) {
    return '$ordinal species collected!';
  }

  @override
  String get streakLost => 'Streak lost';

  @override
  String get viewSpecies => 'Species';

  @override
  String get viewDuplicates => 'Duplicates';

  @override
  String get viewAll => 'Collected';

  @override
  String get viewRegion => 'Region';

  @override
  String get allRarities => 'All rarities';

  @override
  String get theme => 'Theme';

  @override
  String get resident => 'Resident';

  @override
  String get themeBlackbird => 'Blackbird';

  @override
  String get themeSerin => 'Serin';

  @override
  String get themeBlueTit => 'Blue Tit';

  @override
  String get themeGull => 'Gull';

  @override
  String get play => 'Play';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get easyInfo => 'Common birds, songs only';

  @override
  String get mediumInfo => 'Less common birds, songs & calls';

  @override
  String get hardInfo => 'All birds, all vocalizations';

  @override
  String get seasonalInfo => 'Only birds present this month';

  @override
  String get allBirdsInfo => 'All birds in the region';

  @override
  String get creditsSubtitle => 'Sources, licenses and privacy';

  @override
  String get twitch => 'Training';

  @override
  String get twitchZone => 'Training';

  @override
  String get openBooster => 'Open a booster';

  @override
  String get listenAgain => 'Listen again';

  @override
  String get series => 'Series';

  @override
  String get legendaryHunter => 'Legendary hunter';

  @override
  String get fullSet => 'Full set';

  @override
  String get collector => 'Collector';

  @override
  String get localExpert => 'Local expert';

  @override
  String get rareFinds => 'Rare finds';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String ringsInDays(int days, int hours) {
    return 'Rings in $days d $hours h';
  }

  @override
  String ringsInHours(int hours, String minutes) {
    return 'Rings in $hours h $minutes';
  }

  @override
  String ringsInMinutes(int minutes) {
    return 'Rings in $minutes min';
  }

  @override
  String get trade => 'Trade';

  @override
  String get viewMenu => 'Choose the view';

  @override
  String get rarityMenu => 'Rarity';

  @override
  String get lookingForBirder => 'Looking for a birder nearby…';

  @override
  String get lookingHint =>
      'Ask them to open Trade too, phones close together.';

  @override
  String get checkCode => 'Do you both see these two birds?';

  @override
  String get itMatches => 'It matches';

  @override
  String get cancel => 'Cancel';

  @override
  String get youGive => 'Give';

  @override
  String get youGet => 'Receive';

  @override
  String get nothingYet => 'Empty';

  @override
  String get addCards => 'Add';

  @override
  String get validate => 'Agree';

  @override
  String get youValidated => 'Agreed';

  @override
  String get theyValidated => 'They agreed';

  @override
  String get waitingForThem => 'Waiting validation';

  @override
  String get tradeDone => 'Trade done!';

  @override
  String get tradeCancelled => 'Trade cancelled.';

  @override
  String get updateToTrade => 'Update the app to trade with this birder.';

  @override
  String get tradeInvalid => 'Invalid cards. Trade cancelled.';

  @override
  String get openSettings => 'Settings';

  @override
  String tradedOn(String date) {
    return 'Traded on $date';
  }

  @override
  String get globetrotter => 'Globetrotter';

  @override
  String get fullHouse => 'Full house';

  @override
  String get perfectSpecimen => 'Perfect specimen';

  @override
  String goalLegendaryHunter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Legendary cards',
      one: '1 Legendary card',
    );
    return '$_temp0';
  }

  @override
  String goalFullSet(int count) {
    return 'Cards of $count rarities (the 6th: Shiny)';
  }

  @override
  String goalCollector(int count) {
    return '$count cards';
  }

  @override
  String goalLocalExpert(int count) {
    return '$count species of your region';
  }

  @override
  String goalRareFinds(int count) {
    return '$count cards Rare or better';
  }

  @override
  String goalGlobetrotter(int count) {
    return 'Cards from $count regions';
  }

  @override
  String goalFullHouse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series completed',
      one: '1 series completed',
    );
    return '$_temp0';
  }

  @override
  String goalPerfectSpecimen(int count) {
    return 'A card of $count % quality or more';
  }

  @override
  String get seriesComplete => 'Series complete!';

  @override
  String get achievementUnlocked => 'Achievement unlocked!';

  @override
  String rewardRarity(String rarity) {
    return '$rarity reward';
  }

  @override
  String get tapToCollect => 'Tap to collect';

  @override
  String get searchCollection => 'Search your collection';

  @override
  String get noSpeciesFound => 'No species found';

  @override
  String get introWelcome =>
      'Wake up to a new bird each morning: guess it, win its card, learn its song.';

  @override
  String get introRegionTitle => 'Choose a region';

  @override
  String get introRegion => 'Pick your region to hear local birds.';

  @override
  String get introGameTitle => 'Gameplay';

  @override
  String get introLater => 'Harder settings, better rewards.';

  @override
  String get introCollectionTitle => 'Collect cards';

  @override
  String get introTwitch => 'Training: a free booster every 15 min';

  @override
  String get introSeries => 'Series and achievements: guaranteed rare cards';

  @override
  String get introTrade => 'Trade cards, face to face or from afar';

  @override
  String get introExamineTitle => 'Examine cards';

  @override
  String get introExamine => 'Hold the card to examine it!';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get introAgain => 'See the introduction again';

  @override
  String get introRarityTitle => 'Rarity and stats';

  @override
  String get introRarity =>
      'Five rarities and real species stats: aim for 100%!';

  @override
  String get start => 'Start';

  @override
  String get support => 'Support Early Bird';

  @override
  String get tipsTile => 'Buy me a coffee';

  @override
  String get tipsNote =>
      'Early Bird has no ads, no trackers, and is kept going by a solo dev. If the app is useful to you, thank me with a coffee!';

  @override
  String get tipEspresso => 'Espresso';

  @override
  String get tipCappuccino => 'Cappuccino';

  @override
  String get tipBreakfast => 'Breakfast';

  @override
  String get tipBinoculars => 'Stabilized binoculars';

  @override
  String get tipsPayments =>
      'Payments by Google Play. Nothing changes in the game.';

  @override
  String get thankYou => 'Thank you!';

  @override
  String get thankYouBody =>
      'Every coffee helps a solo dev keep Early Bird free of ads and trackers, and bring you new birds and regions. Thank you for being part of it!';

  @override
  String get thankYouPlus =>
      'Early Bird Plus is on: a booster every minute, the radar, the forge and the Lure. Thank you for helping Early Bird stay ad-free and keep growing!';

  @override
  String get purchasesUnavailable =>
      'Purchases are not available on this phone.';

  @override
  String get twitchPlus => 'Early Bird Plus';

  @override
  String get twitchPlusPitch =>
      'Faster boosters, radar, card forge and Lure. 1 month, 6 months or for life: nothing renews.';

  @override
  String get plusMonth => '1 month';

  @override
  String get plusSixMonths => '6 months';

  @override
  String get plusPigeon => 'Pigeon';

  @override
  String get plusDuck => 'Duck';

  @override
  String get plusEagle => 'Eagle';

  @override
  String get plusLife => 'For life';

  @override
  String get paymentsGoogle => 'Payments by Google Play.';

  @override
  String shareTitle(String rarity) {
    return '$rarity card!';
  }

  @override
  String get shareTagline => 'The birders’ alarm · Free on Google Play';

  @override
  String shareText(String bird, String rarity, String link) {
    return 'I knew that song: $bird! $rarity card won. $link';
  }

  @override
  String get shareCopied =>
      'Link copied: paste it in your message if the app leaves it out';

  @override
  String get gyro => 'Gyro';

  @override
  String get gyroHint => 'Cards tilt as you move the phone';

  @override
  String backupMinutes(int minutes) {
    return 'Backup alarm after $minutes min';
  }

  @override
  String get backupOff => 'No backup alarm';

  @override
  String get wakeNotifications => 'Notifications';

  @override
  String get wakeFullScreen => 'Quiz over the lock screen';

  @override
  String get wakeBattery => 'Battery: unrestricted';

  @override
  String get wakeFix => 'Fix';

  @override
  String get wakeMissing =>
      'Without these, an alarm can ring without showing the quiz.';

  @override
  String get wakeOk => 'OK';

  @override
  String get wakeNotOk => 'Missing';

  @override
  String get alarmPermissions => 'Alarm permissions';

  @override
  String get addAlarm => 'Add an alarm';

  @override
  String get supportNudge => 'Enjoying Early Bird? Buy me a coffee';

  @override
  String get viewWorld => 'World';

  @override
  String get sortMenu => 'Sort';

  @override
  String get sortNumber => 'Number';

  @override
  String get sortRarity => 'Rarity';

  @override
  String get sortName => 'Name';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortQuality => 'Quality %';

  @override
  String get coveredArea => 'Red: covered area';

  @override
  String get confirmRegion => 'Confirm';

  @override
  String get notCovered => 'Not covered yet';

  @override
  String get supportShort => 'Free, no ads, no trackers';

  @override
  String get account => 'Account';

  @override
  String get accountPitch =>
      'Sign in with Google to keep your collection on every phone.';

  @override
  String get signInGoogle => 'Sign in with Google';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get switchAccount => 'Switch account';

  @override
  String get switchAccountBody =>
      'Your collection is saved to this account, then removed from this phone. Sign in to another account to load its collection; sign in here again to get yours back. Needs a connection.';

  @override
  String theirCollection(String name) {
    return '$name\'s collection';
  }

  @override
  String get deleteAccountBody =>
      'This deletes your account and its cloud backup. Your cards stay on this phone.';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get accountError =>
      'Something went wrong. Check your connection and try again.';

  @override
  String get orEmail => 'or with an email';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetSent => 'Reset link sent, check your inbox.';

  @override
  String get wrongPassword => 'Wrong email or password.';

  @override
  String get emailInUse => 'This email already has an account: sign in.';

  @override
  String get weakPassword => 'Password: at least 6 characters.';

  @override
  String get invalidEmail => 'Check the email address.';

  @override
  String get introAccountTitle => 'Keep your collection';

  @override
  String get introSocialTitle => 'Play with friends';

  @override
  String get introProfile => 'Profile: your @name, avatar and best cards';

  @override
  String get introFriends => 'Friends: invite them, they get a welcome card';

  @override
  String get introRankings => 'Rankings: the month\'s top 10 win a card';

  @override
  String get introAccount => 'Keeps your cards, friends and rank safe.';

  @override
  String get introPlusBoosters => 'A booster every minute';

  @override
  String get introPlusRadar => 'Radar: where your missing birds live';

  @override
  String get introPlusForge => 'Forge: fuse duplicates into rarer cards';

  @override
  String get introPlusLure => 'Lure: call the bird you want';

  @override
  String get introPlusOnce => '1 month, 6 months or for life. No subscription.';

  @override
  String get introPlusOwned => 'Thank you! Everything is unlocked.';

  @override
  String get introPlusSee => 'See Plus';

  @override
  String get shiny => 'Shiny';

  @override
  String get leucistic => 'Leucistic';

  @override
  String get melanistic => 'Melanistic';

  @override
  String get inviteFriends => 'Invite friends';

  @override
  String inviteText(String link) {
    return 'I wake up to bird songs and collect their cards on Early Bird 🐦 Can you guess them? It\'s free: $link';
  }

  @override
  String friendsJoined(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends joined',
      one: '1 friend joined',
      zero: 'No friend joined yet',
    );
    return '$_temp0';
  }

  @override
  String get enterCode => 'Enter a code';

  @override
  String get redeem => 'Redeem';

  @override
  String get codeUnknown => 'This code doesn\'t exist.';

  @override
  String get codeExpired => 'This code has expired.';

  @override
  String get codeUsed => 'You already used this code.';

  @override
  String get codeDone => 'Code redeemed!';

  @override
  String get codeGift => 'A gift for you!';

  @override
  String get welcomeGift => 'Welcome! A gift from your friend';

  @override
  String get achievements => 'Achievements';

  @override
  String get twitcher => 'Twitcher';

  @override
  String get duplicates => 'Duplicates';

  @override
  String get epicFinds => 'Rarities';

  @override
  String get sharpEar => 'Sharp ear';

  @override
  String get wakeUpStreak => 'Wake-up streak';

  @override
  String get dailyBirder => 'Daily birder';

  @override
  String get fidelity => 'Loyalty';

  @override
  String get trader => 'Trader';

  @override
  String get influencer => 'Influencer';

  @override
  String goalTwitcher(int count) {
    return '$count species in all';
  }

  @override
  String goalDuplicates(int count) {
    return '$count copies of one species';
  }

  @override
  String goalEpicFinds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards Epic or better',
      one: '1 card Epic or better',
    );
    return '$_temp0';
  }

  @override
  String goalSharpEar(int count) {
    return '$count right answers in a row';
  }

  @override
  String goalWakeUpStreak(int count) {
    return 'A $count-day wake-up streak';
  }

  @override
  String goalDailyBirder(int count) {
    return 'Cards won on $count different days';
  }

  @override
  String goalFidelity(int count) {
    return 'Cards won in $count different months';
  }

  @override
  String goalTrader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards traded away',
      one: '1 card traded away',
    );
    return '$_temp0';
  }

  @override
  String goalInfluencer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends joined through your link',
      one: '1 friend joined through your link',
    );
    return '$_temp0';
  }

  @override
  String get songOffline => 'No connection: this song isn\'t on the phone';

  @override
  String get hallOfFame => 'Hall of fame';

  @override
  String get friends => 'Friends';

  @override
  String get chooseCard => 'Choose a card';

  @override
  String get frameAvatar => 'Frame your picture';

  @override
  String get changeAvatar => 'Change your picture';

  @override
  String get signInToKeep => 'Sign in to keep your collection';

  @override
  String get renameTitle => 'Your @name';

  @override
  String get nameRules =>
      '3 to 20 letters, digits or _, once a week. Be respectful: offensive names are removed.';

  @override
  String get nameLength => '3 to 20 characters.';

  @override
  String get nameCharacters => 'Letters, digits and _ only.';

  @override
  String get nameBanned => 'This name isn\'t allowed.';

  @override
  String get nameTaken => 'This name is taken.';

  @override
  String renameTooSoon(String date) {
    return 'Next change possible on $date.';
  }

  @override
  String get addFriend => 'Add a friend';

  @override
  String get friendNameHint => 'their name';

  @override
  String get sendRequest => 'Send';

  @override
  String get requestSent => 'Request sent!';

  @override
  String get friendNotFound => 'No player with this name.';

  @override
  String get friendSelf => 'That\'s you!';

  @override
  String get friendAlready => 'Already your friend.';

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String get noFriendsYet => 'No friends yet: add one by their @name.';

  @override
  String get removeFriend => 'Remove from friends';

  @override
  String get blockPlayer => 'Block';

  @override
  String get reportPlayer => 'Report';

  @override
  String get challenge => 'Challenge';

  @override
  String get bonusCodes => 'Bonus codes';

  @override
  String get statCards => 'Cards';

  @override
  String get statSpecies => 'Species';

  @override
  String get statRegions => 'Regions';

  @override
  String seeAllFriends(int count) {
    return 'See all ($count)';
  }

  @override
  String get tradeWith => 'Trade with…';

  @override
  String get tradeOpen => 'In progress';

  @override
  String get tradeBothOffer => '1 card each minimum';

  @override
  String get cancelTrade => 'Cancel';

  @override
  String get missingSpecies => 'Missing species';

  @override
  String cellCollected(int have, int total, int missing) {
    return '$have / $total collected · $missing missing';
  }

  @override
  String get reminders => 'Reminders';

  @override
  String get remindersInfo =>
      'A nudge after a few days away, twice at most, and one before the month\'s ranking closes.';

  @override
  String get sharePhotos => 'Share your photos';

  @override
  String get sharePhotosInfo => 'or send feedback to the developer';

  @override
  String get sharePhotosSubject => 'Early Bird: photos and feedback';

  @override
  String get sharePhotosBody =>
      'Bird:\nPlace:\nDate:\n\nI took the attached photos myself and allow Early Bird to use them in the app under the CC BY 4.0 licence, credited as:\n\nFeedback:\n';

  @override
  String get reminderTradeTitle => 'A friend is waiting for you';

  @override
  String get reminderTradeBody =>
      'Your card trade is still open. Have a look before it expires!';

  @override
  String get reminderSeriesTitle => 'Almost complete!';

  @override
  String reminderSeriesBody(int missing, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: 'Just $missing birds left to complete $name.',
      one: 'Just 1 bird left to complete $name.',
    );
    return '$_temp0';
  }

  @override
  String get reminderMonthTitle => 'New month, new birds';

  @override
  String get reminderMonthBody =>
      'The season is turning: new birds are singing in your area. Who has arrived?';

  @override
  String get reminderPileTitle => 'Your boosters are ready';

  @override
  String reminderPileBody(int count) {
    return '$count boosters are waiting for you. Which birds will you find?';
  }

  @override
  String get reminderRankingTitle => 'Only 2 days left in the ranking';

  @override
  String get reminderRankingBody =>
      'The month\'s world ranking closes soon: every card you win still counts. Climb a few places for a better reward!';

  @override
  String get reminderMissingTitle => 'Birds to discover';

  @override
  String reminderMissingBody(int count, String region) {
    return '$count species of $region are still missing from your collection.';
  }

  @override
  String get craftTitle => 'Forge';

  @override
  String get craftPitch => 'Fuse cards, rank up.';

  @override
  String get craftAction => 'Forge';

  @override
  String get craftRecipes => 'Recipes';

  @override
  String get craftLocked => 'A selected card is offered in a trade.';

  @override
  String get craftBooster => '+2 boosters';

  @override
  String get statPoints => 'Points';

  @override
  String rankTitle(String month) {
    return '$month ranking';
  }

  @override
  String rankEnds(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ends in $days days',
      one: 'Last day',
    );
    return '$_temp0';
  }

  @override
  String rankReward(String month) {
    return 'Your $month reward';
  }

  @override
  String get rankEnter => 'Win a card this month to enter the ranking.';

  @override
  String get lureInfo => 'Attract the species you want.';

  @override
  String get rankRewardColumn => 'Reward';

  @override
  String rankDaysLeft(int days) {
    return '-$days d';
  }

  @override
  String get rankWorld => 'World ranking';

  @override
  String get lure => 'Lure';

  @override
  String get lureSearch => 'Which bird do you call?';

  @override
  String lurePlayed(String bird) {
    return 'You played the $bird\'s call. Will it come? Open your next card to find out.';
  }

  @override
  String get lureNone => 'No lures left today. Back tomorrow!';

  @override
  String get lureOffline => 'No connection: the call can\'t play.';

  @override
  String get rankAllTime => 'All time';

  @override
  String get rankAllTimeTitle => 'All-time ranking';

  @override
  String rankFinished(String rank, String month) {
    return 'You finished $rank in $month!';
  }

  @override
  String get craftPlusOnly => 'Combine cards';

  @override
  String get ornithologist => 'Ornithologist';

  @override
  String get gallery => 'Gallery';

  @override
  String get crafter => 'Crafter';

  @override
  String get explorer => 'Explorer';

  @override
  String get score => 'Score';

  @override
  String get podium => 'Podium';

  @override
  String goalOrnithologist(int count) {
    return '$count bird families';
  }

  @override
  String goalGallery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every photo of $count species',
      one: 'Every photo of 1 species',
    );
    return '$_temp0';
  }

  @override
  String goalCrafter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards forged',
      one: '1 card forged',
    );
    return '$_temp0';
  }

  @override
  String get birdCaller => 'Bird Caller';

  @override
  String goalBirdCaller(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count birds called with the Lure',
      one: '1 bird called with the Lure',
    );
    return '$_temp0';
  }

  @override
  String goalExplorer(int count) {
    return 'Cards from $count zones of the world';
  }

  @override
  String goalScore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString points';
  }

  @override
  String goalPodium(String top) {
    return 'Reach the top $top % of a month\'s world ranking';
  }

  @override
  String get challengeMinRarity => 'Minimum rarity';

  @override
  String get challengeSend => 'Send challenge';

  @override
  String get challengeYourBet => 'Your bet';

  @override
  String get challengeTheirBet => 'Their bet';

  @override
  String challengeBetRule(String rarity) {
    return 'At least one $rarity card or better';
  }

  @override
  String get challengeCancelled => 'Challenge cancelled.';

  @override
  String duelRound(int n, int total) {
    return 'Round $n/$total';
  }

  @override
  String get duelSuddenDeath => 'Sudden death';

  @override
  String get duelWon => 'You won!';

  @override
  String get duelLost => 'You lost';

  @override
  String get duelDraw => 'Draw: bets returned';

  @override
  String get duelGiveUp => 'Give up (you lose your bet)';

  @override
  String duelWaiting(String name) {
    return 'Waiting for $name…';
  }

  @override
  String get duelBack => 'Back to the duel';

  @override
  String get duelist => '1v1';

  @override
  String goalDuelist(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duels won',
      one: '1 duel won',
    );
    return '$_temp0';
  }

  @override
  String get cardStealer => 'Card stealer';

  @override
  String goalCardStealer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards won in duels',
      one: '1 card won in duels',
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
      other: '$count achievement cards won',
      one: '1 achievement card won',
    );
    return '$_temp0';
  }

  @override
  String get duelVictory => 'Victory!';

  @override
  String get duelDefeat => 'Defeat';

  @override
  String get duelTie => 'Draw';

  @override
  String duelCardsWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards won',
      one: '1 card won',
    );
    return '$_temp0';
  }

  @override
  String duelBetLost(String name) {
    return '$name takes your bet';
  }

  @override
  String get duelYou => 'You';

  @override
  String get duelTooLate => 'Too late';

  @override
  String inviteChallenge(String name) {
    return '$name challenges you to a duel!';
  }

  @override
  String inviteTrade(String name) {
    return '$name wants to trade cards with you';
  }

  @override
  String get inviteView => 'View';

  @override
  String get inviteLater => 'Later';

  @override
  String get inviteChannel => 'Friends';

  @override
  String get rankingTitle => 'Ranking';

  @override
  String get whatsNew => 'What\'s new';

  @override
  String get notesCraft => 'Bug fix: card duplication in the forge and series.';

  @override
  String get notesRanking =>
      'Updated ranking page: check who got the most species!';

  @override
  String get notesChallenge =>
      'Challenge a friend: bet your cards, then 1v1 your friends!';

  @override
  String get notesUi => 'Multiple UI improvements.';

  @override
  String get notesAchievements =>
      'New achievements: Grand Slam (complete all achievements) and Card Stealer (cards won in duels): go challenge your friends!';

  @override
  String get notesTry => 'Test it!';

  @override
  String get challengeWith => 'Challenge…';

  @override
  String duelSpoils(String name) {
    return 'Won from $name';
  }

  @override
  String duelReveal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reveal the $count cards',
      one: 'Reveal the card',
    );
    return '$_temp0';
  }

  @override
  String get viewSelected => 'Selected';

  @override
  String get stackReveal => 'Pull the card to reveal it';

  @override
  String get stackNext => 'Swipe it away for the next card';

  @override
  String get stackAll => 'Swipe it away to see all your cards';

  @override
  String get wakeAlarms => 'Alarms allowed';

  @override
  String get signInApple => 'Sign in with Apple';

  @override
  String get accountPitchApple =>
      'Sign in to keep your collection on every phone.';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get paymentsApple => 'Payments by the App Store.';

  @override
  String get tipsPaymentsApple =>
      'Payments by the App Store. Nothing changes in the game.';

  @override
  String get shareTaglineApple => 'The birders’ alarm · Free on the App Store';
}
