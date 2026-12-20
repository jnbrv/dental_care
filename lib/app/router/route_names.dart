
class RouteNames {
  RouteNames._();

  static const String patientLogin = '/patient-login';
  static const String patientRegister = '/patient-register';

  static const String adminLogin = '/admin-login';

  static const String patientDashboard = '/patient-dashboard';
  static const String receptionDashboard = '/reception-dashboard';
  static const String adminDashboard = '/admin-dashboard';

  // Every Admin page starts with this prefix. The router only lets signed-in
  // Admins into pages that start with it.
  static const String adminPrefix = '/admin-';

  static const String adminPatients = '/admin-patients';
  static const String adminStaff = '/admin-staff';
  static const String adminStaffCreate = '/admin-staff/new';

  // Route patterns for GoRouter, and helpers that build real locations.
  // The optional `from` query tells the Admin shell which bottom tab to
  // highlight (patients or staff) while an account page is open.
  static const String adminUserDetails = '/admin-users/:uid';
  static const String adminUserEdit = '/admin-users/:uid/edit';

  static String adminUserDetailsFor(String uid, {String? role}) =>
      '/admin-users/$uid${_from(role)}';

  static String adminUserEditFor(String uid, {String? role}) =>
      '/admin-users/$uid/edit${_from(role)}';

  static String _from(String? role) =>
      role == 'reception_staff' ? '?from=staff' : '';
}
