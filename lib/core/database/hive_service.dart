import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static Future<void> init() async {
    try {
      await Hive.initFlutter();
      await _openBoxSafely('settings');
      await _openBoxSafely('cache');
    } catch (e, stack) {
      debugPrint('Hive initialization error: $e');
      debugPrint(stack.toString());
    }
  }

  static Future<Box> _openBoxSafely(String boxName) async {
    try {
      return await Hive.openBox(boxName);
    } catch (e) {
      debugPrint(
        'Failed to open Hive box "$boxName", deleting and recreating: $e',
      );
      await Hive.deleteBoxFromDisk(boxName);
      return await Hive.openBox(boxName);
    }
  }

  /// Clears locally cached session data on logout.
  static Future<void> clearSessionCache() async {
    try {
      if (Hive.isBoxOpen('cache')) {
        await Hive.box('cache').clear();
      }
    } catch (e) {
      debugPrint('Failed to clear Hive cache: $e');
    }
  }
}
