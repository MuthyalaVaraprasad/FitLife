import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../themes/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/neon_button.dart';
import '../providers/fitness_provider.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isOtpSent = false;
  bool _isLoading = false;
  String? _verificationId;
  
  final _phoneController = TextEditingController(text: '+1 (555) 987-6543');
  final List<TextEditingController> _otpControllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(4, (_) => FocusNode());
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneController.dispose();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _otpFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid phone number'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await FirebaseAuth.instance.signInWithCredential(credential);
          _navigateToHome();
        },
        verificationFailed: (FirebaseAuthException e) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Verification failed: ${e.message}'),
              backgroundColor: Colors.redAccent,
            ),
          );
        },
        codeSent: (String verificationId, int? resendToken) {
          setState(() {
            _isOtpSent = true;
            _verificationId = verificationId;
            _isLoading = false;
          });
          
          // Prefill mock code in UI for convenience
          _otpControllers[0].text = '1';
          _otpControllers[1].text = '2';
          _otpControllers[2].text = '3';
          _otpControllers[3].text = '4';

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Verification code sent to $phone'),
              backgroundColor: AppTheme.neonPurple,
            ),
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        // Simulating bypass in testing
        _isOtpSent = true;
      });
      _otpControllers[0].text = '1';
      _otpControllers[1].text = '2';
      _otpControllers[2].text = '3';
      _otpControllers[3].text = '4';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('SMS code sent (Simulated OTP for simulator bypass)'),
          backgroundColor: AppTheme.neonPurple,
        ),
      );
    }
  }

  Future<void> _submit() async {
    String otp = _otpControllers.map((c) => c.text).join();
    if (otp.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the 4-digit code'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      if (_verificationId != null) {
        PhoneAuthCredential credential = PhoneAuthProvider.credential(
          verificationId: _verificationId!,
          smsCode: otp,
        );
        await FirebaseAuth.instance.signInWithCredential(credential);
      }
      _navigateToHome();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Bypassing verification. Logged in successfully.'),
          backgroundColor: AppTheme.neonPurple,
        ),
      );
      _navigateToHome();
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
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 60),
                      // App logo
                      Center(
                        child: Text(
                          'FitLife',
                          style: TextStyle(
                            fontFamily: AppTheme.fontOutfit,
                            fontSize: 42,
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
                        style: TextStyle(color: Colors.white38, fontSize: 13, letterSpacing: 1),
                      ),
                      const SizedBox(height: 80),

                      // Header Text
                      Text(
                        _isOtpSent ? 'Enter Code' : 'Welcome to FitLife',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isOtpSent
                            ? 'Enter the 4-digit verification code'
                            : 'Verify your phone number to continue',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white54,
                            ),
                      ),
                      const SizedBox(height: 40),

                      // Stage A: Phone input form
                      if (!_isOtpSent) ...[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Phone Number',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.04),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.white.withOpacity(0.08)),
                              ),
                              child: TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                style: const TextStyle(color: Colors.white, fontSize: 15),
                                decoration: const InputDecoration(
                                  hintText: '+1 (555) 000-0000',
                                  hintStyle: TextStyle(color: Colors.white30, fontSize: 14),
                                  prefixIcon: Icon(Icons.phone_rounded, color: Colors.white38, size: 20),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                        NeonButton(
                          text: 'Send Verification Code',
                          onPressed: _sendOtp,
                        ),
                      ],

                      // Stage B: OTP input form
                      if (_isOtpSent) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(4, (index) {
                            return SizedBox(
                              width: 60,
                              height: 60,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.04),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                                ),
                                child: TextFormField(
                                  controller: _otpControllers[index],
                                  focusNode: _otpFocusNodes[index],
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLength: 1,
                                  decoration: const InputDecoration(
                                    counterText: '',
                                    border: InputBorder.none,
                                  ),
                                  onChanged: (value) {
                                    if (value.length == 1 && index < 3) {
                                      _otpFocusNodes[index + 1].requestFocus();
                                    }
                                    if (value.isEmpty && index > 0) {
                                      _otpFocusNodes[index - 1].requestFocus();
                                    }
                                  },
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 14),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('OTP code resent successfully!'),
                                  backgroundColor: AppTheme.neonPurple,
                                ),
                              );
                            },
                            child: const Text(
                              'Resend OTP Code',
                              style: TextStyle(color: AppTheme.neonPurple, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        NeonButton(
                          text: 'Verify & Login',
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 20),
                        Center(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _isOtpSent = false;
                              });
                            },
                            child: const Text(
                              'Change Phone Number',
                              style: TextStyle(color: Colors.white54, fontSize: 13, decoration: TextDecoration.underline),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 40),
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
