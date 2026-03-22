import 'package:flutter/material.dart';

// MARK: - Daily Activity Carousel View
class DailyActivityCarouselView extends StatefulWidget {
  final DateTime date;
  final VoidCallback onAddExercise;
  final VoidCallback onAddWater;

  const DailyActivityCarouselView({
    super.key,
    required this.date,
    required this.onAddExercise,
    required this.onAddWater,
  });

  @override
  State<DailyActivityCarouselView> createState() => _DailyActivityCarouselViewState();
}

class _DailyActivityCarouselViewState extends State<DailyActivityCarouselView> {
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PageView(
            onPageChanged: (index) => setState(() => _currentPage = index),
            children: [
              // Card 1: Water
              WaterTrackerCard(date: widget.date),
              // Card 2: Exercise
              _ExerciseCard(
                date: widget.date,
                onAddExercise: widget.onAddExercise,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Custom Page Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(2, (index) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: _currentPage == index ? 10 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: _currentPage == index ? Colors.orange : Colors.grey.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
            );
          }),
        ),
      ],
    );
  }
}

// MARK: - Water Tracker Card
class WaterTrackerCard extends StatelessWidget {
  final DateTime date;

  const WaterTrackerCard({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text(
                '今日饮水',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Spacer(),
              Text(
                '0 ml',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.cyan),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.water_drop, size: 48, color: Colors.grey.withOpacity(0.5)),
                  const SizedBox(height: 8),
                  const Text(
                    '暂无饮水记录',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// MARK: - Exercise Card
class _ExerciseCard extends StatelessWidget {
  final DateTime date;
  final VoidCallback onAddExercise;

  const _ExerciseCard({
    required this.date,
    required this.onAddExercise,
  });

  bool get _isToday {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _isToday ? '今日运动' : '${date.month}月${date.day}日 运动',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              const Text(
                '0 kcal',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: InkWell(
              onTap: onAddExercise,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.directions_run, size: 48, color: Colors.grey.withOpacity(0.5)),
                    const SizedBox(height: 8),
                    Text(
                      _isToday ? '暂无运动记录，去动一动吧！' : '该日期暂无运动记录',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// MARK: - Exercise Row
class ExerciseRow extends StatelessWidget {
  final String name;
  final String duration;
  final int calories;

  const ExerciseRow({
    super.key,
    required this.name,
    required this.duration,
    required this.calories,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(name, style: const TextStyle(fontSize: 14)),
        const Spacer(),
        Text(duration, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(width: 8),
        Text('$calories kcal', style: const TextStyle(fontSize: 12, color: Colors.green)),
      ],
    );
  }
}
