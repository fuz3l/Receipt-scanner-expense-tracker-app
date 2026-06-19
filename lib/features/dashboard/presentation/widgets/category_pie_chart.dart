import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class CategoryPieChart extends StatelessWidget {
  const CategoryPieChart({
    required this.categoryTotals,
    required this.selectedCategory,
    required this.onCategorySelected,
    super.key,
  });

  final Map<String, double> categoryTotals;
  final String? selectedCategory;
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final entries = categoryTotals.entries.toList();
    if (entries.isEmpty) {
      return const SizedBox(
        height: 160,
        child: Center(child: Text('No category data')),
      );
    }

    return SizedBox(
      height: 220,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 42,
          pieTouchData: PieTouchData(
            touchCallback: (event, response) {
              if (!event.isInterestedForInteractions) return;
              final index = response?.touchedSection?.touchedSectionIndex;
              if (index == null || index < 0 || index >= entries.length) {
                return;
              }
              final category = entries[index].key;
              onCategorySelected(
                selectedCategory == category ? null : category,
              );
            },
          ),
          sections: [
            for (var index = 0; index < entries.length; index++)
              PieChartSectionData(
                value: entries[index].value,
                title: entries[index].key,
                radius: selectedCategory == entries[index].key ? 70 : 62,
                color: _chartColor(index),
                titleStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
          ],
        ),
      ),
    );
  }

  Color _chartColor(int index) {
    const colors = [
      Color(0xFF22C55E),
      Color(0xFF38BDF8),
      Color(0xFFF59E0B),
      Color(0xFFEF4444),
      Color(0xFFA78BFA),
      Color(0xFF14B8A6),
      Color(0xFFF97316),
    ];
    return colors[index % colors.length];
  }
}
