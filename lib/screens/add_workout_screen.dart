import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../themes/app_theme.dart';
import '../models/workout.dart';
import '../providers/fitness_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/neon_button.dart';

class AddWorkoutScreen extends StatefulWidget {
  const AddWorkoutScreen({Key? key}) : super(key: key);

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedCategory = 'Running';
  String _workoutName = 'Morning Run';
  int _duration = 30;
  int _calories = 250;
  DateTime _selectedDate = DateTime.now();

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Running', 'icon': Icons.directions_run_rounded, 'color': AppTheme.neonPink},
    {'name': 'Cycling', 'icon': Icons.directions_bike_rounded, 'color': AppTheme.neonBlue},
    {'name': 'Yoga', 'icon': Icons.self_improvement_rounded, 'color': AppTheme.neonGreen},
    {'name': 'Gym', 'icon': Icons.fitness_center_rounded, 'color': AppTheme.neonPurple},
    {'name': 'Other', 'icon': Icons.star_rounded, 'color': AppTheme.accentOrange},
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

  void _saveWorkout() {
    final provider = Provider.of<FitnessProvider>(context, listen: false);
    
    // Auto generate nice mock heart rate list based on duration & activity
    List<int> mockHR = [];
    int baseHR = _selectedCategory == 'Yoga' ? 80 : 110;
    for (int i = 0; i < 11; i++) {
      mockHR.add(baseHR + (i % 3) * 10 - (i % 2) * 5);
    }

    final newWorkout = Workout(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _workoutName.isEmpty ? '$_selectedCategory Workout' : _workoutName,
      durationMinutes: _duration,
      caloriesBurned: _calories,
      category: _selectedCategory,
      date: _selectedDate,
      heartRateHistory: mockHR,
    );

    provider.addWorkout(newWorkout);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Saved: ${newWorkout.name} logged!'),
        backgroundColor: AppTheme.neonPurple,
      ),
    );
    
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Workout', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                // Workout Type Dropdown
                const Text(
                  'Workout Type',
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCategory,
                      dropdownColor: AppTheme.darkBgSecondary,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white54),
                      items: _categories.map((cat) {
                        return DropdownMenuItem<String>(
                          value: cat['name'],
                          child: Text(cat['name'], style: const TextStyle(color: Colors.white, fontSize: 15)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedCategory = val;
                            _workoutName = '$val Session';
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 25),

                // Category Grid Selector Icons
                const Text(
                  'Category Icons',
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final isSelected = cat['name'] == _selectedCategory;
                      final Color catColor = cat['color'];
                      
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategory = cat['name'];
                            _workoutName = '${cat['name']} Session';
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.only(right: 14),
                          width: 72,
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? catColor.withOpacity(0.15) 
                                : Colors.white.withOpacity(0.03),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? catColor : Colors.white.withOpacity(0.08),
                              width: 1.5,
                            ),
                            boxShadow: [
                              if (isSelected)
                                BoxShadow(
                                  color: catColor.withOpacity(0.2),
                                  blurRadius: 10,
                                )
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                cat['icon'],
                                color: isSelected ? catColor : Colors.white54,
                                size: 24,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                cat['name'],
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

                // Duration field with - / + Buttons
                const Text(
                  'Duration (minutes)',
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildStepperCard(
                  value: _duration,
                  unit: 'min',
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

                // Calories with - / + Buttons
                const Text(
                  'Calories Burned (kcal)',
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildStepperCard(
                  value: _calories,
                  unit: 'kcal',
                  onDecrement: () {
                    if (_calories > 10) {
                      setState(() {
                        _calories -= 10;
                      });
                    }
                  },
                  onIncrement: () {
                    setState(() {
                      _calories += 10;
                    });
                  },
                ),
                const SizedBox(height: 25),

                // Date Picker Card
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
                  text: 'Save Workout',
                  onPressed: _saveWorkout,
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
              // Minus Button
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
              // Plus Button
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
