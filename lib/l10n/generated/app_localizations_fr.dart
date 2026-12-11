// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'MealBox 🍱';

  @override
  String get breakfast => 'Petit-déjeuner';

  @override
  String get lunch => 'Déjeuner';

  @override
  String get dinner => 'Dîner';

  @override
  String get snack => 'Collation';

  @override
  String get meal => 'Repas';

  @override
  String get addMeal => 'Ajouter';

  @override
  String get addMealTitle => 'Ajouter un repas';

  @override
  String get history => 'Historique';

  @override
  String get settings => 'Paramètres';

  @override
  String get safeFoods => 'Aliments sûrs';

  @override
  String get safeFoodsDesc =>
      'Ajoutez les aliments que vous pouvez toujours manger quand rien d’autre ne fonctionne.';

  @override
  String get therapyExport => 'Export thérapeutique';

  @override
  String get exportPdf => 'Exporter en PDF';

  @override
  String get exportCsv => 'Exporter en CSV';

  @override
  String get exportSuccess => '✅ Données exportées avec succès';

  @override
  String get noEnergy => 'Plus d’énergie ?';

  @override
  String get sosTitle => 'SOS 🆘';

  @override
  String get sosMessageFallback =>
      'Buvez un verre d’eau, mangez une cuillerée de beurre de cacahuète ou croquez une pomme. Juste une bouchée suffit !';

  @override
  String get sosMessagePrefix => 'Plus d’énergie ? Essayez ceci :\n\n';

  @override
  String get cancel => 'Annuler';

  @override
  String get logNow => 'Enregistrer !';

  @override
  String get delete => 'Supprimer';

  @override
  String get deleteConfirmTitle => 'Confirmer la suppression';

  @override
  String deleteConfirmMessage(String mealType, String time) {
    return 'Voulez-vous vraiment supprimer $mealType de $time ?';
  }

  @override
  String todayEaten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'repas',
      one: 'repas',
    );
    return 'Mangé aujourd’hui : $count $_temp0';
  }

  @override
  String water(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'verres',
      one: 'verre',
    );
    return 'Eau : $count $_temp0';
  }

  @override
  String get weeklyStats => 'Statistiques hebdomadaires';

  @override
  String streakDays(int count) {
    return '$count jours';
  }

  @override
  String get statsEncouragement =>
      'Bravo ! Les jours avec 3 repas ou plus, votre énergie est nettement meilleure. 🚀';

  @override
  String get energyHigh => '⚡ Élevée';

  @override
  String get energyMed => '🔋 Moyenne';

  @override
  String get energyLow => '🪫 Faible';

  @override
  String get tookMeds => 'Médicament pris ?';

  @override
  String get loggedLate => 'Enregistré en retard';

  @override
  String timeAt(String time) {
    return 'à $time';
  }

  @override
  String get noMealsToday => 'Aucun repas aujourd’hui';

  @override
  String get pressAddToStart => 'Appuyez sur Ajouter pour commencer !';

  @override
  String get breakfastReminderTitle => 'C’est l’heure du petit-déjeuner ! 🍳';

  @override
  String get breakfastReminderBody =>
      'Avez-vous déjà petit-déjeuné ? Enregistrez votre repas.';

  @override
  String get lunchReminderTitle => 'C’est l’heure du déjeuner ! 🥗';

  @override
  String get lunchReminderBody => 'N’oubliez pas d’enregistrer votre déjeuner.';

  @override
  String get dinnerReminderTitle => 'C’est l’heure du dîner ! 🍽️';

  @override
  String get dinnerReminderBody =>
      'C’est l’heure du dîner. Pensez à l’enregistrer !';

  @override
  String get testNotificationTitle => 'Notification de test 🚀';

  @override
  String get testNotificationBody =>
      'Si vous voyez ce message, les notifications fonctionnent !';

  @override
  String get noMealsDesc =>
      'Appuyez sur Ajouter pour commencer à suivre votre journée.';

  @override
  String get simpleMode => 'Simple';

  @override
  String mealAdded(String mealType) {
    return '$mealType ajouté ✅';
  }

  @override
  String get themeMode => 'Apparence';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get notifications => 'Notifications';

  @override
  String get reminders => 'Rappels (petit-déjeuner, déjeuner, dîner)';

  @override
  String get simpleModeDesc =>
      'Mode simple (ignorer les invites d’heure et d’énergie)';

  @override
  String get showStats =>
      'Afficher les statistiques hebdomadaires sur l’écran d’accueil';

  @override
  String get addSafeFood => 'Ajouter un aliment sûr';

  @override
  String get newSafeFood => 'Nouvel aliment sûr';

  @override
  String get save => 'Enregistrer';

  @override
  String get deleteData => 'Supprimer toutes les données';

  @override
  String get deleteDataWarning =>
      'Cela supprime tous vos repas enregistrés. Cette action est irréversible.';

  @override
  String get dataDeleted => 'Toutes les données ont été supprimées';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get todayMealsTitle => 'Repas du jour';

  @override
  String exportFailed(String error) {
    return '❌ Échec de l’export : $error';
  }

  @override
  String get importDataConfirmTitle => 'Importer les données ?';

  @override
  String get importDataConfirmDesc =>
      'Cela remplacera TOUS les repas existants.\nVoulez-vous vraiment continuer ?';

  @override
  String get importBtn => 'Importer';

  @override
  String get importSuccess => '✅ Données importées avec succès';

  @override
  String importFailed(String error) {
    return '❌ Échec de l’import : $error';
  }

  @override
  String get clearDataConfirmTitle => 'Effacer toutes les données ?';

  @override
  String get clearDataConfirmDesc =>
      'Cette action supprime TOUS les repas enregistrés et est irréversible.\n\nVoulez-vous vraiment continuer ?';

  @override
  String get clearDataBtn => 'Effacer';

  @override
  String get clearDataSuccess => '✅ Toutes les données ont été effacées';

  @override
  String clearDataFailed(String error) {
    return '❌ Erreur lors de l’effacement des données : $error';
  }

  @override
  String get simpleModeDescSub => 'Un seul bouton, sans options';

  @override
  String get renameMeals => 'Renommer les repas';

  @override
  String get renameMealsDesc =>
      'Personnalisez les noms et les emojis des boutons';

  @override
  String get remindersDesc => 'Activer des rappels bienveillants';

  @override
  String get testNotification => 'Notification de test';

  @override
  String get testNotificationDesc => 'Envoyer un message de test immédiat';

  @override
  String get testNotificationSent => 'Notification de test envoyée !';

  @override
  String get reminderTimes => 'Heures des rappels';

  @override
  String get reminderTimesDesc =>
      'Quand l’application doit-elle vous rappeler d’enregistrer un repas ?';

  @override
  String get breakfastLabel => 'Petit-déjeuner';

  @override
  String get lunchLabel => 'Déjeuner';

  @override
  String get dinnerLabel => 'Dîner';

  @override
  String get reminderUpdated => 'Heures des rappels mises à jour !';

  @override
  String get medicationTracker => 'Suivi des médicaments';

  @override
  String get medicationTrackerDesc =>
      'Demander les médicaments lors de l’enregistrement d’un repas';

  @override
  String get weeklyStatsDesc =>
      'Afficher l’aperçu de la série sur l’écran d’accueil';

  @override
  String get exportPdfDesc => 'Journal pour le médecin ou le thérapeute';

  @override
  String get exportCsvName => 'Exporter en CSV (Excel)';

  @override
  String get exportCsvDesc => 'Données brutes sous forme de tableau';

  @override
  String get dataManagement => 'Gestion des données';

  @override
  String get exportData => 'Exporter les données';

  @override
  String get exportDataDesc => 'Créer une sauvegarde JSON';

  @override
  String get importData => 'Importer des données';

  @override
  String get importDataDesc => 'Restaurer depuis un fichier de sauvegarde';

  @override
  String get clearDataWarn => 'Attention : cette action est irréversible';

  @override
  String get darkModeDesc => 'Activer le thème sombre';

  @override
  String get privacy => 'Confidentialité';

  @override
  String get privacyDesc => 'Toutes les données sont stockées localement';

  @override
  String get privacyDialogText =>
      'Toutes les données sont stockées localement sur votre appareil. Aucune information n’est envoyée à un serveur.\n\nLes sauvegardes sont créées uniquement avec votre consentement explicite.';

  @override
  String get ok => 'OK';

  @override
  String get developer => 'Développeur';

  @override
  String get githubRepo => 'Dépôt GitHub';

  @override
  String get githubRepoDesc => 'Voir le code source et contribuer';

  @override
  String get devWebsite => 'Site du développeur';

  @override
  String get devWebsiteDesc => 'En savoir plus sur l’auteur';

  @override
  String get linkError => 'Impossible d’ouvrir le lien';

  @override
  String get aboutApp => 'À propos de MealBox';

  @override
  String get historyTitle => 'Historique des repas 📅';

  @override
  String get mealDeleted => 'Repas supprimé';

  @override
  String get noMealsOnDay => 'Aucun repas ce jour';

  @override
  String totalMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'repas',
      one: 'repas',
    );
    return 'Total : $count $_temp0';
  }

  @override
  String get safeFoodsTitle => 'Aliments sûrs 🛟';

  @override
  String get noSafeFoods => 'Aucun aliment sûr ajouté pour le moment.';

  @override
  String get safeFoodName => 'Nom de l’aliment';

  @override
  String get safeFoodAction => 'Que voulez-vous faire ?';

  @override
  String get logFood => 'Enregistrer (faible énergie)';

  @override
  String get time => 'Heure';

  @override
  String get energyLevelText => 'Niveau d’énergie';

  @override
  String get unknown => 'Inconnu';

  @override
  String get weekPrefix => 'Semaine du';

  @override
  String get whatDidYouEat => 'Qu’avez-vous mangé ? 🍽️';

  @override
  String get selectTime => 'Sélectionner l’heure';

  @override
  String get resetToNow => 'Réinitialiser à maintenant';

  @override
  String get loggedLateHint => 'Sera enregistré comme ajouté en retard';

  @override
  String get currentTimeHint => 'Sans sélection, l’heure actuelle est utilisée';

  @override
  String get energyLevelOpt => 'Niveau d’énergie (facultatif) :';

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String mealNumber(int number) {
    return 'Repas $number';
  }
}
