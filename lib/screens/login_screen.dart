import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/network/network_service.dart';
import '../core/theme/app_theme.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../widgets/auth_validators.dart';
import '../widgets/network_status_banner.dart';

/// Email & Password Login Screen UI for AirVault (Week 1 - Step 2, Part 3).
///
/// Matches the Splash Screen and Registration Screen design using only the
/// four official AirVault brand colors and Poppins typography.
/// Includes local form validation and password visibility toggle only.
/// Backend/Firebase authentication will be connected in a later task.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const String _logoAssetPath = 'assets/images/AppLogo.png';

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _hasSubmitted = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) => AuthValidators.validateEmail(value);

  String? _validatePassword(String? value) =>
      AuthValidators.validateLoginPassword(value);

  Future<void> _handleLogin() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();

    if (!_hasSubmitted) {
      setState(() {
        _hasSubmitted = true;
      });
    }

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final role = await AuthService.instance.loginWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      AppRoutes.navigateToRoleDashboard(context, role);
    } on AuthServiceException catch (e) {
      if (!mounted) return;
      _showErrorSnackBar(e.message);
    } catch (_) {
      if (!mounted) return;
      _showErrorSnackBar('Unable to sign in right now. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorSnackBar(String message) {
    // Avoid duplicate error UI when NetworkStatusBanner already displays offline status.
    if (message == NetworkService.noInternetMessage) {
      return;
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isDark ? AppColors.secondary : AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          action: SnackBarAction(
            label: 'Retry',
            textColor: AppColors.cyan,
            onPressed: _handleLogin,
          ),
          content: Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.cyan,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.bodyText.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  void _handleForgotPassword() {
    Navigator.pushReplacementNamed(context, AppRoutes.forgotPassword);
  }

  void _navigateToRegister() {
    Navigator.pushReplacementNamed(context, AppRoutes.register);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final logoSize = (screenWidth * 0.24).clamp(88.0, 114.0);

    final heroColor = isDark ? AppColors.darkCanvas : AppColors.navyBlue;
    final sheetColor = isDark ? AppColors.darkSurface : AppColors.white;
    final headingColor = isDark ? AppColors.white : AppColors.primaryText;
    final subtitleColor = isDark ? AppColors.accent : AppColors.secondaryText;
    final iconColor = isDark ? AppColors.darkMutedText : AppColors.secondary;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: heroColor,
        statusBarIconBrightness: Brightness.light,
      ),
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: sheetColor,
          body: Container(
            color: heroColor,
            child: SafeArea(
              bottom: false,
              child: Container(
                color: sheetColor,
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Container(
                    color: heroColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Navy Blue Hero Header matching Splash and Registration
                        _buildHeroHeader(logoSize: logoSize),

                        // Overlapping Rounded Form Sheet
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: sheetColor,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(28),
                            ),
                            border: isDark
                                ? const Border(
                                    top: BorderSide(
                                      color: AppColors.darkBorder,
                                      width: 1.2,
                                    ),
                                  )
                                : null,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 460),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  16,
                                  24,
                                  36,
                                ),
                                child: Form(
                                  key: _formKey,
                                  autovalidateMode: _hasSubmitted
                                      ? AutovalidateMode.onUserInteraction
                                      : AutovalidateMode.disabled,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // Crisp Cyan accent pill at top of sheet
                                      Center(
                                        child: Container(
                                          width: 44,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: AppColors.cyan,
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 20),

                                      // Trade Portal Section Badge
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isDark
                                                  ? AppColors.electricBlue
                                                  : AppColors.navyBlue,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              'TRADE PORTAL',
                                              style: AppTextStyles.smallText
                                                  .copyWith(
                                                    color: AppColors.white,
                                                    fontWeight: FontWeight.w600,
                                                    letterSpacing: 0.8,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 20),

                                      NetworkStatusBanner(
                                        onRetry: () => NetworkService.instance
                                            .checkConnectivity(),
                                      ),

                                      // Email Address
                                      _buildFieldLabel(
                                        'Email Address',
                                        headingColor,
                                      ),
                                      const SizedBox(height: 6),
                                      TextFormField(
                                        controller: _emailController,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        autocorrect: false,
                                        textInputAction: TextInputAction.next,
                                        style: AppTextStyles.bodyText.copyWith(
                                          color: headingColor,
                                        ),
                                        decoration: _buildInputDecoration(
                                          hintText: 'name@company.com',
                                          prefixIcon: Icon(
                                            Icons.email_outlined,
                                            color: iconColor,
                                          ),
                                          isDark: isDark,
                                        ),
                                        validator: _validateEmail,
                                      ),
                                      const SizedBox(height: 16),

                                      // Password
                                      _buildFieldLabel(
                                        'Password',
                                        headingColor,
                                      ),
                                      const SizedBox(height: 6),
                                      TextFormField(
                                        controller: _passwordController,
                                        obscureText: _obscurePassword,
                                        textInputAction: TextInputAction.done,
                                        onFieldSubmitted: (_) => _handleLogin(),
                                        style: AppTextStyles.bodyText.copyWith(
                                          color: headingColor,
                                        ),
                                        decoration: _buildInputDecoration(
                                          hintText: 'Enter your password',
                                          prefixIcon: Icon(
                                            Icons.lock_outline_rounded,
                                            color: iconColor,
                                          ),
                                          suffixIcon: IconButton(
                                            tooltip: _obscurePassword
                                                ? 'Show password'
                                                : 'Hide password',
                                            onPressed: () {
                                              setState(() {
                                                _obscurePassword =
                                                    !_obscurePassword;
                                              });
                                            },
                                            icon: Icon(
                                              _obscurePassword
                                                  ? Icons.visibility_off_rounded
                                                  : Icons.visibility_rounded,
                                              color: iconColor,
                                            ),
                                          ),
                                          isDark: isDark,
                                        ),
                                        validator: _validatePassword,
                                      ),
                                      const SizedBox(height: 8),

                                      // Forgot Password action
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          onPressed: _handleForgotPassword,
                                          child: Text(
                                            'Forgot Password?',
                                            style: AppTextStyles.smallText
                                                .copyWith(
                                                  color: subtitleColor,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13,
                                                ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),

                                      // Primary Login CTA Button
                                      SizedBox(
                                        height: 54,
                                        child: ElevatedButton(
                                          onPressed: _isLoading
                                              ? null
                                              : _handleLogin,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                AppColors.electricBlue,
                                            foregroundColor: AppColors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                          child: _isLoading
                                              ? const SizedBox(
                                                  width: 22,
                                                  height: 22,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2.2,
                                                        color: AppColors.white,
                                                      ),
                                                )
                                              : Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      'Login',
                                                      style: AppTextStyles
                                                          .buttonText,
                                                    ),
                                                    const SizedBox(width: 8),
                                                    const Icon(
                                                      Icons
                                                          .arrow_forward_rounded,
                                                      size: 20,
                                                      color: AppColors.white,
                                                    ),
                                                  ],
                                                ),
                                        ),
                                      ),
                                      const SizedBox(height: 24),

                                      // Divider + Bottom Register Prompt
                                      Divider(
                                        color: isDark
                                            ? AppColors.electricBlue
                                            : AppColors.navyBlue,
                                        thickness: 0.5,
                                      ),
                                      const SizedBox(height: 16),

                                      Wrap(
                                        alignment: WrapAlignment.center,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            "Don't have an account? ",
                                            style: AppTextStyles.bodyText
                                                .copyWith(color: headingColor),
                                          ),
                                          TextButton(
                                            onPressed: _navigateToRegister,
                                            style: TextButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                    vertical: 2,
                                                  ),
                                              minimumSize: Size.zero,
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            child: Text(
                                              'Register',
                                              style: AppTextStyles.bodyText
                                                  .copyWith(
                                                    color: subtitleColor,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the Navy Blue hero header with logo, main heading, and subtitle.
  Widget _buildHeroHeader({required double logoSize}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.cyan, width: 2),
            ),
            child: Image.asset(
              _logoAssetPath,
              width: logoSize,
              height: logoSize,
              fit: BoxFit.contain,
              semanticLabel: 'AirVault',
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Welcome Back',
            textAlign: TextAlign.center,
            style: AppTextStyles.displayHeading.copyWith(
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Sign in to your AirVault account.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyText.copyWith(color: AppColors.cyan),
          ),
        ],
      ),
    );
  }

  /// Builds a clean bold field label above each TextFormField.
  Widget _buildFieldLabel(String label, Color color) {
    return Text(
      label,
      style: AppTextStyles.smallText.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
    );
  }

  /// Builds consistent modern InputDecoration using only official brand colors.
  InputDecoration _buildInputDecoration({
    required String hintText,
    required Widget prefixIcon,
    required bool isDark,
    Widget? suffixIcon,
  }) {
    final borderRadius = BorderRadius.circular(12);
    final errorColor = isDark ? AppColors.cyan : AppColors.navyBlue;

    return InputDecoration(
      hintText: hintText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: isDark ? AppColors.darkInputFill : AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.electricBlue,
          width: 1.3,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.electricBlue,
          width: 1.3,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: const BorderSide(color: AppColors.cyan, width: 2.0),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: errorColor, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: errorColor, width: 2.0),
      ),
    );
  }
}
