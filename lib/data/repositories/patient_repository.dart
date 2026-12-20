import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user.dart';

/// Read-only access to Patient profiles for Reception Staff.
///
/// firestore.rules let Reception Staff read profiles whose role is patient
/// (and nothing else), so this query always filters by that role.
class PatientRepository {
  final FirebaseFirestore _firestore;

  PatientRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  // Sorted by name in the app so Firestore needs no extra index.
  Future<List<UserModel>> getPatients({int limit = 500}) async {
    final snapshot = await _users
        .where('role', isEqualTo: UserRoles.patient)
        .limit(limit)
        .get();

    final patients = snapshot.docs
        .map((document) => UserModel.fromMap(document.id, document.data()))
        .toList();

    patients.sort(
      (a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
    );

    return patients;
  }
}
