import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';

/// Official AirVault Splash Screen.
/// Displays the self-contained circular AirVault logo (which already includes
/// the AirVault wordmark and subtitle) on a clean solid Navy Blue canvas,
/// then navigates to the next screen using centralized named routes.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const String _logoAssetPath = 'assets/images/AppLogo.png';
  static const Duration _splashDuration = Duration(seconds: 2);

  Timer? _navigationTimer;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(_splashDuration, () async {
      if (!mounted || _hasNavigated) return;
      final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
      if (!isCurrent) return;

      _hasNavigated = true;
      final role = await AuthService.instance.restoreSessionRole();
      if (!mounted) return;
      if (role != null) {
        AppRoutes.navigateToRoleDashboard(context, role);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final logoSize = (screenWidth * 0.54).clamp(180.0, 240.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.navyBlue,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.navyBlue,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.navyBlue,
        body: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  const Spacer(flex: 3),

                  // Official circular AirVault logo (includes built-in wordmark)
                  Image.asset(
                    _logoAssetPath,
                    width: logoSize,
                    height: logoSize,
                    fit: BoxFit.contain,
                    semanticLabel: 'AirVault',
                  ),

                  const Spacer(flex: 3),

                  // Subtle loading indicator and concise tagline near bottom
                  const SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Everything HVAC. One Place.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.smallText.copyWith(
                      color: AppColors.white,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
