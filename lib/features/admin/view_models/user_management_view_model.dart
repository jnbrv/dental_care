import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../data/models/user.dart';
import '../../../data/repositories/admin_user_repository.dart';
import '../../../data/repositories/auth_repository.dart';

/// Status filter used by the account list ("All statuses  ↓").
enum AccountStatusFilter {
  all('All statuses'),
  active('Active only'),
  disabled('Disabled only');

  final String label;

  const AccountStatusFilter(this.label);
}

/// State for the Patient and Staff account screens: the loaded lists and the
/// actions an Admin can take on one account.
class UserManagementViewModel extends ChangeNotifier {
  final AdminUserRepository _repository;
  final AuthRepository _authRepository;

  UserManagementViewModel({
    AdminUserRepository? repository,
    AuthRepository? authRepository,
  }) : _repository = repository ?? AdminUserRepository(),
       _authRepository = authRepository ?? AuthRepository();

  bool _isDisposed = false;

  final Map<String, List<UserModel>> _usersByRole = {};
  final Map<String, bool> _loadingByRole = {};
  final Map<String, String?> _errorByRole = {};

  List<UserModel> usersFor(String role) => _usersByRole[role] ?? const [];

  bool isLoading(String role) => _loadingByRole[role] ?? false;

  bool hasLoaded(String role) => _usersByRole.containsKey(role);

  String? errorFor(String role) => _errorByRole[role];

  Future<void> loadUsers(String role) async {
    if (isLoading(role)) return;

    _loadingByRole[role] = true;
    _errorByRole[role] = null;
    _notify();

    try {
      _usersByRole[role] = await _repository.getUsersByRole(role);
    } catch (error) {
      _errorByRole[role] = _friendlyError(error);
    } finally {
      _loadingByRole[role] = false;
      _notify();
    }
  }

  /// Search by full name, email address or mobile number, then apply the
  /// status filter. Pure function, so it is easy to test.
  static List<UserModel> filter(
    List<UserModel> users, {
    String query = '',
    AccountStatusFilter status = AccountStatusFilter.all,
  }) {
    final text = query.trim().toLowerCase();
    final digits = text.replaceAll(RegExp(r'\D'), '');

    return users.where((user) {
      switch (status) {
        case AccountStatusFilter.all:
          break;
        case AccountStatusFilter.active:
          if (!user.isActive) return false;
          break;
        case AccountStatusFilter.disabled:
          if (!user.isDeactivated) return false;
          break;
      }

      if (text.isEmpty) return true;

      if (user.fullName.toLowerCase().contains(text)) return true;
      if (user.email.toLowerCase().contains(text)) return true;

      // Compare mobile numbers by digits so "0917 123" finds "0917-123-4567".
      if (digits.isNotEmpty) {
        final mobileDigits = user.mobileNumber.replaceAll(RegExp(r'\D'), '');
        if (mobileDigits.contains(digits)) return true;
      }

      return user.mobileNumber.toLowerCase().contains(text);
    }).toList();
  }

  /// Fresh copy of one account from Firestore. Returns null when it does not
  /// exist or cannot be read.
  Future<UserModel?> fetchUser(String uid) async {
    try {
      final user = await _repository.getUser(uid);

      if (user != null) _replaceInCache(user);

      return user;
    } catch (_) {
      return null;
    }
  }

  /// Returns null on success, otherwise a message to show the Admin.
  Future<String?> updateProfile({
    required String uid,
    required String firstName,
    required String lastName,
    required String mobileNumber,
  }) async {
    try {
      await _repository.updateProfile(
        uid: uid,
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        mobileNumber: mobileNumber.trim(),
      );

      await fetchUser(uid);

      return null;
    } catch (error) {
      return _friendlyError(error);
    }
  }

  /// Returns null on success, otherwise a message to show the Admin.
  Future<String?> createStaff({
    required String firstName,
    required String lastName,
    required String email,
    required String mobileNumber,
    required String temporaryPassword,
  }) async {
    try {
      await _repository.createStaffAccount(
        firstName: firstName,
        lastName: lastName,
        email: email,
        mobileNumber: mobileNumber,
        temporaryPassword: temporaryPassword,
      );

      // The staff list reloads when it opens; drop the old copy now.
      _usersByRole.remove(UserRoles.receptionStaff);
      _notify();

      return null;
    } catch (error) {
      if (error is FirebaseAuthException) {
        switch (error.code) {
          case 'email-already-in-use':
            return 'An account with this email already exists.';
          case 'invalid-email':
            return 'Please enter a valid email address.';
          case 'weak-password':
            return 'Please use a stronger temporary password.';
          case 'operation-not-allowed':
            return 'Email and password sign-in is turned off in Firebase.';
          case 'network-request-failed':
            return 'Please check your internet connection and try again.';
        }
      }

      return _friendlyError(error);
    }
  }

  Future<String?> deactivate(String uid) => _setStatus(
    uid,
    AccountStatus.deactivated,
  );

  Future<String?> reactivate(String uid) => _setStatus(
    uid,
    AccountStatus.active,
  );

  Future<String?> _setStatus(String uid, String status) async {
    try {
      await _repository.setAccountStatus(uid: uid, status: status);

      await fetchUser(uid);

      return null;
    } catch (error) {
      return _friendlyError(error);
    }
  }

  /// Sends Firebase's own reset email. The Admin never sees or sets a
  /// password. Returns null on success, otherwise a message.
  Future<String?> sendPasswordReset(String email) async {
    try {
      await _authRepository.sendPasswordResetEmail(email);

      return null;
    } catch (error) {
      if (error is FirebaseAuthException) {
        switch (error.code) {
          case 'invalid-email':
            return 'This account does not have a valid email address.';
          case 'user-not-found':
            return 'No sign-in account exists for this email.';
          case 'too-many-requests':
            return 'Too many attempts. Please try again later.';
          case 'network-request-failed':
            return 'Please check your internet connection.';
        }
      }

      return 'Could not send the password reset email.';
    }
  }

  void _replaceInCache(UserModel user) {
    final list = _usersByRole[user.role];

    if (list == null) return;

    final index = list.indexWhere((item) => item.uid == user.uid);

    if (index == -1) return;

    final updated = [...list];
    updated[index] = user;
    _usersByRole[user.role] = updated;

    _notify();
  }

  String _friendlyError(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'You do not have permission to do this.';
        case 'not-found':
          return 'This account could not be found.';
        case 'unavailable':
        case 'network-request-failed':
          return 'Please check your internet connection and try again.';
      }
    }

    return 'Something went wrong. Please try again.';
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
