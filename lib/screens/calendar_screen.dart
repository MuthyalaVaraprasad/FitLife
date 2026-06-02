import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/fitness_provider.dart';
import '../widgets/glass_card.dart';
import '../models/workout.dart';
import 'workout_details_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({Key? key}) : super(key: key);

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime(2026, 5, 28);
  final List<int> _logDays = [20, 26, 27, 28]; // Preloaded mock workout days

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FitnessProvider>(context);

    // Days in May 2026: starts on Friday (idx 5), 31 days.
    // We add 5 empty spaces.
    final List<int?> daysInMonth = [];
    for (int i = 0; i < 5; i++) {
      daysInMonth.add(null);
    }
    for (int i = 1; i <= 31; i++) {
      daysInMonth.add(i);
    }

    // Filter workouts for selected date
    final List<Workout> selectedDateWorkouts = provider.workouts.where((w) {
      return w.date.year == _selectedDate.year &&
          w.date.month == _selectedDate.month &&
          w.date.day == _selectedDate.day;
    }).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Custom AppBar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      'Workout Calendar',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                    ),
                    const SizedBox(width: 48), // spacer balance
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Calendar Card Bezel
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: GlassCard(
                  child: Column(
                    children: [
                      // Month Title Row
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Icon(Icons.chevron_left_rounded, color: Colors.white54),
                            Text(
                              'MAY 2026',
                              style: TextStyle(
                                fontFamily: AppTheme.fontOutfit,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, color: Colors.white54),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),

                      // Weekdays Headers
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: const [
                          _WeekdayHeader(label: 'Su'),
                          _WeekdayHeader(label: 'Mo'),
                          _WeekdayHeader(label: 'Tu'),
                          _WeekdayHeader(label: 'We'),
                          _WeekdayHeader(label: 'Th'),
                          _WeekdayHeader(label: 'Fr'),
                          _WeekdayHeader(label: 'Sa'),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Days Grid view
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: daysInMonth.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 1,
                        ),
                        itemBuilder: (context, index) {
                          final day = daysInMonth[index];
                          if (day == null) {
                            return const SizedBox.shrink();
                          }

                          final isSelected = _selectedDate.day == day;
                          final hasLog = _logDays.contains(day) ||
                              provider.workouts.any((w) =>
                                  w.date.year == 2026 && w.date.month == 5 && w.date.day == day);

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedDate = DateTime(2026, 5, day);
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.neonPurple
                                    : Colors.white.withOpacity(0.02),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.neonPurple
                                      : Colors.white.withOpacity(0.06),
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.neonPurple.withOpacity(0.4),
                                          blurRadius: 8,
                                        )
                                      ]
                                    : null,
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    day.toString(),
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : Colors.white70,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (hasLog)
                                    Positioned(
                                      bottom: 4,
                                      child: Container(
                                        width: 4,
                                        height: 4,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppTheme.neonPink,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 25),

              // Selected Day Workouts List
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  'Workouts on May ${_selectedDate.day}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Expanded(
                child: selectedDateWorkouts.isEmpty
                    ? Center(
                        child: Text(
                          'No workouts logged on this day.',
                          style: TextStyle(color: Colors.white30, fontSize: 13),
                        ),
                      )
                    : ListView.builder(
                        itemCount: selectedDateWorkouts.length,
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        itemBuilder: (context, index) {
                          final workout = selectedDateWorkouts[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: GlassCard(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => WorkoutDetailsScreen(workout: workout),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      gradient: AppTheme.purpleGradient,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.fitness_center_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          workout.name,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${workout.durationMinutes} min • ${workout.caloriesBurned} kcal',
                                          style: const TextStyle(color: Colors.white54, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 12),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  final String label;
  const _WeekdayHeader({Key? key, required this.label}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white30,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
