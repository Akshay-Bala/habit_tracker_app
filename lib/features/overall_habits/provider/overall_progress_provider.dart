import 'package:flutter/cupertino.dart';
import 'package:habit_tracker/features/habits/provider/habits_provider.dart';
import 'package:provider/provider.dart';

enum ProgressType { daily, weekly, monthly }

class OverallProgressProvider extends ChangeNotifier {
  int dailyDone = 0;
  int weeklyDone = 0;
  int monthlyDone = 0;
  int totalHabits = 0;

  ProgressType selectedType = ProgressType.daily;

  void setType(ProgressType type) {
    selectedType = type;
    notifyListeners();
  }

  int get selectedValue {
    switch (selectedType) {
      case ProgressType.daily:
        return dailyDone;
      case ProgressType.weekly:
        return weeklyDone;
      case ProgressType.monthly:
        return monthlyDone;
    }
  }

  void calculateProgress(BuildContext context) {
    final habitsProvider = Provider.of<HabitsProvider>(context, listen: false);
    final habits = habitsProvider.habits;

    final today = DateTime.now();
    final todayStr = today.toIso8601String().split("T").first;

    dailyDone = 0;
    weeklyDone = 0;
    monthlyDone = 0;
    totalHabits = habits.length;

    for (var habit in habits) {
      final lastDate = habit['lastCompletedDate'];
      if (lastDate == null) continue;

      final completedDate = DateTime.parse(lastDate);
      if (lastDate == todayStr) dailyDone++;
      if (today.difference(completedDate).inDays <= 7) weeklyDone++;
      if (today.difference(completedDate).inDays <= 30) monthlyDone++;
    }
    notifyListeners();
  }
}
