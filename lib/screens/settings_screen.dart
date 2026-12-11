import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../services/settings_service.dart';
import '../services/meal_service.dart';
import '../services/export_service.dart';
import '../services/notification_service.dart';
import 'package:mealbox/l10n/generated/app_localizations.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'meal_names_screen.dart';
import '../models/meal.dart';
import '../constants.dart';
import 'home_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late SettingsService _settingsService;
  final MealService _mealService = MealService();
  bool _simpleMode = false;
  bool _notifications = true;
  bool _showStats = true;
  bool _trackMedications = false;
  bool _isExporting = false;
  bool _isImporting = false;
  String _appVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    _settingsService = SettingsService.instance;
    _loadSettings();

    _settingsService.addListener(_onSettingsChanged);
  }

  @override
  void dispose() {
    _settingsService.removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onSettingsChanged() {
    if (_settingsService.simpleMode != _simpleMode) {
      setState(() {
        _simpleMode = _settingsService.simpleMode;
      });
    }
    if (_settingsService.notifications != _notifications) {
      setState(() {
        _notifications = _settingsService.notifications;
      });
    }
    if (_settingsService.showStats != _showStats) {
      setState(() {
        _showStats = _settingsService.showStats;
      });
    }
    if (_settingsService.trackMedications != _trackMedications) {
      setState(() {
        _trackMedications = _settingsService.trackMedications;
      });
    }
  }

  Future<void> _loadSettings() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _simpleMode = _settingsService.simpleMode;
      _notifications = _settingsService.notifications;
      _showStats = _settingsService.showStats;
      _trackMedications = _settingsService.trackMedications;
      _appVersion = '${packageInfo.version} "${AppConstants.appCodename}"';
    });
  }

  Future<void> _toggleSimpleMode(bool value) async {
    await _settingsService.setSimpleMode(value);
  }

  Future<void> _exportData() async {
    setState(() => _isExporting = true);

    try {
      // 1. Collect all meals and water data
      final allMeals = await _mealService.getAllMeals();
      final allWater = await _mealService.getAllWaterData();

      // 2. Convert to JSON
      final exportData = {
        'app': 'MealBox',
        'version': '1.2',
        'exportDate': DateTime.now().toIso8601String(),
        'simpleMode': _simpleMode,
        'themeMode':
            _settingsService.themeMode == ThemeMode.dark ? 'dark' : 'light',
        'notifications': _settingsService.notifications,
        'showStats': _settingsService.showStats,
        'trackMedications': _settingsService.trackMedications,
        'reminderTimes': _settingsService.reminderTimes,
        'safeFoods': _settingsService.safeFoods,
        if (_settingsService.hasCustomMealNames)
          'mealNames': _settingsService.mealNames,
        'waterData': allWater,
        'meals': allMeals.entries.map((entry) {
          return {
            'date': entry.key,
            'meals': entry.value.map((meal) => meal.toMap()).toList()
          };
        }).toList()
      };

      final jsonData = jsonEncode(exportData);

      // 3. Save locally
      final directory = await getApplicationDocumentsDirectory();
      final file = File(
          '${directory.path}/mealbox_backup_${DateTime.now().millisecondsSinceEpoch}.json');
      await file.writeAsString(jsonData);

      // 4. Share/Export (nicht blockierend, damit UI nicht hängt)
      Share.shareXFiles(
        [XFile(file.path)],
        text:
            'MealBox Backup - ${DateFormat('dd.MM.yyyy HH:mm').format(DateTime.now())}',
        subject: 'MealBox Daten Export',
      ).catchError((e) {
        return const ShareResult('', ShareResultStatus.unavailable);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.exportSuccess),
            backgroundColor: Colors.teal,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(AppLocalizations.of(context)!.exportFailed(e.toString())),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _importData() async {
    setState(() => _isImporting = true);

    try {
      // 1. Pick file
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (files.isEmpty) {
        setState(() => _isImporting = false);
        return;
      }

      final file = File(files.first.path!);
      final jsonString = await file.readAsString();
      final importData = jsonDecode(jsonString);

      // 2. Validation
      if (importData['app'] != 'MealBox') {
        throw Exception('Ungültige Backup-Datei');
      }

      // 3. Confirmation dialog
      final shouldImport = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppLocalizations.of(context)!.importDataConfirmTitle),
          content: Text(AppLocalizations.of(context)!.importDataConfirmDesc),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppLocalizations.of(context)!.cancel,
                  style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppLocalizations.of(context)!.importBtn,
                  style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );

      if (shouldImport != true) {
        setState(() => _isImporting = false);
        return;
      }

      final mealService = Provider.of<MealService>(context, listen: false);

      // Delete old data
      await mealService.clearAllData();

      // Import new data (Settings)
      if (importData['safeFoods'] != null) {
        await _settingsService
            .setSafeFoods((importData['safeFoods'] as List).cast<String>());
      }
      if (importData['mealNames'] != null) {
        await _settingsService
            .setMealNames((importData['mealNames'] as List).cast<String>());
      } else {
        await _settingsService.resetMealNames();
      }
      if (importData['waterData'] != null) {
        await mealService.importWaterData(
            Map<String, dynamic>.from(importData['waterData']));
      }

      // Import new data (Meals) — preserves all fields (energyLevel, tookMeds, ...)
      if (importData['meals'] != null) {
        final List<Meal> importedMeals = [];
        final Set<String> seenIds = {};

        for (final dayData in importData['meals']) {
          final meals = dayData['meals'] as List;

          for (final mealMap in meals) {
            try {
              final meal = Meal.fromMap(Map<String, dynamic>.from(mealMap));
              if (seenIds.add(meal.id)) {
                importedMeals.add(meal);
              }
            } catch (e) {
              debugPrint('Fehler beim Parsen einer Mahlzeit: $e');
            }
          }
        }

        await mealService.importMeals(importedMeals);
        debugPrint('✅ ${importedMeals.length} Mahlzeiten importiert');
      }

      // Import settings
      if (importData['simpleMode'] != null) {
        await _settingsService.setSimpleMode(importData['simpleMode']);
      }
      if (importData['themeMode'] != null) {
        await _settingsService.setThemeMode(importData['themeMode'] == 'dark'
            ? ThemeMode.dark
            : ThemeMode.light);
      }
      if (importData['notifications'] != null) {
        await _settingsService.setNotifications(importData['notifications']);
      }
      if (importData['showStats'] != null) {
        await _settingsService.setShowStats(importData['showStats']);
      }
      if (importData['trackMedications'] != null) {
        await _settingsService
            .setTrackMedications(importData['trackMedications']);
      }
      if (importData['reminderTimes'] is List &&
          (importData['reminderTimes'] as List).length == 3) {
        final times = (importData['reminderTimes'] as List)
            .map((e) => (e as num).toInt())
            .toList();
        for (var i = 0; i < 3; i++) {
          await _settingsService.setReminderTime(i, times[i]);
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.importSuccess),
          backgroundColor: Colors.teal,
          duration: Duration(seconds: 3),
        ),
      );

      // 6. Return to home screen and reset state
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(AppLocalizations.of(context)!.importFailed(e.toString())),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 5),
        ),
      );
    } finally {
      setState(() => _isImporting = false);
    }
  }

  Widget _reminderTile(int index, String label) {
    final times = _settingsService.reminderTimes;
    final time = TimeOfDay(hour: times[index] ~/ 60, minute: times[index] % 60);
    return ListTile(
      leading: Icon(Icons.schedule, color: Colors.teal),
      title: Text(label),
      subtitle: Text(time.format(context)),
      trailing: Icon(Icons.edit, size: 16, color: Colors.grey),
      onTap: () => _pickReminderTime(index, label),
    );
  }

  Future<void> _pickReminderTime(int index, String label) async {
    final times = _settingsService.reminderTimes;
    final current =
        TimeOfDay(hour: times[index] ~/ 60, minute: times[index] % 60);
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
      helpText: label,
    );
    if (picked == null) return;

    await _settingsService.setReminderTime(
        index, picked.hour * 60 + picked.minute);
    if (_notifications) {
      await NotificationService()
          .scheduleMealReminders(AppLocalizations.of(context)!);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.reminderUpdated),
          backgroundColor: Colors.teal,
        ),
      );
    }
  }

  Future<void> _clearAllData() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.clearDataConfirmTitle),
        content: Text(AppLocalizations.of(context)!.clearDataConfirmDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.cancel,
                style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.clearDataBtn,
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (shouldClear == true) {
      try {
        final mealService = Provider.of<MealService>(context, listen: false);
        await mealService.clearAllData(); // Calls notifyListeners()

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.clearDataSuccess),
            backgroundColor: Colors.teal,
            duration: Duration(seconds: 3),
          ),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
          (route) => false,
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                AppLocalizations.of(context)!.clearDataFailed(e.toString())),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.settings),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: Icon(Icons.accessibility_new, color: Colors.teal),
            title: Text(AppLocalizations.of(context)!.simpleMode),
            subtitle: Text(AppLocalizations.of(context)!.simpleModeDescSub),
            trailing: Switch(
              value: _simpleMode,
              onChanged: _toggleSimpleMode,
              activeColor: Colors.teal,
            ),
          ),
          Divider(),

          ListTile(
            leading: Icon(Icons.edit_note, color: Colors.teal),
            title: Text(AppLocalizations.of(context)!.renameMeals),
            subtitle: Text(AppLocalizations.of(context)!.renameMealsDesc),
            trailing:
                Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const MealNamesScreen()),
              );
            },
          ),
          Divider(),

          ListTile(
            leading: Icon(Icons.notifications, color: Colors.teal),
            title: Text(AppLocalizations.of(context)!.notifications),
            subtitle: Text(AppLocalizations.of(context)!.remindersDesc),
            trailing: Switch(
              value: _notifications,
              onChanged: (value) async {
                await _settingsService.setNotifications(value);
                if (value) {
                  await NotificationService().requestPermissions();
                  await NotificationService()
                      .scheduleMealReminders(AppLocalizations.of(context)!);
                } else {
                  await NotificationService().cancelAllNotifications();
                }
              },
              activeColor: Colors.teal,
            ),
          ),

          if (_notifications) ...[
            // Show test button only if notifications are enabled
            ListTile(
              leading: Icon(Icons.notification_add, color: Colors.teal),
              title: Text(AppLocalizations.of(context)!.testNotification),
              subtitle:
                  Text(AppLocalizations.of(context)!.testNotificationDesc),
              trailing: Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () async {
                await NotificationService()
                    .testNotification(AppLocalizations.of(context)!);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          AppLocalizations.of(context)!.testNotificationSent),
                      backgroundColor: Colors.teal,
                    ),
                  );
                }
              },
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text(
                AppLocalizations.of(context)!.reminderTimes,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
            ),
            _reminderTile(0, AppLocalizations.of(context)!.breakfastLabel),
            _reminderTile(1, AppLocalizations.of(context)!.lunchLabel),
            _reminderTile(2, AppLocalizations.of(context)!.dinnerLabel),
          ],
          Divider(),

          ListTile(
            leading: Icon(Icons.medication, color: Colors.teal),
            title: Text(AppLocalizations.of(context)!.medicationTracker),
            subtitle: Text(AppLocalizations.of(context)!.medicationTrackerDesc),
            trailing: Switch(
              value: _trackMedications,
              onChanged: (value) async {
                await _settingsService.setTrackMedications(value);
              },
              activeColor: Colors.teal,
            ),
          ),
          Divider(),

          ListTile(
            leading: Icon(Icons.bar_chart, color: Colors.teal),
            title: Text(AppLocalizations.of(context)!.weeklyStats),
            subtitle: Text(AppLocalizations.of(context)!.weeklyStatsDesc),
            trailing: Switch(
              value: _showStats,
              onChanged: (value) async {
                await _settingsService.setShowStats(value);
              },
              activeColor: Colors.teal,
            ),
          ),
          Divider(),

          Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              AppLocalizations.of(context)!.therapyExport,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.picture_as_pdf, color: Colors.redAccent),
            title: Text(AppLocalizations.of(context)!.exportPdf),
            subtitle: Text(AppLocalizations.of(context)!.exportPdfDesc),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () async {
              try {
                await ExportService().exportAsPdf();
              } catch (e) {
                if (mounted)
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text('Fehler: $e')));
              }
            },
          ),
          ListTile(
            leading: Icon(Icons.table_chart, color: Colors.green),
            title: Text(AppLocalizations.of(context)!.exportCsvName),
            subtitle: Text(AppLocalizations.of(context)!.exportCsvDesc),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () async {
              try {
                await ExportService().exportAsCsv();
              } catch (e) {
                if (mounted)
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text('Fehler: $e')));
              }
            },
          ),
          Divider(),

          Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              AppLocalizations.of(context)!.dataManagement,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
          ),

          ListTile(
            leading: _isExporting
                ? CircularProgressIndicator(color: Colors.teal, strokeWidth: 2)
                : Icon(Icons.backup, color: Colors.teal),
            title: Text(AppLocalizations.of(context)!.exportData),
            subtitle: Text(AppLocalizations.of(context)!.exportDataDesc),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: _isExporting ? null : _exportData,
          ),

          ListTile(
            leading: _isImporting
                ? CircularProgressIndicator(color: Colors.teal, strokeWidth: 2)
                : Icon(Icons.upload_file, color: Colors.teal),
            title: Text(AppLocalizations.of(context)!.importData),
            subtitle: Text(AppLocalizations.of(context)!.importDataDesc),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: _isImporting ? null : _importData,
          ),

          ListTile(
            leading: Icon(Icons.delete_forever, color: Colors.red),
            title: Text(AppLocalizations.of(context)!.deleteData,
                style: TextStyle(color: Colors.red)),
            subtitle: Text(AppLocalizations.of(context)!.clearDataWarn),
            trailing:
                Icon(Icons.arrow_forward_ios, size: 16, color: Colors.red),
            onTap: _clearAllData,
          ),
          Divider(),

          ListTile(
            leading: Icon(Icons.dark_mode, color: Colors.teal),
            title: Text(AppLocalizations.of(context)!.themeMode),
            subtitle: Text(AppLocalizations.of(context)!.darkModeDesc),
            trailing: Switch(
              value: _settingsService.themeMode == ThemeMode.dark,
              onChanged: (value) {
                _settingsService
                    .setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
              },
              activeColor: Colors.teal,
            ),
          ),

          ListTile(
            leading: Icon(Icons.security, color: Colors.teal),
            title: Text(AppLocalizations.of(context)!.privacy),
            subtitle: Text(AppLocalizations.of(context)!.privacyDesc),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(AppLocalizations.of(context)!.privacy),
                  content:
                      Text(AppLocalizations.of(context)!.privacyDialogText),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(AppLocalizations.of(context)!.ok),
                    ),
                  ],
                ),
              );
            },
          ),

          // Developer Links
          Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              AppLocalizations.of(context)!.developer,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.code, color: Colors.teal),
            title: Text(AppLocalizations.of(context)!.githubRepo),
            subtitle: Text(AppLocalizations.of(context)!.githubRepoDesc),
            trailing: Icon(Icons.open_in_new, size: 16, color: Colors.grey),
            onTap: () async {
              if (!await launchUrl(Uri.parse(AppConstants.githubRepoUrl),
                  mode: LaunchMode.externalApplication)) {
                if (context.mounted)
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(AppLocalizations.of(context)!.linkError)));
              }
            },
          ),
          ListTile(
            leading: Icon(Icons.language, color: Colors.teal),
            title: Text(AppLocalizations.of(context)!.devWebsite),
            subtitle: Text(AppLocalizations.of(context)!.devWebsiteDesc),
            trailing: Icon(Icons.open_in_new, size: 16, color: Colors.grey),
            onTap: () async {
              if (!await launchUrl(Uri.parse(AppConstants.developerWebsiteUrl),
                  mode: LaunchMode.externalApplication)) {
                if (context.mounted)
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(AppLocalizations.of(context)!.linkError)));
              }
            },
          ),
          Divider(),

          ListTile(
            leading: Icon(Icons.info, color: Colors.teal),
            title: Text(AppLocalizations.of(context)!.aboutApp),
            subtitle: Text(
                '${AppLocalizations.of(context)!.appVersion(_appVersion)} • Open Source'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'MealBox',
                applicationVersion: _appVersion,
                applicationLegalese: AppConstants.appLegalese,
                children: [
                  SizedBox(height: 20),
                  Text(
                    'Made with ❤️ for the neurodivergent community',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
