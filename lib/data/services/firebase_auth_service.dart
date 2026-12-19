import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static Future<void>? _googleSignInInitialization;

  FirebaseAuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  // Sign in using Google.
  Future<UserModel> signInWithGoogle() async {
    _googleSignInInitialization ??= GoogleSignIn.instance.initialize(
      serverClientId: '910063750752-tbl4kad1d5kv6mdcgmm4eg5s2td64kq4.apps.googleusercontent.com',
    );

    await _googleSignInInitialization;

    final googleUser = await GoogleSignIn.instance.authenticate();

    final googleAuth = googleUser.authentication;
    final idToken = googleAuth.idToken;

    if (idToken == null) {
      throw Exception('Unable to retrieve Google account token.');
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);

    final userCredential = await _auth.signInWithCredential(credential);

    final firebaseUser = userCredential.user;

    if (firebaseUser == null) {
      throw Exception('Google sign-in failed.');
    }

    final existingProfile = await getUserProfile(firebaseUser.uid);

    if (existingProfile != null) {
      if (existingProfile.role != UserRoles.patient) {
        await _auth.signOut();
        throw Exception('This Google account is not registered as a patient.');
      }

      if (existingProfile.isDeactivated) {
        await _auth.signOut();
        throw Exception(AccountStatus.deactivatedMessage);
      }

      return existingProfile;
    }

    final nameParts = (firebaseUser.displayName ?? '').trim().split(
      RegExp(r'\s+'),
    );

    final firstName = nameParts.isNotEmpty && nameParts.first.isNotEmpty
        ? nameParts.first
        : 'Patient';

    final lastName = nameParts.length > 1 ? nameParts.skip(1).join(' ') : '';

    final patient = UserModel(
      uid: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      firstName: firstName,
      lastName: lastName,
      mobileNumber: '',
      role: UserRoles.patient,
    );

    await _firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .set(patient.toCreateMap());

    return patient;
  }

  // Link an Email/Password sign-in method to the current Google account.
  Future<UserModel> linkEmailPassword({required String password}) async {
    final firebaseUser = _auth.currentUser;

    if (firebaseUser == null) {
      throw Exception('Please sign in before setting a password.');
    }

    final email = firebaseUser.email;

    if (email == null || email.isEmpty) {
      throw Exception('Your Google account does not have an email address.');
    }

    final hasGoogleProvider = firebaseUser.providerData.any(
      (provider) => provider.providerId == 'google.com',
    );

    if (!hasGoogleProvider) {
      throw Exception('This account is not linked to Google.');
    }

    final hasPasswordProvider = firebaseUser.providerData.any(
      (provider) => provider.providerId == 'password',
    );

    if (hasPasswordProvider) {
      throw Exception(
        'This account already has an email and password sign-in method.',
      );
    }

    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );

    await firebaseUser.linkWithCredential(credential);

    await firebaseUser.reload();

    final updatedProfile = await getUserProfile(firebaseUser.uid);

    if (updatedProfile == null) {
      throw Exception('Your profile could not be found.');
    }

    return updatedProfile;
  }

  // Register a new patient using email and password.
  Future<UserModel> registerPatient({
    required String firstName,
    required String lastName,
    required String email,
    required String mobileNumber,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final firebaseUser = credential.user;

    if (firebaseUser == null) {
      throw Exception('Registration failed.');
    }

    final patient = UserModel(
      uid: firebaseUser.uid,
      email: firebaseUser.email ?? email.trim(),
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      mobileNumber: mobileNumber.trim(),
      role: UserRoles.patient,
    );

    try {
      await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .set(patient.toCreateMap());

      return patient;
    } catch (_) {
      await firebaseUser.delete();
      rethrow;
    }
  }

  // Sign in using email and password.
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception('Unable to sign in.');
    }

    final profile = await getUserProfile(user.uid);

    if (profile == null) {
      await _auth.signOut();
      throw Exception('User profile was not found.');
    }

    if (profile.isDeactivated) {
      await _auth.signOut();
      throw Exception(AccountStatus.deactivatedMessage);
    }

    return profile;
  }

  // Listen to the signed-in user's own profile so a deactivation
  // takes effect immediately, even during an existing session.
  Stream<UserModel?> watchUserProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((document) {
      if (!document.exists || document.data() == null) {
        return null;
      }

      return UserModel.fromMap(document.id, document.data()!);
    });
  }

  // Retrieve a user's Firestore profile.
  Future<UserModel?> getUserProfile(String uid) async {
    final document = await _firestore.collection('users').doc(uid).get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return UserModel.fromMap(document.id, document.data()!);
  }

  // Send a password reset email.
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // Sign out the current user.
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
