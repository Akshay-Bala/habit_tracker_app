import 'package:flutter/material.dart';
import 'package:habit_tracker/features/habits/widgets/animation_view.dart';

class HabitCard extends StatefulWidget {
  final Map<String, dynamic> habit;
  final VoidCallback onPin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onComplete;

  const HabitCard({
    super.key,
    required this.habit,
    required this.onPin,
    required this.onEdit,
    required this.onDelete,
    required this.onComplete,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _scale = Tween(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  void handleTap() async {
    final wasCompleted = widget.habit["isCompletedToday"] == true;
    await _controller.forward();
    await _controller.reverse();

    widget.onComplete();
    if (!wasCompleted) {
      showCompletionAnimation(context, color: Color(widget.habit["color"]));
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final habit = widget.habit;

    final icon = IconData(habit["icon"], fontFamily: 'MaterialIcons');
    final color = Color(habit["color"]);

    final isCompleted = habit["isCompletedToday"] == true;

    final subtitle = habit["frequency"] == "Everyday"
        ? "Everyday"
        : (habit["days"] as List? ?? []).join(", ");

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isCompleted ? color.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ScaleTransition(
            scale: _scale,
            child: GestureDetector(
              onTap: handleTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 22,
                width: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted ? Colors.green : Colors.transparent,
                  border: Border.all(
                    color: isCompleted ? Colors.green : Colors.grey.shade400,
                    width: 2,
                  ),
                ),
                child: isCompleted
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Icon(icon, color: color, size: 20),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit["title"],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: isCompleted ? Colors.grey : Colors.black,
                  ),
                ),

                if (subtitle.isNotEmpty ||
                    (habit["reminderOn"] == true &&
                        habit["reminderTimeFormatted"] != null))
                  Text(
                    "${subtitle.isNotEmpty ? subtitle : ""}"
                    "${habit["reminderOn"] == true && habit["reminderTimeFormatted"] != null ? " • ${habit["reminderTimeFormatted"]}" : ""}",
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
              ],
            ),
          ),

          GestureDetector(
            onTap: widget.onPin,
            child: Icon(
              habit['isPinned'] == true
                  ? Icons.push_pin
                  : Icons.push_pin_outlined,
              size: 18,
              color: habit['isPinned'] == true ? Colors.orange : Colors.grey,
            ),
          ),

          PopupMenuButton<String>(
            color: Colors.white,
            onSelected: (value) {
              if (value == "edit") widget.onEdit();
              if (value == "delete") widget.onDelete();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: "edit", child: Text("Edit")),
              const PopupMenuItem(value: "delete", child: Text("Delete")),
            ],
            icon: const Icon(Icons.more_vert, size: 18),
          ),
        ],
      ),
    );
  }
}
