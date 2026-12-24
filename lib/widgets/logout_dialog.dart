import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';

/// Displays the AirVault Logout confirmation dialog.
///
/// Returns `true` if the user confirmed "Log Out", `false` if cancelled,
/// or `null` if dismissed by tapping outside.
///
/// Note: Firebase Authentication is not connected yet. When Firebase is
/// integrated in a later step, pass [onConfirmLogout] (or connect
/// `FirebaseAuth.instance.signOut()` here) before navigating to Login.
Future<bool?> showLogoutConfirmationDialog(
  BuildContext context, {
  VoidCallback? onConfirmLogout,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final dialogBg = isDark ? AppColors.darkSurface : AppColors.white;
  final titleColor = isDark ? AppColors.white : AppColors.primaryText;
  final messageColor = isDark
      ? AppColors.darkMutedText
      : AppColors.secondaryText;

  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.navyBlue,
            width: 1.2,
          ),
        ),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
        contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.electricBlue : AppColors.navyBlue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: AppColors.cyan,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Log Out',
              style: AppTextStyles.sectionHeading.copyWith(color: titleColor),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to log out of your AirVault account?',
          style: AppTextStyles.bodyText.copyWith(color: messageColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Cancel',
              style: AppTextStyles.buttonText.copyWith(
                color: isDark ? AppColors.white : AppColors.navyBlue,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop(true);
              if (onConfirmLogout != null) {
                onConfirmLogout();
                return;
              }
              try {
                await AuthService.instance.signOut();
                if (!context.mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (route) => false,
                );
              } on AuthServiceException catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      backgroundColor: isDark
                          ? AppColors.secondary
                          : AppColors.primary,
                      behavior: SnackBarBehavior.floating,
                      content: Text(
                        e.message,
                        style: AppTextStyles.bodyText.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.electricBlue,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('Log Out', style: AppTextStyles.buttonText),
          ),
        ],
      );
    },
  );
}

/// Reusable AirVault Logout button for future Account / Profile screens.
///
/// Opens [showLogoutConfirmationDialog] when tapped.
class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key, this.onConfirmLogout});

  /// Optional callback invoked when the user confirms "Log Out".
  final VoidCallback? onConfirmLogout;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton.icon(
        onPressed: () => showLogoutConfirmationDialog(
          context,
          onConfirmLogout: onConfirmLogout,
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.navyBlue,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.electricBlue, width: 1.2),
          ),
        ),
        icon: const Icon(Icons.logout_rounded, color: AppColors.cyan, size: 20),
        label: Text('Log Out', style: AppTextStyles.buttonText),
      ),
    );
  }
}
