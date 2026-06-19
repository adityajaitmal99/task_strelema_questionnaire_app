import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../routes/app_pages.dart';
import '../core/constants/app_strings.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _animationController.forward();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    final authController = Get.find<AuthController>();
    
    if (authController.currentUser != null) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E1E2F), Color(0xFF11111D)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final logoSize = constraints.maxWidth * 0.28;
                      final titleSize = screenWidth < 360 ? 22.0 : 28.0;
                      final subtitleSize = screenWidth < 360 ? 12.0 : 14.0;

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Responsive App Logo
                          Container(
                            width: logoSize,
                            height: logoSize,
                            padding: EdgeInsets.all(logoSize * 0.12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                              border: Border.all(
                                color: const Color(0xFF6C63FF).withValues(alpha: 0.4),
                                width: 2,
                              ),
                            ),
                            child: Image.asset(
                              AppStrings.appLogo,
                              fit: BoxFit.contain,
                              errorBuilder: (c, o, s) => Icon(
                                Icons.assignment_turned_in_rounded,
                                size: logoSize * 0.55,
                                color: const Color(0xFF6C63FF),
                              ),
                            ),
                          ),
                          SizedBox(height: screenWidth < 360 ? 20 : 28),
                          Text(
                            'STRELEMA',
                            style: TextStyle(
                              fontSize: titleSize,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 4.0,
                            ),
                          ),
                          SizedBox(height: screenWidth < 360 ? 6 : 10),
                          Text(
                            'Offline-First Questionnaire App',
                            style: TextStyle(
                              fontSize: subtitleSize,
                              color: Colors.grey[400],
                              letterSpacing: 1.2,
                            ),
                          ),
                          SizedBox(height: screenWidth < 360 ? 36 : 48),
                          SizedBox(
                            width: screenWidth < 360 ? 32 : 40,
                            height: screenWidth < 360 ? 32 : 40,
                            child: const CircularProgressIndicator(
                              color: Color(0xFF6C63FF),
                              strokeWidth: 3,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
