import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/custom_charts.dart';

class ActivitySummaryScreen extends StatefulWidget {
  const ActivitySummaryScreen({Key? key}) : super(key: key);

  @override
  State<ActivitySummaryScreen> createState() => _ActivitySummaryScreenState();
}

class _ActivitySummaryScreenState extends State<ActivitySummaryScreen> {
  String _activeFilter = 'This Week';

  // Interactive filter details
  final Map<String, List<double>> _stepsData = {
    'Today': [2000, 3500, 4200, 5800, 7245],
    'This Week': [8000, 10450, 8900, 6100, 11200, 9400, 7245],
    'This Month': [6500, 8000, 9200, 7800, 11000, 8400, 12000, 9800, 10500, 7245],
  };

  final Map<String, List<double>> _caloriesData = {
    'Today': [120, 200, 290, 340, 450],
    'This Week': [350, 480, 420, 290, 530, 410, 450],
    'This Month': [310, 380, 450, 410, 500, 390, 550, 480, 490, 450],
  };

  final Map<String, List<double>> _workoutsData = {
    'Today': [0, 1, 1, 1, 2],
    'This Week': [1, 2, 1, 0, 2, 1, 1],
    'This Month': [1, 1, 2, 0, 1, 1, 2, 1, 0, 1],
  };

  final Map<String, List<String>> _labels = {
    'Today': ['8 AM', '11 AM', '2 PM', '5 PM', '8 PM'],
    'This Week': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    'This Month': ['May 1', 'May 5', 'May 10', 'May 15', 'May 20', 'May 25', 'May 30'],
  };

  @override
  Widget build(BuildContext context) {
    final steps = _stepsData[_activeFilter] ?? [];
    final calories = _caloriesData[_activeFilter] ?? [];
    final workouts = _workoutsData[_activeFilter] ?? [];
    final labels = _labels[_activeFilter] ?? [];

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter dropdown
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: DropdownButton<String>(
                  value: _activeFilter,
                  dropdownColor: AppTheme.darkBgSecondary,
                  underline: const SizedBox(),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70),
                  items: ['Today', 'This Week', 'This Month']
                      .map((String val) => DropdownMenuItem<String>(
                            value: val,
                            child: Text(
                              val,
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ))
                      .toList(),
                  onChanged: (newVal) {
                    if (newVal != null) {
                      setState(() {
                        _activeFilter = newVal;
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Steps Metric Card
            _buildChartSection(
              title: 'Steps',
              value: _activeFilter == 'Today' ? '7,245' : '52,345',
              unit: 'Steps total',
              chartColor: AppTheme.neonGreen,
              chart: SleekSparklineChart(
                values: steps,
                labels: labels,
                lineColor: AppTheme.neonGreen,
              ),
            ),
            const SizedBox(height: 20),

            // Calories Metric Card
            _buildChartSection(
              title: 'Calories',
              value: _activeFilter == 'Today' ? '450' : '2,930',
              unit: 'kcal burned',
              chartColor: AppTheme.neonPink,
              chart: SleekSparklineChart(
                values: calories,
                labels: labels,
                lineColor: AppTheme.neonPink,
              ),
            ),
            const SizedBox(height: 20),

            // Workouts Metric Card
            _buildChartSection(
              title: 'Workouts',
              value: _activeFilter == 'Today' ? '2' : '7',
              unit: 'Sessions completed',
              chartColor: AppTheme.neonPurple,
              chart: SleekSparklineChart(
                values: workouts,
                labels: labels,
                lineColor: AppTheme.neonPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartSection({
    required String title,
    required String value,
    required String unit,
    required Color chartColor,
    required Widget chart,
  }) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white30, size: 14),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            baseline: TextBaseline.alphabetic,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            children: [
              Text(
                value,
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900),
              ),
              const SizedBox(width: 6),
              Text(
                unit,
                style: const TextStyle(color: Colors.white38, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          chart,
        ],
      ),
    );
  }
}
