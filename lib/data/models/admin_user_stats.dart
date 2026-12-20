/// Numbers shown on the Admin dashboard.
///
/// Only Patient and Reception Staff accounts are counted. Admin accounts are
/// not managed from the app, so they are left out of every figure.
class AdminUserStats {
  final int patients;
  final int receptionStaff;
  final int deactivated;
  final int newThisWeek;

  const AdminUserStats({
    required this.patients,
    required this.receptionStaff,
    required this.deactivated,
    required this.newThisWeek,
  });

  int get totalAccounts => patients + receptionStaff;

  // Accounts created before the Admin module have no accountStatus field, so
  // "active" is everything that is not deactivated.
  int get active {
    final value = totalAccounts - deactivated;
    return value < 0 ? 0 : value;
  }
}
