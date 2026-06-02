import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/custom_charts.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({Key? key}) : super(key: key);

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String _timeframe = 'This Month';

  final Map<String, List<double>> _weightHistory = {
    'This Week': [73.5, 73.2, 73.0, 72.8, 72.5],
    'This Month': [74.0, 73.8, 73.5, 73.2, 73.0, 72.8, 72.5],
    'This Year': [76.5, 75.8, 75.0, 74.2, 73.5, 72.5],
  };

  final Map<String, List<String>> _weightLabels = {
    'This Week': ['Mon', 'Wed', 'Fri', 'Sat', 'Sun'],
    'This Month': ['1 May', '5 May', '10 May', '15 May', '20 May', '25 May', '30 May'],
    'This Year': ['Jan', 'Mar', 'May', 'Jul', 'Sep', 'Nov'],
  };

  @override
  Widget build(BuildContext context) {
    final weights = _weightHistory[_timeframe] ?? [];
    final labels = _weightLabels[_timeframe] ?? [];

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month Dropdown selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  child: DropdownButton<String>(
                    value: _timeframe,
                    dropdownColor: AppTheme.darkBgSecondary,
                    underline: const SizedBox(),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70),
                    items: ['This Week', 'This Month', 'This Year']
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
                          _timeframe = newVal;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Overall Progress radial indicator
            GlassCard(
              glow: true,
              child: Row(
                children: [
                  const TodayProgressCircle(
                    percentage: 0.78,
                    size: 86,
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Overall Progress',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "Great job! You're on track.",
                          style: TextStyle(color: AppTheme.neonGreen, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'You have completed 78% of your fitness goals set for this period.',
                          style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // Weight progress line chart
            const Text(
              'Weight Progress (kg)',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 14),
            GlassCard(
              child: Column(
                children: [
                  SleekSparklineChart(
                    values: weights,
                    labels: labels,
                    lineColor: AppTheme.neonPurple,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // Workouts completed bar chart
            const Text(
              'Workouts Completed',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 14),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    baseline: TextBaseline.alphabetic,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    children: [
                      const Text(
                        '18',
                        style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Workouts',
                        style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  const NeonBarChart(
                    values: [3, 4, 2, 5, 4, 3, 2],
                    labels: ['1 May', '5 May', '10 May', '15 May', '20 May', '25 May', '30 May'],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
