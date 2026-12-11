import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../models/meal.dart';
import 'package:mealbox/l10n/generated/app_localizations.dart';

class MealListTile extends StatelessWidget {
  final Meal meal;
  final Function(Meal) onDelete;
  final bool showDate;

  const MealListTile({
    Key? key,
    required this.meal,
    required this.onDelete,
    this.showDate = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 15, vertical: 6),
      child: ListTile(
        leading: meal.imagePath != null
            ? GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => Dialog(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(File(meal.imagePath!)),
                      ),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(meal.imagePath!),
                    width: 45,
                    height: 45,
                    fit: BoxFit.cover,
                  ),
                ),
              )
            : Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getMealColor(meal.type).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  _getMealIcon(meal.type),
                  color: _getMealColor(meal.type),
                ),
              ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                '${meal.type}${showDate ? ' (${meal.dateKey})' : ''}',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: meal.isLoggedLate ? Theme.of(context).colorScheme.onSurfaceVariant : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            if (meal.tookMeds == true)
              Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.medication,
                  color: Colors.red[400],
                  size: 18,
                ),
              ),
            if (meal.isLoggedLate)
              Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.access_time,
                  color: Colors.orange,
                  size: 18,
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.timeAt(meal.timeString)),
            if (meal.energyLevel != null)
              Text(
                meal.energyLevel!,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            if (meal.isLoggedLate)
              Text(
                AppLocalizations.of(context)!.loggedLate,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange,
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => onDelete(meal),
        ),
      ),
    );
  }

  IconData _getMealIcon(String type) {
    final lower = type.toLowerCase();
    if (lower.contains('frühstück') ||
        lower.contains('breakfast') ||
        lower.contains('desayuno') ||
        lower.contains('petit-déjeuner') ||
        type.contains('🍳')) {
      return Icons.breakfast_dining;
    }
    if (lower.contains('mittag') ||
        lower.contains('lunch') ||
        lower.contains('almuerzo') ||
        lower.contains('déjeuner') ||
        type.contains('🥗')) {
      return Icons.lunch_dining;
    }
    if (lower.contains('abend') ||
        lower.contains('dinner') ||
        lower.contains('cena') ||
        lower.contains('dîner') ||
        type.contains('🍽')) {
      return Icons.dinner_dining;
    }
    if (lower.contains('snack') ||
        lower.contains('collation') ||
        type.contains('🍎')) {
      return Icons.cookie;
    }
    return Icons.restaurant;
  }

  Color _getMealColor(String type) {
    final lower = type.toLowerCase();
    if (lower.contains('frühstück') ||
        lower.contains('breakfast') ||
        lower.contains('desayuno') ||
        lower.contains('petit-déjeuner') ||
        type.contains('🍳')) {
      return Colors.orange;
    }
    if (lower.contains('mittag') ||
        lower.contains('lunch') ||
        lower.contains('almuerzo') ||
        lower.contains('déjeuner') ||
        type.contains('🥗')) {
      return Colors.green;
    }
    if (lower.contains('abend') ||
        lower.contains('dinner') ||
        lower.contains('cena') ||
        lower.contains('dîner') ||
        type.contains('🍽')) {
      return Colors.blue;
    }
    if (lower.contains('snack') ||
        lower.contains('collation') ||
        type.contains('🍎')) {
      return Colors.red;
    }
    return Colors.teal;
  }
}