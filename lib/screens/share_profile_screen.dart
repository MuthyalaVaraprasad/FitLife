import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../providers/fitness_provider.dart';
import '../widgets/glass_card.dart';

class ShareProfileScreen extends StatelessWidget {
  const ShareProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FitnessProvider>(context);
    final profile = provider.profile!;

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
                      'Share QR Card',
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
              const SizedBox(height: 40),

              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: GlassCard(
                      glow: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 20),
                          // Avatar circle with neon border
                          Container(
                            width: 72,
                            height: 72,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppTheme.pinkPurpleGradient,
                            ),
                            padding: const EdgeInsets.all(3),
                            child: Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.darkBgSecondary,
                              ),
                              child: const Center(
                                child: Text(
                                  'AJ',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontOutfit,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            profile.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            profile.email,
                            style: const TextStyle(
                              color: Colors.white38,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 25),

                          // Visual QR Code Bezel box
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppTheme.neonPurple, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.neonPurple.withOpacity(0.3),
                                  blurRadius: 16,
                                )
                              ],
                            ),
                            padding: const EdgeInsets.all(12),
                            child: CustomPaint(
                              painter: _QrPainter(),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Scan Profile QR Code',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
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

class _QrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintPurple = Paint()..color = AppTheme.neonPurple;
    final paintPink = Paint()..color = AppTheme.neonPink;
    final paintBlue = Paint()..color = AppTheme.neonBlue;

    // QR Code visual matrix lines & boxes
    // Top-Left corner finder box
    canvas.drawRect(const Rect.fromLTWH(0, 0, 30, 30), paintPurple);
    canvas.drawRect(const Rect.fromLTWH(5, 5, 20, 20), Paint()..color = Colors.white);
    canvas.drawRect(const Rect.fromLTWH(9, 9, 12, 12), paintPurple);

    // Top-Right corner finder box
    canvas.drawRect(Rect.fromLTWH(size.width - 30, 0, 30, 30), paintPurple);
    canvas.drawRect(Rect.fromLTWH(size.width - 25, 5, 20, 20), Paint()..color = Colors.white);
    canvas.drawRect(Rect.fromLTWH(size.width - 21, 9, 12, 12), paintPurple);

    // Bottom-Left corner finder box
    canvas.drawRect(Rect.fromLTWH(0, size.height - 30, 30, 30), paintPurple);
    canvas.drawRect(Rect.fromLTWH(5, size.height - 25, 20, 20), Paint()..color = Colors.white);
    canvas.drawRect(Rect.fromLTWH(9, size.height - 21, 12, 12), paintPurple);

    // Dynamic central pixel blobs
    canvas.drawRect(Rect.fromLTWH(size.width / 2 - 6, size.height / 2 - 6, 12, 12), paintPink);
    canvas.drawRect(Rect.fromLTWH(size.width / 2 + 10, size.height / 2 + 10, 10, 10), paintBlue);
    canvas.drawRect(Rect.fromLTWH(size.width - 35, size.height - 35, 15, 12), paintPurple);
    canvas.drawRect(Rect.fromLTWH(40, size.height - 30, 12, 15), paintBlue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
