import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/fitness_provider.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/glass_card.dart';
import '../widgets/custom_charts.dart';

// Sub-screens imports
import 'add_workout_screen.dart';
import 'log_activity_screen.dart';
import 'water_intake_screen.dart';
import 'body_stats_screen.dart';
import 'activity_summary_screen.dart';
import 'progress_screen.dart';
import 'profile_screen.dart';
import 'workout_details_screen.dart';
import 'calendar_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Pre load database records on entry
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FitnessProvider>(context, listen: false).init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FitnessProvider>(context);
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: Column(
          children: [
            Expanded(
              child: _isInitialized(provider)
                  ? _buildActiveBody(provider)
                  : const Center(child: CircularProgressIndicator(color: AppTheme.neonPurple)),
            ),
            const BottomNavBar(),
          ],
        ),
      ),
    );
  }

  bool _isInitialized(FitnessProvider provider) {
    return provider.isInitialized && provider.profile != null;
  }

  Widget _buildActiveBody(FitnessProvider provider) {
    switch (provider.selectedNavIndex) {
      case 0:
        return const DashboardView();
      case 1:
        return const WorkoutsHubView();
      case 2:
        return const ProgressHubView();
      case 3:
        return const ProfileScreen();
      default:
        return const DashboardView();
    }
  }
}

// ========================================================
// A. DASHBOARD VIEW (INDEX 0)
// ========================================================

class DashboardView extends StatelessWidget {
  const DashboardView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FitnessProvider>(context);
    final profile = provider.profile!;

    // Metrics totals
    final double stepProgress = (provider.todaySteps / profile.dailyStepGoal).clamp(0.0, 1.0);
    final double calorieProgress = (provider.todayCaloriesBurned / profile.dailyCalorieGoal).clamp(0.0, 1.0);
    final double waterProgress = (provider.todayWaterIntakeMl / profile.dailyWaterGoalMl).clamp(0.0, 1.0);

    // Compound today's progress (average of metrics)
    final double todayOverallProgress = ((stepProgress + calorieProgress + waterProgress) / 3).clamp(0.0, 1.0);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CalendarScreen()),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good Morning, ${profile.name.split(" ").first}! 👋',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              fontSize: 22,
                            ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Thursday, May 28, 2026 📅",
                        style: TextStyle(color: AppTheme.neonPurple, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                // Notification Icon
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Fitness Tip: Stay hydrated! Water speeds up metabolism by up to 30%.'),
                          backgroundColor: AppTheme.neonPurple,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),

            // Today's Progress Card
            GlassCard(
              glow: true,
              child: Row(
                children: [
                  // Progress Circle
                  TodayProgressCircle(percentage: todayOverallProgress == 0 ? 0.75 : todayOverallProgress),
                  const SizedBox(width: 20),
                  // Progress Stats List
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Today's Progress",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 14),
                        _buildMetricMiniRow(
                          context,
                          Icons.local_fire_department_rounded,
                          'Calories',
                          '${provider.todayCaloriesBurned} / ${profile.dailyCalorieGoal} kcal',
                          Colors.orangeAccent,
                        ),
                        const SizedBox(height: 10),
                        _buildMetricMiniRow(
                          context,
                          Icons.directions_walk_rounded,
                          'Steps',
                          '${provider.todaySteps} / ${profile.dailyStepGoal}',
                          AppTheme.neonBlue,
                        ),
                        const SizedBox(height: 10),
                        _buildMetricMiniRow(
                          context,
                          Icons.access_time_filled_rounded,
                          'Workouts',
                          '${provider.todayWorkoutDuration} / 60 min',
                          AppTheme.neonPurple,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // Quick Actions Section
            const Text(
              'Quick Actions',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildQuickActionBtn(
                  context,
                  Icons.fitness_center_rounded,
                  'Workout',
                  AppTheme.neonPurple,
                  () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddWorkoutScreen())),
                ),
                _buildQuickActionBtn(
                  context,
                  Icons.edit_calendar_rounded,
                  'Log Activity',
                  Colors.redAccent,
                  () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LogActivityScreen())),
                ),
                _buildQuickActionBtn(
                  context,
                  Icons.water_drop_rounded,
                  'Water',
                  AppTheme.neonBlue,
                  () => Navigator.push(context, MaterialPageRoute(builder: (context) => const WaterIntakeScreen())),
                ),
                _buildQuickActionBtn(
                  context,
                  Icons.query_stats_rounded,
                  'Body Stats',
                  Colors.indigoAccent,
                  () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BodyStatsScreen())),
                ),
              ],
            ),
            const SizedBox(height: 25),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricMiniRow(BuildContext context, IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
                  Text(value, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionBtn(
    BuildContext context,
    IconData icon,
    String label,
    Color glowColor,
    VoidCallback onTap,
  ) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppTheme.isDarkMode ? Colors.white.withOpacity(0.04) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
              boxShadow: [
                BoxShadow(
                  color: glowColor.withOpacity(0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Icon(icon, color: glowColor, size: 24),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

// ========================================================
// B. WORKOUTS HUB VIEW (INDEX 1)
// ========================================================

class WorkoutsHubView extends StatelessWidget {
  const WorkoutsHubView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FitnessProvider>(context);
    final workouts = provider.workouts;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Workouts',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        fontSize: 24,
                      ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline_rounded, color: AppTheme.neonPurple, size: 28),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AddWorkoutScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: workouts.isEmpty
                  ? Center(
                      child: Text(
                        'No workouts logged yet!\nTap + to log your first workout.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white30, fontSize: 14, height: 1.5),
                      ),
                    )
                  : ListView.builder(
                      itemCount: workouts.length,
                      padding: const EdgeInsets.only(bottom: 100),
                      itemBuilder: (context, index) {
                        final workout = workouts[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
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
                                // Category Icon Avatar with glow
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.purpleGradient,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    _getCategoryIcon(workout.category),
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                // Title details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        workout.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${workout.durationMinutes} min • ${workout.caloriesBurned} kcal',
                                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white30, size: 14),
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

// ========================================================
// C. PROGRESS HUB VIEW (INDEX 2)
// ========================================================

class ProgressHubView extends StatefulWidget {
  const ProgressHubView({Key? key}) : super(key: key);

  @override
  State<ProgressHubView> createState() => _ProgressHubViewState();
}

class _ProgressHubViewState extends State<ProgressHubView> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Sub tabs header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
            child: Container(
              height: 44,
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
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                tabs: const [
                  Tab(text: 'Weekly'),
                  Tab(text: 'Monthly'),
                  Tab(text: 'Calendar'),
                ],
              ),
            ),
          ),
          // Tab bodies
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                ActivitySummaryScreen(),
                ProgressScreen(),
                CalendarScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
