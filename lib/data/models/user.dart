
class UserModel {
  final String uid;
  final String email;
  final String firstName;
  final String lastName;
  final String mobileNumber;
  final String role;

  const UserModel({
    required this.uid,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.mobileNumber,
    required this.role,
  });

  // Keep fullName available for existing parts of the app.
  String get fullName => '$firstName $lastName'.trim();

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
      role: data['role'] ?? 'patient',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'fullName': fullName,
      'mobileNumber': mobileNumber,
      'role': role,
    };
  }
}
