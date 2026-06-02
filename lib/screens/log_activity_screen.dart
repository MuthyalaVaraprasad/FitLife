import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../themes/app_theme.dart';
import '../models/activity.dart';
import '../providers/fitness_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/neon_button.dart';

class LogActivityScreen extends StatefulWidget {
  const LogActivityScreen({Key? key}) : super(key: key);

  @override
  State<LogActivityScreen> createState() => _LogActivityScreenState();
}

class _LogActivityScreenState extends State<LogActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedType = 'Walking';
  int _steps = 8000;
  int _calories = 300;
  int _duration = 45;
  DateTime _selectedDate = DateTime.now();

  final List<Map<String, dynamic>> _types = [
    {'name': 'Walking', 'icon': Icons.directions_walk_rounded, 'color': AppTheme.neonBlue},
    {'name': 'Running', 'icon': Icons.directions_run_rounded, 'color': AppTheme.neonPink},
    {'name': 'Cycling', 'icon': Icons.directions_bike_rounded, 'color': AppTheme.neonGreen},
    {'name': 'Hiking', 'icon': Icons.terrain_rounded, 'color': AppTheme.accentOrange},
    {'name': 'Gym', 'icon': Icons.fitness_center_rounded, 'color': AppTheme.neonPurple},
  ];

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.neonPurple,
              onPrimary: Colors.white,
              surface: AppTheme.darkBgSecondary,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveActivity() {
    final provider = Provider.of<FitnessProvider>(context, listen: false);

    final newActivity = Activity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      steps: _selectedType == 'Walking' || _selectedType == 'Running' ? _steps : 0,
      caloriesBurned: _calories,
      durationMinutes: _duration,
      type: _selectedType,
      date: _selectedDate,
    );

    provider.addActivity(newActivity);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Saved: logged $_selectedType activity!'),
        backgroundColor: AppTheme.neonPurple,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Activity', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Activity Type Header Grid
                const Text(
                  'Activity Type',
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _types.length,
                    itemBuilder: (context, index) {
                      final item = _types[index];
                      final isSelected = item['name'] == _selectedType;
                      final Color themeColor = item['color'];

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedType = item['name'];
                            if (_selectedType == 'Running') {
                              _steps = 10000;
                              _calories = 400;
                            } else if (_selectedType == 'Walking') {
                              _steps = 8000;
                              _calories = 320;
                            } else {
                              _steps = 0;
                              _calories = 250;
                            }
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.only(right: 14),
                          width: 72,
                          decoration: BoxDecoration(
                            color: isSelected ? themeColor.withOpacity(0.15) : Colors.white.withOpacity(0.03),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? themeColor : Colors.white.withOpacity(0.08),
                              width: 1.5,
                            ),
                            boxShadow: [
                              if (isSelected)
                                BoxShadow(
                                  color: themeColor.withOpacity(0.2),
                                  blurRadius: 10,
                                )
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                item['icon'],
                                color: isSelected ? themeColor : Colors.white54,
                                size: 24,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item['name'],
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.white38,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 25),

                // Steps Field (only visible if Walking/Running)
                if (_selectedType == 'Walking' || _selectedType == 'Running') ...[
                  const Text(
                    'Steps',
                    style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  _buildStepperCard(
                    value: _steps,
                    unit: 'steps',
                    stepSize: 500,
                    onDecrement: () {
                      if (_steps > 500) {
                        setState(() {
                          _steps -= 500;
                        });
                      }
                    },
                    onIncrement: () {
                      setState(() {
                        _steps += 500;
                      });
                    },
                  ),
                  const SizedBox(height: 25),
                ],

                // Calories Burned Field
                const Text(
                  'Calories Burned (kcal)',
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildStepperCard(
                  value: _calories,
                  unit: 'kcal',
                  stepSize: 20,
                  onDecrement: () {
                    if (_calories > 20) {
                      setState(() {
                        _calories -= 20;
                      });
                    }
                  },
                  onIncrement: () {
                    setState(() {
                      _calories += 20;
                    });
                  },
                ),
                const SizedBox(height: 25),

                // Duration Field
                const Text(
                  'Duration (minutes)',
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildStepperCard(
                  value: _duration,
                  unit: 'min',
                  stepSize: 5,
                  onDecrement: () {
                    if (_duration > 5) {
                      setState(() {
                        _duration -= 5;
                      });
                    }
                  },
                  onIncrement: () {
                    setState(() {
                      _duration += 5;
                    });
                  },
                ),
                const SizedBox(height: 25),

                // Date Picker
                const Text(
                  'Date',
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  onTap: () => _selectDate(context),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('dd MMMM yyyy').format(_selectedDate),
                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      const Icon(Icons.calendar_today_rounded, color: AppTheme.neonPurple, size: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // Save button
                NeonButton(
                  text: 'Save Activity',
                  onPressed: _saveActivity,
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepperCard({
    required int value,
    required String unit,
    required int stepSize,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                '$value',
                style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900),
              ),
              const SizedBox(width: 6),
              Text(
                unit,
                style: const TextStyle(color: Colors.white38, fontSize: 13),
              ),
            ],
          ),
          Row(
            children: [
              GestureDetector(
                onTap: onDecrement,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  child: const Icon(Icons.remove, color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(width: 14),
              GestureDetector(
                onTap: onIncrement,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
