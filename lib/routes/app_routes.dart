import 'package:flutter/material.dart';

import '../models/user_role.dart';
import '../screens/admin_dashboard_screen.dart';
import '../screens/customer_dashboard_screen.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/initial_screen.dart';
import '../screens/login_screen.dart';
import '../screens/registration_screen.dart';
import '../screens/role_profile_screens.dart';
import '../screens/splash_screen.dart';
import '../screens/warehouse_dashboard_screen.dart';

/// Centralized named routes for AirVault.
///   ._ prevents creating an instance of AppRoutes.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String initial = '/initial';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String adminDashboard = '/admin-dashboard';
  static const String customerDashboard = '/customer-dashboard';
  static const String warehouseDashboard = '/warehouse-dashboard';
  static const String adminProfile = '/admin-profile';
  static const String customerProfile = '/customer-profile';
  static const String warehouseProfile = '/warehouse-profile';

  static Map<String, WidgetBuilder> get routes => {
    splash: (context) => const SplashScreen(),
    initial: (context) => const InitialScreen(),
    login: (context) => const LoginScreen(),
    register: (context) => const RegistrationScreen(),
    forgotPassword: (context) => const ForgotPasswordScreen(),
    adminDashboard: (context) => const AdminDashboardScreen(),
    customerDashboard: (context) => const CustomerDashboardScreen(),
    warehouseDashboard: (context) => const WarehouseDashboardScreen(),
    adminProfile: (context) => const AdminProfileScreen(),
    customerProfile: (context) => const CustomerProfileScreen(),
    warehouseProfile: (context) => const WarehouseProfileScreen(),
  };

  /// Returns the profile route for a verified [UserRole].
  ///
  /// If [role] is `null`, keeps the user on [login].
  static String profileRouteForRole(UserRole? role) {
    switch (role) {
      case UserRole.admin:
        return adminProfile;
      case UserRole.customer:
        return customerProfile;
      case UserRole.warehouseStaff:
        return warehouseProfile;
      case null:
        return login;
    }
  }

  /// Returns the dashboard route for a verified [UserRole].
  ///
  /// If [role] is `null` (missing or unrecognized), keeps the user in the
  /// unauthenticated [login] route rather than opening a privileged dashboard.
  static String dashboardRouteForRole(UserRole? role) {
    switch (role) {
      case UserRole.admin:
        return adminDashboard;
      case UserRole.customer:
        return customerDashboard;
      case UserRole.warehouseStaff:
        return warehouseDashboard;
      case null:
        return login;
    }
  }

  /// Navigates to the dashboard matching [role], clearing the back stack so
  /// duplicate dashboard instances are not created.
  static void navigateToRoleDashboard(BuildContext context, UserRole? role) {
    final targetRoute = dashboardRouteForRole(role);
    Navigator.pushNamedAndRemoveUntil(context, targetRoute, (route) => false);
  }

  /// Checks whether [role] is authorized to access [routeName].
  ///
  /// Returns `false` for `null`/unknown roles on all protected dashboard and
  /// profile routes. Server-side enforcement is handled by Firestore Rules.
  static bool isRoleAuthorizedForRoute(UserRole? role, String routeName) {
    switch (routeName) {
      case adminDashboard:
      case adminProfile:
        return role == UserRole.admin;
      case customerDashboard:
      case customerProfile:
        return role == UserRole.customer;
      case warehouseDashboard:
      case warehouseProfile:
        return role == UserRole.warehouseStaff;
      default:
        return true;
    }
  }
}
