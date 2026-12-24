import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Represents actual internet reachability and connection quality.
enum NetworkQuality { online, weak, offline }

/// User-friendly exception for network, timeout, and server-availability errors.
class NetworkException implements Exception {
  const NetworkException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Checks real internet reachability (DNS + TCP socket latency) and maps
/// network exceptions into user-friendly AirVault messages.
class NetworkService {
  NetworkService._();

  static final NetworkService instance = NetworkService._();

  static const String noInternetMessage =
      'No internet connection. Please check your network connection.';
  static const String weakNetworkMessage =
      'Your internet connection is weak. Please try again.';
  static const String timeoutMessage =
      'Connection timed out. Please check your network and try again.';
  static const String serverUnavailableMessage =
      'Service is temporarily unavailable. Please try again later.';
  static const String restoredMessage = 'Internet connection restored.';

  static const Duration weakLatencyThreshold = Duration(milliseconds: 1500);
  static const Duration probeTimeout = Duration(seconds: 4);

  Future<NetworkQuality> Function()? _probeOverride;

  /// Reactive network status for UI indicators.
  final ValueNotifier<NetworkQuality> statusNotifier =
      ValueNotifier<NetworkQuality>(NetworkQuality.online);

  /// Tracks whether the connection just recovered from an offline/weak state.
  final ValueNotifier<bool> restoredNotifier = ValueNotifier<bool>(false);

  NetworkQuality _lastQuality = NetworkQuality.online;

  /// Allows tests to inject deterministic network quality probes.
  @visibleForTesting
  void setProbeOverride(Future<NetworkQuality> Function()? probe) {
    _probeOverride = probe;
  }

  /// Resets cached state (for tests).
  @visibleForTesting
  void resetForTest() {
    _probeOverride = null;
    _lastQuality = NetworkQuality.online;
    statusNotifier.value = NetworkQuality.online;
    restoredNotifier.value = false;
  }

  /// Performs an actual internet reachability check (not just Wi-Fi/data state)
  /// and updates [statusNotifier] and [restoredNotifier].
  Future<NetworkQuality> checkConnectivity() async {
    final quality = _probeOverride != null
        ? await _probeOverride!()
        : await _probeRealInternet();

    if ((_lastQuality == NetworkQuality.offline ||
            _lastQuality == NetworkQuality.weak) &&
        quality == NetworkQuality.online) {
      restoredNotifier.value = true;
    } else if (quality != NetworkQuality.online) {
      restoredNotifier.value = false;
    }

    _lastQuality = quality;
    statusNotifier.value = quality;
    return quality;
  }

  /// Clears the transient "Internet connection restored." flag.
  void clearRestoredBanner() {
    restoredNotifier.value = false;
  }

  Future<NetworkQuality> _probeRealInternet() async {
    final stopwatch = Stopwatch()..start();
    Socket? socket;
    try {
      final addresses = await InternetAddress.lookup('clients3.google.com')
          .timeout(probeTimeout);
      if (addresses.isEmpty) {
        return NetworkQuality.offline;
      }

      socket = await Socket.connect(
        addresses.first,
        443,
        timeout: probeTimeout,
      );
      stopwatch.stop();

      if (stopwatch.elapsed >= weakLatencyThreshold) {
        return NetworkQuality.weak;
      }
      return NetworkQuality.online;
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        debugPrint('Network probe timeout: $e');
      }
      return NetworkQuality.offline;
    } on SocketException catch (e) {
      if (kDebugMode) {
        debugPrint('Network probe socket error: $e');
      }
      return NetworkQuality.offline;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Network probe unexpected error: $e');
      }
      return NetworkQuality.offline;
    } finally {
      try {
        await socket?.close();
      } catch (_) {}
    }
  }

  /// Maps a [DioException] into a user-friendly [NetworkException] without
  /// exposing raw technical details or tokens.
  static NetworkException mapDioException(DioException e) {
    if (kDebugMode) {
      debugPrint('Dio error [${e.type}]: ${e.message}');
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException(timeoutMessage);
      case DioExceptionType.connectionError:
        return const NetworkException(noInternetMessage);
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode ?? 0;
        if (status >= 500) {
          return const NetworkException(serverUnavailableMessage);
        }
        return const NetworkException(serverUnavailableMessage);
      case DioExceptionType.cancel:
        return const NetworkException(
          'Request was cancelled. Please try again.',
        );
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        if (e.error is SocketException) {
          return const NetworkException(noInternetMessage);
        }
        return const NetworkException(serverUnavailableMessage);
      default:
        return const NetworkException(timeoutMessage);
    }
  }
}
