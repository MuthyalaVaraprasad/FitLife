import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/fitness_provider.dart';
import '../widgets/glass_card.dart';
import 'auth_screen.dart';
import 'goals_screen.dart';
import 'reminders_screen.dart';
import 'share_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  void _showAchievements(BuildContext context, List<String> achievements) {
    showModalBottomSheet(
      context: context,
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
          padding: const EdgeInsets.all(20),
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
                'Your Achievements',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: [
                  _buildBadgeCard('First Workout', Icons.fitness_center_rounded, achievements.contains('First Workout'), Colors.purpleAccent),
                  _buildBadgeCard('Hydration Hero', Icons.water_drop_rounded, achievements.contains('Hydration Hero'), AppTheme.neonBlue),
                  _buildBadgeCard('Step Master', Icons.directions_walk_rounded, achievements.contains('Step Master'), AppTheme.neonGreen),
                  _buildBadgeCard('5-Day Streak', Icons.bolt_rounded, achievements.contains('5-Day Streak'), AppTheme.accentOrange),
                  _buildBadgeCard('Workout Beast', Icons.local_fire_department_rounded, achievements.contains('Workout Beast'), AppTheme.neonPink),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBadgeCard(String label, IconData icon, bool isUnlocked, Color color) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: isUnlocked ? Colors.white.withOpacity(0.04) : Colors.white.withOpacity(0.01),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked ? color : Colors.white10,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: isUnlocked ? color : Colors.white24,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isUnlocked ? Colors.white : Colors.white24,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _logout(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FitnessProvider>(context);
    final profile = provider.profile!;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Avatar circle with neon border
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppTheme.pinkPurpleGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.neonPurple.withOpacity(0.4),
                            blurRadius: 16,
                          )
                        ],
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.darkBgSecondary,
                        ),
                        child: const Center(
                          child: Icon(Icons.person_rounded, color: Colors.white, size: 50),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      profile.name,
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile.email,
                      style: const TextStyle(color: Colors.white38, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 35),

              // Options list
              GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Column(
                  children: [
                    _buildOptionTile(
                      context,
                      Icons.adjust_rounded,
                      'My Goals',
                      trailing: Text(
                        '${(profile.dailyStepGoal / 1000).toStringAsFixed(0)}k steps',
                        style: const TextStyle(color: AppTheme.neonPurple, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const GoalsScreen()),
                      ),
                    ),
                    _buildDivider(),
                    _buildOptionTile(
                      context,
                      Icons.notifications_active_rounded,
                      'Reminders',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RemindersScreen()),
                      ),
                    ),
                    _buildDivider(),
                    _buildOptionTile(
                      context,
                      Icons.emoji_events_rounded,
                      'Achievements',
                      onTap: () => _showAchievements(context, profile.achievements),
                    ),
                    _buildDivider(),
                    _buildOptionTile(
                      context,
                      Icons.analytics_rounded,
                      'Statistics',
                      onTap: () {
                        provider.setNavIndex(2); // Go to progress screen tab
                      },
                    ),
                    _buildDivider(),
                    _buildOptionTile(
                      context,
                      Icons.settings_brightness_rounded,
                      'Dark Mode',
                      trailing: Switch(
                        value: provider.isDarkMode,
                        activeColor: AppTheme.neonPurple,
                        onChanged: (_) => provider.toggleDarkMode(),
                      ),
                    ),
                    _buildDivider(),
                    _buildOptionTile(
                      context,
                      Icons.qr_code_2_rounded,
                      'Share Profile',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ShareProfileScreen()),
                      ),
                    ),
                    _buildDivider(),
                    _buildOptionTile(
                      context,
                      Icons.logout_rounded,
                      'Logout',
                      textColor: Colors.redAccent,
                      iconColor: Colors.redAccent,
                      onTap: () => _logout(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionTile(
    BuildContext context,
    IconData icon,
    String title, {
    Color? textColor,
    Color? iconColor,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 14.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor ?? Colors.white70, size: 20),
                const SizedBox(width: 14),
                Text(
                  title,
                  style: TextStyle(
                    color: textColor ?? Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            trailing ?? const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      color: Colors.white.withOpacity(0.04),
      height: 1,
      thickness: 1,
    );
  }
}
