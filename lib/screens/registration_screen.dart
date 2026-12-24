import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/network/network_service.dart';
import '../core/theme/app_theme.dart';
import '../models/user_role.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../widgets/auth_validators.dart';
import '../widgets/network_status_banner.dart';

/// Customer Registration Screen UI for AirVault (Week 1 - Step 2, Part 2).
///
/// Modern, commercial HVAC trade-supply registration layout using only the
/// four official AirVault brand colors and Poppins typography.
/// Includes local form validation (with Indian mobile number format) and
/// password visibility toggles only.
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  static const String _logoAssetPath = 'assets/images/AppLogo.png';

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _hasSubmitted = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateFullName(String? value) =>
      AuthValidators.validateFullName(value);

  String? _validateEmail(String? value) => AuthValidators.validateEmail(value);

  String? _validateMobile(String? value) =>
      AuthValidators.validateIndianMobile(value);

  String? _validatePassword(String? value) =>
      AuthValidators.validateRegistrationPassword(value);

  String? _validateConfirmPassword(String? value) =>
      AuthValidators.validateConfirmPassword(value, _passwordController.text);

  Future<void> _handleCreateAccount() async {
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
      await AuthService.instance.registerCustomer(
        fullName: _fullNameController.text,
        email: _emailController.text,
        mobile: _mobileController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;

      _showFeedbackSnackBar(
        'Account created successfully. Welcome to AirVault!',
      );
      AppRoutes.navigateToRoleDashboard(context, UserRole.customer);
    } on AuthServiceException catch (e) {
      if (!mounted) return;
      _showFeedbackSnackBar(e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      _showFeedbackSnackBar(
        'Something went wrong. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showFeedbackSnackBar(String message, {bool isError = false}) {
    // Avoid duplicate error UI when NetworkStatusBanner already displays offline status.
    if (isError && message == NetworkService.noInternetMessage) {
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
          action: isError
              ? SnackBarAction(
                  label: 'Retry',
                  textColor: AppColors.cyan,
                  onPressed: _handleCreateAccount,
                )
              : null,
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final logoSize = (screenWidth * 0.23).clamp(84.0, 110.0);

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
          backgroundColor: heroColor,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Navy Blue Hero Header matching the Splash Screen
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
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
                          child: Form(
                            key: _formKey,
                            autovalidateMode: _hasSubmitted
                                ? AutovalidateMode.onUserInteraction
                                : AutovalidateMode.disabled,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Crisp Cyan accent pill at top of sheet
                                Center(
                                  child: Container(
                                    width: 44,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: AppColors.cyan,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // Trade Account Section Label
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
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'TRADE ACCOUNT',
                                        style: AppTextStyles.smallText.copyWith(
                                          color: AppColors.white,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                NetworkStatusBanner(
                                  onRetry: () => NetworkService.instance
                                      .checkConnectivity(),
                                ),

                                // Full Name
                                _buildFieldLabel('Full Name', headingColor),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _fullNameController,
                                  keyboardType: TextInputType.name,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  style: AppTextStyles.bodyText.copyWith(
                                    color: headingColor,
                                  ),
                                  decoration: _buildInputDecoration(
                                    hintText: 'Enter your full name',
                                    prefixIcon: Icon(
                                      Icons.person_outline_rounded,
                                      color: iconColor,
                                    ),
                                    isDark: isDark,
                                  ),
                                  validator: _validateFullName,
                                ),
                                const SizedBox(height: 16),

                                // Email Address
                                _buildFieldLabel('Email Address', headingColor),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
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

                                // Mobile Number (Indian +91)
                                _buildFieldLabel('Mobile Number', headingColor),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _mobileController,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.next,
                                  style: AppTextStyles.bodyText.copyWith(
                                    color: headingColor,
                                  ),
                                  decoration: _buildInputDecoration(
                                    hintText: '98765 43210',
                                    prefixIcon: _buildIndiaCodePrefix(isDark),
                                    isDark: isDark,
                                  ),
                                  validator: _validateMobile,
                                ),
                                const SizedBox(height: 16),

                                // Password
                                _buildFieldLabel('Password', headingColor),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.next,
                                  onChanged: (_) {
                                    // Re-validate Confirm Password when Password changes
                                    if (_hasSubmitted) {
                                      _formKey.currentState?.validate();
                                    }
                                  },
                                  style: AppTextStyles.bodyText.copyWith(
                                    color: headingColor,
                                  ),
                                  decoration: _buildInputDecoration(
                                    hintText: 'Min 8 chars, A-Z, a-z & 0-9',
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
                                          _obscurePassword = !_obscurePassword;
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
                                const SizedBox(height: 16),

                                // Confirm Password
                                _buildFieldLabel(
                                  'Confirm Password',
                                  headingColor,
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _confirmPasswordController,
                                  obscureText: _obscureConfirmPassword,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) =>
                                      _handleCreateAccount(),
                                  style: AppTextStyles.bodyText.copyWith(
                                    color: headingColor,
                                  ),
                                  decoration: _buildInputDecoration(
                                    hintText: 'Re-enter your password',
                                    prefixIcon: Icon(
                                      Icons.lock_outline_rounded,
                                      color: iconColor,
                                    ),
                                    suffixIcon: IconButton(
                                      tooltip: _obscureConfirmPassword
                                          ? 'Show confirm password'
                                          : 'Hide confirm password',
                                      onPressed: () {
                                        setState(() {
                                          _obscureConfirmPassword =
                                              !_obscureConfirmPassword;
                                        });
                                      },
                                      icon: Icon(
                                        _obscureConfirmPassword
                                            ? Icons.visibility_off_rounded
                                            : Icons.visibility_rounded,
                                        color: iconColor,
                                      ),
                                    ),
                                    isDark: isDark,
                                  ),
                                  validator: _validateConfirmPassword,
                                ),
                                const SizedBox(height: 28),

                                // Primary CTA Button
                                SizedBox(
                                  height: 54,
                                  child: ElevatedButton(
                                    onPressed: _isLoading
                                        ? null
                                        : _handleCreateAccount,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.electricBlue,
                                      foregroundColor: AppColors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: _isLoading
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.2,
                                              color: AppColors.white,
                                            ),
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                'Create Account',
                                                style: AppTextStyles.buttonText,
                                              ),
                                              const SizedBox(width: 8),
                                              const Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 20,
                                                color: AppColors.white,
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // Divider + Bottom Login Prompt
                                Divider(
                                  color: isDark
                                      ? AppColors.electricBlue
                                      : AppColors.navyBlue,
                                  thickness: 0.5,
                                ),
                                const SizedBox(height: 16),

                                // Bottom Login prompt
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      'Already have an account? ',
                                      style: AppTextStyles.bodyText.copyWith(
                                        color: headingColor,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pushReplacementNamed(
                                          context,
                                          AppRoutes.login,
                                        );
                                      },
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 2,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        'Login',
                                        style: AppTextStyles.bodyText.copyWith(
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
    );
  }

  /// Builds the Navy Blue hero header with logo, main heading, and subtitle.
  Widget _buildHeroHeader({required double logoSize}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 26),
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
            'Create Your Account',
            textAlign: TextAlign.center,
            style: AppTextStyles.displayHeading.copyWith(
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Register to access AirVault trade supplies.',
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

  /// Builds a clean +91 Indian country-code prefix badge for the Mobile field.
  Widget _buildIndiaCodePrefix(bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.phone_outlined,
            color: isDark ? AppColors.accent : AppColors.secondary,
            size: 20,
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? AppColors.electricBlue : AppColors.navyBlue,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '+91',
              style: AppTextStyles.smallText.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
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
