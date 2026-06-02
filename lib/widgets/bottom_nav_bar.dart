import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/fitness_provider.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FitnessProvider>(context);
    final activeIndex = provider.selectedNavIndex;

    return Container(
      height: 72,
      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
      decoration: BoxDecoration(
        color: AppTheme.isDarkMode ? const Color(0x1AFFFFFF) : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(36),
        border: Border.all(
          color: AppTheme.isDarkMode ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.08),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(context, 0, Icons.home_rounded, 'Home', activeIndex, provider),
              _buildNavItem(context, 1, Icons.fitness_center_rounded, 'Workouts', activeIndex, provider),
              _buildNavItem(context, 2, Icons.bar_chart_rounded, 'Progress', activeIndex, provider),
              _buildNavItem(context, 3, Icons.person_rounded, 'Profile', activeIndex, provider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
    IconData icon,
    String label,
    int activeIndex,
    FitnessProvider provider,
  ) {
    final isActive = index == activeIndex;
    final color = isActive ? AppTheme.neonPurple : (AppTheme.isDarkMode ? Colors.white54 : Colors.black45);

    return InkWell(
      onTap: () => provider.setNavIndex(index),
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: color,
                    fontSize: 10,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
