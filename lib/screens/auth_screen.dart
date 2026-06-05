import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../themes/app_theme.dart';
import '../widgets/glass_card.dart';
import '../providers/fitness_provider.dart';
import '../services/firebase_service.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLoading = false;

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final userData = await FirebaseService.instance.loginWithGoogle();
      
      // Update local profile with display details from Google Sign-In
      final fitnessProvider = Provider.of<FitnessProvider>(context, listen: false);
      await fitnessProvider.init();
      
      if (fitnessProvider.profile != null) {
        await fitnessProvider.updateProfile(
          fitnessProvider.profile!.copyWith(
            name: userData['displayName'].toString().isNotEmpty 
                ? userData['displayName'] 
                : fitnessProvider.profile!.name,
            email: userData['email'].toString().isNotEmpty 
                ? userData['email'] 
                : fitnessProvider.profile!.email,
          ),
        );
      }
      
      _navigateToHome();
    } on FirebaseAuthException catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? 'Google Sign-In failed'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An unexpected error occurred: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _navigateToHome() {
    final fitnessProvider = Provider.of<FitnessProvider>(context, listen: false);
    fitnessProvider.init();

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, anim1, anim2) => const HomeScreen(),
        transitionsBuilder: (context, anim1, anim2, child) => FadeTransition(
          opacity: anim1,
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 600),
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
        child: Stack(
          children: [
            // Decorative Purple Glow
            Positioned(
              bottom: -80,
              right: -50,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.neonPink.withOpacity(0.15),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.neonPink.withOpacity(0.4),
                      blurRadius: 120,
                      spreadRadius: 20,
                    )
                  ],
                ),
              ),
            ),
            // Decorative Top Glow
            Positioned(
              top: -100,
              left: -50,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.neonPurple.withOpacity(0.1),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.neonPurple.withOpacity(0.3),
                      blurRadius: 100,
                      spreadRadius: 10,
                    )
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // App logo
                      Center(
                        child: Text(
                          'FitLife',
                          style: TextStyle(
                            fontFamily: AppTheme.fontOutfit,
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.0,
                            foreground: Paint()
                              ..shader = const LinearGradient(
                                colors: [AppTheme.neonPink, AppTheme.neonPurple],
                              ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Your Health, Your Strength',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 14,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 80),

                      // Welcome Header
                      Text(
                        'Welcome Back',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Sign in to sync your premium fitness stats',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 50),

                      // Sign in UI block
                      if (_isLoading)
                        const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.neonPurple),
                          ),
                        )
                      else
                        Column(
                          children: [
                            GlassCard(
                              padding: EdgeInsets.zero,
                              borderRadius: BorderRadius.circular(28),
                              glow: true,
                              onTap: _signInWithGoogle,
                              child: Container(
                                height: 56,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  gradient: AppTheme.darkCardGradient,
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // High-Fidelity Google Logo Icon Container
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          'G',
                                          style: TextStyle(
                                            fontFamily: AppTheme.fontOutfit,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: AppTheme.darkBgPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    const Text(
                                      'Sign in with Google',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),
                            const Text(
                              'Secure authentication powered by Google Cloud Console OAuth 2.0',
                              style: TextStyle(
                                color: Colors.white30,
                                fontSize: 11,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
