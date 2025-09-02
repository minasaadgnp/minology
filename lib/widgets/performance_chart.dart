// lib/widgets/performance_chart.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PerformanceChart extends StatelessWidget {
  final List<DocumentSnapshot> results;

  const PerformanceChart({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    // عرض آخر 10 نتائج فقط، أو أقل إذا كان العدد لا يسمح
    final recentResults = results.take(10).toList().reversed.toList();

    final List<FlSpot> spots = [];
    for (int i = 0; i < recentResults.length; i++) {
      final result = recentResults[i].data() as Map<String, dynamic>;
      final score = (result['score'] as num).toDouble();
      final total = (result['totalQuestions'] as num).toDouble();
      final percentage = total > 0 ? (score / total) * 100 : 0.0;
      spots.add(FlSpot(i.toDouble(), percentage));
    }

    return AspectRatio(
      aspectRatio: 1.7,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: const Color(0xff232d37), // لون خلفية المخطط
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: true,
                getDrawingHorizontalLine: (value) {
                  return const FlLine(color: Color(0xff37434d), strokeWidth: 1);
                },
                getDrawingVerticalLine: (value) {
                  return const FlLine(color: Color(0xff37434d), strokeWidth: 1);
                },
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) {
                      return Text('الاختبار ${value.toInt() + 1}', style: const TextStyle(color: Colors.white, fontSize: 10));
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) {
                      if (value % 20 == 0) { // عرض الأرقام كل 20 درجة
                        return Text('${value.toInt()}%', style: const TextStyle(color: Colors.white, fontSize: 10));
                      }
                      return const Text('');
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: true, border: Border.all(color: const Color(0xff37434d), width: 1)),
              minX: 0,
              maxX: spots.length.toDouble() - 1,
              minY: 0,
              maxY: 100,
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  gradient: const LinearGradient(colors: [Colors.cyan, Colors.blue]),
                  barWidth: 5,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [Colors.cyan.withOpacity(0.3), Colors.blue.withOpacity(0.3)],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}