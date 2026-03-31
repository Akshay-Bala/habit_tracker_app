import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:habit_tracker/features/overall_habits/provider/overall_progress_provider.dart';
import 'package:provider/provider.dart';

class OverallProgressPage extends StatefulWidget {
  const OverallProgressPage({super.key});

  @override
  State<OverallProgressPage> createState() => _OverallProgressPageState();
}

class _OverallProgressPageState extends State<OverallProgressPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<OverallProgressProvider>(
        context,
        listen: false,
      ).calculateProgress(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OverallProgressProvider>(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(title: Text("Overall Progress")),
      body: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(color: Colors.white),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: provider.totalHabits == 0
              ? const Center(child: Text("No Habits found"))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _summaryCards(provider),
                      const SizedBox(height: 20),
                      _pieChart(provider),
                      const SizedBox(height: 20),
                      _barChart(provider),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _summaryCards(OverallProgressProvider p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _card("Daily", p.dailyDone, Colors.green, ProgressType.daily),
        _card("Weekly", p.weeklyDone, Colors.blue, ProgressType.weekly),
        _card("Monthly", p.monthlyDone, Colors.orange, ProgressType.monthly),
      ],
    );
  }

  Widget _card(String title, int value, Color color, ProgressType type) {
    final provider = Provider.of<OverallProgressProvider>(context);
    final isSelected = provider.selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => provider.setType(type),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 5),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isSelected
                  ? [color, color]
                  : [color.withOpacity(0.5), color.withOpacity(0.3)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(title, style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 8),
              Text(
                value.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pieChart(OverallProgressProvider p) {
    final value = p.selectedValue;
    final remaining = p.totalHabits - value;
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              "${p.selectedType.name.toUpperCase()} Progress",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                      value: value.toDouble(),
                      color: Colors.green,
                      title: "Done",
                    ),
                    PieChartSectionData(
                      value: remaining.toDouble(),
                      color: Colors.grey,
                      title: "Pending",
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barChart(OverallProgressProvider p) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Progress",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  barGroups: [
                    _bar(0, p.selectedValue, Colors.green),
                    _bar(1, p.totalHabits, Colors.grey),
                  ],
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(value == 0 ? "Done" : "Total");
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _bar(int x, int value, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: value.toDouble(),
          color: color,
          width: 18,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }
}
