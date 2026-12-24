import 'package:air_vault/core/network/network_service.dart';
import 'package:air_vault/core/theme/app_theme.dart';
import 'package:air_vault/main.dart';
import 'package:air_vault/models/user_profile.dart';
import 'package:air_vault/models/user_role.dart';
import 'package:air_vault/routes/app_routes.dart';
import 'package:air_vault/screens/admin_dashboard_screen.dart';
import 'package:air_vault/screens/customer_dashboard_screen.dart';
import 'package:air_vault/screens/forgot_password_screen.dart';
import 'package:air_vault/screens/login_screen.dart';
import 'package:air_vault/screens/registration_screen.dart';
import 'package:air_vault/screens/role_profile_screens.dart';
import 'package:air_vault/screens/splash_screen.dart';
import 'package:air_vault/screens/warehouse_dashboard_screen.dart';
import 'package:air_vault/services/auth_service.dart';
import 'package:air_vault/widgets/auth_validators.dart';
import 'package:air_vault/widgets/logout_dialog.dart';
import 'package:air_vault/widgets/network_status_banner.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AirVault renders SplashScreen and navigates to Registration', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pump();

    expect(find.byType(MyApp), findsOneWidget);
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.bySemanticsLabel('AirVault'), findsOneWidget);
    expect(find.text('AirVault'), findsNothing);
    expect(find.text('Everything HVAC. One Place.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Wait for splash timer and confirm named-route navigation
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets(
    'RegistrationScreen renders required fields and validates Indian mobile',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          initialRoute: AppRoutes.register,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RegistrationScreen), findsOneWidget);
      expect(find.text('Create Your Account'), findsOneWidget);
      expect(
        find.text('Register to access AirVault trade supplies.'),
        findsOneWidget,
      );
      expect(find.byType(TextFormField), findsNWidgets(5));
      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Already have an account? '), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);

      Future<void> enterIntoField(Finder field, String value) async {
        await tester.enterText(field, value);
        await tester.pump();
      }

      Future<void> tapSubmit() async {
        final submitButton = find.widgetWithText(
          ElevatedButton,
          'Create Account',
        );
        await tester.tap(submitButton);
        await tester.pumpAndSettle();
      }

      // Submit empty form to trigger validation errors
      await tapSubmit();

      expect(find.text('Please enter your full name.'), findsOneWidget);
      expect(find.text('Please enter your email address.'), findsOneWidget);
      expect(find.text('Please enter your mobile number.'), findsOneWidget);
      expect(find.text('Please enter a password.'), findsOneWidget);
      expect(find.text('Please confirm your password.'), findsOneWidget);

      // Enter invalid full name, email, non-Indian mobile, weak password, mismatch
      final fields = find.byType(TextFormField);
      await enterIntoField(fields.at(0), 'R1');
      await enterIntoField(fields.at(1), 'invalid..email@test');
      await enterIntoField(fields.at(2), '0412 345 678');
      await enterIntoField(fields.at(3), 'weakpass');
      await enterIntoField(fields.at(4), 'different');
      await tapSubmit();

      expect(
        find.text('Full name can only contain letters and spaces.'),
        findsOneWidget,
      );
      expect(find.text('Please enter a valid email address.'), findsOneWidget);
      expect(find.text('Enter a valid mobile number.'), findsOneWidget);
      expect(
        find.text('Include uppercase, lowercase, and at least 1 number.'),
        findsOneWidget,
      );
      expect(find.text('Passwords do not match.'), findsOneWidget);

      // Fix full name and verify error clears immediately
      await enterIntoField(fields.at(0), 'Rahul Sharma');
      expect(
        find.text('Full name can only contain letters and spaces.'),
        findsNothing,
      );

      // Typing a valid 10-digit Indian mobile clears its error immediately
      await enterIntoField(fields.at(2), '9876543210');
      expect(find.text('Enter a valid mobile number.'), findsNothing);

      // Toggle password visibility
      final showPasswordButton = find.byTooltip('Show password');
      await tester.ensureVisible(showPasswordButton);
      await tester.pumpAndSettle();
      await tester.tap(showPasswordButton);
      await tester.pump();
      expect(find.byTooltip('Hide password'), findsOneWidget);

      // Enter valid Indian mobile details
      await enterIntoField(fields.at(1), 'rahul@airvault.in');
      await enterIntoField(fields.at(2), '+91 98765 43210');
      await enterIntoField(fields.at(3), 'AirVault123');
      await enterIntoField(fields.at(4), 'AirVault123');
      await tapSubmit();

      expect(
        find.text(
          'Firebase is not configured yet. Add your Firebase config files and restart the app.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'LoginScreen renders required fields, validates inputs, and navigates to Register',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          initialRoute: AppRoutes.login,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Sign in to your AirVault account.'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Forgot Password?'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.text("Don't have an account? "), findsOneWidget);
      expect(find.text('Register'), findsOneWidget);

      final loginButton = find.widgetWithText(ElevatedButton, 'Login');

      // Submit empty form to trigger validation errors
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      expect(find.text('Please enter your email address.'), findsOneWidget);
      expect(find.text('Please enter your password.'), findsOneWidget);

      // Enter invalid email
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'invalid-email');
      await tester.pump();
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      expect(find.text('Please enter a valid email address.'), findsOneWidget);

      // Toggle password visibility
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(find.byTooltip('Hide password'), findsOneWidget);

      // Navigate to Registration screen via Register link, then back to Login
      await tester.tap(find.widgetWithText(TextButton, 'Register'));
      await tester.pumpAndSettle();
      expect(find.byType(RegistrationScreen), findsOneWidget);

      await tester.ensureVisible(find.widgetWithText(TextButton, 'Login'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Login'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      // Enter valid credentials and submit -> shows safe Firebase config error
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'rahul@airvault.in',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'AirVault123');
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Firebase is not configured yet. Add your Firebase config files and restart the app.',
        ),
        findsOneWidget,
      );
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets(
    'ForgotPasswordScreen renders, validates email, and navigates back to Login',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          initialRoute: AppRoutes.login,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Navigate from LoginScreen to ForgotPasswordScreen
      await tester.tap(find.text('Forgot Password?'));
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      expect(find.text('Forgot Password?'), findsOneWidget);
      expect(
        find.text(
          "Enter your registered email address and we'll help you reset your password.",
        ),
        findsOneWidget,
      );
      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text('Send Reset Link'), findsOneWidget);
      expect(find.text('Back to Login'), findsOneWidget);

      final resetButton = find.widgetWithText(
        ElevatedButton,
        'Send Reset Link',
      );

      // Submit empty form
      await tester.tap(resetButton);
      await tester.pumpAndSettle();
      expect(find.text('Please enter your email address.'), findsOneWidget);

      // Enter invalid email
      final emailField = find.byType(TextFormField);
      await tester.enterText(emailField, 'invalid-email');
      await tester.pump();
      await tester.tap(resetButton);
      await tester.pumpAndSettle();
      expect(find.text('Please enter a valid email address.'), findsOneWidget);

      // Enter valid email and verify error clears & validation passes
      await tester.enterText(emailField, 'rahul@airvault.in');
      await tester.pump();
      expect(find.text('Please enter a valid email address.'), findsNothing);

      await tester.tap(resetButton);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Firebase is not configured yet. Add your Firebase config files and restart the app.',
        ),
        findsOneWidget,
      );

      // Navigate back to LoginScreen
      await tester.tap(find.text('Back to Login'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets(
    'LogoutButton opens confirmation dialog and Cancel closes it cleanly',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          routes: {AppRoutes.login: AppRoutes.routes[AppRoutes.login]!},
          home: const Scaffold(
            body: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: LogoutButton(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap LogoutButton to open confirmation dialog
      await tester.tap(find.widgetWithText(ElevatedButton, 'Log Out'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.text('Are you sure you want to log out of your AirVault account?'),
        findsOneWidget,
      );
      expect(find.text('Cancel'), findsOneWidget);

      // Tap Cancel and confirm dialog closes without navigating away
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(LogoutButton), findsOneWidget);

      // Re-open dialog and tap Log Out -> signs out and navigates to LoginScreen
      await tester.tap(find.widgetWithText(ElevatedButton, 'Log Out'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(ElevatedButton, 'Log Out'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(
        Navigator.of(tester.element(find.byType(LoginScreen))).canPop(),
        isFalse,
      );
    },
  );

  test('AuthValidators handles edge cases consistently', () {
    // Full name edge cases
    expect(AuthValidators.validateFullName('   '), isNotNull);
    expect(AuthValidators.validateFullName('A'), isNotNull);
    expect(AuthValidators.validateFullName('Rahul123'), isNotNull);
    expect(AuthValidators.validateFullName('Rahul Sharma'), isNull);

    // Email edge cases
    expect(AuthValidators.validateEmail(''), isNotNull);
    expect(AuthValidators.validateEmail('a b@test.com'), isNotNull);
    expect(AuthValidators.validateEmail('a..b@test.com'), isNotNull);
    expect(AuthValidators.validateEmail('rahul@airvault.in'), isNull);

    // Indian mobile edge cases
    expect(AuthValidators.validateIndianMobile(''), isNotNull);
    expect(AuthValidators.validateIndianMobile('0412 345 678'), isNotNull);
    expect(AuthValidators.validateIndianMobile('5123456789'), isNotNull);
    expect(AuthValidators.validateIndianMobile('9876543210'), isNull);
    expect(AuthValidators.validateIndianMobile('+91 98765 43210'), isNull);
    expect(AuthValidators.validateIndianMobile('09876543210'), isNull);

    // Password edge cases
    expect(AuthValidators.validateRegistrationPassword(''), isNotNull);
    expect(
      AuthValidators.validateRegistrationPassword('Air Vault1'),
      isNotNull,
    );
    expect(AuthValidators.validateRegistrationPassword('short1A'), isNotNull);
    expect(AuthValidators.validateRegistrationPassword('weakpass'), isNotNull);
    expect(AuthValidators.validateRegistrationPassword('AirVault123'), isNull);

    // Confirm password edge cases
    expect(
      AuthValidators.validateConfirmPassword('', 'AirVault123'),
      isNotNull,
    );
    expect(
      AuthValidators.validateConfirmPassword('AirVault124', 'AirVault123'),
      isNotNull,
    );
    expect(
      AuthValidators.validateConfirmPassword('AirVault123', 'AirVault123'),
      isNull,
    );
  });

  testWidgets(
    'AdminDashboardScreen renders overview, quick access, empty orders, and logout dialog',
    (WidgetTester tester) async {
      // Phone portrait viewport
      tester.view.physicalSize = const Size(420, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          initialRoute: AppRoutes.adminDashboard,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AdminDashboardScreen), findsOneWidget);
      expect(find.text('Admin Dashboard'), findsOneWidget);
      expect(find.text('Total Customers'), findsOneWidget);
      expect(find.text('Total Orders'), findsOneWidget);
      expect(find.text('Products'), findsNWidgets(2));
      expect(find.text('Inventory Overview'), findsOneWidget);
      expect(find.text('No orders available yet.'), findsOneWidget);
      expect(find.text('Customers'), findsOneWidget);
      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('Reports'), findsOneWidget);
      expect(find.text('Admin Profile'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      // Navigate to a Quick Access placeholder and back
      await tester.ensureVisible(find.text('Customers'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Customers'));
      await tester.pumpAndSettle();

      expect(find.text('Back to Overview'), findsOneWidget);
      await tester.tap(find.text('Back to Overview'));
      await tester.pumpAndSettle();
      expect(find.text('Dashboard Overview'), findsOneWidget);

      // Open Logout confirmation dialog from Profile & Settings section
      await tester.ensureVisible(find.text('Logout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.text('Are you sure you want to log out of your AirVault account?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    },
  );

  testWidgets(
    'CustomerDashboardScreen renders sections, categories, empty orders, and bottom nav',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(420, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          initialRoute: AppRoutes.customerDashboard,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CustomerDashboardScreen), findsOneWidget);
      expect(find.text('Welcome to AirVault'), findsOneWidget);
      expect(find.text('Your HVAC trade supply partner.'), findsOneWidget);
      expect(find.text('Search products, model numbers...'), findsOneWidget);
      expect(find.text('Compressors'), findsOneWidget);
      expect(find.text('Fan Motors'), findsOneWidget);
      expect(find.text('Run Capacitors'), findsOneWidget);
      expect(find.text('Air Filters'), findsOneWidget);
      expect(find.text('Refrigeration Brassware'), findsOneWidget);
      expect(find.text('Browse Products'), findsOneWidget);
      expect(find.text('My Orders'), findsOneWidget);
      expect(find.text('My Account'), findsOneWidget);
      expect(find.text('No orders available yet.'), findsOneWidget);

      // Tap a category to open Products placeholder and return Home
      await tester.ensureVisible(find.text('Compressors'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Compressors'));
      await tester.pumpAndSettle();
      expect(find.text('Products — Compressors'), findsOneWidget);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to AirVault'), findsOneWidget);

      // Switch to Profile tab via BottomNavigationBar and verify LogoutButton
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(LogoutButton), findsOneWidget);
    },
  );

  testWidgets(
    'WarehouseDashboardScreen renders overview, quick actions, empty activities, and bottom nav',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(420, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          initialRoute: AppRoutes.warehouseDashboard,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(WarehouseDashboardScreen), findsOneWidget);
      expect(find.text('Welcome to Warehouse'), findsOneWidget);
      expect(
        find.text('Manage inventory and fulfil orders efficiently.'),
        findsOneWidget,
      );
      expect(find.text('Inventory Overview'), findsOneWidget);
      expect(find.text('Pending Orders'), findsOneWidget);
      expect(find.text('Processing Orders'), findsOneWidget);
      expect(find.text('Dispatch Overview'), findsOneWidget);
      expect(find.text('View Orders'), findsOneWidget);
      expect(find.text('Manage Inventory'), findsOneWidget);
      expect(find.text('Stock Availability'), findsOneWidget);
      expect(find.text('Order Dispatch'), findsOneWidget);
      expect(find.text('No recent activities available.'), findsOneWidget);

      // Tap a Quick Action and return Home
      await tester.ensureVisible(find.text('Manage Inventory'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Manage Inventory'));
      await tester.pumpAndSettle();
      expect(find.text('Back to Home'), findsOneWidget);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to Warehouse'), findsOneWidget);

      // Switch to Profile tab via BottomNavigationBar and verify LogoutButton
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(LogoutButton), findsOneWidget);
    },
  );

  test(
    'UserRole.fromString and AppRoutes.dashboardRouteForRole map safely',
    () {
      expect(UserRole.fromString('admin'), UserRole.admin);
      expect(UserRole.fromString('customer'), UserRole.customer);
      expect(UserRole.fromString('warehouseStaff'), UserRole.warehouseStaff);
      expect(UserRole.fromString('warehouse_staff'), UserRole.warehouseStaff);

      // Unknown or missing roles must return null, never a privileged role
      expect(UserRole.fromString(null), isNull);
      expect(UserRole.fromString(''), isNull);
      expect(UserRole.fromString('superadmin'), isNull);

      expect(
        AppRoutes.dashboardRouteForRole(UserRole.admin),
        AppRoutes.adminDashboard,
      );
      expect(
        AppRoutes.dashboardRouteForRole(UserRole.customer),
        AppRoutes.customerDashboard,
      );
      expect(
        AppRoutes.dashboardRouteForRole(UserRole.warehouseStaff),
        AppRoutes.warehouseDashboard,
      );
      expect(AppRoutes.dashboardRouteForRole(null), AppRoutes.login);
    },
  );

  testWidgets(
    'AppRoutes.navigateToRoleDashboard routes each role and keeps null on Login',
    (WidgetTester tester) async {
      Future<void> pumpAndRouteRole(UserRole? role) async {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey(role),
            theme: AppTheme.lightTheme,
            initialRoute: AppRoutes.login,
            routes: AppRoutes.routes,
          ),
        );
        await tester.pumpAndSettle();

        final context = tester.element(find.byType(LoginScreen));
        AppRoutes.navigateToRoleDashboard(context, role);
        await tester.pumpAndSettle();
      }

      await pumpAndRouteRole(UserRole.admin);
      expect(find.byType(AdminDashboardScreen), findsOneWidget);

      await pumpAndRouteRole(UserRole.customer);
      expect(find.byType(CustomerDashboardScreen), findsOneWidget);

      await pumpAndRouteRole(UserRole.warehouseStaff);
      expect(find.byType(WarehouseDashboardScreen), findsOneWidget);

      await pumpAndRouteRole(null);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(AdminDashboardScreen), findsNothing);
    },
  );

  testWidgets(
    'Role profile screens and dashboard profile navigation work per role',
    (WidgetTester tester) async {
      expect(
        AppRoutes.profileRouteForRole(UserRole.admin),
        AppRoutes.adminProfile,
      );
      expect(
        AppRoutes.profileRouteForRole(UserRole.customer),
        AppRoutes.customerProfile,
      );
      expect(
        AppRoutes.profileRouteForRole(UserRole.warehouseStaff),
        AppRoutes.warehouseProfile,
      );
      expect(AppRoutes.profileRouteForRole(null), AppRoutes.login);

      // Admin Dashboard -> Admin Profile
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          initialRoute: AppRoutes.adminDashboard,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Admin Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(AdminProfileScreen), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Mobile Number'), findsNothing);
      expect(find.text('Admin'), findsOneWidget);
      expect(find.text('Account Settings'), findsOneWidget);
      expect(find.byType(LogoutButton), findsOneWidget);

      // Customer Dashboard -> Customer Profile
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('customer-profile-test'),
          theme: AppTheme.lightTheme,
          initialRoute: AppRoutes.customerDashboard,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byTooltip('Profile'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CustomerProfileScreen), findsOneWidget);
      expect(find.text('Mobile Number'), findsOneWidget);
      expect(find.text('Customer'), findsOneWidget);
      expect(find.byType(LogoutButton), findsOneWidget);

      // Warehouse Dashboard -> Warehouse Staff Profile
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('warehouse-profile-test'),
          theme: AppTheme.lightTheme,
          initialRoute: AppRoutes.warehouseDashboard,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byTooltip('Profile'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(WarehouseProfileScreen), findsOneWidget);
      expect(find.text('Mobile Number'), findsNothing);
      expect(find.text('Warehouse Staff'), findsOneWidget);
      expect(find.byType(LogoutButton), findsOneWidget);
    },
  );

  test('AuthService and AuthState handle unconfigured state safely', () async {
    final authService = AuthService();
    expect(authService.isConfigured, isFalse);
    expect(authService.authInstance, isNull);
    expect(authService.currentUser, isNull);
    expect(authService.isAuthenticated, isFalse);
    expect(authService.currentUserId, isNull);

    expect(await authService.authStateChanges().first, isNull);

    final states = await authService.watchAuthState().toList();
    expect(states.length, 2);
    expect(states[0].status, AuthStatus.loading);
    expect(states[1].status, AuthStatus.unauthenticated);

    const errorState = AuthState.error('Test error');
    expect(errorState.status, AuthStatus.error);
    expect(errorState.errorMessage, 'Test error');

    // Verify session restoration role checks for all roles & invalid cases
    expect(
      authService.verifyProfileRole(
        const UserProfile(
          uid: 'u1',
          fullName: 'Admin',
          email: 'a@b.com',
          role: UserRole.admin,
        ),
        expectedUid: 'u1',
      ),
      UserRole.admin,
    );
    expect(
      authService.verifyProfileRole(
        const UserProfile(
          uid: 'u2',
          fullName: 'Customer',
          email: 'c@b.com',
          role: UserRole.customer,
        ),
        expectedUid: 'u2',
      ),
      UserRole.customer,
    );
    expect(
      authService.verifyProfileRole(
        const UserProfile(
          uid: 'u3',
          fullName: 'Staff',
          email: 's@b.com',
          role: UserRole.warehouseStaff,
        ),
        expectedUid: 'u3',
      ),
      UserRole.warehouseStaff,
    );
    expect(authService.verifyProfileRole(null, expectedUid: 'u1'), isNull);
    expect(
      authService.verifyProfileRole(
        const UserProfile(
          uid: 'other-uid',
          fullName: 'Admin',
          email: 'a@b.com',
          role: UserRole.admin,
        ),
        expectedUid: 'u1',
      ),
      isNull,
    );
    expect(
      authService.verifyProfileRole(
        const UserProfile(
          uid: 'u1',
          fullName: 'Unknown',
          email: 'u@b.com',
          role: null,
        ),
        expectedUid: 'u1',
      ),
      isNull,
    );
  });

  test('UserProfile.fromMap parses Firestore user documents safely', () {
    final profile = UserProfile.fromMap('uid-123', {
      'uid': 'uid-123',
      'fullName': 'Rahul Sharma',
      'email': 'rahul@airvault.in',
      'mobile': '9876543210',
      'role': 'customer',
    });
    expect(profile.uid, 'uid-123');
    expect(profile.fullName, 'Rahul Sharma');
    expect(profile.email, 'rahul@airvault.in');
    expect(profile.mobile, '9876543210');
    expect(profile.role, UserRole.customer);

    final unknownRoleProfile = UserProfile.fromMap('uid-456', {
      'fullName': 'Test User',
      'email': 'test@airvault.in',
      'role': 'unknown_role',
    });
    expect(unknownRoleProfile.role, isNull);
    expect(unknownRoleProfile.mobile, isNull);
  });

  testWidgets(
    'Dark theme buttons preserve brand contrast without white disabled bg',
    (WidgetTester tester) async {
      final darkElevatedStyle = AppTheme.darkTheme.elevatedButtonTheme.style!;
      final disabledBg = darkElevatedStyle.backgroundColor?.resolve({
        WidgetState.disabled,
      });
      final disabledFg = darkElevatedStyle.foregroundColor?.resolve({
        WidgetState.disabled,
      });
      expect(disabledBg, AppColors.electricBlue);
      expect(disabledFg, AppColors.white);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          initialRoute: AppRoutes.customerProfile,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CustomerProfileScreen), findsOneWidget);
      expect(find.byType(LogoutButton), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('dark-login-test'),
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          initialRoute: AppRoutes.login,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    },
  );

  test('Role-based route authorization blocks cross-role and null access', () {
    // Admin access
    expect(
      AppRoutes.isRoleAuthorizedForRoute(
        UserRole.admin,
        AppRoutes.adminDashboard,
      ),
      isTrue,
    );
    expect(
      AppRoutes.isRoleAuthorizedForRoute(
        UserRole.admin,
        AppRoutes.adminProfile,
      ),
      isTrue,
    );
    expect(
      AppRoutes.isRoleAuthorizedForRoute(
        UserRole.admin,
        AppRoutes.customerDashboard,
      ),
      isFalse,
    );

    // Customer restrictions
    expect(
      AppRoutes.isRoleAuthorizedForRoute(
        UserRole.customer,
        AppRoutes.customerDashboard,
      ),
      isTrue,
    );
    expect(
      AppRoutes.isRoleAuthorizedForRoute(
        UserRole.customer,
        AppRoutes.adminDashboard,
      ),
      isFalse,
    );
    expect(
      AppRoutes.isRoleAuthorizedForRoute(
        UserRole.customer,
        AppRoutes.warehouseDashboard,
      ),
      isFalse,
    );

    // Warehouse Staff restrictions
    expect(
      AppRoutes.isRoleAuthorizedForRoute(
        UserRole.warehouseStaff,
        AppRoutes.warehouseDashboard,
      ),
      isTrue,
    );
    expect(
      AppRoutes.isRoleAuthorizedForRoute(
        UserRole.warehouseStaff,
        AppRoutes.adminDashboard,
      ),
      isFalse,
    );
    expect(
      AppRoutes.isRoleAuthorizedForRoute(
        UserRole.warehouseStaff,
        AppRoutes.customerDashboard,
      ),
      isFalse,
    );

    // Unauthenticated / null role blocked from all protected routes
    expect(
      AppRoutes.isRoleAuthorizedForRoute(null, AppRoutes.adminDashboard),
      isFalse,
    );
    expect(
      AppRoutes.isRoleAuthorizedForRoute(null, AppRoutes.customerDashboard),
      isFalse,
    );
    expect(
      AppRoutes.isRoleAuthorizedForRoute(null, AppRoutes.warehouseDashboard),
      isFalse,
    );
    expect(
      AppRoutes.isRoleAuthorizedForRoute(null, AppRoutes.adminProfile),
      isFalse,
    );
    expect(
      AppRoutes.isRoleAuthorizedForRoute(null, AppRoutes.customerProfile),
      isFalse,
    );
    expect(
      AppRoutes.isRoleAuthorizedForRoute(null, AppRoutes.warehouseProfile),
      isFalse,
    );

    // Cross-role profile restrictions
    expect(
      AppRoutes.isRoleAuthorizedForRoute(
        UserRole.admin,
        AppRoutes.warehouseDashboard,
      ),
      isFalse,
    );
    expect(
      AppRoutes.isRoleAuthorizedForRoute(
        UserRole.customer,
        AppRoutes.adminProfile,
      ),
      isFalse,
    );
    expect(
      AppRoutes.isRoleAuthorizedForRoute(
        UserRole.warehouseStaff,
        AppRoutes.adminProfile,
      ),
      isFalse,
    );
  });

  test('AuthService maps Firebase Auth and Firestore errors safely', () {
    final auth = AuthService.instance;

    expect(
      auth.mapAuthErrorCode('email-already-in-use'),
      'An account already exists for this email address.',
    );
    expect(
      auth.mapAuthErrorCode('invalid-email'),
      'Please enter a valid email address.',
    );
    expect(
      auth.mapAuthErrorCode('weak-password'),
      'Password is too weak. Please choose a stronger password.',
    );
    expect(
      auth.mapAuthErrorCode('user-not-found'),
      'Invalid email or password. Please check and try again.',
    );
    expect(
      auth.mapAuthErrorCode('wrong-password'),
      'Invalid email or password. Please check and try again.',
    );
    expect(
      auth.mapAuthErrorCode('invalid-credential'),
      'Invalid email or password. Please check and try again.',
    );
    expect(
      auth.mapAuthErrorCode('user-disabled'),
      'This account has been disabled. Please contact support.',
    );
    expect(
      auth.mapAuthErrorCode('too-many-requests'),
      'Too many attempts. Please wait a moment and try again.',
    );
    expect(
      auth.mapAuthErrorCode('network-request-failed'),
      NetworkService.noInternetMessage,
    );
    expect(
      auth.mapAuthErrorCode('operation-not-allowed'),
      'Email/Password sign-in is not enabled in Firebase Console.',
    );
    expect(
      auth.mapAuthErrorCode('some-internal-code'),
      'Authentication failed. Please try again.',
    );

    expect(
      auth.mapFirestoreErrorCode('permission-denied'),
      contains('Firestore permissions'),
    );
    expect(
      auth.mapFirestoreErrorCode('unavailable'),
      NetworkService.serverUnavailableMessage,
    );
    expect(
      auth.mapFirestoreErrorCode('internal'),
      'Could not complete the profile request. Please try again.',
    );
  });

  test(
    'NetworkService detects offline, weak, restored, and Dio errors',
    () async {
      final service = NetworkService.instance;
      addTearDown(service.resetForTest);

      // 1. Internet unavailable
      service.setProbeOverride(() async => NetworkQuality.offline);
      expect(await service.checkConnectivity(), NetworkQuality.offline);
      expect(service.statusNotifier.value, NetworkQuality.offline);
      expect(service.restoredNotifier.value, isFalse);

      // 2. Weak/unstable connection
      service.setProbeOverride(() async => NetworkQuality.weak);
      expect(await service.checkConnectivity(), NetworkQuality.weak);
      expect(service.statusNotifier.value, NetworkQuality.weak);

      // 3. Internet restored
      service.setProbeOverride(() async => NetworkQuality.online);
      expect(await service.checkConnectivity(), NetworkQuality.online);
      expect(service.restoredNotifier.value, isTrue);

      // 4. Request timeout (Dio)
      final timeoutEx = NetworkService.mapDioException(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/health'),
          type: DioExceptionType.connectionTimeout,
        ),
      );
      expect(timeoutEx.message, NetworkService.timeoutMessage);

      // 5. Dio connection failure & server unavailable
      final connEx = NetworkService.mapDioException(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/health'),
          type: DioExceptionType.connectionError,
        ),
      );
      expect(connEx.message, NetworkService.noInternetMessage);

      final serverEx = NetworkService.mapDioException(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/health'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/api/v1/health'),
            statusCode: 503,
          ),
        ),
      );
      expect(serverEx.message, NetworkService.serverUnavailableMessage);

      // 6. Firebase network failure
      expect(
        AuthService.instance.mapAuthErrorCode('network-request-failed'),
        NetworkService.noInternetMessage,
      );
    },
  );

  testWidgets(
    'NetworkStatusBanner displays offline, weak, restored states and preserves form data',
    (WidgetTester tester) async {
      final service = NetworkService.instance;
      addTearDown(service.resetForTest);

      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          initialRoute: AppRoutes.login,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Enter form data before network failure
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'rahul@airvault.in',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'AirVault123');
      await tester.pump();

      // Simulate offline
      service.setProbeOverride(() async => NetworkQuality.offline);
      await service.checkConnectivity();
      await tester.pump();
      expect(find.byType(NetworkStatusBanner), findsOneWidget);
      expect(find.text(NetworkService.noInternetMessage), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      // Entered form data is preserved
      expect(find.text('rahul@airvault.in'), findsOneWidget);

      // Simulate weak network
      service.setProbeOverride(() async => NetworkQuality.weak);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(find.text(NetworkService.weakNetworkMessage), findsOneWidget);

      // Simulate connection restored
      service.setProbeOverride(() async => NetworkQuality.online);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(find.text(NetworkService.restoredMessage), findsOneWidget);
    },
  );
}
