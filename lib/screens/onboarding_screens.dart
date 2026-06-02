import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../widgets/neon_button.dart';
import 'auth_screen.dart';

class OnboardingScreens extends StatefulWidget {
  const OnboardingScreens({Key? key}) : super(key: key);

  @override
  State<OnboardingScreens> createState() => _OnboardingScreensState();
}

class _OnboardingScreensState extends State<OnboardingScreens> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<OnboardingData> _screens = [
    OnboardingData(
      title: 'Track Your Workouts',
      description: 'Track workouts, steps, calories and all your activities in one place.',
      illustrationType: IllustrationType.workouts,
    ),
    OnboardingData(
      title: 'Stay Healthy Every Day',
      description: 'Set goals, build healthy habits and stay consistent for a better you.',
      illustrationType: IllustrationType.healthy,
    ),
    OnboardingData(
      title: 'Achieve Your Fitness Goals',
      description: 'Get insights, track progress and achieve your fitness goals faster.',
      illustrationType: IllustrationType.goals,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentIndex < _screens.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToAuth();
    }
  }

  void _navigateToAuth() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, anim1, anim2) => const AuthScreen(),
        transitionsBuilder: (context, anim1, anim2, child) => FadeTransition(
          opacity: anim1,
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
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
            children: [
              // Skip button on top right
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 16.0, top: 8.0),
                  child: TextButton(
                    onPressed: _navigateToAuth,
                    child: Text(
                      'Skip',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white38,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
              ),
              // PageView contents
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  itemCount: _screens.length,
                  itemBuilder: (context, index) {
                    final item = _screens[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Graphic Illustration
                          SizedBox(
                            width: 250,
                            height: 250,
                            child: CustomPaint(
                              painter: OnboardingPainter(type: item.illustrationType),
                            ),
                          ),
                          const SizedBox(height: 50),
                          // Title
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  color: Colors.white,
                                ),
                          ),
                          const SizedBox(height: 16),
                          // Description
                          Text(
                            item.description,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.white54,
                                  height: 1.5,
                                ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              // Bottom Indicators & Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                child: Column(
                  children: [
                    // Dot Indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _screens.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          width: _currentIndex == index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: _currentIndex == index ? AppTheme.neonPurple : Colors.white12,
                            boxShadow: [
                              if (_currentIndex == index)
                                BoxShadow(
                                  color: AppTheme.neonPurple.withOpacity(0.5),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                )
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    // Action Button
                    NeonButton(
                      text: _currentIndex == _screens.length - 1 ? 'Get Started' : 'Next',
                      onPressed: _onNext,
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
}

enum IllustrationType { workouts, healthy, goals }

class OnboardingData {
  final String title;
  final String description;
  final IllustrationType illustrationType;

  OnboardingData({
    required this.title,
    required this.description,
    required this.illustrationType,
  });
}

// Vector Illustrator for Onboarding Graphs
class OnboardingPainter extends CustomPainter {
  final IllustrationType type;

  OnboardingPainter({required this.type});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2.5;

    // Background decorative ring
    final ringPaint = Paint()
      ..color = AppTheme.neonPurple.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius, ringPaint);

    final fillPaint = Paint()
      ..color = AppTheme.neonViolet.withOpacity(0.04)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 10, fillPaint);

    // Neon detail paints
    final purplePaint = Paint()
      ..color = AppTheme.neonPurple
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final pinkPaint = Paint()
      ..color = AppTheme.neonPink
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final whitePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    switch (type) {
      case IllustrationType.workouts:
        // Draw Workout Girl Custom Vector Painter (running character detail inside neon frame)
        // 1. Running profile lines
        final bodyPath = Path()
          ..moveTo(center.dx - 15, center.dy - 35)
          ..quadraticBezierTo(center.dx + 5, center.dy - 10, center.dx - 10, center.dy + 20);
        canvas.drawPath(bodyPath, purplePaint);

        // Head
        canvas.drawCircle(Offset(center.dx - 15, center.dy - 45), 7, pinkPaint);

        // Active arms
        final armsPath = Path()
          ..moveTo(center.dx - 5, center.dy - 20)
          ..lineTo(center.dx + 20, center.dy - 15)
          ..lineTo(center.dx + 30, center.dy - 30);
        canvas.drawPath(armsPath, purplePaint);

        // Legs running
        final legPath1 = Path()
          ..moveTo(center.dx - 10, center.dy + 20)
          ..lineTo(center.dx + 15, center.dy + 35)
          ..lineTo(center.dx + 5, center.dy + 60);
        final legPath2 = Path()
          ..moveTo(center.dx - 10, center.dy + 20)
          ..lineTo(center.dx - 30, center.dy + 35)
          ..lineTo(center.dx - 25, center.dy + 65);
        canvas.drawPath(legPath1, purplePaint);
        canvas.drawPath(legPath2, pinkPaint);

        // Active Speed rings
        canvas.drawArc(Rect.fromCircle(center: center, radius: radius + 15), -0.5, 1.2, false, pinkPaint);
        break;

      case IllustrationType.healthy:
        // Draw Health/Yoga Meditation illustration (Zen balanced geometric structures)
        // 1. Base Lotus seating geometry
        final path = Path()
          ..moveTo(center.dx - 30, center.dy + 30)
          ..lineTo(center.dx + 30, center.dy + 30)
          ..lineTo(center.dx, center.dy - 20)
          ..close();
        canvas.drawPath(path, fillPaint..color = AppTheme.neonPurple.withOpacity(0.1));

        // Center spine / head of meditating character
        canvas.drawLine(Offset(center.dx, center.dy + 30), Offset(center.dx, center.dy - 15), purplePaint);
        canvas.drawCircle(Offset(center.dx, center.dy - 25), 8, pinkPaint);

        // Rounded arms in prayer/balance position
        final armsPath = Path()
          ..moveTo(center.dx - 25, center.dy)
          ..quadraticBezierTo(center.dx - 45, center.dy + 15, center.dx - 20, center.dy + 30)
          ..moveTo(center.dx + 25, center.dy)
          ..quadraticBezierTo(center.dx + 45, center.dy + 15, center.dx + 20, center.dy + 30);
        canvas.drawPath(armsPath, purplePaint);

        // Concentric expanding zen rings
        canvas.drawCircle(center, 40, whitePaint..color = Colors.white24);
        canvas.drawCircle(center, 65, whitePaint..color = Colors.white10);
        break;

      case IllustrationType.goals:
        // Draw Lifting / Fitness success illustration (Dumbbell and glowing bar charts)
        // 1. A glowing barbell across the center
        canvas.drawLine(Offset(center.dx - 50, center.dy), Offset(center.dx + 50, center.dy), purplePaint..strokeWidth = 6);
        // Dumbbell weights
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(center.dx - 60, center.dy - 20, 10, 40), const Radius.circular(4)), pinkPaint);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(center.dx + 50, center.dy - 20, 10, 40), const Radius.circular(4)), pinkPaint);

        // 2. Glowing progress bars rising behind the barbell
        final bar1 = Rect.fromLTWH(center.dx - 35, center.dy - 65, 12, 45);
        final bar2 = Rect.fromLTWH(center.dx - 10, center.dy - 85, 12, 65);
        final bar3 = Rect.fromLTWH(center.dx + 15, center.dy - 105, 12, 85);
        
        final barPaint = Paint()
          ..shader = AppTheme.purpleGradient.createShader(bar3)
          ..style = PaintingStyle.fill;
        
        canvas.drawRRect(RRect.fromRectAndRadius(bar1, const Radius.circular(3)), barPaint);
        canvas.drawRRect(RRect.fromRectAndRadius(bar2, const Radius.circular(3)), barPaint);
        canvas.drawRRect(RRect.fromRectAndRadius(bar3, const Radius.circular(3)), barPaint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
