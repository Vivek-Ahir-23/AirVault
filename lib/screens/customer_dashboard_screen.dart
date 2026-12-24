import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/user_role.dart';
import '../routes/app_routes.dart';
import '../widgets/profile_section_view.dart';

/// Product categories displayed on the Customer Dashboard.
class _ProductCategory {
  const _ProductCategory({required this.name, required this.icon});

  final String name;
  final IconData icon;
}

/// Customer Dashboard UI for AirVault (Week 1 - Step 3, Part 2).
///
/// Uses only the four official AirVault brand colors and Poppins typography.
/// Displays clearly labelled empty states and placeholder destinations until
/// Firebase, product catalog, and order APIs are connected in later steps.
class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({super.key});

  @override
  State<CustomerDashboardScreen> createState() =>
      _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  static const String _logoAssetPath = 'assets/images/AppLogo.png';
  static const double _tabletBreakpoint = 768.0;

  static const List<_ProductCategory> _categories = [
    _ProductCategory(name: 'Compressors', icon: Icons.ac_unit_rounded),
    _ProductCategory(name: 'Fan Motors', icon: Icons.wind_power_outlined),
    _ProductCategory(
      name: 'Run Capacitors',
      icon: Icons.electrical_services_outlined,
    ),
    _ProductCategory(name: 'Air Filters', icon: Icons.air_rounded),
    _ProductCategory(
      name: 'Refrigeration Brassware',
      icon: Icons.plumbing_rounded,
    ),
  ];

  final TextEditingController _searchController = TextEditingController();

  int _selectedTabIndex = 0;
  String? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectTab(int index, {String? category}) {
    setState(() {
      _selectedTabIndex = index;
      _selectedCategory = category;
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

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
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
      ),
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
                'TRADE SUPPLY',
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
              Navigator.pushNamed(context, AppRoutes.customerProfile),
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
          icon: Icons.inventory_2_outlined,
          title: _selectedCategory == null
              ? 'Products'
              : 'Products — $_selectedCategory',
          description:
              'Product catalog listings will appear here once connected.',
        );
      case 2:
        return _buildTabPlaceholder(
          isDark: isDark,
          icon: Icons.receipt_long_outlined,
          title: 'Orders',
          description: 'No orders available yet.',
        );
      case 3:
        return const ProfileSectionView(
          role: UserRole.customer,
          showMobileNumber: true,
        );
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
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
            'Welcome to AirVault',
            style: AppTextStyles.displayHeading.copyWith(color: headingColor),
          ),
          const SizedBox(height: 4),
          Text(
            'Your HVAC trade supply partner.',
            style: AppTextStyles.bodyText.copyWith(color: subtitleColor),
          ),
          const SizedBox(height: 20),

          // C. Product Search (UI only)
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            style: AppTextStyles.bodyText.copyWith(color: headingColor),
            decoration: InputDecoration(
              hintText: 'Search products, model numbers...',
              prefixIcon: Icon(
                Icons.search_rounded,
                color: isDark ? AppColors.cyan : AppColors.electricBlue,
              ),
              filled: true,
              fillColor: isDark ? AppColors.darkInputFill : AppColors.white,
            ),
          ),
          const SizedBox(height: 28),

          // D. Product Categories
          Text(
            'Product Categories',
            style: AppTextStyles.sectionHeading.copyWith(color: headingColor),
          ),
          const SizedBox(height: 12),
          _buildCategoriesGrid(isDark: isDark, isTablet: isTablet),
          const SizedBox(height: 28),

          // E. Quick Access
          Text(
            'Quick Access',
            style: AppTextStyles.sectionHeading.copyWith(color: headingColor),
          ),
          const SizedBox(height: 12),
          _buildQuickAccessSection(isDark: isDark, isTablet: isTablet),
          const SizedBox(height: 28),

          // F. Recent Orders
          Text(
            'Recent Orders',
            style: AppTextStyles.sectionHeading.copyWith(color: headingColor),
          ),
          const SizedBox(height: 12),
          _buildRecentOrdersEmptyState(isDark: isDark),
        ],
      ),
    );
  }

  Widget _buildCategoriesGrid({required bool isDark, required bool isTablet}) {
    final bgColor = isDark ? AppColors.darkSurface : AppColors.white;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.navyBlue;
    final textColor = isDark ? AppColors.white : AppColors.navyBlue;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = isTablet ? 3 : 2;
        const spacing = 12.0;
        final cardWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: List.generate(_categories.length, (index) {
            final category = _categories[index];
            final isLastOdd =
                !isTablet &&
                _categories.length.isOdd &&
                index == _categories.length - 1;
            final width = isLastOdd ? constraints.maxWidth : cardWidth;

            return SizedBox(
              width: width,
              child: Material(
                color: bgColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: borderColor, width: 1.0),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _selectTab(1, category: category.name),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: isLastOdd
                        ? Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.electricBlue.withValues(
                                          alpha: 0.16,
                                        )
                                      : AppColors.navyBlue,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  category.icon,
                                  color: AppColors.cyan,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  category.name,
                                  style: AppTextStyles.cardHeading.copyWith(
                                    color: textColor,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: isDark
                                    ? AppColors.darkMutedText
                                    : AppColors.electricBlue,
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.electricBlue.withValues(
                                          alpha: 0.16,
                                        )
                                      : AppColors.navyBlue,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  category.icon,
                                  color: AppColors.cyan,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                category.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.cardHeading.copyWith(
                                  color: textColor,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildQuickAccessSection({
    required bool isDark,
    required bool isTablet,
  }) {
    final actions = [
      (label: 'Browse Products', icon: Icons.inventory_2_outlined, tabIndex: 1),
      (label: 'My Orders', icon: Icons.receipt_long_outlined, tabIndex: 2),
      (label: 'My Account', icon: Icons.person_outline_rounded, tabIndex: 3),
    ];

    final bgColor = isDark ? AppColors.darkSurface : AppColors.white;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.electricBlue;
    final textColor = isDark ? AppColors.white : AppColors.navyBlue;
    final iconColor = isDark ? AppColors.cyan : AppColors.electricBlue;

    return Row(
      children: List.generate(actions.length, (index) {
        final action = actions[index];
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index < actions.length - 1 ? 10 : 0,
            ),
            child: Material(
              color: bgColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: borderColor, width: 1.1),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _selectTab(action.tabIndex),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 14,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(action.icon, size: 22, color: iconColor),
                      const SizedBox(height: 8),
                      Text(
                        action.label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.smallText.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildRecentOrdersEmptyState({required bool isDark}) {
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
          Icon(Icons.receipt_long_outlined, size: 36, color: subtitleColor),
          const SizedBox(height: 12),
          Text(
            'No orders available yet.',
            textAlign: TextAlign.center,
            style: AppTextStyles.cardHeading.copyWith(color: titleColor),
          ),
          const SizedBox(height: 4),
          Text(
            'Your trade supply orders will appear here once order tracking is connected.',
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

  /// G. Modern Material 3 NavigationBar with Home, Products, Orders, Profile.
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
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Products',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Orders',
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
