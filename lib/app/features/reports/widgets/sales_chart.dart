import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class SalesChart extends StatelessWidget {

  final List<double> sales;

  const SalesChart({
    super.key,
    required this.sales,
  });

  @override
  Widget build(BuildContext context) {

    return SizedBox(
      height: 200,

      child: LineChart(

        LineChartData(

          borderData: FlBorderData(show: false),

          gridData: FlGridData(show: true),

          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {

                  const days = [
                    "Mon",
                    "Tue",
                    "Wed",
                    "Thu",
                    "Fri",
                    "Sat",
                    "Sun"
                  ];

                  if (value.toInt() >= days.length) {
                    return const Text("");
                  }

                  return Text(days[value.toInt()]);
                },
              ),
            ),
          ),

          lineBarsData: [

            LineChartBarData(

              isCurved: true,

              spots: sales
                  .asMap()
                  .entries
                  .map(
                    (e) => FlSpot(
                  e.key.toDouble(),
                  e.value,
                ),
              )
                  .toList(),

            ),
          ],
        ),
      ),
    );
  }
}