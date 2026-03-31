import 'package:flutter/material.dart';
import 'package:habit_tracker/features/habits/provider/habits_provider.dart';
import 'package:provider/provider.dart';

Future<IconData?> showIcons(BuildContext context) async {
  final provider = Provider.of<HabitsProvider>(context, listen: false);

  final icons = [
    Icons.check,
    Icons.fitness_center,
    Icons.book,
    Icons.self_improvement,
    Icons.run_circle,
    Icons.water_drop,
    Icons.nightlight,
    Icons.alarm,
    Icons.code,
    Icons.star,
    Icons.favorite,
    Icons.school,
    Icons.work,
    Icons.sports_soccer,
    Icons.music_note,
    Icons.brush,
    Icons.camera_alt,
    Icons.fastfood,
  ];

  return await showModalBottomSheet<IconData>(
    context: context,
    builder: (_) {
      return Container(
        padding: const EdgeInsets.all(16),
        height: 300,
        decoration: BoxDecoration(color: Colors.white),
        child: GridView.builder(
          itemCount: icons.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            final icon = icons[index];
            final isSelected = provider.selectedIcon == icon;

            return GestureDetector(
              onTap: () {
                Navigator.pop(context, icon);
              },
              child: CircleAvatar(
                backgroundColor: isSelected
                    ? provider.selectedColor
                    : Colors.grey[200],
                child: Icon(
                  icon,
                  color: isSelected ? Colors.white : Colors.black,
                ),
              ),
            );
          },
        ),
      );
    },
  );
}
