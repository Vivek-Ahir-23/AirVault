import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../routes/app_routes.dart';
import '../widgets/logout_dialog.dart';

/// Destinations available in the Admin Dashboard navigation.
enum _AdminSection {
  overview('Overview', Icons.dashboard_outlined),
  customers('Customers', Icons.people_outline_rounded),
  orders('Orders', Icons.shopping_bag_outlined),
  products('Products', Icons.inventory_2_outlined),
  inventory('Inventory', Icons.warehouse_outlined),
  reports('Reports', Icons.bar_chart_rounded),
  profile('Admin Profile', Icons.person_outline_rounded),
  settings('Settings', Icons.settings_outlined);

  const _AdminSection(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Enterprise Admin Dashboard UI for AirVault (Week 1 - Step 3, Part 1).
///
/// Uses only the four official AirVault brand colors and Poppins typography.
/// Displays clearly labelled empty states/placeholders until Firebase and
/// Firestore data integration are implemented in a later step.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  static const String _logoAssetPath = 'assets/images/AppLogo.png';
  static const double _tabletBreakpoint = 768.0;

  _AdminSection _selectedSection = _AdminSection.overview;

  void _selectSection(_AdminSection section, {bool closeDrawer = false}) {
    if (closeDrawer) {
      Navigator.of(context).pop();
    }
    if (section == _AdminSection.profile) {
      Navigator.pushNamed(context, AppRoutes.adminProfile);
      return;
    }
    setState(() {
      _selectedSection = section;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isTablet = screenWidth >= _tabletBreakpoint;

    final scaffoldBg = isDark ? AppColors.darkCanvas : AppColors.white;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: isTablet ? null : _buildMobileAppBar(isDark),
      drawer: isTablet ? null : _buildNavigationDrawer(isDark),
      body: SafeArea(
        child: isTablet
            ? Row(
                children: [
                  _buildTabletSidebar(isDark),
                  Expanded(
                    child: Column(
                      children: [
                        _buildTabletHeader(isDark),
                        Expanded(
                          child: _buildMainContent(
                            isDark: isDark,
                            isTablet: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : _buildMainContent(isDark: isDark, isTablet: false),
      ),
    );
  }

  /// Mobile AppBar with menu button, AirVault logo badge, title, and profile.
  PreferredSizeWidget _buildMobileAppBar(bool isDark) {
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
      titleSpacing: 0,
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
          Expanded(
            child: Text(
              'Admin Dashboard',
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sectionHeading.copyWith(
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
      actions: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            tooltip: 'Admin Profile',
            onPressed: () => _selectSection(_AdminSection.profile),
            icon: const Icon(
              Icons.person_outline_rounded,
              color: AppColors.cyan,
              size: 22,
            ),
          ),
        ),
        const SizedBox(width: 12),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: dividerColor),
      ),
    );
  }

  /// Tablet top header bar with section title and profile icon.
  Widget _buildTabletHeader(bool isDark) {
    final borderColor = isDark ? AppColors.darkBorder : AppColors.navyBlue;
    final titleColor = isDark ? AppColors.white : AppColors.navyBlue;

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        border: Border(bottom: BorderSide(color: borderColor, width: 0.8)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _selectedSection == _AdminSection.overview
                  ? 'Admin Dashboard'
                  : _selectedSection.label,
              style: AppTextStyles.sectionHeading.copyWith(color: titleColor),
            ),
          ),
          IconButton(
            tooltip: 'Admin Profile',
            onPressed: () => _selectSection(_AdminSection.profile),
            icon: Icon(
              Icons.account_circle_outlined,
              color: isDark ? AppColors.cyan : AppColors.electricBlue,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  /// Compact Drawer for mobile screens.
  Widget _buildNavigationDrawer(bool isDark) {
    return Drawer(
      backgroundColor: AppColors.navyBlue,
      child: SafeArea(
        child: _buildNavigationMenu(isDark: isDark, closeDrawerOnTap: true),
      ),
    );
  }

  /// Permanent left sidebar for tablet/wide screens.
  Widget _buildTabletSidebar(bool isDark) {
    return SizedBox(
      width: 248,
      child: Material(
        color: AppColors.navyBlue,
        shape: const Border(
          right: BorderSide(color: AppColors.electricBlue, width: 1),
        ),
        child: _buildNavigationMenu(isDark: isDark, closeDrawerOnTap: false),
      ),
    );
  }

  /// Shared navigation list used by both Drawer and Tablet Sidebar.
  Widget _buildNavigationMenu({
    required bool isDark,
    required bool closeDrawerOnTap,
  }) {
    const primarySections = [
      _AdminSection.overview,
      _AdminSection.customers,
      _AdminSection.orders,
      _AdminSection.products,
      _AdminSection.inventory,
      _AdminSection.reports,
    ];
    const accountSections = [_AdminSection.profile, _AdminSection.settings];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Brand Header inside Drawer / Sidebar
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.cyan, width: 1.5),
                ),
                child: Image.asset(
                  _logoAssetPath,
                  width: 40,
                  height: 40,
                  fit: BoxFit.contain,
                  semanticLabel: 'AirVault',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AirVault',
                      style: AppTextStyles.cardHeading.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                    Text(
                      'Admin Portal',
                      style: AppTextStyles.smallText.copyWith(
                        color: AppColors.cyan,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(color: AppColors.electricBlue, thickness: 0.8, height: 1),

        // Scrollable navigation items
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            children: [
              _buildNavSectionLabel('OPERATIONS'),
              ...primarySections.map(
                (section) => _buildNavTile(
                  section: section,
                  closeDrawerOnTap: closeDrawerOnTap,
                ),
              ),
              const SizedBox(height: 12),
              const Divider(color: AppColors.electricBlue, thickness: 0.6),
              const SizedBox(height: 8),
              _buildNavSectionLabel('ACCOUNT'),
              ...accountSections.map(
                (section) => _buildNavTile(
                  section: section,
                  closeDrawerOnTap: closeDrawerOnTap,
                ),
              ),
            ],
          ),
        ),

        // Bottom Logout item reusing existing confirmation dialog
        const Divider(color: AppColors.electricBlue, thickness: 0.8, height: 1),
        Padding(
          padding: const EdgeInsets.all(12),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            leading: const Icon(Icons.logout_rounded, color: AppColors.cyan),
            title: Text(
              'Logout',
              style: AppTextStyles.bodyText.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            onTap: () {
              if (closeDrawerOnTap) {
                Navigator.of(context).pop();
              }
              showLogoutConfirmationDialog(context);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNavSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
      child: Text(
        label,
        style: AppTextStyles.smallText.copyWith(
          color: AppColors.cyan,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildNavTile({
    required _AdminSection section,
    required bool closeDrawerOnTap,
  }) {
    final isSelected = _selectedSection == section;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        selected: isSelected,
        selectedTileColor: AppColors.electricBlue,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        leading: Icon(
          section.icon,
          color: isSelected ? AppColors.white : AppColors.cyan,
        ),
        title: Text(
          section.label,
          style: AppTextStyles.bodyText.copyWith(
            color: AppColors.white,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        onTap: () => _selectSection(section, closeDrawer: closeDrawerOnTap),
      ),
    );
  }

  /// Main scrollable dashboard content.
  Widget _buildMainContent({required bool isDark, required bool isTablet}) {
    if (_selectedSection != _AdminSection.overview) {
      return _buildSectionPlaceholder(isDark: isDark);
    }

    final headingColor = isDark ? AppColors.white : AppColors.navyBlue;
    final subtextColor = isDark ? AppColors.cyan : AppColors.electricBlue;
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
          // Overview Heading
          Text(
            'Dashboard Overview',
            style: AppTextStyles.sectionHeading.copyWith(color: headingColor),
          ),
          const SizedBox(height: 4),
          Text(
            'Live metrics will appear once Firestore is connected.',
            style: AppTextStyles.smallText.copyWith(color: subtextColor),
          ),
          const SizedBox(height: 16),

          // B. Dashboard Overview Grid (2 columns on phone, 4 on tablet)
          _buildOverviewGrid(isDark: isDark, isTablet: isTablet),
          const SizedBox(height: 28),

          // C. Quick Access Sections
          Text(
            'Quick Access',
            style: AppTextStyles.sectionHeading.copyWith(color: headingColor),
          ),
          const SizedBox(height: 12),
          _buildQuickAccessGrid(isDark: isDark, isTablet: isTablet),
          const SizedBox(height: 28),

          // D. Recent Orders Section
          Text(
            'Recent Orders',
            style: AppTextStyles.sectionHeading.copyWith(color: headingColor),
          ),
          const SizedBox(height: 12),
          _buildRecentOrdersEmptyState(isDark: isDark),
          const SizedBox(height: 28),

          // E. Profile & Settings Quick Links
          Text(
            'Profile & Settings',
            style: AppTextStyles.sectionHeading.copyWith(color: headingColor),
          ),
          const SizedBox(height: 12),
          _buildProfileAndSettingsCard(isDark: isDark),
        ],
      ),
    );
  }

  Widget _buildOverviewGrid({required bool isDark, required bool isTablet}) {
    const items = [
      (title: 'Total Customers', icon: Icons.people_outline_rounded),
      (title: 'Total Orders', icon: Icons.shopping_bag_outlined),
      (title: 'Products', icon: Icons.inventory_2_outlined),
      (title: 'Inventory Overview', icon: Icons.warehouse_outlined),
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
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.electricBlue : AppColors.navyBlue,
              borderRadius: BorderRadius.circular(8),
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

  Widget _buildQuickAccessGrid({required bool isDark, required bool isTablet}) {
    const quickSections = [
      _AdminSection.customers,
      _AdminSection.orders,
      _AdminSection.products,
      _AdminSection.inventory,
      _AdminSection.reports,
    ];

    final bgColor = isDark ? AppColors.darkSurface : AppColors.white;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.electricBlue;
    final textColor = isDark ? AppColors.white : AppColors.navyBlue;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: quickSections.map((section) {
        return SizedBox(
          width: isTablet ? 168 : null,
          child: OutlinedButton.icon(
            onPressed: () => _selectSection(section),
            style: OutlinedButton.styleFrom(
              backgroundColor: bgColor,
              foregroundColor: textColor,
              side: BorderSide(color: borderColor, width: 1.2),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: Icon(
              section.icon,
              size: 18,
              color: isDark ? AppColors.cyan : AppColors.electricBlue,
            ),
            label: Text(
              section.label,
              style: AppTextStyles.bodyText.copyWith(
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRecentOrdersEmptyState({required bool isDark}) {
    final bgColor = isDark ? AppColors.navyBlue : AppColors.white;
    final borderColor = isDark ? AppColors.electricBlue : AppColors.navyBlue;
    final titleColor = isDark ? AppColors.white : AppColors.navyBlue;
    final subtitleColor = isDark ? AppColors.cyan : AppColors.electricBlue;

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
          Icon(Icons.receipt_long_outlined, size: 36, color: subtitleColor),
          const SizedBox(height: 12),
          Text(
            'No orders available yet.',
            textAlign: TextAlign.center,
            style: AppTextStyles.cardHeading.copyWith(color: titleColor),
          ),
          const SizedBox(height: 4),
          Text(
            'Recent customer orders will appear here once order tracking is connected.',
            textAlign: TextAlign.center,
            style: AppTextStyles.smallText.copyWith(color: subtitleColor),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileAndSettingsCard({required bool isDark}) {
    final bgColor = isDark ? AppColors.navyBlue : AppColors.white;
    final borderColor = isDark ? AppColors.electricBlue : AppColors.navyBlue;
    final titleColor = isDark ? AppColors.white : AppColors.navyBlue;
    final iconColor = isDark ? AppColors.cyan : AppColors.electricBlue;

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: 1.1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.person_outline_rounded, color: iconColor),
            title: Text(
              'Admin Profile',
              style: AppTextStyles.bodyText.copyWith(
                color: titleColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: Icon(Icons.chevron_right_rounded, color: iconColor),
            onTap: () => _selectSection(_AdminSection.profile),
          ),
          Divider(color: borderColor, height: 1, thickness: 0.6),
          ListTile(
            leading: Icon(Icons.settings_outlined, color: iconColor),
            title: Text(
              'Settings',
              style: AppTextStyles.bodyText.copyWith(
                color: titleColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: Icon(Icons.chevron_right_rounded, color: iconColor),
            onTap: () => _selectSection(_AdminSection.settings),
          ),
          Divider(color: borderColor, height: 1, thickness: 0.6),
          ListTile(
            leading: Icon(Icons.logout_rounded, color: iconColor),
            title: Text(
              'Logout',
              style: AppTextStyles.bodyText.copyWith(
                color: titleColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: Icon(Icons.chevron_right_rounded, color: iconColor),
            onTap: () => showLogoutConfirmationDialog(context),
          ),
        ],
      ),
    );
  }

  /// Placeholder view when a Quick Access, Profile, or Settings destination
  /// is selected.
  Widget _buildSectionPlaceholder({required bool isDark}) {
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
                Icon(_selectedSection.icon, size: 40, color: subtitleColor),
                const SizedBox(height: 14),
                Text(
                  _selectedSection.label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sectionHeading.copyWith(
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'This section is a UI placeholder. Data and management actions will be connected in a later step.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyText.copyWith(color: subtitleColor),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => _selectSection(_AdminSection.overview),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Back to Overview'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
