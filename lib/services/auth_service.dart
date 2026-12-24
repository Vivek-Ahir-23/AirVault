import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../core/database/hive_service.dart';
import '../core/network/network_service.dart';
import '../firebase_options.dart';
import '../models/user_profile.dart';
import '../models/user_role.dart';

/// High-level authentication status for AirVault UI and state listeners.
enum AuthStatus { loading, authenticated, unauthenticated, error }

/// Represents the current Firebase authentication state.
class AuthState {
  const AuthState._({required this.status, this.user, this.errorMessage});

  const AuthState.loading() : this._(status: AuthStatus.loading);

  const AuthState.authenticated(User user)
    : this._(status: AuthStatus.authenticated, user: user);

  const AuthState.unauthenticated()
    : this._(status: AuthStatus.unauthenticated);

  const AuthState.error(String message)
    : this._(status: AuthStatus.error, errorMessage: message);

  final AuthStatus status;
  final User? user;
  final String? errorMessage;
}

/// User-facing exception thrown by [AuthService] for authentication and
/// Firestore role/profile errors.
class AuthServiceException implements Exception {
  const AuthServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Centralized Firebase Authentication and Firestore user-role service.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _injectedAuth = auth,
      _injectedFirestore = firestore;

  static final AuthService instance = AuthService();

  final FirebaseAuth? _injectedAuth;
  final FirebaseFirestore? _injectedFirestore;

  bool get isConfigured =>
      (_injectedAuth != null && _injectedFirestore != null) ||
      Firebase.apps.isNotEmpty;

  FirebaseAuth get _auth => _injectedAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  /// Returns the active [FirebaseAuth] instance if Firebase is initialized.
  FirebaseAuth? get authInstance => isConfigured ? _auth : null;

  /// Returns the currently signed-in Firebase [User], or `null`.
  User? get currentUser => isConfigured ? _auth.currentUser : null;

  /// Whether a Firebase user is currently authenticated.
  bool get isAuthenticated => currentUser != null;

  /// Returns the current authenticated user's UID, or `null`.
  String? get currentUserId => currentUser?.uid;

  /// Emits Firebase authentication state changes, or `null` if unconfigured.
  Stream<User?> authStateChanges() {
    if (!isConfigured) {
      return Stream<User?>.value(null);
    }
    return _auth.authStateChanges();
  }

  /// Maps [authStateChanges] into [AuthState] values for loading,
  /// authenticated, unauthenticated, and error states.
  Stream<AuthState> watchAuthState() async* {
    yield const AuthState.loading();
    if (!isConfigured) {
      yield const AuthState.unauthenticated();
      return;
    }
    try {
      await for (final user in _auth.authStateChanges()) {
        if (user == null) {
          yield const AuthState.unauthenticated();
        } else {
          yield AuthState.authenticated(user);
        }
      }
    } on FirebaseAuthException catch (e) {
      yield AuthState.error(_mapAuthError(e));
    } catch (_) {
      yield const AuthState.error(
        'Unable to read authentication state. Please try again.',
      );
    }
  }

  Future<void> _ensureConfigured() async {
    if (!isConfigured) {
      throw const AuthServiceException(
        'Firebase is not configured yet. Add your Firebase config files and restart the app.',
      );
    }
    final quality = await NetworkService.instance.checkConnectivity();
    if (quality == NetworkQuality.offline) {
      throw const AuthServiceException(NetworkService.noInternetMessage);
    }
  }

  /// Registers a new customer in Firebase Authentication and stores their
  /// profile in Firestore `users/{uid}` with the `customer` role.
  Future<void> registerCustomer({
    required String fullName,
    required String email,
    required String mobile,
    required String password,
  }) async {
    await _ensureConfigured();

    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();
    final trimmedMobile = mobile.trim();

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw const AuthServiceException(
          'Unable to create account right now. Please try again.',
        );
      }

