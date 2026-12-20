
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../data/models/user.dart';
import '../../../data/repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;

  AuthViewModel({
    AuthRepository? authRepository,
  }) : _authRepository = authRepository ?? AuthRepository() {
    _authSubscription =
        _authRepository.authStateChanges.listen(_restoreSession);
  }

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<UserModel?>? _profileSubscription;
  int _authCheckId = 0;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  bool _isInitializing = true;
  bool get isInitializing => _isInitializing;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _successMessage;
  String? get successMessage => _successMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> _restoreSession(User? firebaseUser) async {
    final checkId = ++_authCheckId;

    if (firebaseUser == null) {
      await _profileSubscription?.cancel();
      _profileSubscription = null;
      _currentUser = null;
      _isInitializing = false;
      notifyListeners();
      return;
    }

    try {
      final userProfile =
          await _authRepository.getUserProfile(firebaseUser.uid);

      if (checkId != _authCheckId) return;

      // An authenticated account without a Firestore profile
      // cannot enter the app.
      if (userProfile == null) {
        _currentUser = null;
        await _authRepository.signOut();
        return;
      }

      // A deactivated account cannot enter the app, even if its
      // saved session is still valid.
      if (userProfile.isDeactivated) {
        _currentUser = null;
        _errorMessage = AccountStatus.deactivatedMessage;
        await _authRepository.signOut();
        return;
      }

      _currentUser = userProfile;
      _watchProfile(firebaseUser.uid);
    } catch (error) {
      if (checkId != _authCheckId) return;

      _currentUser = null;
      _errorMessage = _getErrorMessage(error);
    }

    if (checkId != _authCheckId) return;

    _isInitializing = false;
    notifyListeners();
  }

  // Sign the user out as soon as an Admin deactivates their account,
  // without waiting for the next app launch.
  void _watchProfile(String uid) {
    _profileSubscription?.cancel();

    _profileSubscription = _authRepository.watchUserProfile(uid).listen(
      (profile) async {
        if (profile != null && profile.isDeactivated) {
          _currentUser = null;
          _errorMessage = AccountStatus.deactivatedMessage;
          notifyListeners();
          await _authRepository.signOut();
        }
      },
      onError: (_) {},
    );
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  String _getErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'user-not-found':
        case 'invalid-credential':
          return 'Invalid email or password.';
        case 'wrong-password':
          return 'Incorrect password.';
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'weak-password':
          return 'Please use a stronger password.';
        case 'network-request-failed':
          return 'Please check your internet connection.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        default:
          return error.message ?? 'Authentication failed.';
      }
    }

    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<UserModel?> signInWithGoogle() async {
    clearMessages();
    _setLoading(true);

    try {
      final user = await _authRepository.signInWithGoogle();

      if (user.role != 'patient') {
        await _authRepository.signOut();
        _errorMessage =
            'This Google account is not registered as a patient.';
        return null;
      }

      _currentUser = user;
      _successMessage = 'Google sign-in successful!';
      return user;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<UserModel?> registerPatient({
    required String firstName,
    required String lastName,
    required String email,
    required String mobileNumber,
    required String password,
  }) async {
    clearMessages();
    _setLoading(true);

    try {
      _currentUser = await _authRepository.registerPatient(
        firstName: firstName,
        lastName: lastName,
        email: email,
        mobileNumber: mobileNumber,
        password: password,
      );

      _successMessage = 'Registration successful!';
      return _currentUser;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<UserModel?> signIn({
    required String email,
    required String password,
    String? expectedRole,
    Set<String>? allowedRoles,
  }) async {
    clearMessages();
    _setLoading(true);

    try {
      final user = await _authRepository.signIn(
        email: email,
        password: password,
      );

      final isRoleAllowed =
          (expectedRole == null || user.role == expectedRole) &&
          (allowedRoles == null || allowedRoles.contains(user.role));

      if (!isRoleAllowed) {
        await _authRepository.signOut();
        _errorMessage = 'You are not authorized to access this login.';
        return null;
      }

      _currentUser = user;
      _successMessage = 'Login successful!';
      return user;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    clearMessages();
    _setLoading(true);

    try {
      await _authRepository.sendPasswordResetEmail(email);
      _successMessage = 'Password reset email sent successfully!';
      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    clearMessages();
    _setLoading(true);

    try {
      await _authRepository.signOut();
      _currentUser = null;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
    } finally {
      _setLoading(false);
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _profileSubscription?.cancel();
    super.dispose();
  }
}
