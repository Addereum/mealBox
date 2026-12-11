import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hive_ce/hive.dart';
import 'package:mealbox/l10n/generated/app_localizations.dart';
import '../constants.dart';

class SettingsService with ChangeNotifier {
  static const String _simpleModeKey = 'simpleMode';
  static const String _themeModeKey = 'themeMode';
  static const String _notificationsKey = 'notifications';
  static const String _showStatsKey = 'showStats';
  static const String _safeFoodsKey = 'safeFoods';
  static const String _mealNamesKey = 'mealNames';
  static const String _trackMedicationsKey = 'trackMedications';
  static const String _reminderTimesKey = 'reminderTimes';

  bool _simpleMode = false;
  bool _notifications = true;
  bool _showStats = true;
  ThemeMode _themeMode = ThemeMode.light;
  bool _trackMedications = false;
  List<String> _safeFoods = [];
  List<String>? _customMealNames;
  // Minutes since midnight for breakfast, lunch, dinner reminders
  List<int> _reminderTimes = [9 * 60, 13 * 60, 19 * 60];

  static SettingsService? _instance;

  SettingsService._internal() {
    _loadSettings();
  }

  static SettingsService get instance {
    _instance ??= SettingsService._internal();
    return _instance!;
  }

  bool get simpleMode => _simpleMode;
  bool get notifications => _notifications;
  bool get showStats => _showStats;
  ThemeMode get themeMode => _themeMode;
  bool get trackMedications => _trackMedications;
  List<String> get safeFoods => _safeFoods;
  bool get hasCustomMealNames =>
      _customMealNames != null && _customMealNames!.isNotEmpty;
  List<String> get mealNames => _customMealNames ?? [];
  List<int> get reminderTimes => List.unmodifiable(_reminderTimes);

  /// Returns custom meal names if configured, otherwise localized defaults.
  List<String> getLocalizedMealNames(AppLocalizations l10n) {
    if (hasCustomMealNames) {
      return _customMealNames!;
    }
    return [
      '${l10n.breakfast} 🍳',
      '${l10n.lunch} 🥗',
      '${l10n.dinner} 🍽️',
      '${l10n.snack} 🍎',
    ];
  }

  Future<Box> _getBox() async {
    if (!Hive.isBoxOpen(AppConstants.settingsBoxName)) {
      return await Hive.openBox(AppConstants.settingsBoxName);
    }
    return Hive.box(AppConstants.settingsBoxName);
  }

  Future<void> _loadSettings() async {
    final box = await _getBox();

    _simpleMode = box.get(_simpleModeKey, defaultValue: false);
    _notifications = box.get(_notificationsKey, defaultValue: true);
    _showStats = box.get(_showStatsKey, defaultValue: true);
    _trackMedications = box.get(_trackMedicationsKey, defaultValue: false);
    _safeFoods =
        box.get(_safeFoodsKey, defaultValue: <String>[]).cast<String>();

    final storedMealNames = box.get(_mealNamesKey);
    if (storedMealNames is List && storedMealNames.isNotEmpty) {
      _customMealNames = storedMealNames.cast<String>();
    } else {
      _customMealNames = null;
    }

    final themeStr = box.get(_themeModeKey, defaultValue: 'light') as String;
    _themeMode = themeStr == 'dark' ? ThemeMode.dark : ThemeMode.light;

    final storedTimes = box.get(_reminderTimesKey);
    if (storedTimes is List && storedTimes.length == 3) {
      _reminderTimes = storedTimes.map((e) => (e as num).toInt()).toList();
    }

    notifyListeners();
  }

  Future<void> setSimpleMode(bool value) async {
    final box = await _getBox();
    await box.put(_simpleModeKey, value);
    _simpleMode = value;
    notifyListeners();
  }

  Future<void> setNotifications(bool value) async {
    final box = await _getBox();
    await box.put(_notificationsKey, value);
    _notifications = value;
    notifyListeners();
  }

  Future<void> setShowStats(bool value) async {
    final box = await _getBox();
    await box.put(_showStatsKey, value);
    _showStats = value;
    notifyListeners();
  }

  Future<void> setTrackMedications(bool value) async {
    final box = await _getBox();
    await box.put(_trackMedicationsKey, value);
    _trackMedications = value;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final box = await _getBox();

    // Only save light/dark, everything else defaults to light
    final themeStr = (mode == ThemeMode.dark) ? 'dark' : 'light';

    await box.put(_themeModeKey, themeStr);
    _themeMode = themeStr == 'dark' ? ThemeMode.dark : ThemeMode.light;

    notifyListeners();
  }

  Future<void> addSafeFood(String food) async {
    if (!_safeFoods.contains(food)) {
      _safeFoods.add(food);
      final box = await _getBox();
      await box.put(_safeFoodsKey, _safeFoods);
      notifyListeners();
    }
  }

  Future<void> removeSafeFood(String food) async {
    if (_safeFoods.contains(food)) {
      _safeFoods.remove(food);
      final box = await _getBox();
      await box.put(_safeFoodsKey, _safeFoods);
      notifyListeners();
    }
  }

  Future<void> setSafeFoods(List<String> foods) async {
    _safeFoods = foods;
    final box = await _getBox();
    await box.put(_safeFoodsKey, _safeFoods);
    notifyListeners();
  }

  Future<void> setMealNames(List<String> names) async {
    final box = await _getBox();
    if (names.isEmpty) {
      _customMealNames = null;
      await box.delete(_mealNamesKey);
    } else {
      _customMealNames = List<String>.from(names);
      await box.put(_mealNamesKey, _customMealNames);
    }
    notifyListeners();
  }

  Future<void> resetMealNames() async {
    _customMealNames = null;
    final box = await _getBox();
    await box.delete(_mealNamesKey);
    notifyListeners();
  }

  /// index: 0 = breakfast, 1 = lunch, 2 = dinner.
  /// [minutes] is minutes since midnight (0..1439).
  Future<void> setReminderTime(int index, int minutes) async {
    if (index < 0 || index >= _reminderTimes.length) return;
    _reminderTimes[index] = minutes.clamp(0, 24 * 60 - 1);
    final box = await _getBox();
    await box.put(_reminderTimesKey, _reminderTimes);
    notifyListeners();
  }
}
