import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:habit_tracker/core/constants/widget_scaffold_messenger.dart';
import 'package:habit_tracker/core/service/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HabitsProvider extends ChangeNotifier {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController searchController = TextEditingController();

  final GlobalKey<FormState> addHabitFormKey = GlobalKey<FormState>();

  bool isLoading = false;
  bool isReminderOn = false;
  bool isDeleting = false;

  TimeOfDay? reminderTime;

  Timer? _debounce;

  IconData selectedIcon = Icons.person;
  Color selectedColor = Colors.black54;

  String frequency = "Everyday";

  List<String> selectedDays = [];
  List<Map<String, dynamic>> habits = [];

  List<Map<String, dynamic>> _filteredHabits = [];
  List<Map<String, dynamic>> get filteredHabits =>
      searchController.text.isEmpty ? habits : _filteredHabits;

  final List<String> weekDays = [
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun",
  ];

  void setIcon(IconData icon) {
    selectedIcon = icon;
    notifyListeners();
  }

  void setColor(Color color) {
    selectedColor = color;
    notifyListeners();
  }

  void setFrequency(String value) {
    frequency = value;
    notifyListeners();
  }

  void toggleDay(String day) {
    if (selectedDays.contains(day)) {
      selectedDays.remove(day);
    } else {
      selectedDays.add(day);
    }
    notifyListeners();
  }

  void clearSearch() {
    searchController.clear();
    _filteredHabits = [];
    notifyListeners();
  }

  void toggleReminder(bool value) {
    isReminderOn = value;
    notifyListeners();
  }

  void setReminderTime(TimeOfDay time) {
    reminderTime = time;
    notifyListeners();
  }

  void clear() {
    titleController.clear();
    descController.clear();
    selectedIcon = Icons.person;
    selectedColor = Colors.black54;
    selectedDays.clear();
    reminderTime = null;
    isReminderOn = false;
    frequency = "Everyday";
    notifyListeners();
  }

  Future<void> loadHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList("habits") ?? [];
    habits = data.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
    for (var habit in habits) {
      await NotificationService().scheduleHabitNotification(habit);
    }
    sortHabits();
    notifyListeners();
  }

  void searchHabits() {
    final query = searchController.text.toLowerCase();
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (query.isEmpty) {
        _filteredHabits = [];
      } else {
        _filteredHabits = habits.where((habit) {
          final title = habit['title'].toString().toLowerCase();
          return title.contains(query);
        }).toList();
      }
      notifyListeners();
    });
  }

  Future<void> deleteHabit(int index) async {
    isDeleting = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await Future.delayed(const Duration(milliseconds: 500));
    habits.removeAt(index);
    List<String> habitsList = habits.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList("habits", habitsList);
    isDeleting = false;
    notifyListeners();
  }

  Future<void> saveHabit(BuildContext context) async {
    if (isLoading) return;
    if (!addHabitFormKey.currentState!.validate()) return;
    try {
      isLoading = true;
      notifyListeners();
      final prefs = await SharedPreferences.getInstance();
      List<String> habitsList = prefs.getStringList("habits") ?? [];
      final newHabit = {
        "id": DateTime.now().millisecondsSinceEpoch.toString(),
        "title": titleController.text.trim(),
        "description": descController.text.trim(),
        "icon": selectedIcon.codePoint,
        "color": selectedColor.value,
        "frequency": frequency,
        "days": frequency == "Custom" ? List.from(selectedDays) : [],
        "reminderOn": isReminderOn,
        "reminderTime": reminderTime != null
            ? "${reminderTime!.hour}:${reminderTime!.minute}"
            : null,
        "reminderTimeFormatted": reminderTime != null
            ? reminderTime!.format(context)
            : null,
        "isPinned": false,
        "pinnedAt": null,
        "isCompletedToday": false,
        "lastCompletedDate": null,
        "createdAt": DateTime.now().toIso8601String(),
      };

      habitsList.add(jsonEncode(newHabit));
      await prefs.setStringList("habits", habitsList);
      habits.add(newHabit);
      await NotificationService().scheduleHabitNotification(newHabit);
      sortHabits();
      notifyListeners();
      WidgetScaffoldMessenger.show(
        context: context,
        message: "Habit Saved Successfully",
        type: SnackBarType.success,
      );
      Navigator.pop(context);
      clear();
    } catch (e) {
      debugPrint("Error saving habit: $e");
      WidgetScaffoldMessenger.show(
        context: context,
        message: "Failed to Save",
        type: SnackBarType.success,
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleCompletion(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split("T").first;
    bool isCompleted = habits[index]["isCompletedToday"] ?? false;
    if (isCompleted) {
      habits[index]["isCompletedToday"] = false;
      habits[index]["lastCompletedDate"] = null;
    } else {
      habits[index]["isCompletedToday"] = true;
      habits[index]["lastCompletedDate"] = today;
    }
    await prefs.setStringList(
      "habits",
      habits.map((e) => jsonEncode(e)).toList(),
    );
    notifyListeners();
  }

  Future<void> updateHabit(String id, BuildContext context) async {
    if (!addHabitFormKey.currentState!.validate()) return;
    isLoading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final index = habits.indexWhere((h) => h["id"] == id);
    if (index != -1) {
      habits[index] = {
        "id": id,
        "title": titleController.text.trim(),
        "description": descController.text.trim(),
        "icon": selectedIcon.codePoint,
        "color": selectedColor.value,
        "frequency": frequency,
        "days": frequency == "Custom" ? List.from(selectedDays) : [],
        "reminderOn": isReminderOn,
        "reminderTime": reminderTime != null
            ? "${reminderTime!.hour}:${reminderTime!.minute}"
            : null,
        "reminderTimeFormatted": reminderTime != null
            ? reminderTime!.format(context)
            : null,
        "isPinned": habits[index]["isPinned"],
        "pinnedAt": habits[index]["pinnedAt"],
        "createdAt": habits[index]["createdAt"],
      };
    }
    await prefs.setStringList(
      "habits",
      habits.map((e) => jsonEncode(e)).toList(),
    );
    isLoading = false;
    notifyListeners();
    Navigator.pop(context);
    WidgetScaffoldMessenger.show(
      context: context,
      message: "Habit Updated Successfully",
      type: SnackBarType.success,
    );
    clear();
  }

  void setHabitForEdit(Map<String, dynamic> habit) {
    titleController.text = habit["title"];
    descController.text = habit["description"] ?? "";
    selectedIcon = IconData(habit["icon"], fontFamily: 'MaterialIcons');
    selectedColor = Color(habit["color"]);
    frequency = habit["frequency"];
    selectedDays = List<String>.from(habit["days"] ?? []);
    isReminderOn = habit["reminderOn"] ?? false;
    if (habit["reminderOn"] == true && habit["reminderTime"] != null) {
      final parts = habit["reminderTime"].split(":");
      reminderTime = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    } else {
      reminderTime = null;
    }
    notifyListeners();
  }

  Future<void> togglePin(int index) async {
    final prefs = await SharedPreferences.getInstance();
    bool current = habits[index]['isPinned'] ?? false;
    habits[index]['isPinned'] = !current;
    if (!current) {
      habits[index]['pinnedAt'] = DateTime.now().toIso8601String();
    } else {
      habits[index]['pinnedAt'] = null;
    }
    List<String> habitsList = habits.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList("habits", habitsList);
    sortHabits();
    notifyListeners();
  }

  void sortHabits() {
    habits.sort((a, b) {
      bool aPinned = a['isPinned'] ?? false;
      bool bPinned = b['isPinned'] ?? false;
      if (aPinned && bPinned) {
        return DateTime.parse(
          b['pinnedAt'],
        ).compareTo(DateTime.parse(a['pinnedAt']));
      }
      if (aPinned) return -1;
      if (bPinned) return 1;
      return DateTime.parse(
        b['createdAt'],
      ).compareTo(DateTime.parse(a['createdAt']));
    });
  }

  Future<void> clearSharedPreferences() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