      try {
        await user.updateDisplayName(trimmedName);

        // Never store passwords in Firestore. Public registration always
        // assigns the 'customer' role; Admin and Warehouse Staff roles must
        // be assigned by a trusted administrative process.
        try {
          await _firestore
              .collection('users')
              .doc(user.uid)
              .set({
                'uid': user.uid,
                'fullName': trimmedName,
                'email': trimmedEmail,
                if (trimmedMobile.isNotEmpty) 'mobile': trimmedMobile,
                'role': UserRole.customer.name,
                'createdAt': FieldValue.serverTimestamp(),
              })
              .timeout(const Duration(seconds: 8));
        } on TimeoutException {
          // Fallback to official Firestore HTTPS REST API if gRPC hangs on
          // restricted networks/emulators, or to surface exact server errors
          // (e.g., database not created yet).
          await _writeUserProfileViaRest(
            user: user,
            fullName: trimmedName,
            email: trimmedEmail,
            mobile: trimmedMobile,
          );
        }
      } on AuthServiceException {
        await _rollbackCreatedAuthUser(user);
        rethrow;
      } on FirebaseException catch (e) {
        await _rollbackCreatedAuthUser(user);
        throw AuthServiceException(_mapFirestoreError(e));
      } catch (_) {
        await _rollbackCreatedAuthUser(user);
        throw const AuthServiceException(
          'Could not save your profile. Registration was cancelled—please try again.',
        );
      }
    } on FirebaseAuthException catch (e) {
      throw AuthServiceException(_mapAuthError(e));
    }
  }

  /// Authenticates with email and password, fetches the user's [UserProfile]
  /// from Firestore `users/{uid}`, verifies UID and role, and returns the
  /// trusted [UserRole].
  ///
  /// If the profile is missing, UID does not match, or role is unknown, signs
  /// out immediately and throws [AuthServiceException] so no dashboard opens.
  Future<UserRole> loginWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _ensureConfigured();

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw const AuthServiceException('Sign in failed. Please try again.');
      }

      try {
        final profile = await _fetchUserProfileForUser(user);
        if (profile == null) {
          await _auth.signOut();
          throw AuthServiceException(
            'User profile not found at users/${user.uid}. Create this document in Firestore.',
          );
        }
        if (profile.uid != user.uid) {
          await _auth.signOut();
          throw const AuthServiceException(
            'User profile UID mismatch. Check that the uid field matches the Auth UID.',
          );
        }

        final role = profile.role;
        if (role == null) {
          await _auth.signOut();
          throw const AuthServiceException(
            'Your account role is missing or invalid. Please contact support.',
          );
        }

        return role;
      } on AuthServiceException {
        await _auth.signOut();
        rethrow;
      } on FirebaseException catch (e) {
        await _auth.signOut();
        throw AuthServiceException(_mapFirestoreError(e));
      } catch (_) {
        await _auth.signOut();
        throw const AuthServiceException(
          'Unable to verify your account profile. Please try again.',
        );
      }
    } on FirebaseAuthException catch (e) {
      throw AuthServiceException(_mapAuthError(e));
    }
  }

  /// Sends a Firebase password-reset email to [email].
  ///
  /// For `user-not-found`, completes silently so callers can show a neutral
  /// confirmation without revealing whether an email address is registered.
  Future<void> sendPasswordResetEmail(String email) async {
    await _ensureConfigured();

    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return;
      }
      throw AuthServiceException(_mapAuthError(e));
    }
  }

  /// Checks whether a Firebase user is currently signed in and returns their
  /// verified [UserRole] from Firestore.
  ///
  /// Returns `null` if Firebase is unconfigured, no user is signed in, or the
  /// Firestore profile/role is missing or invalid (signing out in that case).
  Future<UserRole?> restoreSessionRole() async {
    if (!isConfigured) {
      return null;
    }

    final user =
        _auth.currentUser ??
        await _auth.authStateChanges().first.timeout(
          const Duration(seconds: 5),
          onTimeout: () => null,
        );
    if (user == null) {
      return null;
    }

    try {
      final profile = await _fetchUserProfileForUser(user);
      final role = verifyProfileRole(profile, expectedUid: user.uid);
      if (role == null) {
        await _auth.signOut();
        return null;
      }
      return role;
    } catch (_) {
      try {
        await _auth.signOut();
      } catch (_) {}
      return null;
    }
  }

  /// Validates that [profile] exists, matches [expectedUid], and has a valid
  /// [UserRole]. Returns `null` if any check fails.
  UserRole? verifyProfileRole(
    UserProfile? profile, {
    required String expectedUid,
  }) {
    if (profile == null || profile.uid != expectedUid) {
      return null;
    }
    return profile.role;
  }

  /// Signs out from Firebase Authentication and clears local session cache.
  ///
  /// Throws [AuthServiceException] if Firebase sign-out fails so callers do
  /// not silently pretend logout succeeded.
  Future<void> signOut() async {
    if (isConfigured) {
      try {
        await _auth.signOut();
      } on FirebaseAuthException catch (e) {
        throw AuthServiceException(_mapAuthError(e));
      } catch (_) {
        throw const AuthServiceException(
          'Unable to log out right now. Please try again.',
        );
      }
    }
    await HiveService.clearSessionCache();
  }

  /// Fetches the current signed-in user's profile from Firestore `users/{uid}`.
  ///
  /// Uses a single document read (Spark-plan friendly). Returns `null` if
  /// unconfigured, signed out, or the document does not exist.
  Future<UserProfile?> fetchCurrentUserProfile() async {
    if (!isConfigured) {
      return null;
    }
    final user = _auth.currentUser;
    if (user == null) {
      return null;
    }
    return _fetchUserProfileForUser(user);
  }

  Future<UserProfile?> _fetchUserProfileForUser(User user) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 8));
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return UserProfile.fromMap(user.uid, doc.data()!);
    } on TimeoutException {
      final data = await _fetchUserDocumentViaRest(user);
      if (data == null) return null;
      return UserProfile.fromMap(user.uid, data);
    }
  }

  Future<void> _rollbackCreatedAuthUser(User user) async {
    try {
      await user.delete();
    } catch (_) {
      await _auth.signOut();
    }
  }

  Future<void> _writeUserProfileViaRest({
    required User user,
    required String fullName,
    required String email,
    required String mobile,
  }) async {
    final token = await user.getIdToken();
    final projectId = DefaultFirebaseOptions.currentPlatform.projectId;
    final url =
        'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/users/${user.uid}';

    final fields = <String, dynamic>{
      'uid': {'stringValue': user.uid},
      'fullName': {'stringValue': fullName},
      'email': {'stringValue': email},
      'role': {'stringValue': UserRole.customer.name},
      'createdAt': {'timestampValue': DateTime.now().toUtc().toIso8601String()},
      if (mobile.isNotEmpty) 'mobile': {'stringValue': mobile},
    };

    try {
      await Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      ).patch(
        url,
        data: {'fields': fields},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      throw AuthServiceException(_mapRestFirestoreError(e));
    }
  }

  Future<Map<String, dynamic>?> _fetchUserDocumentViaRest(User user) async {
    final token = await user.getIdToken();
    final projectId = DefaultFirebaseOptions.currentPlatform.projectId;
    final url =
        'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/users/${user.uid}';

    try {
      final response =
          await Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          ).get<Map<String, dynamic>>(
            url,
            options: Options(headers: {'Authorization': 'Bearer $token'}),
          );

      final rawFields = response.data?['fields'] as Map<String, dynamic>?;
      if (rawFields == null) return null;

      String? readString(String key) =>
          (rawFields[key] as Map<String, dynamic>?)?['stringValue'] as String?;

      return {
        'uid': readString('uid') ?? user.uid,
        'fullName': readString('fullName') ?? '',
        'email': readString('email') ?? '',
        if (readString('mobile') != null) 'mobile': readString('mobile'),
        'role': readString('role'),
      };
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        final message = _extractRestErrorMessage(e);
        if (message.toLowerCase().contains('database')) {
          throw AuthServiceException(
            'Cloud Firestore database is not created yet in Firebase Console.',
          );
        }
        return null;
      }
      throw AuthServiceException(_mapRestFirestoreError(e));
    }
  }

  String _extractRestErrorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      final error = data['error'];
      if (error is Map<String, dynamic>) {
        return (error['message'] as String?) ?? '';
      }
    }
    return '';
  }

  String _mapRestFirestoreError(DioException e) {
    final status = e.response?.statusCode;
    final serverMessage = _extractRestErrorMessage(e);
    if (status == 403) {
      return 'Profile could not be saved due to Firestore permissions. Please check your security rules.';
    }
    if (status == 404 && serverMessage.toLowerCase().contains('database')) {
      return 'Cloud Firestore database is not created yet in Firebase Console.';
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return NetworkService.timeoutMessage;
    }
    if (e.type == DioExceptionType.connectionError) {
      return NetworkService.noInternetMessage;
    }
    return NetworkService.mapDioException(e).message;
  }

  String _mapFirestoreError(FirebaseException e) =>
      mapFirestoreErrorCode(e.code);

  /// Maps a Cloud Firestore error code to a user-friendly message without
  /// exposing raw technical exceptions.
  @visibleForTesting
  String mapFirestoreErrorCode(String code) {
    switch (code) {
      case 'permission-denied':
        return 'Profile access was denied by Firestore permissions. Please check your security rules.';
      case 'unavailable':
        return NetworkService.serverUnavailableMessage;
      default:
        return 'Could not complete the profile request. Please try again.';
    }
  }

  String _mapAuthError(FirebaseAuthException e) => mapAuthErrorCode(e.code);

  /// Maps a Firebase Auth error code to a user-friendly message without
  /// exposing raw technical exceptions.
  @visibleForTesting
  String mapAuthErrorCode(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account already exists for this email address.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password. Please check and try again.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return NetworkService.noInternetMessage;
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in Firebase Console.';
      case 'user-token-expired':
      case 'requires-recent-login':
        return 'Your session has expired. Please sign in again.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
