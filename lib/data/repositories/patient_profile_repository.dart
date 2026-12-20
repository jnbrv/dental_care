import 'package:cloud_firestore/cloud_firestore.dart';

/// Lets a signed-in patient update their own profile.
///
/// firestore.rules only allow these fields on a self-update: firstName,
/// lastName, fullName, mobileNumber, dateOfBirth and updatedAt. The role,
/// email and account status can never be changed from here.
class PatientProfileRepository {
  final FirebaseFirestore _firestore;

  PatientProfileRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> updateProfile({
    required String uid,
    required String firstName,
    required String lastName,
    required String mobileNumber,
    required DateTime dateOfBirth,
  }) {
    final first = firstName.trim();
    final last = lastName.trim();

    return _firestore.collection('users').doc(uid).update({
      'firstName': first,
      'lastName': last,
      'fullName': '$first $last'.trim(),
      'mobileNumber': mobileNumber.trim(),
      'dateOfBirth': Timestamp.fromDate(dateOfBirth),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// A short message that is safe to show to a patient.
  static String friendlyError(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'You do not have permission to update this profile.';
        case 'unavailable':
        case 'network-request-failed':
          return 'No connection. Please check your internet and try again.';
      }
    }

    return 'Something went wrong. Please try again.';
  }
}
