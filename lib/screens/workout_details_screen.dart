import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../themes/app_theme.dart';
import '../models/workout.dart';
import '../providers/fitness_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/custom_charts.dart';

class WorkoutDetailsScreen extends StatelessWidget {
  final Workout workout;

  const WorkoutDetailsScreen({Key? key, required this.workout}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FitnessProvider>(context, listen: false);

    // Mock Heart Rate performance data
    final hrList = workout.heartRateHistory.isNotEmpty
        ? workout.heartRateHistory.map((e) => e.toDouble()).toList()
        : [110.0, 118.0, 125.0, 132.0, 140.0, 135.0, 128.0, 130.0, 120.0];

    final hrLabels = List.generate(hrList.length, (index) => '${index * 5}m');

    // Mock Calories over time path
    final calList = [0.0, 50.0, 110.0, 180.0, 240.0, 310.0, 370.0, 420.0, workout.caloriesBurned.toDouble()];
    final calLabels = List.generate(calList.length, (index) => '${index * 5}m');

    return Scaffold(
      appBar: AppBar(
        title: Text(workout.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Category Banner Card
              GlassCard(
                glow: true,
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: AppTheme.purpleGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        _getCategoryIcon(workout.category),
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            workout.category,
                            style: const TextStyle(color: AppTheme.neonPurple, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('dd MMMM yyyy - hh:mm a').format(workout.date),
                            style: const TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Core stats row
              Row(
                children: [
                  Expanded(
                    child: _buildMiniStatCard(
                      'Duration',
                      '${workout.durationMinutes}:00',
                      'min',
                      AppTheme.neonBlue,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildMiniStatCard(
                      'Calories',
                      '${workout.caloriesBurned}',
                      'kcal',
                      AppTheme.neonPink,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildMiniStatCard(
                      'Avg Heart Rate',
                      '128',
                      'bpm',
                      AppTheme.neonPurple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),

              // Heart Rate Sparkline Chart
              const Text(
                'Heart Rate (bpm)',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('128 bpm', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('Average', style: TextStyle(color: Colors.white38, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SleekSparklineChart(
                      values: hrList,
                      labels: hrLabels,
                      lineColor: AppTheme.neonPink,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // Calories Chart
              const Text(
                'Calories Burned',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${workout.caloriesBurned} kcal', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const Text('Total', style: TextStyle(color: Colors.white38, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SleekSparklineChart(
                      values: calList,
                      labels: calLabels,
                      lineColor: AppTheme.neonBlue,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Delete Button
              GestureDetector(
                onTap: () {
                  provider.deleteWorkout(workout.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Deleted: ${workout.name} removed.'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  Navigator.pop(context);
                },
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                  ),
                  child: const Center(
                    child: Text(
                      'Delete Workout',
                      style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStatCard(String label, String value, String unit, Color glowColor) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 2),
          Text(
            unit,
            style: TextStyle(color: glowColor, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Running':
        return Icons.directions_run_rounded;
      case 'Cycling':
        return Icons.directions_bike_rounded;
      case 'Yoga':
        return Icons.self_improvement_rounded;
      case 'Gym':
        return Icons.fitness_center_rounded;
      default:
        return Icons.star_rounded;
    }
  }
}
