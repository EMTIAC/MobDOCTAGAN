import 'package:flutter/material.dart';
import '../../core/app_export.dart';

/// DOCTAGAN – Splash Screen
/// Modern medical intro screen + API-ready auth redirection
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeLogo;

  @override
  void initState() {
    super.initState();
    _initAnimation();
    _initApp();
  }

  /// ---------------------------------------------
  /// 🟦 Init Fade Animation (Logo)
  /// ---------------------------------------------
  void _initAnimation() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );

    _fadeLogo = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  /// ---------------------------------------------
  /// 🟩 Simulated Init + Future API Auth Check
  /// ---------------------------------------------
  Future<void> _initApp() async {
    await Future.delayed(const Duration(seconds: 2));

    // 🔒 In the future: Check secure token here
    final bool isAuthenticated = false;

    if (!mounted) return;

    if (isAuthenticated) {
      Navigator.pushReplacementNamed(context, '/home-dashboard');
    } else {
      Navigator.pushReplacementNamed(context, '/login-screen');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// ---------------------------------------------
  /// 🟦 UI (Modern + Clean)
  /// ---------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _fadeLogo,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                /// Logo (keep Figma style)
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white, 
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Image.asset(
                    "assets/images/DOCTAGAN.png", 
                    fit: BoxFit.contain,
                  ),
                ),


                const SizedBox(height: 20),

                /// Brand
                Text(
                  "DOCTAGAN",
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF213244),
                  ),
                ),

                const SizedBox(height: 6),

                /// Underline Accent
                Container(
                  width: 80,
                  height: 3,
                  decoration: BoxDecoration(
                    color: const Color(0xFF53AD31),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                const SizedBox(height: 12),

                /// Tagline
                Text(
                  "Prêt(e) pour gérer vos soins ?",
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF7A8590),
                  ),
                ),

                const SizedBox(height: 40),

                /// Loader
                const CircularProgressIndicator(
                  strokeWidth: 2.8,
                  valueColor: AlwaysStoppedAnimation(Color(0xFF2072B8)),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
