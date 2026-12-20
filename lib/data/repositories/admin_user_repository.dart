import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/admin_user_stats.dart';
import '../models/user.dart';

/// Firestore access for the Admin module. Reuses the existing `users`
/// collection; no new collections are created.
class AdminUserRepository {
  final FirebaseFirestore _firestore;

  AdminUserRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  // count() is an aggregate query: it does not download the documents.
  Future<int> _count(Query<Map<String, dynamic>> query) async {
    final snapshot = await query.count().get();
    return snapshot.count ?? 0;
  }

  Future<AdminUserStats> getUserStats() async {
    final weekAgo = Timestamp.fromDate(
      DateTime.now().subtract(const Duration(days: 7)),
    );

    final counts = await Future.wait<int>([
      _count(_users.where('role', isEqualTo: UserRoles.patient)),
      _count(_users.where('role', isEqualTo: UserRoles.receptionStaff)),
      _count(
        _users.where('accountStatus', isEqualTo: AccountStatus.deactivated),
      ),
      _count(_users.where('createdAt', isGreaterThanOrEqualTo: weekAgo)),
    ]);

    return AdminUserStats(
      patients: counts[0],
      receptionStaff: counts[1],
      deactivated: counts[2],
      newThisWeek: counts[3],
    );
  }

  // All accounts with one role, sorted by name. Sorting happens in the app
  // so Firestore does not need an extra index. A clinic-sized list is small;
  // the limit is a safety cap.
  Future<List<UserModel>> getUsersByRole(String role, {int limit = 500}) async {
    final snapshot = await _users
        .where('role', isEqualTo: role)
        .limit(limit)
        .get();

    final users = snapshot.docs
        .map((document) => UserModel.fromMap(document.id, document.data()))
        .toList();

    users.sort(
      (a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
    );

    return users;
  }

  Future<UserModel?> getUser(String uid) async {
    final document = await _users.doc(uid).get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return UserModel.fromMap(document.id, document.data()!);
  }

  // Only the fields an Admin is allowed to change. Email, role and password
  // are never written here. firestore.rules enforces the same list.
  Future<void> updateProfile({
    required String uid,
    required String firstName,
    required String lastName,
    required String mobileNumber,
  }) {
    return _users.doc(uid).update({
      'firstName': firstName,
      'lastName': lastName,
      'fullName': '$firstName $lastName'.trim(),
      'mobileNumber': mobileNumber,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Deactivating keeps the account and all of its records.
  Future<void> setAccountStatus({required String uid, required String status}) {
    return _users.doc(uid).update({
      'accountStatus': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Name of the temporary second Firebase app used only to create logins.
  static const String _creatorAppName = 'staffAccountCreator';

  Future<FirebaseApp> _creatorApp() async {
    try {
      return Firebase.app(_creatorAppName);
    } catch (_) {
      // Same project and keys as the main app, but a separate sign-in
      // session, so the Admin stays signed in.
      return Firebase.initializeApp(
        name: _creatorAppName,
        options: Firebase.app().options,
      );
    }
  }

  /// Creates a Reception Staff account without signing the Admin out.
  ///
  /// 1. The login is created on a second Firebase app, because creating a
  ///    user signs that app in as the new user.
  /// 2. The Firestore profile (role: reception_staff) is written by the Admin
  ///    on the main app. firestore.rules only allow an Admin to do this.
  /// 3. If the profile cannot be saved, the new login is deleted again, so no
  ///    half-created account is left behind.
  ///
  /// The password is sent to Firebase Authentication only. It is never stored
  /// in Firestore.
  Future<UserModel> createStaffAccount({
    required String firstName,
    required String lastName,
    required String email,
    required String mobileNumber,
    required String temporaryPassword,
  }) async {
    final creatorAuth = FirebaseAuth.instanceFor(app: await _creatorApp());

    try {
      final credential = await creatorAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: temporaryPassword,
      );

      final newUser = credential.user;

      if (newUser == null) {
        throw Exception('The staff account could not be created.');
      }

      final staff = UserModel(
        uid: newUser.uid,
        email: newUser.email ?? email.trim(),
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        mobileNumber: mobileNumber.trim(),
        role: UserRoles.receptionStaff,
      );

      try {
        await _users.doc(newUser.uid).set(staff.toCreateMap());
      } catch (_) {
        // Roll back so the email can be used again.
        try {
          await newUser.delete();
        } catch (_) {}

        rethrow;
      }

      return staff;
    } finally {
      // End the temporary session no matter what happened.
      await creatorAuth.signOut();
    }
  }

  // Newest accounts first. Profiles created before the Admin module have no
  // createdAt, so they do not appear in this list.
  Future<List<UserModel>> getRecentUsers({int limit = 5}) async {
    // Read a few extra in case Admin accounts are in the newest results.
    final snapshot = await _users
        .orderBy('createdAt', descending: true)
        .limit(limit + 3)
        .get();

    return snapshot.docs
        .map((document) => UserModel.fromMap(document.id, document.data()))
        .where((user) => user.role != UserRoles.admin)
        .take(limit)
        .toList();
  }
}
