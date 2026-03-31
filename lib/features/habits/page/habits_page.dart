import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:habit_tracker/core/constants/widget_scaffold_messenger.dart';
import 'package:habit_tracker/features/habits/provider/habits_provider.dart';
import 'package:habit_tracker/features/habits/widgets/add_habit_page.dart';
import 'package:habit_tracker/features/habits/widgets/habit_card.dart';
import 'package:habit_tracker/features/overall_habits/pages/overall_progress_page.dart';
import 'package:habit_tracker/shared/widgets/confirmation_dialog.dart';
import 'package:provider/provider.dart';

class HabitsPage extends StatefulWidget {
  const HabitsPage({super.key});

  @override
  State<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends State<HabitsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<HabitsProvider>(context, listen: false).loadHabits();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HabitsProvider>(context);
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Home"),
        actions: [
          InkWell(
            onTap: () {
              provider.clearSharedPreferences();
              setState(() {});
            },
            child: Text("Clear prefs"),
          ),
        ],
      ),
      floatingActionButton: SpeedDial(
        icon: Icons.add,
        activeIcon: Icons.close,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        activeForegroundColor: Colors.white,
        overlayOpacity: 0.4,
        spacing: 20,
        children: [
          SpeedDialChild(
            child: const Icon(Icons.add_task),
            label: 'Add Habit',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddHabitPage(isEdit: false),
                ),
              );
            },
          ),
          SpeedDialChild(
            child: const Icon(Icons.auto_graph_outlined),
            label: 'Overall Progress',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OverallProgressPage()),
              );
            },
          ),
        ],
      ),

      body: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(color: Colors.white),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: provider.searchController,
                decoration: InputDecoration(
                  hintText: "Search",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: provider.searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: provider.clearSearch,
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (_) => provider.searchHabits(),
              ),
            ),
            const SizedBox(height: 20),
            provider.filteredHabits.isEmpty
                ? const Center(child: Text("No habits added"))
                : Expanded(
                    child: ListView.builder(
                      itemCount: provider.filteredHabits.length,
                      padding: const EdgeInsets.all(12),
                      itemBuilder: (context, index) {
                        final habit = provider.filteredHabits[index];

                        final actualIndex = provider.habits.indexOf(habit);

                        return HabitCard(
                          onComplete: () =>
                              provider.toggleCompletion(actualIndex),
                          habit: habit,
                          onPin: () => provider.togglePin(actualIndex),
                          onDelete: () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => ConfirmationDialog(
                                title: "Delete this habit?",
                                confirmText: "Delete",
                                cancelText: "Cancel",
                                onCancel: () => Navigator.pop(context),
                                onConfirm: () async {
                                  await provider.deleteHabit(actualIndex);
                                  Navigator.pop(context);
                                  WidgetScaffoldMessenger.show(
                                    context: context,
                                    message: "Successfully Deleted",
                                    type: SnackBarType.success,
                                  );
                                },
                              ),
                            );
                          },
                          onEdit: () {
                            provider.setHabitForEdit(habit);

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddHabitPage(isEdit: true, habit: habit),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
