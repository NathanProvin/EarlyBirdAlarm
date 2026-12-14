// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get noAlarms => 'Aucune alarme';

  @override
  String get guessTheBird => 'Devinez l\'oiseau !';

  @override
  String get snooze => 'Répéter';

  @override
  String snoozeMinutes(int minutes) {
    return 'Répéter après $minutes min';
  }

  @override
  String streak(int count) {
    return 'Série : $count';
  }

  @override
  String get once => 'Une fois';

  @override
  String get label => 'Libellé';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get done => 'Terminé';

  @override
  String get settings => 'Réglages';

  @override
  String get difficulty => 'Difficulté';

  @override
  String get easy => 'Facile';

  @override
  String get medium => 'Moyen';

  @override
  String get hard => 'Difficile';

  @override
  String get allBirds => 'Tous les oiseaux';

  @override
  String get language => 'Langue';

  @override
  String get systemLanguage => 'Téléphone';

  @override
  String get region => 'Région';

  @override
  String get alarms => 'Alarmes';

  @override
  String get collection => 'Collection';

  @override
  String get common => 'Commune';

  @override
  String get uncommon => 'Peu commune';

  @override
  String get rare => 'Rare';

  @override
  String get epic => 'Épique';

  @override
  String get legendary => 'Légendaire';

  @override
  String get heard => 'Entendu';

  @override
  String get weight => 'Poids';

  @override
  String get birdRarity => 'Rareté';

  @override
  String get familyLabel => 'Famille';

  @override
  String get habitatLabel => 'Habitat';

  @override
  String get dietLabel => 'Régime';

  @override
  String habitatName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'forest': 'Forêt',
      'woodland': 'Bois',
      'shrubland': 'Broussailles',
      'grassland': 'Prairie',
      'wetland': 'Zone humide',
      'riverine': 'Rivières',
      'coastal': 'Côte',
      'marine': 'Mer',
      'desert': 'Désert',
      'rock': 'Rochers',
      'human_modified': 'Villes & cultures',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String dietName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'frugivore': 'Fruits',
      'granivore': 'Graines',
      'nectarivore': 'Nectar',
      'herbivore_aquatic': 'Plantes aquatiques',
      'herbivore_terrestrial': 'Plantes',
      'invertivore': 'Invertébrés',
      'vertivore': 'Vertébrés',
      'aquatic_predator': 'Poissons & proies aquatiques',
      'scavenger': 'Charognes',
      'omnivore': 'Omnivore',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String get wikipedia => 'Wikipédia';

  @override
  String get expert => 'Expert';

  @override
  String get expertInfo => 'Tous les oiseaux, tous les sons, sans choix';

  @override
  String get typeTheBird => 'Tapez le nom de l\'oiseau';

  @override
  String get wingspan => 'Envergure';

  @override
  String get length => 'Longueur';

  @override
  String get flightDistance => 'Vol';

  @override
  String get share => 'Partager';

  @override
  String progress(int owned, int total) {
    return '$owned / $total cartes';
  }

  @override
  String get useMyLocation => 'Utiliser ma position';

  @override
  String get searchRegion => 'Chercher un pays ou une région';

  @override
  String get offline =>
      'Pas de connexion. Connectez-vous à Internet pour télécharger les oiseaux de votre région.';

  @override
  String get comingSoon => 'À venir';

  @override
  String get retry => 'Réessayer';

  @override
  String nearCell(String lat, String lon) {
    return 'Autour de $lat $lon';
  }

  @override
  String get locationDenied =>
      'Position indisponible. Cherchez votre région ou touchez-la sur la carte.';

  @override
  String get song => 'chant';

  @override
  String get call => 'cri';

  @override
  String get alarmCall => 'cri d\'alarme';

  @override
  String get seasonalBirds => 'Oiseaux de saison';

  @override
  String get credits => 'Crédits';

  @override
  String get creditsBody =>
      'Logo : Fanny Crepin.\n\nPrésence et saisons des oiseaux : données d\'observation de GBIF.org.\n\nNoms et photos : Wikidata et Wikimedia Commons (CC0, domaine public, CC BY, CC BY-SA) ; l\'auteur et la licence de chaque photo sont sur sa carte (ⓘ).\n\nChants et cris : enregistrements de xeno-canto.org et iNaturalist (CC0, CC BY, CC BY-SA) ; l\'auteur et la licence sont sur la carte (ⓘ). Coq du réveil de secours : Kalvin Chan, iNaturalist (CC0).\n\nStatistiques des cartes : AVONET (Tobias et al. 2022, Ecology Letters, CC BY 4.0), Wikipédia et Wikidata.';

  @override
  String get tryNextTime => 'Ce sera pour la prochaine fois !';

  @override
  String speciesCollected(String ordinal) {
    return '$ordinal espèce collectée !';
  }

  @override
  String get streakLost => 'Série perdue';

  @override
  String get viewSpecies => 'Espèces';

  @override
  String get viewDuplicates => 'Doublons';

  @override
  String get viewAll => 'Collectionnées';

  @override
  String get viewRegion => 'Région';

  @override
  String get allRarities => 'Toutes raretés';

  @override
  String get theme => 'Thème';

  @override
  String get resident => 'Sédentaire';

  @override
  String get themeBlackbird => 'Merle';

  @override
  String get themeSerin => 'Serin';

  @override
  String get themeBlueTit => 'Mésange';

  @override
  String get themeGull => 'Mouette';

  @override
  String get play => 'Écouter';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get easyInfo => 'Oiseaux communs, chants seulement';

  @override
  String get mediumInfo => 'Oiseaux moins communs, chants et cris';

  @override
  String get hardInfo => 'Tous les oiseaux, tous les sons';

  @override
  String get seasonalInfo => 'Seulement les oiseaux présents ce mois-ci';

  @override
  String get allBirdsInfo => 'Tous les oiseaux de la région';

  @override
  String get creditsSubtitle => 'Sources, licences et confidentialité';

  @override
  String get twitch => 'Entraînement';

  @override
  String get twitchZone => 'Entraînement';

  @override
  String get openBooster => 'Ouvrir un booster';

  @override
  String get listenAgain => 'Réécouter';

  @override
  String get series => 'Séries';

  @override
  String get legendaryHunter => 'Chasseur de légendes';

  @override
  String get fullSet => 'Panoplie';

  @override
  String get collector => 'Collectionneur';

  @override
  String get localExpert => 'Expert local';

  @override
  String get rareFinds => 'Belles trouvailles';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String ringsInDays(int days, int hours) {
    return 'Sonne dans $days j $hours h';
  }

  @override
  String ringsInHours(int hours, String minutes) {
    return 'Sonne dans $hours h $minutes';
  }

  @override
  String ringsInMinutes(int minutes) {
    return 'Sonne dans $minutes min';
  }

  @override
  String get trade => 'Échanger';

  @override
  String get viewMenu => 'Choisir la vue';

  @override
  String get rarityMenu => 'Rareté';

  @override
  String get lookingForBirder => 'Recherche d\'un ornithologue à proximité…';

  @override
  String get lookingHint =>
      'Demandez-lui d\'ouvrir Échanger aussi, téléphones proches.';

  @override
  String get checkCode => 'Voyez-vous tous les deux ces deux oiseaux ?';

  @override
  String get itMatches => 'C\'est bien ça';

  @override
  String get cancel => 'Annuler';

  @override
  String get youGive => 'Donner';

  @override
  String get youGet => 'Recevoir';

  @override
  String get nothingYet => 'Vide';

  @override
  String get addCards => 'Ajouter';

  @override
  String get validate => 'Accepter';

  @override
  String get youValidated => 'Accepté';

  @override
  String get theyValidated => 'Accord reçu';

  @override
  String get waitingForThem => 'En attente';

  @override
  String get tradeDone => 'Échange conclu !';

  @override
  String get tradeCancelled => 'Échange annulé.';

  @override
  String get updateToTrade =>
      'Mettez l\'application à jour pour échanger avec cet ornithologue.';

  @override
  String get tradeInvalid => 'Cartes invalides. Échange annulé.';

  @override
  String get openSettings => 'Réglages';

  @override
  String tradedOn(String date) {
    return 'Échangée le $date';
  }

  @override
  String get globetrotter => 'Globe-trotter';

  @override
  String get fullHouse => 'Carton plein';

  @override
  String get perfectSpecimen => 'Spécimen parfait';

  @override
  String goalLegendaryHunter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartes Légendaires',
      one: '1 carte Légendaire',
    );
    return '$_temp0';
  }

  @override
  String goalFullSet(int count) {
    return 'Des cartes de $count raretés (la 6e : Shiny)';
  }

  @override
  String goalCollector(int count) {
    return '$count cartes';
  }

  @override
  String goalLocalExpert(int count) {
    return '$count espèces de ta région';
  }

  @override
  String goalRareFinds(int count) {
    return '$count cartes Rare ou mieux';
  }

  @override
  String goalGlobetrotter(int count) {
    return 'Des cartes de $count régions';
  }

  @override
  String goalFullHouse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries complétées',
      one: '1 série complétée',
    );
    return '$_temp0';
  }

  @override
  String goalPerfectSpecimen(int count) {
    return 'Une carte de qualité $count % ou plus';
  }

  @override
  String get seriesComplete => 'Série complétée !';

  @override
  String get achievementUnlocked => 'Succès débloqué !';

  @override
  String rewardRarity(String rarity) {
    return 'Récompense : $rarity';
  }

  @override
  String get tapToCollect => 'Touchez pour récupérer';

  @override
  String get searchCollection => 'Chercher dans la collection';

  @override
  String get noSpeciesFound => 'Aucune espèce trouvée';

  @override
  String get introWelcome =>
      'Chaque matin, un nouvel oiseau : devinez-le, gagnez sa carte, apprenez son chant.';

  @override
  String get introRegionTitle => 'Choisir une région';

  @override
  String get introRegion =>
      'Choisissez votre région pour entendre les oiseaux locaux.';

  @override
  String get introGameTitle => 'Gameplay';

  @override
  String get introLater =>
      'Plus c\'est difficile, meilleures sont les récompenses.';

  @override
  String get introCollectionTitle => 'Collectionner des cartes';

  @override
  String get introTwitch =>
      'Entraînement : un booster gratuit toutes les 15 min';

  @override
  String get introSeries => 'Séries et succès : des cartes rares garanties';

  @override
  String get introTrade => 'Échanges : en personne ou à distance';

  @override
  String get introExamineTitle => 'Examiner les cartes';

  @override
  String get introExamine => 'Maintenez la carte pour l\'examiner !';

  @override
  String get next => 'Suivant';

  @override
  String get skip => 'Passer';

  @override
  String get introAgain => 'Revoir l\'introduction';

  @override
  String get introRarityTitle => 'Rareté et statistiques';

  @override
  String get introRarity =>
      'Cinq raretés et les vraies stats de l\'espèce : visez 100 % !';

  @override
  String get start => 'Commencer';

  @override
  String get support => 'Soutenir Early Bird';

  @override
  String get tipsTile => 'M\'offrir un café';

  @override
  String get tipsNote =>
      'Early Bird est sans pub, sans traqueurs, et maintenue par un dev solo. Si l\'app vous est utile, remerciez-moi avec un café !';

  @override
  String get tipEspresso => 'Expresso';

  @override
  String get tipCappuccino => 'Cappuccino';

  @override
  String get tipBreakfast => 'Petit-déjeuner';

  @override
  String get tipBinoculars => 'Jumelles stabilisées';

  @override
  String get tipsPayments =>
      'Paiement par Google Play. Rien ne change dans le jeu.';

  @override
  String get thankYou => 'Merci !';

  @override
  String get thankYouBody =>
      'Chaque café aide un dev solo à garder Early Bird sans pub ni traqueurs, et à vous apporter de nouveaux oiseaux et de nouvelles régions. Merci d\'en faire partie !';

  @override
  String get thankYouPlus =>
      'Early Bird Plus est activé : un booster chaque minute, le radar, la forge et la Repasse. Merci d\'aider Early Bird à rester sans publicité et à grandir !';

  @override
  String get purchasesUnavailable =>
      'Les achats ne sont pas disponibles sur ce téléphone.';

  @override
  String get twitchPlus => 'Early Bird Plus';

  @override
  String get twitchPlusPitch =>
      'Boosters plus rapides, radar, forge et Repasse. 1 mois, 6 mois ou à vie : rien ne se renouvelle.';

  @override
  String get plusMonth => '1 mois';

  @override
  String get plusSixMonths => '6 mois';

  @override
  String get plusPigeon => 'Pigeon';

  @override
  String get plusDuck => 'Canard';

  @override
  String get plusEagle => 'Aigle';

  @override
  String get plusLife => 'À vie';

  @override
  String get paymentsGoogle => 'Paiement par Google Play.';

  @override
  String shareTitle(String rarity) {
    return 'Carte $rarity !';
  }

  @override
  String get shareTagline => 'Le réveil des ornithos · Gratuit sur Google Play';

  @override
  String shareText(String bird, String rarity, String link) {
    return 'J’ai reconnu le chant : $bird ! Carte $rarity gagnée. $link';
  }

  @override
  String get shareCopied =>
      'Lien copié : colle-le dans ton message si l’app ne l’ajoute pas';

  @override
  String get gyro => 'Gyro';

  @override
  String get gyroHint => 'Les cartes s’inclinent quand tu bouges le téléphone';

  @override
  String backupMinutes(int minutes) {
    return 'Réveil de secours après $minutes min';
  }

  @override
  String get backupOff => 'Pas de réveil de secours';

  @override
  String get wakeNotifications => 'Notifications';

  @override
  String get wakeFullScreen => 'Quiz sur l\'écran verrouillé';

  @override
  String get wakeBattery => 'Batterie : non restreinte';

  @override
  String get wakeFix => 'Corriger';

  @override
  String get wakeMissing =>
      'Sans cela, une alarme peut sonner sans afficher le quiz.';

  @override
  String get wakeOk => 'OK';

  @override
  String get wakeNotOk => 'Manquant';

  @override
  String get alarmPermissions => 'Autorisations du réveil';

  @override
  String get addAlarm => 'Ajouter une alarme';

  @override
  String get supportNudge => 'Early Bird vous plaît ? Offrez-moi un café';

  @override
  String get viewWorld => 'Monde';

  @override
  String get sortMenu => 'Trier';

  @override
  String get sortNumber => 'Numéro';

  @override
  String get sortRarity => 'Rareté';

  @override
  String get sortName => 'Nom';

  @override
  String get sortNewest => 'Récentes';

  @override
  String get sortQuality => 'Qualité %';

  @override
  String get coveredArea => 'Rouge : zone couverte';

  @override
  String get confirmRegion => 'Valider';

  @override
  String get notCovered => 'Pas encore couvert';

  @override
  String get supportShort => 'Gratuit, sans pub, sans traceurs';

  @override
  String get account => 'Compte';

  @override
  String get accountPitch =>
      'Connectez-vous avec Google pour garder votre collection sur tous vos téléphones.';

  @override
  String get signInGoogle => 'Se connecter avec Google';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get switchAccount => 'Changer de compte';

  @override
  String get switchAccountBody =>
      'Votre collection est sauvegardée sur ce compte, puis retirée de ce téléphone. Connectez-vous à un autre compte pour charger sa collection ; reconnectez-vous ici pour retrouver la vôtre. Connexion requise.';

  @override
  String theirCollection(String name) {
    return 'Collection de $name';
  }

  @override
  String get deleteAccountBody =>
      'Votre compte et sa sauvegarde en ligne seront supprimés. Vos cartes restent sur ce téléphone.';

  @override
  String get accountDeleted => 'Compte supprimé';

  @override
  String get accountError =>
      'Un problème est survenu. Vérifiez votre connexion et réessayez.';

  @override
  String get orEmail => 'ou avec un e-mail';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get signIn => 'Se connecter';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get resetSent => 'Lien envoyé, vérifiez votre boîte mail.';

  @override
  String get wrongPassword => 'E-mail ou mot de passe incorrect.';

  @override
  String get emailInUse => 'Cet e-mail a déjà un compte : connectez-vous.';

  @override
  String get weakPassword => 'Mot de passe : 6 caractères minimum.';

  @override
  String get invalidEmail => 'Vérifiez l\'adresse e-mail.';

  @override
  String get introAccountTitle => 'Gardez votre collection';

  @override
  String get introSocialTitle => 'Jouez entre amis';

  @override
  String get introProfile =>
      'Profil : votre @pseudo, avatar et plus belles cartes';

  @override
  String get introFriends =>
      'Amis : invitez-les, ils reçoivent une carte de bienvenue';

  @override
  String get introRankings => 'Classements : le top 10 du mois gagne une carte';

  @override
  String get introAccount => 'Garde vos cartes, amis et rang en sécurité.';

  @override
  String get introPlusBoosters => 'Un booster chaque minute';

  @override
  String get introPlusRadar =>
      'Radar : où vivent les oiseaux qui vous manquent';

  @override
  String get introPlusForge => 'Forge : fusionnez vos doublons';

  @override
  String get introPlusLure => 'Repasse : appelez l\'oiseau de votre choix';

  @override
  String get introPlusOnce => '1 mois, 6 mois ou à vie. Sans abonnement.';

  @override
  String get introPlusOwned => 'Merci ! Tout est débloqué.';

  @override
  String get introPlusSee => 'Voir Plus';

  @override
  String get shiny => 'Shiny';

  @override
  String get leucistic => 'Leucique';

  @override
  String get melanistic => 'Mélanique';

  @override
  String get inviteFriends => 'Inviter des amis';

  @override
  String inviteText(String link) {
    return 'Je me réveille au chant des oiseaux et je collectionne leurs cartes sur Early Bird 🐦 Sauras-tu les reconnaître ? C’est gratuit : $link';
  }

  @override
  String friendsJoined(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count amis ont rejoint',
      one: '1 ami a rejoint',
      zero: 'Aucun ami inscrit pour l’instant',
    );
    return '$_temp0';
  }

  @override
  String get enterCode => 'Entrer un code';

  @override
  String get redeem => 'Valider';

  @override
  String get codeUnknown => 'Ce code n’existe pas.';

  @override
  String get codeExpired => 'Ce code a expiré.';

  @override
  String get codeUsed => 'Vous avez déjà utilisé ce code.';

  @override
  String get codeDone => 'Code validé !';

  @override
  String get codeGift => 'Un cadeau pour vous !';

  @override
  String get welcomeGift => 'Bienvenue ! Un cadeau de la part de votre ami';

  @override
  String get achievements => 'Succès';

  @override
  String get twitcher => 'Cocheur';

  @override
  String get duplicates => 'Doublons';

  @override
  String get epicFinds => 'Raretés';

  @override
  String get sharpEar => 'Oreille fine';

  @override
  String get wakeUpStreak => 'Série du réveil';

  @override
  String get dailyBirder => 'Ornitho du quotidien';

  @override
  String get fidelity => 'Fidélité';

  @override
  String get trader => 'Trader';

  @override
  String get influencer => 'Influenceur';

  @override
  String goalTwitcher(int count) {
    return '$count espèces en tout';
  }

  @override
  String goalDuplicates(int count) {
    return '$count exemplaires d’une même espèce';
  }

  @override
  String goalEpicFinds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartes Épique ou mieux',
      one: '1 carte Épique ou mieux',
    );
    return '$_temp0';
  }

  @override
  String goalSharpEar(int count) {
    return '$count bonnes réponses d’affilée';
  }

  @override
  String goalWakeUpStreak(int count) {
    return '$count jours de réveil d’affilée';
  }

  @override
  String goalDailyBirder(int count) {
    return 'Des cartes gagnées $count jours différents';
  }

  @override
  String goalFidelity(int count) {
    return 'Des cartes gagnées sur $count mois différents';
  }

  @override
  String goalTrader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartes échangées',
      one: '1 carte échangée',
    );
    return '$_temp0';
  }

  @override
  String goalInfluencer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count amis venus par ton lien',
      one: '1 ami venu par ton lien',
    );
    return '$_temp0';
  }

  @override
  String get songOffline =>
      'Pas de connexion : ce chant n’est pas sur le téléphone';

  @override
  String get hallOfFame => 'Panthéon';

  @override
  String get friends => 'Amis';

  @override
  String get chooseCard => 'Choisir une carte';

  @override
  String get frameAvatar => 'Cadre ta photo';

  @override
  String get changeAvatar => 'Changer de photo';

  @override
  String get signInToKeep => 'Connecte-toi pour garder ta collection';

  @override
  String get renameTitle => 'Ton @pseudo';

  @override
  String get nameRules =>
      '3 à 20 lettres, chiffres ou _, une fois par semaine. Sois respectueux : les pseudos offensants sont supprimés.';

  @override
  String get nameLength => 'De 3 à 20 caractères.';

  @override
  String get nameCharacters => 'Lettres, chiffres et _ seulement.';

  @override
  String get nameBanned => 'Ce pseudo n’est pas autorisé.';

  @override
  String get nameTaken => 'Ce pseudo est déjà pris.';

  @override
  String renameTooSoon(String date) {
    return 'Prochain changement possible le $date.';
  }

  @override
  String get addFriend => 'Ajouter un ami';

  @override
  String get friendNameHint => 'son pseudo';

  @override
  String get sendRequest => 'Envoyer';

  @override
  String get requestSent => 'Demande envoyée !';

  @override
  String get friendNotFound => 'Aucun joueur avec ce pseudo.';

  @override
  String get friendSelf => 'C’est toi !';

  @override
  String get friendAlready => 'Déjà ton ami.';

  @override
  String get accept => 'Accepter';

  @override
  String get decline => 'Refuser';

  @override
  String get noFriendsYet =>
      'Pas encore d’amis : ajoutes-en un avec son @pseudo.';

  @override
  String get removeFriend => 'Retirer des amis';

  @override
  String get blockPlayer => 'Bloquer';

  @override
  String get reportPlayer => 'Signaler';

  @override
  String get challenge => 'Défier';

  @override
  String get bonusCodes => 'Codes bonus';

  @override
  String get statCards => 'Cartes';

  @override
  String get statSpecies => 'Espèces';

  @override
  String get statRegions => 'Régions';

  @override
  String seeAllFriends(int count) {
    return 'Voir tout ($count)';
  }

  @override
  String get tradeWith => 'Échanger avec…';

  @override
  String get tradeOpen => 'En cours';

  @override
  String get tradeBothOffer => '1 carte chacun minimum';

  @override
  String get cancelTrade => 'Annuler';

  @override
  String get missingSpecies => 'Espèces manquantes';

  @override
  String cellCollected(int have, int total, int missing) {
    return '$have / $total collectées · $missing manquantes';
  }

  @override
  String get reminders => 'Rappels';

  @override
  String get remindersInfo =>
      'Un petit rappel après quelques jours d’absence, deux au plus, et un avant la fin du classement du mois.';

  @override
  String get sharePhotos => 'Partagez vos photos';

  @override
  String get sharePhotosInfo => 'ou envoyez un avis au développeur';

  @override
  String get sharePhotosSubject => 'Early Bird : photos et avis';

  @override
  String get sharePhotosBody =>
      'Oiseau :\nLieu :\nDate :\n\nJ\'ai pris moi-même les photos jointes et j\'autorise Early Bird à les utiliser dans l\'application sous licence CC BY 4.0, avec le crédit :\n\nAvis :\n';

  @override
  String get reminderTradeTitle => 'Un ami t’attend';

  @override
  String get reminderTradeBody =>
      'Ton échange de cartes est toujours ouvert. Jette un œil avant qu’il expire !';

  @override
  String get reminderSeriesTitle => 'Presque complète !';

  @override
  String reminderSeriesBody(int missing, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: 'Plus que $missing oiseaux pour compléter $name.',
      one: 'Plus qu’un oiseau pour compléter $name.',
    );
    return '$_temp0';
  }

  @override
  String get reminderMonthTitle => 'Nouveau mois, nouveaux oiseaux';

  @override
  String get reminderMonthBody =>
      'La saison tourne : de nouveaux oiseaux chantent près de chez toi. Qui est arrivé ?';

  @override
  String get reminderPileTitle => 'Tes boosters sont prêts';

  @override
  String reminderPileBody(int count) {
    return '$count boosters t’attendent. Quels oiseaux vas-tu trouver ?';
  }

  @override
  String get reminderRankingTitle => 'Plus que 2 jours de classement';

  @override
  String get reminderRankingBody =>
      'Le classement mondial du mois se termine bientôt : chaque carte gagnée compte encore. Grimpe de quelques places pour une meilleure récompense !';

  @override
  String get reminderMissingTitle => 'Des oiseaux à découvrir';

  @override
  String reminderMissingBody(int count, String region) {
    return 'Il manque encore $count espèces de $region à ta collection.';
  }

  @override
  String get craftTitle => 'Forge';

  @override
  String get craftPitch => 'Fusionnez, montez en rareté.';

  @override
  String get craftAction => 'Forger';

  @override
  String get craftRecipes => 'Recettes';

  @override
  String get craftLocked => 'Une carte choisie est proposée dans un échange.';

  @override
  String get craftBooster => '+2 boosters';

  @override
  String get statPoints => 'Points';

  @override
  String rankTitle(String month) {
    return 'Classement de $month';
  }

  @override
  String rankEnds(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Se termine dans $days jours',
      one: 'Dernier jour',
    );
    return '$_temp0';
  }

  @override
  String rankReward(String month) {
    return 'Votre récompense de $month';
  }

  @override
  String get rankEnter =>
      'Gagnez une carte ce mois-ci pour entrer au classement.';

  @override
  String get lureInfo => 'Attirez l\'espèce de votre choix.';

  @override
  String get rankRewardColumn => 'Récompense';

  @override
  String rankDaysLeft(int days) {
    return '-$days j';
  }

  @override
  String get rankWorld => 'Classement mondial';

  @override
  String get lure => 'Repasse';

  @override
  String get lureSearch => 'Quel oiseau appeler ?';

  @override
  String lurePlayed(String bird) {
    return 'Repasse : $bird. Va-t-il venir ? Ouvrez votre prochaine carte pour le savoir.';
  }

  @override
  String get lureNone => 'Plus de repasse aujourd\'hui. À demain !';

  @override
  String get lureOffline => 'Pas de connexion : impossible de jouer le chant.';

  @override
  String get rankAllTime => 'Toujours';

  @override
  String get rankAllTimeTitle => 'Classement de tous les temps';

  @override
  String rankFinished(String rank, String month) {
    return 'Vous avez fini $rank en $month !';
  }

  @override
  String get craftPlusOnly => 'Combinez vos cartes';

  @override
  String get ornithologist => 'Ornithologue';

  @override
  String get gallery => 'Galeriste';

  @override
  String get crafter => 'Forgeron';

  @override
  String get explorer => 'Explorateur';

  @override
  String get score => 'Score';

  @override
  String get podium => 'Podium';

  @override
  String goalOrnithologist(int count) {
    return '$count familles d\'oiseaux';
  }

  @override
  String goalGallery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toutes les photos de $count espèces',
      one: 'Toutes les photos d\'1 espèce',
    );
    return '$_temp0';
  }

  @override
  String goalCrafter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartes forgées',
      one: '1 carte forgée',
    );
    return '$_temp0';
  }

  @override
  String get birdCaller => 'Appeleur';

  @override
  String goalBirdCaller(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oiseaux appelés avec la Repasse',
      one: '1 oiseau appelé avec la Repasse',
    );
    return '$_temp0';
  }

  @override
  String goalExplorer(int count) {
    return 'Des cartes de $count zones du monde';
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
    return 'Atteindre le top $top % du classement mondial d\'un mois';
  }

  @override
  String get challengeMinRarity => 'Rareté minimale';

  @override
  String get challengeSend => 'Envoyer le défi';

  @override
  String get challengeYourBet => 'Ta mise';

  @override
  String get challengeTheirBet => 'Sa mise';

  @override
  String challengeBetRule(String rarity) {
    return 'Au moins une carte $rarity ou mieux';
  }

  @override
  String get challengeCancelled => 'Défi annulé.';

  @override
  String duelRound(int n, int total) {
    return 'Manche $n/$total';
  }

  @override
  String get duelSuddenDeath => 'Mort subite';

  @override
  String get duelWon => 'Tu as gagné !';

  @override
  String get duelLost => 'Tu as perdu';

  @override
  String get duelDraw => 'Égalité : mises rendues';

  @override
  String get duelGiveUp => 'Abandonner (tu perds ta mise)';

  @override
  String duelWaiting(String name) {
    return 'En attente de $name…';
  }

  @override
  String get duelBack => 'Reprendre le duel';

  @override
  String get duelist => '1v1';

  @override
  String goalDuelist(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duels gagnés',
      one: '1 duel gagné',
    );
    return '$_temp0';
  }

  @override
  String get cardStealer => 'Voleur de cartes';

  @override
  String goalCardStealer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartes gagnées en duel',
      one: '1 carte gagnée en duel',
    );
    return '$_temp0';
  }

  @override
  String get grandChelem => 'Grand Chelem';

  @override
  String goalGrandChelem(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartes gagnées par les succès',
      one: '1 carte gagnée par les succès',
    );
    return '$_temp0';
  }

  @override
  String get duelVictory => 'Victoire !';

  @override
  String get duelDefeat => 'Défaite';

  @override
  String get duelTie => 'Égalité';

  @override
  String duelCardsWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartes gagnées',
      one: '1 carte gagnée',
    );
    return '$_temp0';
  }

  @override
  String duelBetLost(String name) {
    return '$name remporte ta mise';
  }

  @override
  String get duelYou => 'Toi';

  @override
  String get duelTooLate => 'Trop tard';

  @override
  String inviteChallenge(String name) {
    return '$name te défie en duel !';
  }

  @override
  String inviteTrade(String name) {
    return '$name veut échanger des cartes avec toi';
  }

  @override
  String get inviteView => 'Voir';

  @override
  String get inviteLater => 'Plus tard';

  @override
  String get inviteChannel => 'Amis';

  @override
  String get rankingTitle => 'Classement';

  @override
  String get whatsNew => 'Nouveautés !';

  @override
  String get notesCraft =>
      'Correction de bug : duplications de carte dans la forge et les quêtes.';

  @override
  String get notesRanking =>
      'Nouveau classement : découvre qui a le plus d\'espèces !';

  @override
  String get notesChallenge =>
      'Défie un ami : mise tes cartes, puis affronte tes amis en 1v1 !';

  @override
  String get notesUi => 'Nombreuses améliorations de l\'interface.';

  @override
  String get notesAchievements =>
      'Nouveaux succès : Grand Chelem (complétez tous les succès) et Voleur de cartes (cartes gagnées en duel) : allez défier vos amis !';

  @override
  String get notesTry => 'Essayer !';

  @override
  String get challengeWith => 'Défier…';

  @override
  String duelSpoils(String name) {
    return 'Gagnée contre $name';
  }

  @override
  String duelReveal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Révéler les $count cartes',
      one: 'Révéler la carte',
    );
    return '$_temp0';
  }

  @override
  String get viewSelected => 'Choisies';

  @override
  String get stackReveal => 'Tire la carte pour la révéler';

  @override
  String get stackNext => 'Balaie-la pour la carte suivante';

  @override
  String get stackAll => 'Balaie-la pour voir toutes tes cartes';

  @override
  String get wakeAlarms => 'Alarmes autorisées';

  @override
  String get signInApple => 'Se connecter avec Apple';

  @override
  String get accountPitchApple =>
      'Connectez-vous pour garder votre collection sur tous vos téléphones.';

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String get paymentsApple => 'Paiement par l\'App Store.';

  @override
  String get tipsPaymentsApple =>
      'Paiement par l\'App Store. Rien ne change dans le jeu.';

  @override
  String get shareTaglineApple =>
      'Le réveil des ornithos · Gratuit sur l\'App Store';
}
