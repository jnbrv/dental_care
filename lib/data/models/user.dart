import 'package:cloud_firestore/cloud_firestore.dart';

class AccountStatus {
  AccountStatus._();

  static const String active = 'active';
  static const String deactivated = 'deactivated';

  static const String deactivatedMessage =
      'This account has been deactivated. Please contact the clinic.';
}

class UserRoles {
  UserRoles._();

  static const String patient = 'patient';
  static const String receptionStaff = 'reception_staff';
  static const String admin = 'admin';

  // Readable role name for screens.
  static String label(String role) {
    switch (role) {
      case receptionStaff:
        return 'Reception staff';
      case admin:
        return 'Admin';
      default:
        return 'Patient';
    }
  }
}

class UserModel {
  final String uid;
  final String email;
  final String firstName;
  final String lastName;
  final String mobileNumber;
  final String role;

  // Profiles created before the Admin module have no accountStatus.
  // They are treated as active.
  final String accountStatus;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.uid,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.mobileNumber,
    required this.role,
    this.accountStatus = AccountStatus.active,
    this.createdAt,
    this.updatedAt,
  });

  // Keep fullName available for existing parts of the app.
  String get fullName => '$firstName $lastName'.trim();

  bool get isActive => accountStatus != AccountStatus.deactivated;

  bool get isDeactivated => accountStatus == AccountStatus.deactivated;

  factory UserModel.fromMap(
    String uid,
    Map<String, dynamic> data,
  ) {
    // Supports older profiles that only stored fullName.
    final storedFirstName = data['firstName'] as String?;
    final storedLastName = data['lastName'] as String?;

    final oldName = (data['fullName'] as String?) ?? '';
    final nameParts = oldName.trim().split(RegExp(r'\s+'));

    return UserModel(
      uid: uid,
      email: data['email'] ?? '',
      firstName: storedFirstName ??
          (nameParts.isNotEmpty ? nameParts.first : ''),
      lastName: storedLastName ??
          (nameParts.length > 1
              ? nameParts.skip(1).join(' ')
              : ''),
      mobileNumber: data['mobileNumber'] ?? '',
      role: data['role'] ?? UserRoles.patient,
      accountStatus: data['accountStatus'] ?? AccountStatus.active,
      createdAt: _toDateTime(data['createdAt']),
      updatedAt: _toDateTime(data['updatedAt']),
    );
  }

  static DateTime? _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate();
    return null;
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'fullName': fullName,
      'mobileNumber': mobileNumber,
      'role': role,
      'accountStatus': accountStatus,
    };
  }

  // Used only when a profile document is first created.
  Map<String, dynamic> toCreateMap() {
    return {
      ...toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
