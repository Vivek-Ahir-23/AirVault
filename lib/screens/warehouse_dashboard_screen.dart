import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/user_role.dart';
import '../routes/app_routes.dart';
import '../widgets/profile_section_view.dart';

/// Warehouse Staff Dashboard UI for AirVault (Week 1 - Step 3, Part 3).
///
/// Uses only the four official AirVault brand colors and Poppins typography.
/// Displays clearly labelled placeholders and empty states until Firebase,
/// Firestore inventory, and order fulfilment APIs are connected.
class WarehouseDashboardScreen extends StatefulWidget {
  const WarehouseDashboardScreen({super.key});

  @override
  State<WarehouseDashboardScreen> createState() =>
      _WarehouseDashboardScreenState();
}

class _WarehouseDashboardScreenState extends State<WarehouseDashboardScreen> {
  static const String _logoAssetPath = 'assets/images/AppLogo.png';
  static const double _tabletBreakpoint = 768.0;

  int _selectedTabIndex = 0;
  String? _selectedActionLabel;

  void _selectTab(int index, {String? actionLabel}) {
    setState(() {
      _selectedTabIndex = index;
      _selectedActionLabel = actionLabel;
    });
  }

  void _showNotificationsPlaceholder() {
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
            'Notifications will be connected in a later step.',
            style: AppTextStyles.bodyText.copyWith(color: AppColors.white),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isTablet = screenWidth >= _tabletBreakpoint;

    final scaffoldBg = isDark ? AppColors.darkCanvas : AppColors.white;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: _buildHeader(isDark),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: _buildCurrentTab(isDark: isDark, isTablet: isTablet),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(isDark),
    );
  }

  /// A. Modern Header with AirVault logo badge, notifications, and profile.
  PreferredSizeWidget _buildHeader(bool isDark) {
    final barBg = isDark ? AppColors.darkSurface : AppColors.navyBlue;
    final dividerColor = isDark
        ? AppColors.darkBorder
        : AppColors.electricBlue.withValues(alpha: 0.25);

    return AppBar(
      toolbarHeight: 64,
      backgroundColor: barBg,
      foregroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.navyBlue,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.cyan.withValues(alpha: 0.6),
                width: 1,
              ),
            ),
            child: Image.asset(
              _logoAssetPath,
              width: 28,
              height: 28,
              fit: BoxFit.contain,
              semanticLabel: 'AirVault',
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'AirVault',
                style: AppTextStyles.cardHeading.copyWith(
                  color: AppColors.white,
                  height: 1.1,
                ),
              ),
              Text(
                'WAREHOUSE',
                style: AppTextStyles.smallText.copyWith(
                  color: AppColors.cyan,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.9,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        _buildHeaderAction(
          tooltip: 'Notifications',
          icon: Icons.notifications_outlined,
          onPressed: _showNotificationsPlaceholder,
        ),
        const SizedBox(width: 8),
        _buildHeaderAction(
          tooltip: 'Profile',
          icon: Icons.person_outline_rounded,
          onPressed: () =>
              Navigator.pushNamed(context, AppRoutes.warehouseProfile),
        ),
        const SizedBox(width: 12),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: dividerColor),
      ),
    );
  }

  Widget _buildHeaderAction({
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.08),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.12),
          width: 1,
        ),
      ),
      child: IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.cyan, size: 20),
      ),
    );
  }

  Widget _buildCurrentTab({required bool isDark, required bool isTablet}) {
    switch (_selectedTabIndex) {
      case 0:
        return _buildHomeTab(isDark: isDark, isTablet: isTablet);
      case 1:
        return _buildTabPlaceholder(
          isDark: isDark,
          icon: Icons.receipt_long_outlined,
          title: _selectedActionLabel ?? 'Orders',
          description: 'Warehouse order fulfilment queues will appear here once connected.',
        );
      case 2:
        return _buildTabPlaceholder(
          isDark: isDark,
          icon: Icons.inventory_2_outlined,
          title: _selectedActionLabel ?? 'Inventory',
          description: 'HVAC product stock levels and warehouse locations will appear here once connected.',
        );
      case 3:
        return const ProfileSectionView(role: UserRole.warehouseStaff);
      default:
        return _buildHomeTab(isDark: isDark, isTablet: isTablet);
    }
  }

  Widget _buildHomeTab({required bool isDark, required bool isTablet}) {
    final headingColor = isDark ? AppColors.white : AppColors.navyBlue;
    final subtitleColor = isDark
        ? AppColors.darkMutedText
        : AppColors.electricBlue;
    final horizontalPadding = isTablet ? 24.0 : 16.0;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        20,
        horizontalPadding,
        28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // B. Welcome Section
          Text(
            'Welcome to Warehouse',
            style: AppTextStyles.displayHeading.copyWith(color: headingColor),
          ),
          const SizedBox(height: 4),
          Text(
            'Manage inventory and fulfil orders efficiently.',
            style: AppTextStyles.bodyText.copyWith(color: subtitleColor),
          ),
          const SizedBox(height: 24),

          // C. Overview Section
          Text(
            'Warehouse Overview',
            style: AppTextStyles.sectionHeading.copyWith(color: headingColor),
          ),
          const SizedBox(height: 12),
          _buildOverviewGrid(isDark: isDark, isTablet: isTablet),
          const SizedBox(height: 28),

          // D. Quick Actions
          Text(
            'Quick Actions',
            style: AppTextStyles.sectionHeading.copyWith(color: headingColor),
          ),
          const SizedBox(height: 12),
          _buildQuickActionsGrid(isDark: isDark, isTablet: isTablet),
          const SizedBox(height: 28),

          // E. Recent Activities
          Text(
            'Recent Activities',
            style: AppTextStyles.sectionHeading.copyWith(color: headingColor),
          ),
          const SizedBox(height: 12),
          _buildRecentActivitiesEmptyState(isDark: isDark),
        ],
      ),
    );
  }

  Widget _buildOverviewGrid({required bool isDark, required bool isTablet}) {
    const items = [
      (title: 'Inventory Overview', icon: Icons.warehouse_outlined),
      (title: 'Pending Orders', icon: Icons.pending_actions_outlined),
      (title: 'Processing Orders', icon: Icons.sync_rounded),
      (title: 'Dispatch Overview', icon: Icons.local_shipping_outlined),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = isTablet ? 4 : 2;
        const spacing = 12.0;
        final cardWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items.map((item) {
            return SizedBox(
              width: cardWidth,
              child: _buildOverviewCard(
                title: item.title,
                icon: item.icon,
                isDark: isDark,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildOverviewCard({
    required String title,
    required IconData icon,
    required bool isDark,
  }) {
    final bgColor = isDark ? AppColors.darkSurface : AppColors.white;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.navyBlue;
    final titleColor = isDark ? AppColors.white : AppColors.navyBlue;
    final valueColor = isDark ? AppColors.cyan : AppColors.electricBlue;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.electricBlue.withValues(alpha: 0.16)
                  : AppColors.navyBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.cyan, size: 20),
          ),
          const SizedBox(height: 14),
          Text(
            '--',
            style: AppTextStyles.displayHeading.copyWith(color: valueColor),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.cardHeading.copyWith(
              color: titleColor,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'No data yet',
            style: AppTextStyles.smallText.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsGrid({
    required bool isDark,
    required bool isTablet,
  }) {
    const actions = [
      (label: 'View Orders', icon: Icons.receipt_long_outlined, tabIndex: 1),
      (
        label: 'Manage Inventory',
        icon: Icons.inventory_2_outlined,
        tabIndex: 2,
      ),
      (
        label: 'Stock Availability',
        icon: Icons.fact_check_outlined,
        tabIndex: 2,
      ),
      (
        label: 'Order Dispatch',
        icon: Icons.local_shipping_outlined,
        tabIndex: 1,
      ),
    ];

    final bgColor = isDark ? AppColors.darkSurface : AppColors.white;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.electricBlue;
    final textColor = isDark ? AppColors.white : AppColors.navyBlue;
    final iconColor = isDark ? AppColors.cyan : AppColors.electricBlue;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = isTablet ? 4 : 2;
        const spacing = 12.0;
        final buttonWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: actions.map((action) {
            return SizedBox(
              width: buttonWidth,
              child: OutlinedButton.icon(
                onPressed: () =>
                    _selectTab(action.tabIndex, actionLabel: action.label),
                style: OutlinedButton.styleFrom(
                  backgroundColor: bgColor,
                  foregroundColor: textColor,
                  side: BorderSide(color: borderColor, width: 1.2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: Icon(action.icon, size: 18, color: iconColor),
                label: Text(
                  action.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyText.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildRecentActivitiesEmptyState({required bool isDark}) {
    final bgColor = isDark ? AppColors.darkSurface : AppColors.white;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.navyBlue;
    final titleColor = isDark ? AppColors.white : AppColors.navyBlue;
    final subtitleColor = isDark
        ? AppColors.darkMutedText
        : AppColors.electricBlue;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.1),
      ),
      child: Column(
        children: [
          Icon(Icons.history_rounded, size: 36, color: subtitleColor),
          const SizedBox(height: 12),
          Text(
            'No recent activities available.',
            textAlign: TextAlign.center,
            style: AppTextStyles.cardHeading.copyWith(color: titleColor),
          ),
          const SizedBox(height: 4),
          Text(
            'Warehouse stock updates and dispatch logs will appear here once connected.',
            textAlign: TextAlign.center,
            style: AppTextStyles.smallText.copyWith(color: subtitleColor),
          ),
        ],
      ),
    );
  }

  Widget _buildTabPlaceholder({
    required bool isDark,
    required IconData icon,
    required String title,
    required String description,
  }) {
    final titleColor = isDark ? AppColors.white : AppColors.navyBlue;
    final subtitleColor = isDark ? AppColors.cyan : AppColors.electricBlue;
    final borderColor = isDark ? AppColors.electricBlue : AppColors.navyBlue;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? AppColors.navyBlue : AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 40, color: subtitleColor),
                const SizedBox(height: 14),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sectionHeading.copyWith(
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyText.copyWith(color: subtitleColor),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => _selectTab(0),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Back to Home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// F. Modern Material 3 NavigationBar with Home, Orders, Inventory, Profile.
  Widget _buildBottomNavigation(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark
                ? AppColors.darkBorder
                : AppColors.navyBlue.withValues(alpha: 0.12),
            width: 1,
          ),
        ),
      ),
      child: NavigationBar(
        selectedIndex: _selectedTabIndex,
        onDestinationSelected: (index) => _selectTab(index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2_rounded),
            label: 'Inventory',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
