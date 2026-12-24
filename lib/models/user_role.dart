/// Supported user roles in AirVault.
///
/// In production, the authenticated user's role will be fetched from Firestore
/// after Firebase Authentication succeeds.
enum UserRole {
  admin('Admin'),
  customer('Customer'),
  warehouseStaff('Warehouse Staff');

  const UserRole(this.displayName);

  /// Human-readable label for the role.
  final String displayName;

  /// Parses a role string (e.g. from Firestore) into a [UserRole].
  ///
  /// Returns `null` when [value] is `null`, empty, or unrecognized so callers
  /// never guess a privileged default role.
  static UserRole? fromString(String? value) {
    final normalized = value?.trim().toLowerCase();
    switch (normalized) {
      case 'admin':
        return UserRole.admin;
      case 'customer':
        return UserRole.customer;
      case 'warehousestaff':
      case 'warehouse_staff':
      case 'warehouse':
        return UserRole.warehouseStaff;
      default:
        return null;
    }
  }
}
