import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/repositories/patient_profile_repository.dart';
import '../../../shared/widgets/app_alert.dart';
import '../../authentication/view_models/auth.dart';
import '../widgets/patient_header.dart';

class PatientProfileScreen extends StatelessWidget {
  final VoidCallback onSignOut;

  const PatientProfileScreen({super.key, required this.onSignOut});

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final currentUser = authViewModel.currentUser;

    if (currentUser == null) {
      return _withHeader(
        const Center(child: Text('Unable to load your patient profile.')),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _withHeader(
            const Center(
              child: Text('Unable to load your profile. Please try again.'),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return _withHeader(
            const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        final data = snapshot.data?.data() ?? {};

        final firstName =
            data['firstName']?.toString() ?? currentUser.firstName;

        final lastName = data['lastName']?.toString() ?? currentUser.lastName;

        final fullName = data['fullName']?.toString().trim().isNotEmpty == true
            ? data['fullName'].toString()
            : '$firstName $lastName'.trim();

        final email = data['email']?.toString() ?? currentUser.email;

        final mobileNumber =
            data['mobileNumber']?.toString() ?? currentUser.mobileNumber;

        final dateOfBirth = _formatDate(data['dateOfBirth']);

        final patientSince = _formatDate(data['createdAt']);

        final patientId = data['patientId']?.toString() ?? currentUser.uid;

        return _withHeader(
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PROFILE',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                          letterSpacing: 0.3,
                        ),
                      ),

                      const SizedBox(height: 18),

                      Text(
                        fullName.isEmpty ? 'Patient Name' : fullName,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        patientSince == 'Not available'
                            ? 'Dental Care User'
                            : 'Started since $patientSince',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 22),

                      _ProfileDetail(
                        label: 'Email address',
                        value: email.isEmpty ? 'Not provided' : email,
                      ),

                      const SizedBox(height: 18),

                      _ProfileDetail(
                        label: 'Mobile number',
                        value: mobileNumber.isEmpty
                            ? 'Not provided'
                            : mobileNumber,
                      ),

                      const SizedBox(height: 18),

                      _ProfileDetail(
                        label: 'Date of birth',
                        value: dateOfBirth,
                      ),

                      const SizedBox(height: 18),

                      _ProfileDetail(label: 'ID', value: patientId),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () {
                            _editProfile(
                              context,
                              firstName: firstName,
                              lastName: lastName,
                              mobileNumber: mobileNumber,
                              dateOfBirth: data['dateOfBirth'],
                              uid: currentUser.uid,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.deepCyan,
                            side: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: const Text(
                            'Edit profile',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Your personal information is kept private.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Need help with an appointment? Contact the clinic team.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: onSignOut,
                    icon: const Icon(Icons.logout, size: 18),
                    label: const Text('Sign out'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF9F253B),
                      side: const BorderSide(color: Color(0xFFFECDD3)),
                      backgroundColor: const Color(0xFFFFF1F2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _editProfile(
    BuildContext context, {
    required String firstName,
    required String lastName,
    required String mobileNumber,
    required dynamic dateOfBirth,
    required String uid,
  }) async {
    try {
      final updatedValues = await showDialog<Map<String, String>>(
        context: context,
        builder: (dialogContext) {
          return _EditProfileDialog(
            firstName: firstName,
            lastName: lastName,
            mobileNumber: mobileNumber,
            dateOfBirth: dateOfBirth,
          );
        },
      );

      if (updatedValues == null) return;

      final updatedFirstName = updatedValues['firstName']!;
      final updatedLastName = updatedValues['lastName']!;

      final updatedDateOfBirth = DateTime.tryParse(
        updatedValues['dateOfBirth'] ?? '',
      );

      // Never save a made-up date of birth.
      if (updatedDateOfBirth == null) {
        throw const FormatException('Invalid date of birth.');
      }

      await PatientProfileRepository().updateProfile(
        uid: uid,
        firstName: updatedFirstName,
        lastName: updatedLastName,
        mobileNumber: updatedValues['mobileNumber'] ?? '',
        dateOfBirth: updatedDateOfBirth,
      );

      if (!context.mounted) return;

      AppAlert.success(
        context,
        title: 'Profile updated',
        message: 'Your profile has been updated.',
      );
    } catch (error) {
      if (!context.mounted) return;

      AppAlert.error(
        context,
        title: 'Update failed',
        message: error is FormatException
            ? 'Please choose a valid date of birth.'
            : PatientProfileRepository.friendlyError(error),
      );
    }
  }

  Widget _withHeader(Widget child) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [const PatientHeader(), child],
    );
  }

  static String _formatDate(dynamic value) {
    if (value == null) return 'Not available';

    DateTime? date;

    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    } else if (value is String) {
      date = DateTime.tryParse(value);
    }

    if (date == null) return 'Not available';

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _ProfileDetail extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileDetail({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String mobileNumber;
  final dynamic dateOfBirth;

  const _EditProfileDialog({
    required this.firstName,
    required this.lastName,
    required this.mobileNumber,
    required this.dateOfBirth,
  });

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _dateOfBirthController;
  DateTime? _dateOfBirth;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.firstName);
    _lastNameController = TextEditingController(text: widget.lastName);
    _mobileController = TextEditingController(text: widget.mobileNumber);
    _dateOfBirth = _parseDateOfBirth(widget.dateOfBirth);
    _dateOfBirthController = TextEditingController(
      text: _dateOfBirth == null ? '' : _formatInputDate(_dateOfBirth!),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _mobileController.dispose();
    _dateOfBirthController.dispose();
    super.dispose();
  }

  DateTime? _parseDateOfBirth(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  String _formatInputDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$month/$day/${date.year}';
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final initialDate =
        _dateOfBirth ?? DateTime(now.year - 18, now.month, now.day);
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: now,
    );

    if (pickedDate == null) return;

    setState(() {
      _dateOfBirth = pickedDate;
      _dateOfBirthController.text = _formatInputDate(pickedDate);
    });
  }

  void _submit() {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final mobileNumber = _mobileController.text.trim();

    if (firstName.isEmpty ||
        lastName.isEmpty ||
        mobileNumber.isEmpty ||
        _dateOfBirth == null) {
      AppAlert.warning(
        context,
        title: 'Incomplete details',
        message: 'Please complete all fields.',
      );
      return;
    }

    if (RegExp(r'\d').hasMatch(firstName) ||
        RegExp(r'\d').hasMatch(lastName)) {
      AppAlert.warning(
        context,
        title: 'Invalid name',
        message: 'Names cannot contain numbers.',
      );
      return;
    }

    final mobileDigits = mobileNumber.replaceAll(RegExp(r'\D'), '');

    if (mobileDigits.length < 7 || mobileDigits.length > 15) {
      AppAlert.warning(
        context,
        title: 'Invalid mobile number',
        message: 'Please enter a valid mobile number.',
      );
      return;
    }

    Navigator.pop(context, {
      'firstName': firstName,
      'lastName': lastName,
      'mobileNumber': mobileNumber,
      'dateOfBirth': _dateOfBirth!.toIso8601String(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PROFILE',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Edit profile',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Update your personal details below.',
                style: TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              _EditProfileField(
                label: 'First name',
                controller: _firstNameController,
              ),
              const SizedBox(height: 14),
              _EditProfileField(
                label: 'Last name',
                controller: _lastNameController,
              ),
              const SizedBox(height: 14),
              _EditProfileField(
                label: 'Mobile number',
                controller: _mobileController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _dateOfBirthController,
                readOnly: true,
                onTap: _pickDateOfBirth,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'Date of birth',
                  labelStyle: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                  suffixIcon: const Icon(
                    Icons.calendar_today_outlined,
                    size: 19,
                    color: AppColors.primary,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 17),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    'Save changes',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 11),
              SizedBox(
                width: double.infinity,
                height: 38,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(
                      color: AppColors.primary,
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditProfileField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;

  const _EditProfileField({
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 13,
          color: AppColors.textSecondary,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}
