import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../data/models/admin_user_stats.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/admin_user_repository.dart';

/// State for the Admin dashboard.
class AdminViewModel extends ChangeNotifier {
  final AdminUserRepository _repository;

  AdminViewModel({AdminUserRepository? repository})
    : _repository = repository ?? AdminUserRepository();

  bool _isDisposed = false;

  AdminUserStats? _stats;
  AdminUserStats? get stats => _stats;

  List<UserModel> _recentUsers = const [];
  List<UserModel> get recentUsers => _recentUsers;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadDashboard() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      _stats = await _repository.getUserStats();
      _recentUsers = await _repository.getRecentUsers(limit: 5);
    } catch (error) {
      _errorMessage = _friendlyError(error);
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  String _friendlyError(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'You do not have permission to view this data.';
        case 'unavailable':
        case 'network-request-failed':
          return 'Please check your internet connection and try again.';
      }
    }

    return 'Something went wrong while loading the dashboard.';
  }

  // A screen can be closed while a request is still running.
  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
