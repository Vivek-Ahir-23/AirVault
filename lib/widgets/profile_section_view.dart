import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/user_profile.dart';
import '../models/user_role.dart';
import '../services/auth_service.dart';
import 'logout_dialog.dart';

/// Reusable role-aware Profile Section body for AirVault.
///
/// Loads the authenticated user's profile from Firestore `users/{uid}` when
/// signed in, or displays clearly labelled placeholders when unauthenticated.
class ProfileSectionView extends StatelessWidget {
  const ProfileSectionView({
    super.key,
    required this.role,
    this.showMobileNumber = false,
  });

  final UserRole role;
  final bool showMobileNumber;

  String get _headingText {
    switch (role) {
      case UserRole.admin:
        return 'Admin Profile';
      case UserRole.customer:
        return 'Customer Profile';
      case UserRole.warehouseStaff:
        return 'Warehouse Staff Profile';
    }
  }

  void _handleAccountSettingsTap(BuildContext context) {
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
          content: Text(
            'Account Settings will be connected in a later step.',
            style: AppTextStyles.bodyText.copyWith(color: AppColors.white),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkSurface : AppColors.white;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.navyBlue;
    final titleColor = isDark ? AppColors.white : AppColors.navyBlue;
    final subtitleColor = isDark
        ? AppColors.darkMutedText
        : AppColors.electricBlue;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Profile Heading Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor, width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.electricBlue
                            : AppColors.navyBlue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        color: AppColors.cyan,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _headingText,
                            style: AppTextStyles.sectionHeading.copyWith(
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Account Role: ${role.displayName}',
                            style: AppTextStyles.smallText.copyWith(
                              color: subtitleColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Profile Information Section
              Text(
                'Profile Information',
                style: AppTextStyles.sectionHeading.copyWith(color: titleColor),
              ),
              const SizedBox(height: 10),
              FutureBuilder<UserProfile?>(
                future: AuthService.instance.fetchCurrentUserProfile(),
                builder: (context, snapshot) {
                  final profile = snapshot.data;
                  final hasError = snapshot.hasError;
                  final isLoading =
                      snapshot.connectionState == ConnectionState.waiting &&
                      AuthService.instance.isAuthenticated;

                  final fullNameValue = isLoading
                      ? 'Loading...'
                      : hasError
                      ? 'Unable to load right now'
                      : (profile != null && profile.fullName.isNotEmpty)
                      ? profile.fullName
                      : 'Available after sign-in';
                  final emailValue = isLoading
                      ? 'Loading...'
                      : hasError
                      ? 'Unable to load right now'
                      : (profile != null && profile.email.isNotEmpty)
                      ? profile.email
                      : 'Available after sign-in';
                  final mobileValue = isLoading
                      ? 'Loading...'
                      : hasError
                      ? 'Unable to load right now'
                      : (profile?.mobile != null && profile!.mobile!.isNotEmpty)
                      ? profile.mobile!
                      : 'Available after sign-in';
                  final roleValue =
                      profile?.role?.displayName ?? role.displayName;

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor, width: 1.1),
                    ),
                    child: Column(
                      children: [
                        _buildInfoRow(
                          icon: Icons.badge_outlined,
                          label: 'Full Name',
                          value: fullNameValue,
                          titleColor: titleColor,
                          subtitleColor: subtitleColor,
                        ),
                        Divider(color: borderColor, thickness: 0.6, height: 22),
                        _buildInfoRow(
                          icon: Icons.email_outlined,
                          label: 'Email Address',
                          value: emailValue,
                          titleColor: titleColor,
                          subtitleColor: subtitleColor,
                        ),
                        if (showMobileNumber) ...[
                          Divider(
                            color: borderColor,
                            thickness: 0.6,
                            height: 22,
                          ),
                          _buildInfoRow(
                            icon: Icons.phone_outlined,
                            label: 'Mobile Number',
                            value: mobileValue,
                            titleColor: titleColor,
                            subtitleColor: subtitleColor,
                          ),
                        ],
                        Divider(color: borderColor, thickness: 0.6, height: 22),
                        _buildInfoRow(
                          icon: Icons.verified_user_outlined,
                          label: 'Account Role',
                          value: roleValue,
                          titleColor: titleColor,
                          subtitleColor: subtitleColor,
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // Account Settings
              Material(
                color: bgColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: borderColor, width: 1.1),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: Icon(Icons.settings_outlined, color: subtitleColor),
                  title: Text(
                    'Account Settings',
                    style: AppTextStyles.bodyText.copyWith(
                      color: titleColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Preferences and security options',
                    style: AppTextStyles.smallText.copyWith(
                      color: subtitleColor,
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: subtitleColor,
                  ),
                  onTap: () => _handleAccountSettingsTap(context),
                ),
              ),
              const SizedBox(height: 24),

              // Logout Button (reuses existing Logout confirmation dialog)
              const LogoutButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color titleColor,
    required Color subtitleColor,
  }) {
    return Row(
      children: [
        Icon(icon, color: subtitleColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.smallText.copyWith(
                  color: subtitleColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodyText.copyWith(color: titleColor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
