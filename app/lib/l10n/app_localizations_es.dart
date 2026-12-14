// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get noAlarms => 'Sin alarmas';

  @override
  String get guessTheBird => '¡Adivina el pájaro!';

  @override
  String get snooze => 'Posponer';

  @override
  String snoozeMinutes(int minutes) {
    return 'Posponer $minutes min';
  }

  @override
  String streak(int count) {
    return 'Racha: $count';
  }

  @override
  String get once => 'Una vez';

  @override
  String get label => 'Etiqueta';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get done => 'Listo';

  @override
  String get settings => 'Ajustes';

  @override
  String get difficulty => 'Dificultad';

  @override
  String get easy => 'Fácil';

  @override
  String get medium => 'Media';

  @override
  String get hard => 'Difícil';

  @override
  String get allBirds => 'Todas las aves';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Teléfono';

  @override
  String get region => 'Región';

  @override
  String get alarms => 'Alarmas';

  @override
  String get collection => 'Colección';

  @override
  String get common => 'Común';

  @override
  String get uncommon => 'Poco común';

  @override
  String get rare => 'Rara';

  @override
  String get epic => 'Épica';

  @override
  String get legendary => 'Legendaria';

  @override
  String get heard => 'Oído';

  @override
  String get weight => 'Peso';

  @override
  String get birdRarity => 'Rareza';

  @override
  String get familyLabel => 'Familia';

  @override
  String get habitatLabel => 'Hábitat';

  @override
  String get dietLabel => 'Dieta';

  @override
  String habitatName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'forest': 'Bosque',
      'woodland': 'Arbolado',
      'shrubland': 'Matorral',
      'grassland': 'Pradera',
      'wetland': 'Humedal',
      'riverine': 'Ríos',
      'coastal': 'Costa',
      'marine': 'Mar',
      'desert': 'Desierto',
      'rock': 'Rocas',
      'human_modified': 'Ciudad y campo',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String dietName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'frugivore': 'Frutas',
      'granivore': 'Semillas',
      'nectarivore': 'Néctar',
      'herbivore_aquatic': 'Plantas acuáticas',
      'herbivore_terrestrial': 'Plantas',
      'invertivore': 'Invertebrados',
      'vertivore': 'Vertebrados',
      'aquatic_predator': 'Peces y presas acuáticas',
      'scavenger': 'Carroña',
      'omnivore': 'Omnívoro',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String get wikipedia => 'Wikipedia';

  @override
  String get expert => 'Experto';

  @override
  String get expertInfo => 'Todas las aves, todos los sonidos, sin opciones';

  @override
  String get typeTheBird => 'Escribe el nombre del ave';

  @override
  String get wingspan => 'Envergadura';

  @override
  String get length => 'Longitud';

  @override
  String get flightDistance => 'Vuelo';

  @override
  String get share => 'Compartir';

  @override
  String progress(int owned, int total) {
    return '$owned / $total cartas';
  }

  @override
  String get useMyLocation => 'Usar mi ubicación';

  @override
  String get searchRegion => 'Buscar un país o una región';

  @override
  String get offline =>
      'Sin conexión. Conéctate a Internet para descargar las aves de tu región.';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String get retry => 'Reintentar';

  @override
  String nearCell(String lat, String lon) {
    return 'Cerca de $lat $lon';
  }

  @override
  String get locationDenied =>
      'Ubicación no disponible. Busca tu región o tócala en el mapa.';

  @override
  String get song => 'canto';

  @override
  String get call => 'reclamo';

  @override
  String get alarmCall => 'alarma';

  @override
  String get seasonalBirds => 'Aves de temporada';

  @override
  String get credits => 'Créditos';

  @override
  String get creditsBody =>
      'Logo: Fanny Crepin.\n\nPresencia y temporadas de las aves: datos de observación de GBIF.org.\n\nNombres y fotos: Wikidata y Wikimedia Commons (CC0, dominio público, CC BY, CC BY-SA); el autor y la licencia de cada foto están en su carta (ⓘ).\n\nCantos y reclamos: grabaciones de xeno-canto.org e iNaturalist (CC0, CC BY, CC BY-SA); el autor y la licencia están en la carta (ⓘ). Gallo de la alarma de respaldo: Kalvin Chan, iNaturalist (CC0).\n\nEstadísticas de las cartas: AVONET (Tobias et al. 2022, Ecology Letters, CC BY 4.0), Wikipedia y Wikidata.';

  @override
  String get tryNextTime => '¡La próxima vez será!';

  @override
  String speciesCollected(String ordinal) {
    return '¡$ordinal especie conseguida!';
  }

  @override
  String get streakLost => 'Racha perdida';

  @override
  String get viewSpecies => 'Especies';

  @override
  String get viewDuplicates => 'Repetidas';

  @override
  String get viewAll => 'Coleccionadas';

  @override
  String get viewRegion => 'Región';

  @override
  String get allRarities => 'Todas las rarezas';

  @override
  String get theme => 'Tema';

  @override
  String get resident => 'Sedentaria';

  @override
  String get themeBlackbird => 'Mirlo';

  @override
  String get themeSerin => 'Verdecillo';

  @override
  String get themeBlueTit => 'Herrerillo';

  @override
  String get themeGull => 'Gaviota';

  @override
  String get play => 'Escuchar';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get easyInfo => 'Aves comunes, solo cantos';

  @override
  String get mediumInfo => 'Aves menos comunes, cantos y reclamos';

  @override
  String get hardInfo => 'Todas las aves, todos los sonidos';

  @override
  String get seasonalInfo => 'Solo las aves presentes este mes';

  @override
  String get allBirdsInfo => 'Todas las aves de la región';

  @override
  String get creditsSubtitle => 'Fuentes, licencias y privacidad';

  @override
  String get twitch => 'Entrenamiento';

  @override
  String get twitchZone => 'Entrenamiento';

  @override
  String get openBooster => 'Abrir un sobre';

  @override
  String get listenAgain => 'Escuchar otra vez';

  @override
  String get series => 'Series';

  @override
  String get legendaryHunter => 'Cazador de leyendas';

  @override
  String get fullSet => 'Juego completo';

  @override
  String get collector => 'Coleccionista';

  @override
  String get localExpert => 'Experto local';

  @override
  String get rareFinds => 'Hallazgos raros';

  @override
  String version(String version) {
    return 'Versión $version';
  }

  @override
  String ringsInDays(int days, int hours) {
    return 'Suena en $days d $hours h';
  }

  @override
  String ringsInHours(int hours, String minutes) {
    return 'Suena en $hours h $minutes';
  }

  @override
  String ringsInMinutes(int minutes) {
    return 'Suena en $minutes min';
  }

  @override
  String get trade => 'Intercambiar';

  @override
  String get viewMenu => 'Elegir la vista';

  @override
  String get rarityMenu => 'Rareza';

  @override
  String get lookingForBirder => 'Buscando pajareros cerca…';

  @override
  String get lookingHint =>
      'Pídele que abra Intercambiar también, con los teléfonos cerca.';

  @override
  String get checkCode => '¿Veis los dos estas dos aves?';

  @override
  String get itMatches => 'Coincide';

  @override
  String get cancel => 'Cancelar';

  @override
  String get youGive => 'Dar';

  @override
  String get youGet => 'Recibir';

  @override
  String get nothingYet => 'Vacío';

  @override
  String get addCards => 'Añadir';

  @override
  String get validate => 'Aceptar';

  @override
  String get youValidated => 'Aceptado';

  @override
  String get theyValidated => 'Ya aceptó';

  @override
  String get waitingForThem => 'Esperando';

  @override
  String get tradeDone => '¡Intercambio hecho!';

  @override
  String get tradeCancelled => 'Intercambio cancelado.';

  @override
  String get updateToTrade =>
      'Actualiza la app para intercambiar con esta persona.';

  @override
  String get tradeInvalid => 'Cartas no válidas. Intercambio cancelado.';

  @override
  String get openSettings => 'Ajustes';

  @override
  String tradedOn(String date) {
    return 'Intercambiada el $date';
  }

  @override
  String get globetrotter => 'Trotamundos';

  @override
  String get fullHouse => 'Pleno';

  @override
  String get perfectSpecimen => 'Ejemplar perfecto';

  @override
  String goalLegendaryHunter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartas Legendarias',
      one: '1 carta Legendaria',
    );
    return '$_temp0';
  }

  @override
  String goalFullSet(int count) {
    return 'Cartas de $count rarezas (la 6.ª: Shiny)';
  }

  @override
  String goalCollector(int count) {
    return '$count cartas';
  }

  @override
  String goalLocalExpert(int count) {
    return '$count especies de tu región';
  }

  @override
  String goalRareFinds(int count) {
    return '$count cartas Rara o mejor';
  }

  @override
  String goalGlobetrotter(int count) {
    return 'Cartas de $count regiones';
  }

  @override
  String goalFullHouse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series completadas',
      one: '1 serie completada',
    );
    return '$_temp0';
  }

  @override
  String goalPerfectSpecimen(int count) {
    return 'Una carta de calidad $count % o más';
  }

  @override
  String get seriesComplete => '¡Serie completada!';

  @override
  String get achievementUnlocked => '¡Logro desbloqueado!';

  @override
  String rewardRarity(String rarity) {
    return 'Recompensa: $rarity';
  }

  @override
  String get tapToCollect => 'Toca para recoger';

  @override
  String get searchCollection => 'Buscar en tu colección';

  @override
  String get noSpeciesFound => 'Ninguna especie encontrada';

  @override
  String get introWelcome =>
      'Cada mañana, un ave nueva: adivínala, gana su carta, aprende su canto.';

  @override
  String get introRegionTitle => 'Elegir región';

  @override
  String get introRegion => 'Elige tu región para oír aves locales.';

  @override
  String get introGameTitle => 'Modo de juego';

  @override
  String get introLater => 'Más difícil, mejores recompensas.';

  @override
  String get introCollectionTitle => 'Colecciona cartas';

  @override
  String get introTwitch => 'Entrenamiento: un sobre gratis cada 15 min';

  @override
  String get introSeries => 'Series y logros: cartas raras garantizadas';

  @override
  String get introTrade => 'Intercambios: en persona o a distancia';

  @override
  String get introExamineTitle => 'Examinar cartas';

  @override
  String get introExamine => '¡Mantén pulsada la carta para examinarla!';

  @override
  String get next => 'Siguiente';

  @override
  String get skip => 'Saltar';

  @override
  String get introAgain => 'Ver otra vez la introducción';

  @override
  String get introRarityTitle => 'Rareza y estadísticas';

  @override
  String get introRarity =>
      'Cinco rarezas y estadísticas reales de la especie: ¡apunta al 100 %!';

  @override
  String get start => 'Empezar';

  @override
  String get support => 'Apoya Early Bird';

  @override
  String get tipsTile => 'Invítame a un café';

  @override
  String get tipsNote =>
      'Early Bird no tiene anuncios ni rastreadores y lo mantiene un desarrollador en solitario. Si la app te resulta útil, ¡agradécemelo con un café!';

  @override
  String get tipEspresso => 'Expreso';

  @override
  String get tipCappuccino => 'Capuchino';

  @override
  String get tipBreakfast => 'Desayuno';

  @override
  String get tipBinoculars => 'Prismáticos estabilizados';

  @override
  String get tipsPayments => 'Pago con Google Play. Nada cambia en el juego.';

  @override
  String get thankYou => '¡Gracias!';

  @override
  String get thankYouBody =>
      'Cada café ayuda a un desarrollador en solitario a mantener Early Bird sin anuncios ni rastreadores, y a traerte nuevas aves y regiones. ¡Gracias por formar parte!';

  @override
  String get thankYouPlus =>
      'Early Bird Plus está activado: un sobre cada minuto, el radar, la forja y el Reclamo. ¡Gracias por ayudar a Early Bird a seguir sin anuncios y crecer!';

  @override
  String get purchasesUnavailable =>
      'Las compras no están disponibles en este teléfono.';

  @override
  String get twitchPlus => 'Early Bird Plus';

  @override
  String get twitchPlusPitch =>
      'Sobres más rápidos, radar, forja y Reclamo. 1 mes, 6 meses o para siempre: nada se renueva.';

  @override
  String get plusMonth => '1 mes';

  @override
  String get plusSixMonths => '6 meses';

  @override
  String get plusPigeon => 'Paloma';

  @override
  String get plusDuck => 'Pato';

  @override
  String get plusEagle => 'Águila';

  @override
  String get plusLife => 'Para siempre';

  @override
  String get paymentsGoogle => 'Pago con Google Play.';

  @override
  String shareTitle(String rarity) {
    return '¡Carta $rarity!';
  }

  @override
  String get shareTagline =>
      'El despertador de los pajareros · Gratis en Google Play';

  @override
  String shareText(String bird, String rarity, String link) {
    return '¡Reconocí el canto: $bird! Carta $rarity ganada. $link';
  }

  @override
  String get shareCopied =>
      'Enlace copiado: pégalo en tu mensaje si la app no lo incluye';

  @override
  String get gyro => 'Giro';

  @override
  String get gyroHint => 'Las cartas se inclinan al mover el teléfono';

  @override
  String backupMinutes(int minutes) {
    return 'Alarma de respaldo a los $minutes min';
  }

  @override
  String get backupOff => 'Sin alarma de respaldo';

  @override
  String get wakeNotifications => 'Notificaciones';

  @override
  String get wakeFullScreen => 'Quiz en la pantalla de bloqueo';

  @override
  String get wakeBattery => 'Batería: sin restricciones';

  @override
  String get wakeFix => 'Arreglar';

  @override
  String get wakeMissing =>
      'Sin esto, una alarma puede sonar sin mostrar el quiz.';

  @override
  String get wakeOk => 'OK';

  @override
  String get wakeNotOk => 'Falta';

  @override
  String get alarmPermissions => 'Permisos del despertador';

  @override
  String get addAlarm => 'Añadir una alarma';

  @override
  String get supportNudge => '¿Te gusta Early Bird? Invítame a un café';

  @override
  String get viewWorld => 'Mundo';

  @override
  String get sortMenu => 'Ordenar';

  @override
  String get sortNumber => 'Número';

  @override
  String get sortRarity => 'Rareza';

  @override
  String get sortName => 'Nombre';

  @override
  String get sortNewest => 'Recientes';

  @override
  String get sortQuality => 'Calidad %';

  @override
  String get coveredArea => 'Rojo: zona cubierta';

  @override
  String get confirmRegion => 'Confirmar';

  @override
  String get notCovered => 'Aún no cubierto';

  @override
  String get supportShort => 'Gratis, sin anuncios, sin rastreadores';

  @override
  String get account => 'Cuenta';

  @override
  String get accountPitch =>
      'Inicia sesión con Google para conservar tu colección en todos tus móviles.';

  @override
  String get signInGoogle => 'Iniciar sesión con Google';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get switchAccount => 'Cambiar de cuenta';

  @override
  String get switchAccountBody =>
      'Tu colección se guarda en esta cuenta y luego se quita de este teléfono. Inicia sesión en otra cuenta para cargar su colección; vuelve a iniciar sesión aquí para recuperar la tuya. Necesita conexión.';

  @override
  String theirCollection(String name) {
    return 'Colección de $name';
  }

  @override
  String get deleteAccountBody =>
      'Se eliminarán tu cuenta y su copia en la nube. Tus cartas se quedan en este móvil.';

  @override
  String get accountDeleted => 'Cuenta eliminada';

  @override
  String get accountError =>
      'Algo salió mal. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get orEmail => 'o con un correo';

  @override
  String get email => 'Correo';

  @override
  String get password => 'Contraseña';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get forgotPassword => '¿Olvidaste la contraseña?';

  @override
  String get resetSent => 'Enlace enviado, revisa tu correo.';

  @override
  String get wrongPassword => 'Correo o contraseña incorrectos.';

  @override
  String get emailInUse => 'Este correo ya tiene cuenta: inicia sesión.';

  @override
  String get weakPassword => 'Contraseña: al menos 6 caracteres.';

  @override
  String get invalidEmail => 'Revisa la dirección de correo.';

  @override
  String get introAccountTitle => 'Conserva tu colección';

  @override
  String get introSocialTitle => 'Juega con amigos';

  @override
  String get introProfile => 'Perfil: tu @nombre, avatar y mejores cartas';

  @override
  String get introFriends =>
      'Amigos: invítalos, reciben una carta de bienvenida';

  @override
  String get introRankings =>
      'Clasificaciones: el top 10 del mes gana una carta';

  @override
  String get introAccount => 'Guarda tus cartas, amigos y puesto a salvo.';

  @override
  String get introPlusBoosters => 'Un sobre cada minuto';

  @override
  String get introPlusRadar => 'Radar: dónde viven las aves que te faltan';

  @override
  String get introPlusForge => 'Forja: fusiona tus repetidas';

  @override
  String get introPlusLure => 'Reclamo: llama al ave que quieras';

  @override
  String get introPlusOnce => '1 mes, 6 meses o para siempre. Sin suscripción.';

  @override
  String get introPlusOwned => '¡Gracias! Todo está desbloqueado.';

  @override
  String get introPlusSee => 'Ver Plus';

  @override
  String get shiny => 'Shiny';

  @override
  String get leucistic => 'Leucístico';

  @override
  String get melanistic => 'Melánico';

  @override
  String get inviteFriends => 'Invitar amigos';

  @override
  String inviteText(String link) {
    return 'Me despierto con cantos de pájaros y colecciono sus cartas en Early Bird 🐦 ¿Sabrás reconocerlos? Es gratis: $link';
  }

  @override
  String friendsJoined(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count amigos se han unido',
      one: '1 amigo se ha unido',
      zero: 'Aún no se ha unido ningún amigo',
    );
    return '$_temp0';
  }

  @override
  String get enterCode => 'Introducir un código';

  @override
  String get redeem => 'Canjear';

  @override
  String get codeUnknown => 'Este código no existe.';

  @override
  String get codeExpired => 'Este código ha caducado.';

  @override
  String get codeUsed => 'Ya has usado este código.';

  @override
  String get codeDone => '¡Código canjeado!';

  @override
  String get codeGift => '¡Un regalo para ti!';

  @override
  String get welcomeGift => '¡Bienvenido! Un regalo de tu amigo';

  @override
  String get achievements => 'Logros';

  @override
  String get twitcher => 'Twitcher';

  @override
  String get duplicates => 'Duplicados';

  @override
  String get epicFinds => 'Rarezas';

  @override
  String get sharpEar => 'Oído fino';

  @override
  String get wakeUpStreak => 'Racha de despertares';

  @override
  String get dailyBirder => 'Pajarero diario';

  @override
  String get fidelity => 'Fidelidad';

  @override
  String get trader => 'Comerciante';

  @override
  String get influencer => 'Influencer';

  @override
  String goalTwitcher(int count) {
    return '$count especies en total';
  }

  @override
  String goalDuplicates(int count) {
    return '$count copias de una especie';
  }

  @override
  String goalEpicFinds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartas Épica o mejor',
      one: '1 carta Épica o mejor',
    );
    return '$_temp0';
  }

  @override
  String goalSharpEar(int count) {
    return '$count respuestas correctas seguidas';
  }

  @override
  String goalWakeUpStreak(int count) {
    return 'Una racha de $count días';
  }

  @override
  String goalDailyBirder(int count) {
    return 'Cartas ganadas en $count días distintos';
  }

  @override
  String goalFidelity(int count) {
    return 'Cartas ganadas en $count meses distintos';
  }

  @override
  String goalTrader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartas intercambiadas',
      one: '1 carta intercambiada',
    );
    return '$_temp0';
  }

  @override
  String goalInfluencer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count amigos llegaron por tu enlace',
      one: '1 amigo llegó por tu enlace',
    );
    return '$_temp0';
  }

  @override
  String get songOffline => 'Sin conexión: este canto no está en el teléfono';

  @override
  String get hallOfFame => 'Salón de la fama';

  @override
  String get friends => 'Amigos';

  @override
  String get chooseCard => 'Elegir una carta';

  @override
  String get frameAvatar => 'Encuadra tu foto';

  @override
  String get changeAvatar => 'Cambiar foto';

  @override
  String get signInToKeep => 'Inicia sesión para conservar tu colección';

  @override
  String get renameTitle => 'Tu @nombre';

  @override
  String get nameRules =>
      'De 3 a 20 letras, cifras o _, una vez por semana. Sé respetuoso: los nombres ofensivos se eliminan.';

  @override
  String get nameLength => 'De 3 a 20 caracteres.';

  @override
  String get nameCharacters => 'Solo letras, cifras y _.';

  @override
  String get nameBanned => 'Este nombre no está permitido.';

  @override
  String get nameTaken => 'Este nombre ya está en uso.';

  @override
  String renameTooSoon(String date) {
    return 'Próximo cambio posible el $date.';
  }

  @override
  String get addFriend => 'Añadir un amigo';

  @override
  String get friendNameHint => 'su nombre';

  @override
  String get sendRequest => 'Enviar';

  @override
  String get requestSent => '¡Solicitud enviada!';

  @override
  String get friendNotFound => 'Ningún jugador con este nombre.';

  @override
  String get friendSelf => '¡Eres tú!';

  @override
  String get friendAlready => 'Ya es tu amigo.';

  @override
  String get accept => 'Aceptar';

  @override
  String get decline => 'Rechazar';

  @override
  String get noFriendsYet => 'Aún no tienes amigos: añade uno con su @nombre.';

  @override
  String get removeFriend => 'Quitar de amigos';

  @override
  String get blockPlayer => 'Bloquear';

  @override
  String get reportPlayer => 'Denunciar';

  @override
  String get challenge => 'Desafiar';

  @override
  String get bonusCodes => 'Códigos de bonificación';

  @override
  String get statCards => 'Cartas';

  @override
  String get statSpecies => 'Especies';

  @override
  String get statRegions => 'Regiones';

  @override
  String seeAllFriends(int count) {
    return 'Ver todos ($count)';
  }

  @override
  String get tradeWith => 'Intercambiar con…';

  @override
  String get tradeOpen => 'En curso';

  @override
  String get tradeBothOffer => 'Mínimo 1 carta cada uno';

  @override
  String get cancelTrade => 'Cancelar';

  @override
  String get missingSpecies => 'Especies que faltan';

  @override
  String cellCollected(int have, int total, int missing) {
    return '$have / $total conseguidas · faltan $missing';
  }

  @override
  String get reminders => 'Recordatorios';

  @override
  String get remindersInfo =>
      'Un pequeño aviso tras unos días sin jugar, dos como máximo, y uno antes de que cierre la clasificación del mes.';

  @override
  String get sharePhotos => 'Comparte tus fotos';

  @override
  String get sharePhotosInfo => 'o envía tu opinión al desarrollador';

  @override
  String get sharePhotosSubject => 'Early Bird: fotos y opiniones';

  @override
  String get sharePhotosBody =>
      'Ave:\nLugar:\nFecha:\n\nHe tomado yo mismo las fotos adjuntas y autorizo a Early Bird a usarlas en la app con licencia CC BY 4.0, con el crédito:\n\nOpinión:\n';

  @override
  String get reminderTradeTitle => 'Un amigo te espera';

  @override
  String get reminderTradeBody =>
      'Tu intercambio de cartas sigue abierto. ¡Échale un vistazo antes de que caduque!';

  @override
  String get reminderSeriesTitle => '¡Casi completa!';

  @override
  String reminderSeriesBody(int missing, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: 'Solo te faltan $missing aves para completar $name.',
      one: 'Solo te falta 1 ave para completar $name.',
    );
    return '$_temp0';
  }

  @override
  String get reminderMonthTitle => 'Nuevo mes, nuevas aves';

  @override
  String get reminderMonthBody =>
      'Cambia la estación: nuevas aves cantan en tu zona. ¿Quién ha llegado?';

  @override
  String get reminderPileTitle => 'Tus sobres están listos';

  @override
  String reminderPileBody(int count) {
    return '$count sobres te esperan. ¿Qué aves encontrarás?';
  }

  @override
  String get reminderRankingTitle => 'Solo quedan 2 días de clasificación';

  @override
  String get reminderRankingBody =>
      'La clasificación mundial del mes termina pronto: cada carta que ganes aún cuenta. ¡Sube unos puestos para una mejor recompensa!';

  @override
  String get reminderMissingTitle => 'Aves por descubrir';

  @override
  String reminderMissingBody(int count, String region) {
    return 'Aún faltan $count especies de $region en tu colección.';
  }

  @override
  String get craftTitle => 'Forja';

  @override
  String get craftPitch => 'Fusiona cartas, sube de rareza.';

  @override
  String get craftAction => 'Forjar';

  @override
  String get craftRecipes => 'Recetas';

  @override
  String get craftLocked => 'Una carta elegida está en un intercambio.';

  @override
  String get craftBooster => '+2 sobres';

  @override
  String get statPoints => 'Puntos';

  @override
  String rankTitle(String month) {
    return 'Clasificación de $month';
  }

  @override
  String rankEnds(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Termina en $days días',
      one: 'Último día',
    );
    return '$_temp0';
  }

  @override
  String rankReward(String month) {
    return 'Tu recompensa de $month';
  }

  @override
  String get rankEnter =>
      'Gana una carta este mes para entrar en la clasificación.';

  @override
  String get lureInfo => 'Atrae la especie que quieras.';

  @override
  String get rankRewardColumn => 'Recompensa';

  @override
  String rankDaysLeft(int days) {
    return '-$days d';
  }

  @override
  String get rankWorld => 'Clasificación mundial';

  @override
  String get lure => 'Reclamo';

  @override
  String get lureSearch => '¿Qué ave llamas?';

  @override
  String lurePlayed(String bird) {
    return 'Reclamo: $bird. ¿Vendrá? Abre tu próxima carta para saberlo.';
  }

  @override
  String get lureNone => 'No quedan reclamos hoy. ¡Hasta mañana!';

  @override
  String get lureOffline => 'Sin conexión: no se puede reproducir el canto.';

  @override
  String get rankAllTime => 'Siempre';

  @override
  String get rankAllTimeTitle => 'Clasificación histórica';

  @override
  String rankFinished(String rank, String month) {
    return '¡Terminaste $rank en $month!';
  }

  @override
  String get craftPlusOnly => 'Combina tus cartas';

  @override
  String get ornithologist => 'Ornitólogo';

  @override
  String get gallery => 'Galerista';

  @override
  String get crafter => 'Herrero';

  @override
  String get explorer => 'Explorador';

  @override
  String get score => 'Puntuación';

  @override
  String get podium => 'Podio';

  @override
  String goalOrnithologist(int count) {
    return '$count familias de aves';
  }

  @override
  String goalGallery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Todas las fotos de $count especies',
      one: 'Todas las fotos de 1 especie',
    );
    return '$_temp0';
  }

  @override
  String goalCrafter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartas forjadas',
      one: '1 carta forjada',
    );
    return '$_temp0';
  }

  @override
  String get birdCaller => 'Reclamista';

  @override
  String goalBirdCaller(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aves llamadas con el Reclamo',
      one: '1 ave llamada con el Reclamo',
    );
    return '$_temp0';
  }

  @override
  String goalExplorer(int count) {
    return 'Cartas de $count zonas del mundo';
  }

  @override
  String goalScore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString puntos';
  }

  @override
  String goalPodium(String top) {
    return 'Llegar al $top % superior de la clasificación mundial de un mes';
  }

  @override
  String get challengeMinRarity => 'Rareza mínima';

  @override
  String get challengeSend => 'Enviar desafío';

  @override
  String get challengeYourBet => 'Tu apuesta';

  @override
  String get challengeTheirBet => 'Su apuesta';

  @override
  String challengeBetRule(String rarity) {
    return 'Al menos una carta $rarity o mejor';
  }

  @override
  String get challengeCancelled => 'Desafío cancelado.';

  @override
  String duelRound(int n, int total) {
    return 'Ronda $n/$total';
  }

  @override
  String get duelSuddenDeath => 'Muerte súbita';

  @override
  String get duelWon => '¡Has ganado!';

  @override
  String get duelLost => 'Has perdido';

  @override
  String get duelDraw => 'Empate: apuestas devueltas';

  @override
  String get duelGiveUp => 'Rendirse (pierdes tu apuesta)';

  @override
  String duelWaiting(String name) {
    return 'Esperando a $name…';
  }

  @override
  String get duelBack => 'Volver al duelo';

  @override
  String get duelist => '1v1';

  @override
  String goalDuelist(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duelos ganados',
      one: '1 duelo ganado',
    );
    return '$_temp0';
  }

  @override
  String get cardStealer => 'Ladrón de cartas';

  @override
  String goalCardStealer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartas ganadas en duelos',
      one: '1 carta ganada en duelos',
    );
    return '$_temp0';
  }

  @override
  String get grandChelem => 'Gran Slam';

  @override
  String goalGrandChelem(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartas ganadas con logros',
      one: '1 carta ganada con logros',
    );
    return '$_temp0';
  }

  @override
  String get duelVictory => '¡Victoria!';

  @override
  String get duelDefeat => 'Derrota';

  @override
  String get duelTie => 'Empate';

  @override
  String duelCardsWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartas ganadas',
      one: '1 carta ganada',
    );
    return '$_temp0';
  }

  @override
  String duelBetLost(String name) {
    return '$name se lleva tu apuesta';
  }

  @override
  String get duelYou => 'Tú';

  @override
  String get duelTooLate => 'Demasiado tarde';

  @override
  String inviteChallenge(String name) {
    return '¡$name te reta a un duelo!';
  }

  @override
  String inviteTrade(String name) {
    return '$name quiere intercambiar cartas contigo';
  }

  @override
  String get inviteView => 'Ver';

  @override
  String get inviteLater => 'Más tarde';

  @override
  String get inviteChannel => 'Amigos';

  @override
  String get rankingTitle => 'Clasificación';

  @override
  String get whatsNew => 'Novedades';

  @override
  String get notesCraft =>
      'Corrección: duplicación de cartas en la forja y las series.';

  @override
  String get notesRanking =>
      'Nueva clasificación: ¡mira quién tiene más especies!';

  @override
  String get notesChallenge =>
      'Reta a un amigo: apuesta tus cartas y enfréntate 1v1.';

  @override
  String get notesUi => 'Varias mejoras de la interfaz.';

  @override
  String get notesAchievements =>
      'Nuevos logros: Gran Slam (completa todos los logros) y Ladrón de cartas (cartas ganadas en duelos): ¡reta a tus amigos!';

  @override
  String get notesTry => '¡Pruébalo!';

  @override
  String get challengeWith => 'Retar a…';

  @override
  String duelSpoils(String name) {
    return 'Ganada a $name';
  }

  @override
  String duelReveal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Revelar las $count cartas',
      one: 'Revelar la carta',
    );
    return '$_temp0';
  }

  @override
  String get viewSelected => 'Elegidas';

  @override
  String get stackReveal => 'Arrastra la carta para revelarla';

  @override
  String get stackNext => 'Deslízala para ver la siguiente';

  @override
  String get stackAll => 'Deslízala para ver todas tus cartas';

  @override
  String get wakeAlarms => 'Alarmas permitidas';

  @override
  String get signInApple => 'Iniciar sesión con Apple';

  @override
  String get accountPitchApple =>
      'Inicia sesión para conservar tu colección en todos tus móviles.';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get paymentsApple => 'Pago con el App Store.';

  @override
  String get tipsPaymentsApple =>
      'Pago con el App Store. Nada cambia en el juego.';

  @override
  String get shareTaglineApple =>
      'El despertador de los pajareros · Gratis en el App Store';
}
