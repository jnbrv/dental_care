
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user.dart';
import '../services/firebase_auth_service.dart';

class AuthRepository {
  final FirebaseAuthService _authService;

  AuthRepository({
    FirebaseAuthService? authService,
  }) : _authService = authService ?? FirebaseAuthService();

  Stream<User?> get authStateChanges => _authService.authStateChanges;

  User? get currentUser => _authService.currentUser;
  
  Future<UserModel> signInWithGoogle() {
  return _authService.signInWithGoogle();
}

  Future<UserModel> registerPatient({
    required String firstName,
    required String lastName,
    required String email,
    required String mobileNumber,
    required String password,
  }) {
    return _authService.registerPatient(
      firstName: firstName,
      lastName: lastName,
      email: email,
      mobileNumber: mobileNumber,
      password: password,
    );
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) {
    return _authService.signIn(
      email: email,
      password: password,
    );
  }

  Future<UserModel?> getUserProfile(String uid) {
    return _authService.getUserProfile(uid);
  }

  Stream<UserModel?> watchUserProfile(String uid) {
    return _authService.watchUserProfile(uid);
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _authService.sendPasswordResetEmail(email);
  }

  Future<void> signOut() {
    return _authService.signOut();
  }
}
