import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../themes/app_theme.dart';
import '../providers/fitness_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/neon_button.dart';

class BodyStatsScreen extends StatefulWidget {
  const BodyStatsScreen({Key? key}) : super(key: key);

  @override
  State<BodyStatsScreen> createState() => _BodyStatsScreenState();
}

class _BodyStatsScreenState extends State<BodyStatsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showUpdateStatsDialog(BuildContext context) {
    final provider = Provider.of<FitnessProvider>(context, listen: false);
    final stats = provider.latestBodyStats;

    final weightController = TextEditingController(text: stats.weightKg.toString());
    final heightController = TextEditingController(text: stats.heightCm.toString());
    final fatController = TextEditingController(text: stats.bodyFatPercentage.toString());
    final muscleController = TextEditingController(text: stats.muscleMassKg.toString());
    final waterController = TextEditingController(text: stats.waterIntakeLiters.toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.darkBgSecondary,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Update Body Stats',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                _buildDialogField('Weight (kg)', weightController),
                const SizedBox(height: 12),
                _buildDialogField('Height (cm)', heightController),
                const SizedBox(height: 12),
                _buildDialogField('Body Fat %', fatController),
                const SizedBox(height: 12),
                _buildDialogField('Muscle Mass (kg)', muscleController),
                const SizedBox(height: 12),
                _buildDialogField('Water Intake (Liters)', waterController),
                const SizedBox(height: 25),
                NeonButton(
                  text: 'Update Stats',
                  onPressed: () {
                    final weight = double.tryParse(weightController.text) ?? stats.weightKg;
                    final height = double.tryParse(heightController.text) ?? stats.heightCm;
                    final fat = double.tryParse(fatController.text) ?? stats.bodyFatPercentage;
                    final muscle = double.tryParse(muscleController.text) ?? stats.muscleMassKg;
                    final water = double.tryParse(waterController.text) ?? stats.waterIntakeLiters;

                    provider.updateBodyStats(weight, height, fat, muscle, water);
                    Navigator.pop(context);
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Body statistics updated successfully!'),
                        backgroundColor: AppTheme.neonPurple,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDialogField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FitnessProvider>(context);
    final stats = provider.latestBodyStats;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Body Stats', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
        child: Column(
          children: [
            // Tabs selector header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    gradient: AppTheme.purpleGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white38,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  tabs: const [
                    Tab(text: 'Overview'),
                    Tab(text: 'History'),
                  ],
                ),
              ),
            ),

            // Tab contents
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Overview
                  SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // BMI summary row
                        GlassCard(
                          glow: true,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Your BMI Status', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                  const SizedBox(height: 6),
                                  Text(
                                    stats.bmi.toStringAsFixed(1),
                                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    stats.bmiCategory,
                                    style: const TextStyle(
                                      color: AppTheme.neonGreen,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              // Visual gauge details
                              Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(0.02),
                                  border: Border.all(color: AppTheme.neonGreen.withOpacity(0.2), width: 3),
                                ),
                                child: const Center(
                                  child: Icon(Icons.speed_rounded, color: AppTheme.neonGreen, size: 36),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Stats Grid list
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.3,
                          children: [
                            _buildStatGridItem('Weight', '${stats.weightKg}', 'kg', Icons.monitor_weight_outlined, Colors.redAccent),
                            _buildStatGridItem('Height', '${stats.heightCm}', 'cm', Icons.height_rounded, AppTheme.neonBlue),
                            _buildStatGridItem('Body Fat', '${stats.bodyFatPercentage}', '%', Icons.percent_rounded, Colors.orangeAccent),
                            _buildStatGridItem('Muscle Mass', '${stats.muscleMassKg}', 'kg', Icons.fitness_center_rounded, AppTheme.neonPurple),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Water log card
                        GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Water Intake', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
                                  Text('2.1 L / 3.0 L', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              const SizedBox(height: 14),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: 0.7,
                                  minHeight: 10,
                                  backgroundColor: Colors.white.withOpacity(0.05),
                                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.neonBlue),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),

                        // Update button
                        NeonButton(
                          text: 'Update Stats',
                          onPressed: () => _showUpdateStatsDialog(context),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),

                  // Tab 2: History list
                  provider.bodyStatsList.isEmpty
                      ? const Center(child: Text('No stats history logged.', style: TextStyle(color: Colors.white30)))
                      : ListView.builder(
                          itemCount: provider.bodyStatsList.length,
                          padding: const EdgeInsets.all(20),
                          itemBuilder: (context, index) {
                            final log = provider.bodyStatsList[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: GlassCard(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          DateFormat('dd MMMM yyyy').format(log.date),
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Fat: ${log.bodyFatPercentage}% • Muscle: ${log.muscleMassKg}kg',
                                          style: const TextStyle(color: Colors.white54, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${log.weightKg} kg',
                                      style: const TextStyle(color: AppTheme.neonPurple, fontWeight: FontWeight.bold, fontSize: 16),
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
          ],
        ),
      ),
    );
  }

  Widget _buildStatGridItem(String label, String value, String unit, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
              Icon(icon, color: color, size: 18),
            ],
          ),
          Row(
            baseline: TextBaseline.alphabetic,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            children: [
              Text(
                value,
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: const TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
