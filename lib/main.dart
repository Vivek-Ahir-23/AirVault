import 'package:flutter/material.dart';
import 'core/database/hive_service.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await HiveService.init();
  } catch (e, stack) {
    debugPrint('Error during app initialization: $e');
    debugPrint(stack.toString());
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AirVault',
      theme: AppTheme.industrialTheme,
      home: const Scaffold(
        body: Center(
          child: Text('App Initialized Successfully'),
        ),
      ),
    );
  }
}
