import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/fitness_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/neon_button.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({Key? key}) : super(key: key);

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  late int _stepsTarget;
  late int _caloriesTarget;
  late int _waterTarget;

  @override
  void initState() {
    super.initState();
    final profile = Provider.of<FitnessProvider>(context, listen: false).profile!;
    _stepsTarget = profile.dailyStepGoal;
    _caloriesTarget = profile.dailyCalorieGoal;
    _waterTarget = profile.dailyWaterGoalMl;
  }

  void _save() async {
    final provider = Provider.of<FitnessProvider>(context, listen: false);
    final currentProfile = provider.profile!;
    
    final updatedProfile = currentProfile.copyWith(
      dailyStepGoal: _stepsTarget,
      dailyCalorieGoal: _caloriesTarget,
      dailyWaterGoalMl: _waterTarget,
    );

    await provider.updateProfile(updatedProfile);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎯 Success: Goals updated successfully!'),
        backgroundColor: AppTheme.neonPurple,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
                      'Edit Goals',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    children: [
                      // Steps target stepper card
                      _buildStepperCard(
                        title: 'Daily Steps Target',
                        value: _stepsTarget,
                        unit: 'steps',
                        onMinus: () {
                          if (_stepsTarget > 1000) {
                            setState(() => _stepsTarget -= 1000);
                          }
                        },
                        onPlus: () {
                          setState(() => _stepsTarget += 1000);
                        },
                      ),
                      const SizedBox(height: 20),

                      // Calories target stepper card
                      _buildStepperCard(
                        title: 'Daily Calories Target',
                        value: _caloriesTarget,
                        unit: 'kcal',
                        onMinus: () {
                          if (_caloriesTarget > 500) {
                            setState(() => _caloriesTarget -= 100);
                          }
                        },
                        onPlus: () {
                          setState(() => _caloriesTarget += 100);
                        },
                      ),
                      const SizedBox(height: 20),

                      // Water target stepper card
                      _buildStepperCard(
                        title: 'Daily Hydration Target',
                        value: _waterTarget,
                        unit: 'ml',
                        onMinus: () {
                          if (_waterTarget > 500) {
                            setState(() => _waterTarget -= 250);
                          }
                        },
                        onPlus: () {
                          setState(() => _waterTarget += 250);
                        },
                      ),
                      const SizedBox(height: 40),

                      NeonButton(
                        text: 'Save Goals',
                        onPressed: _save,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepperCard({
    required String title,
    required int value,
    required String unit,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        GlassCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    value.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    unit,
                    style: const TextStyle(color: Colors.white38, fontSize: 13),
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.remove, color: Colors.white, size: 16),
                      onPressed: onMinus,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add, color: Colors.white, size: 16),
                      onPressed: onPlus,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
