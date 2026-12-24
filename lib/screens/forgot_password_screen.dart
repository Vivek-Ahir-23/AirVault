import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/network/network_service.dart';
import '../core/theme/app_theme.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../widgets/auth_validators.dart';
import '../widgets/network_status_banner.dart';

/// Forgot Password Screen UI for AirVault (Week 1 - Step 2, Part 4).
///
/// Matches the Login and Registration screens using only the four official
/// AirVault brand colors and Poppins typography.
/// Performs local email validation only; Firebase password reset will be
/// connected in a later task.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const String _logoAssetPath = 'assets/images/AppLogo.png';

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  bool _hasSubmitted = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) => AuthValidators.validateEmail(value);

  Future<void> _handleSendResetLink() async {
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
      await AuthService.instance.sendPasswordResetEmail(_emailController.text);
      if (!mounted) return;
      await _showResetSuccessDialog();
    } on AuthServiceException catch (e) {
      if (!mounted) return;
      _showFeedbackSnackBar(e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      _showFeedbackSnackBar(
        'Unable to send reset email right now. Please try again.',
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

  Future<void> _showResetSuccessDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? AppColors.navyBlue : AppColors.white;
    final titleColor = isDark ? AppColors.white : AppColors.primaryText;
    final messageColor = isDark ? AppColors.accent : AppColors.secondaryText;

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: dialogBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isDark ? AppColors.electricBlue : AppColors.navyBlue,
              width: 1.2,
            ),
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.electricBlue : AppColors.navyBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.mark_email_read_outlined,
                  color: AppColors.cyan,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Reset Link Sent',
                  style: AppTextStyles.sectionHeading.copyWith(
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'If an account exists for this email, a password reset link has been sent. Please check your inbox.',
            style: AppTextStyles.bodyText.copyWith(color: messageColor),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _navigateBackToLogin();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.electricBlue,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text('Back to Sign In', style: AppTextStyles.buttonText),
              ),
            ),
          ],
        );
      },
    );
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
                  onPressed: _handleSendResetLink,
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

  void _navigateBackToLogin() {
    Navigator.pushReplacementNamed(context, AppRoutes.login);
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
          backgroundColor: heroColor,
          body: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Navy Blue Hero Header matching Login and Registration
                          _buildHeroHeader(logoSize: logoSize),

                          // Overlapping Rounded Form Sheet filling remaining height
                          Expanded(
                            child: Container(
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
                                  constraints: const BoxConstraints(
                                    maxWidth: 460,
                                  ),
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
                                                borderRadius:
                                                    BorderRadius.circular(2),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 20),

                                          // Account Recovery Badge
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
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
                                                  'ACCOUNT RECOVERY',
                                                  style: AppTextStyles.smallText
                                                      .copyWith(
                                                        color: AppColors.white,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        letterSpacing: 0.8,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 20),

                                          NetworkStatusBanner(
                                            onRetry: () => NetworkService
                                                .instance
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
                                            textInputAction:
                                                TextInputAction.done,
                                            onFieldSubmitted: (_) =>
                                                _handleSendResetLink(),
                                            style: AppTextStyles.bodyText
                                                .copyWith(color: headingColor),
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
                                          const SizedBox(height: 28),

                                          // Primary Send Reset Link CTA Button
                                          SizedBox(
                                            height: 54,
                                            child: ElevatedButton(
                                              onPressed: _isLoading
                                                  ? null
                                                  : _handleSendResetLink,
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.electricBlue,
                                                foregroundColor:
                                                    AppColors.white,
                                                disabledBackgroundColor:
                                                    AppColors.electricBlue,
                                                disabledForegroundColor:
                                                    AppColors.white,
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
                                                            color:
                                                                AppColors.white,
                                                          ),
                                                    )
                                                  : Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text(
                                                          'Send Reset Link',
                                                          style: AppTextStyles
                                                              .buttonText,
                                                        ),
                                                        const SizedBox(
                                                          width: 8,
                                                        ),
                                                        const Icon(
                                                          Icons
                                                              .arrow_forward_rounded,
                                                          size: 20,
                                                          color:
                                                              AppColors.white,
                                                        ),
                                                      ],
                                                    ),
                                            ),
                                          ),
                                          const SizedBox(height: 24),

                                          // Divider + Back to Login Link
                                          Divider(
                                            color: isDark
                                                ? AppColors.electricBlue
                                                : AppColors.navyBlue,
                                            thickness: 0.5,
                                          ),
                                          const SizedBox(height: 16),

                                          Center(
                                            child: TextButton.icon(
                                              onPressed: _navigateBackToLogin,
                                              icon: Icon(
                                                Icons.arrow_back_rounded,
                                                size: 18,
                                                color: subtitleColor,
                                              ),
                                              label: Text(
                                                'Back to Login',
                                                style: AppTextStyles.bodyText
                                                    .copyWith(
                                                      color: subtitleColor,
                                                      fontWeight:
                                                          FontWeight.w700,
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
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the Navy Blue hero header with logo, heading, and description.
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
            'Forgot Password?',
            textAlign: TextAlign.center,
            style: AppTextStyles.displayHeading.copyWith(
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Enter your registered email address and we'll help you reset your password.",
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyText.copyWith(color: AppColors.cyan),
          ),
        ],
      ),
    );
  }

  /// Builds a clean bold field label above the TextFormField.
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
  }) {
    final borderRadius = BorderRadius.circular(12);
    final errorColor = isDark ? AppColors.cyan : AppColors.navyBlue;

    return InputDecoration(
      hintText: hintText,
      prefixIcon: prefixIcon,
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
