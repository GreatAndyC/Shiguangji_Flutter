import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

// MARK: - Stats View
class StatsView extends StatefulWidget {
  const StatsView({super.key});

  @override
  State<StatsView> createState() => _StatsViewState();
}

class _StatsViewState extends State<StatsView> {
  WeightChartTimeRange _selectedTimeRange = WeightChartTimeRange.month;
  DateTime? _selectedDate;
  double? _selectedWeight;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('统计'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          children: [
            // 数据看板
            _buildStatsBoard(),
            const SizedBox(height: 24),
            // 体重趋势图表
            _buildWeightChartSection(),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsBoard() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              title: 'BMI 指数',
              value: '22.5',
              unit: '正常',
              icon: Icons.favorite,
              color: Colors.green,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              title: '距目标',
              value: '5.0',
              unit: 'kg',
              icon: Icons.flag,
              color: Colors.purple,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              title: '基础代谢',
              value: '1500',
              unit: 'kcal',
              icon: Icons.local_fire_department,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightChartSection() {
    return Column(
      children: [
        // 时间范围选择器
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Text('体重趋势', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              SegmentedButton<WeightChartTimeRange>(
                segments: WeightChartTimeRange.values.map((range) {
                  return ButtonSegment(value: range, label: Text(range.rawValue));
                }).toList(),
                selected: {_selectedTimeRange},
                onSelectionChanged: (selection) {
                  setState(() => _selectedTimeRange = selection.first);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // 图表
        Container(
          height: 300,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              // 当前数据信息
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('最新体重', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        children: const [
                          Text('70.0', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.orange)),
                          Text(' kg', style: TextStyle(fontSize: 14, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  // 趋势指示器
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.arrow_downward, size: 14, color: Colors.green),
                        Text('-0.5 kg', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // 图表
              Expanded(
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) {
                            return Text(value.toInt().toString(), style: const TextStyle(fontSize: 10, color: Colors.grey));
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            return Text('${value.toInt()}/M', style: const TextStyle(fontSize: 10, color: Colors.grey));
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: [
                          const FlSpot(1, 70),
                          const FlSpot(5, 69.5),
                          const FlSpot(10, 70.2),
                          const FlSpot(15, 69.8),
                          const FlSpot(20, 70.0),
                          const FlSpot(25, 69.5),
                          const FlSpot(30, 70.0),
                        ],
                        isCurved: true,
                        color: Colors.orange,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: Colors.orange.withOpacity(0.1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 4),
              Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(unit, style: TextStyle(fontSize: 11, color: color)),
        ],
      ),
    );
  }
}

// MARK: - Weight Chart Time Range
enum WeightChartTimeRange {
  week('周'),
  month('月'),
  year('年'),
  all('全部');

  final String rawValue;
  const WeightChartTimeRange(this.rawValue);
}
