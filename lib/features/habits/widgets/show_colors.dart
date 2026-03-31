import 'package:flutter/material.dart';

Future<Color?> showColors(BuildContext context) async {
  final colors = [
    Colors.green,
    Colors.blue,
    Colors.orange,
    Colors.purple,
    Colors.red,
    Colors.teal,
    Colors.indigo,
    Colors.pink,
    Colors.brown,
    Colors.cyan,
    Colors.amber,
    Colors.deepOrange,
  ];

  return await showModalBottomSheet<Color>(
    context: context,
    builder: (_) {
      return Container(
        padding: const EdgeInsets.all(16),
        height: 300,
        decoration: BoxDecoration(color: Colors.white),
        child: GridView.builder(
          itemCount: colors.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            final color = colors[index];

            return GestureDetector(
              onTap: () {
                Navigator.pop(context, color);
              },
              child: CircleAvatar(backgroundColor: color),
            );
          },
        ),
      );
    },
  );
}
