import 'dart:async';
import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import 'onboarding_screens.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _loadingController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _loadingController, curve: Curves.easeInOut),
    );

    _loadingController.forward();

    Timer(const Duration(milliseconds: 3200), () {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, anim1, anim2) => const OnboardingScreens(),
          transitionsBuilder: (context, anim1, anim2, child) => FadeTransition(
            opacity: anim1,
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    });
  }

  @override
  void dispose() {
    _loadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: Stack(
          children: [
            // Background ambient glow circles
            Positioned(
              top: -100,
              left: -50,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.neonPurple.withOpacity(0.15),
                  // ignore: prefer_const_literals_to_create_immutables
                  boxShadow: [
                    const BoxShadow(
                      color: AppTheme.neonPurple,
                      blurRadius: 100,
                      spreadRadius: 20,
                    )
                  ],
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Premium Neon Runner Illustration
                  const SizedBox(
                    width: 180,
                    height: 180,
                    child: CustomPaint(
                      painter: RunnerIllustrationPainter(),
                    ),
                  ),
                  const SizedBox(height: 40),
                  // App Title
                  Text(
                    'FitLife',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 48,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w900,
                          foreground: Paint()
                            ..shader = AppTheme.pinkPurpleGradient.createShader(
                              const Rect.fromLTWH(0, 0, 200, 70),
                            ),
                        ),
                  ),
                  const SizedBox(height: 10),
                  // Tagline
                  Text(
                    'Your Health, Your Strength',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white54,
                          fontSize: 16,
                          letterSpacing: 1.2,
                        ),
                  ),
                  const SizedBox(height: 60),
                  // Loading Indicator
                  Column(
                    children: [
                      Text(
                        'Loading...',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white38,
                              fontSize: 12,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: 200,
                        height: 6,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: AnimatedBuilder(
                          animation: _progressAnimation,
                          builder: (context, child) {
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                width: 200 * _progressAnimation.value,
                                height: 6,
                                decoration: BoxDecoration(
                                  gradient: AppTheme.pinkPurpleGradient,
                                  borderRadius: BorderRadius.circular(3),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.neonPink.withOpacity(0.4),
                                      blurRadius: 6,
                                      offset: const Offset(0, 0),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Glowing Vector Runner Illustration Custom Painter
class RunnerIllustrationPainter extends CustomPainter {
  const RunnerIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Dynamic background glow
    final glowPaint = Paint()
      ..color = AppTheme.neonPurple.withOpacity(0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 40, glowPaint);

    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final neonPaint = Paint()
      ..color = AppTheme.neonPurple
      ..strokeWidth = 4.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final pinkPaint = Paint()
      ..color = AppTheme.neonPink
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Draw runner posture (futuristic dynamic neon lines)
    // 1. Torso/spine line
    final torsoPath = Path()
      ..moveTo(center.dx - 10, center.dy - 35)
      ..quadraticBezierTo(center.dx + 5, center.dy - 10, center.dx - 5, center.dy + 15);

    canvas.drawPath(torsoPath, neonPaint);
    canvas.drawPath(torsoPath, linePaint);

    // 2. Head
    canvas.drawCircle(Offset(center.dx - 12, center.dy - 46), 8, neonPaint);
    canvas.drawCircle(Offset(center.dx - 12, center.dy - 46), 7, linePaint);

    // 3. Front Leg (Running forward)
    final frontLegPath = Path()
      ..moveTo(center.dx - 5, center.dy + 15)
      ..lineTo(center.dx + 20, center.dy + 25)
      ..lineTo(center.dx + 10, center.dy + 50);

    canvas.drawPath(frontLegPath, neonPaint);
    canvas.drawPath(frontLegPath, linePaint);

    // 4. Back Leg (Running backward/extended)
    final backLegPath = Path()
      ..moveTo(center.dx - 5, center.dy + 15)
      ..lineTo(center.dx - 25, center.dy + 25)
      ..lineTo(center.dx - 22, center.dy + 55);

    canvas.drawPath(backLegPath, neonPaint);
    canvas.drawPath(backLegPath, pinkPaint);

    // 5. Front Arm
    final frontArmPath = Path()
      ..moveTo(center.dx - 5, center.dy - 20)
      ..lineTo(center.dx + 15, center.dy - 15)
      ..lineTo(center.dx + 25, center.dy - 35);

    canvas.drawPath(frontArmPath, neonPaint);
    canvas.drawPath(frontArmPath, linePaint);

    // 6. Back Arm
    final backArmPath = Path()
      ..moveTo(center.dx - 5, center.dy - 20)
      ..lineTo(center.dx - 20, center.dy - 10)
      ..lineTo(center.dx - 30, center.dy - 25);

    canvas.drawPath(backArmPath, neonPaint);
    canvas.drawPath(backArmPath, pinkPaint);

    // 7. Motion streaks behind
    canvas.drawLine(Offset(center.dx - 45, center.dy - 20), Offset(center.dx - 35, center.dy - 20), neonPaint);
    canvas.drawLine(Offset(center.dx - 50, center.dy), Offset(center.dx - 38, center.dy), pinkPaint);
    canvas.drawLine(Offset(center.dx - 40, center.dy + 20), Offset(center.dx - 32, center.dy + 20), neonPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
