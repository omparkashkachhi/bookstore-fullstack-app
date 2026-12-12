import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_config.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/responsive.dart';
import '../../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  late final Animation<double> _fade = Tween<double>(
    begin: 0.35,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final auth = context.read<AuthProvider>();
    await Future.wait([
      auth.init(),
      Future.delayed(const Duration(milliseconds: 2200)),
    ]);
    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      auth.isLoggedIn ? Routes.main : Routes.login,
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
      isDark ? const Color(0xFF061121) : const Color(0xFFEAF6FF),
      body: SizedBox.expand(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double indicatorSize =
            (constraints.maxWidth * 0.085).clamp(30.0, 40.0);

            return Stack(
              fit: StackFit.expand,
              children: [
                // CUSTOM SPLASH BACKGROUND IMAGE (with Gradient Fallback)
                Image.asset(
                  'assets/images/auth_image/splash_book.jpeg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF0A3F8A),
                          Color(0xFF1E88E5),
                          Color(0xFF8FD3FF),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: SafeArea(
                      child: ResponsiveCenter(
                        maxWidth: 500,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.auto_stories_rounded,
                                size: 72,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              AppConfig.appName,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              AppConfig.tagline,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Subtle Dark Mode tint if Dark Theme is active
                if (isDark)
                  Container(
                    color: const Color(0xFF061121).withValues(alpha: 0.25),
                  ),

                // DYNAMIC LOADING INDICATOR
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: constraints.maxHeight * 0.175,
                  child: Center(
                    child: SizedBox(
                      height: indicatorSize,
                      width: indicatorSize,
                      child: CircularProgressIndicator(
                        strokeWidth: 3.5,
                        color: isDark ? AppColors.accent : context.primary,
                      ),
                    ),
                  ),
                ),

                // ANIMATED WELCOME TEXT
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: constraints.maxHeight * 0.115,
                  child: Center(
                    child: FadeTransition(
                      opacity: _fade,
                      child: Text(
                        'Welcome...',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.4,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF082B62),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}