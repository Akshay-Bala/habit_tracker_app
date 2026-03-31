import 'package:flutter/material.dart';
import 'package:habit_tracker/features/habits/widgets/show_colors.dart';
import 'package:habit_tracker/features/habits/widgets/show_icons.dart';
import 'package:habit_tracker/features/habits/provider/habits_provider.dart';
import 'package:provider/provider.dart';

class AddHabitPage extends StatefulWidget {
  final bool isEdit;
  final Map<String, dynamic>? habit;
  const AddHabitPage({super.key, this.isEdit = false, this.habit});

  @override
  State<AddHabitPage> createState() => _AddHabitPageState();
}

class _AddHabitPageState extends State<AddHabitPage> {
  @override
  void initState() {
    super.initState();

    final provider = context.read<HabitsProvider>();

    if (widget.isEdit && widget.habit != null) {
      final habit = widget.habit!;

      provider.titleController.text = habit["title"];
      provider.descController.text = habit["description"] ?? "";

      provider.selectedIcon = IconData(
        habit["icon"],
        fontFamily: 'MaterialIcons',
      );
      provider.selectedColor = Color(habit["color"]);

      provider.frequency = habit["frequency"];
      provider.selectedDays = List<String>.from(habit["days"] ?? []);

      provider.isReminderOn = habit["reminderOn"] ?? false;
    } else {
      provider.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HabitsProvider>(context);
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(title: const Text("Add Habit"), centerTitle: true),
      body: Container(
        height: size.height,
        width: size.width,
        decoration: BoxDecoration(color: Colors.white),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: provider.addHabitFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: provider.selectedColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: provider.selectedColor,
                        child: Icon(
                          provider.selectedIcon,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          provider.titleController.text.isEmpty
                              ? "Your Habit"
                              : provider.titleController.text,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                _sectionTitle("Habit Info"),
                const SizedBox(height: 10),

                _textField(
                  controller: provider.titleController,
                  hint: "Habit Title",
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Habit title is required";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                _textField(
                  controller: provider.descController,
                  hint: "Description",
                ),

                const SizedBox(height: 20),

                _sectionTitle("Customization"),
                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: _cardDecoration(),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text("Select Icon"),
                        trailing: CircleAvatar(
                          backgroundColor: provider.selectedColor,
                          child: Icon(
                            provider.selectedIcon,
                            color: Colors.white,
                          ),
                        ),
                        onTap: () async {
                          final icon = await showIcons(context);
                          if (icon != null) provider.setIcon(icon);
                        },
                      ),
                      const Divider(),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text("Select Color"),
                        trailing: CircleAvatar(
                          backgroundColor: provider.selectedColor,
                        ),
                        onTap: () async {
                          final color = await showColors(context);
                          if (color != null) provider.setColor(color);
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                _sectionTitle("Frequency"),
                const SizedBox(height: 10),

                Container(
                  decoration: _cardDecoration(),
                  child: Column(
                    children: [
                      RadioListTile(
                        title: const Text("Everyday"),
                        value: "Everyday",
                        groupValue: provider.frequency,
                        onChanged: (value) => provider.setFrequency(value!),
                      ),
                      RadioListTile(
                        title: const Text("Specific Days"),
                        value: "Custom",
                        groupValue: provider.frequency,
                        onChanged: (value) => provider.setFrequency(value!),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                if (provider.frequency == "Custom")
                  Wrap(
                    spacing: 8,
                    children: provider.weekDays.map((day) {
                      final isSelected = provider.selectedDays.contains(day);

                      return ChoiceChip(
                        label: Text(day),
                        selected: isSelected,
                        selectedColor: provider.selectedColor,
                        onSelected: (_) => provider.toggleDay(day),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 10),
                _sectionTitle("Set Remainder"),
                const SizedBox(height: 10),
                Container(
                  decoration: _cardDecoration(),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text("Set Reminder"),
                        value: provider.isReminderOn,
                        onChanged: (value) {
                          provider.toggleReminder(value);
                        },
                      ),

                      if (provider.isReminderOn) ...[
                        const Divider(),

                        ListTile(
                          title: const Text("Select Time"),
                          trailing: Text(
                            provider.reminderTime == null
                                ? "Choose"
                                : provider.reminderTime!.format(context),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          onTap: () async {
                            final pickedTime = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now(),
                            );

                            if (pickedTime != null) {
                              provider.setReminderTime(pickedTime);
                            }
                          },
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      if (widget.isEdit) {
                        await provider.updateHabit(
                          widget.habit!["id"],
                          context,
                        );
                      } else {
                        await provider.saveHabit(context);
                      }
                    },
                    child: provider.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            widget.isEdit ? "Update Habit" : "Add Habit",
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,

        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade200),
    );
  }
}
