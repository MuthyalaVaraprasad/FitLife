import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/fitness_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/neon_button.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({Key? key}) : super(key: key);

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  bool _waterReminder = true;
  bool _workoutReminder = true;
  int _waterHours = 2;
  TimeOfDay _workoutTime = const TimeOfDay(hour: 8, minute: 0);

  @override
  void initState() {
    super.initState();
    final profile = Provider.of<FitnessProvider>(context, listen: false).profile!;
    _waterReminder = profile.remindersEnabled;
    _workoutReminder = profile.remindersEnabled;
  }

  void _save() {
    final provider = Provider.of<FitnessProvider>(context, listen: false);
    final currentProfile = provider.profile!;
    
    final updatedProfile = currentProfile.copyWith(
      remindersEnabled: _waterReminder || _workoutReminder,
    );
    provider.updateProfile(updatedProfile);

    final timeStr = '${_workoutTime.hour.toString().padLeft(2, '0')}:${_workoutTime.minute.toString().padLeft(2, '0')}';
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🔔 Alarms Saved! Water: every $_waterHours hrs. Workout: $timeStr'),
        backgroundColor: AppTheme.neonPurple,
      ),
    );

    Navigator.pop(context);
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _workoutTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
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
    if (picked != null && picked != _workoutTime) {
      setState(() {
        _workoutTime = picked;
      });
    }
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
                      'Reminders',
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
                      // Water alarm settings card
                      GlassCard(
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: const [
                                    Text('💧', style: TextStyle(fontSize: 18)),
                                    SizedBox(width: 10),
                                    Text(
                                      'Water Reminder',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                Switch(
                                  value: _waterReminder,
                                  activeColor: AppTheme.neonPurple,
                                  onChanged: (val) => setState(() => _waterReminder = val),
                                ),
                              ],
                            ),
                            if (_waterReminder) ...[
                              const Divider(color: Colors.white10, height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Remind Every',
                                    style: TextStyle(color: Colors.white60, fontSize: 13),
                                  ),
                                  DropdownButton<int>(
                                    value: _waterHours,
                                    dropdownColor: AppTheme.darkBgSecondary,
                                    underline: const SizedBox.shrink(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => _waterHours = val);
                                      }
                                    },
                                    items: const [
                                      DropdownMenuItem(value: 1, child: Text('1 Hour')),
                                      DropdownMenuItem(value: 2, child: Text('2 Hours')),
                                      DropdownMenuItem(value: 3, child: Text('3 Hours')),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Workout alarm settings card
                      GlassCard(
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: const [
                                    Text('🏋️', style: TextStyle(fontSize: 18)),
                                    SizedBox(width: 10),
                                    Text(
                                      'Daily Workout Reminder',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                Switch(
                                  value: _workoutReminder,
                                  activeColor: AppTheme.neonPurple,
                                  onChanged: (val) => setState(() => _workoutReminder = val),
                                ),
                              ],
                            ),
                            if (_workoutReminder) ...[
                              const Divider(color: Colors.white10, height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Reminder Time',
                                    style: TextStyle(color: Colors.white60, fontSize: 13),
                                  ),
                                  TextButton(
                                    onPressed: () => _selectTime(context),
                                    style: TextButton.styleFrom(
                                      backgroundColor: Colors.white.withOpacity(0.04),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        side: const BorderSide(color: Colors.white10),
                                      ),
                                    ),
                                    child: Text(
                                      '${_workoutTime.hour.toString().padLeft(2, '0')}:${_workoutTime.minute.toString().padLeft(2, '0')}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),

                      NeonButton(
                        text: 'Save Reminders',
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
}
