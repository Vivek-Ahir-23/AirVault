import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/user_role.dart';
import '../widgets/profile_section_view.dart';

/// Admin Profile Screen for AirVault (Week 1 - Step 3, Part 5).
class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkCanvas : AppColors.white,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.navyBlue,
        foregroundColor: AppColors.white,
        title: const Text('Admin Profile'),
      ),
      body: const SafeArea(child: ProfileSectionView(role: UserRole.admin)),
    );
  }
}

/// Customer Profile Screen for AirVault (Week 1 - Step 3, Part 5).
class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkCanvas : AppColors.white,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.navyBlue,
        foregroundColor: AppColors.white,
        title: const Text('Customer Profile'),
      ),
      body: const SafeArea(
        child: ProfileSectionView(
          role: UserRole.customer,
          showMobileNumber: true,
        ),
      ),
    );
  }
}

/// Warehouse Staff Profile Screen for AirVault (Week 1 - Step 3, Part 5).
class WarehouseProfileScreen extends StatelessWidget {
  const WarehouseProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkCanvas : AppColors.white,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.navyBlue,
        foregroundColor: AppColors.white,
        title: const Text('Warehouse Staff Profile'),
      ),
      body: const SafeArea(
        child: ProfileSectionView(role: UserRole.warehouseStaff),
      ),
    );
  }
}
