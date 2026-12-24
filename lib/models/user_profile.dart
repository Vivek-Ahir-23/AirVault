import 'user_role.dart';

/// Represents a user profile stored in Cloud Firestore `users/{uid}`.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    this.mobile,
    this.role,
  });

  final String uid;
  final String fullName;
  final String email;
  final String? mobile;
  final UserRole? role;

  /// Parses a Firestore `users/{uid}` document map into a [UserProfile].
  factory UserProfile.fromMap(String uid, Map<String, dynamic> data) {
    final rawUid = (data['uid'] as String?)?.trim();
    final rawMobile = (data['mobile'] as String?)?.trim();
    return UserProfile(
      uid: (rawUid == null || rawUid.isEmpty) ? uid : rawUid,
      fullName: (data['fullName'] as String?)?.trim() ?? '',
      email: (data['email'] as String?)?.trim() ?? '',
      mobile: (rawMobile == null || rawMobile.isEmpty) ? null : rawMobile,
      role: UserRole.fromString(data['role'] as String?),
    );
  }
}
