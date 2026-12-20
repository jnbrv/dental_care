import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/patient_repository.dart';
import '../utils/appointment_filters.dart';
import '../widgets/patient_record_sheet.dart';
import '../widgets/reception_patient_card.dart';
import '../widgets/staff_page_intro.dart';

/// "Patients" tab: searchable list of registered patients with a record
/// sheet showing their appointment history. Staff can read, never edit,
/// patient profiles (see firestore.rules).
class ReceptionPatientsScreen extends StatefulWidget {
  final List<AppointmentModel> appointments;
  final ValueChanged<AppointmentModel> onOpenBooking;

  const ReceptionPatientsScreen({
    super.key,
    required this.appointments,
    required this.onOpenBooking,
  });

  @override
  State<ReceptionPatientsScreen> createState() =>
      _ReceptionPatientsScreenState();
}

class _ReceptionPatientsScreenState extends State<ReceptionPatientsScreen> {
  final PatientRepository _repository = PatientRepository();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<UserModel>> _patients;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _patients = _repository.getPatients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() => _patients = _repository.getPatients());
  }

  bool _matches(UserModel patient) {
    final text = _query.trim().toLowerCase();

    if (text.isEmpty) return true;

    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');

    return patient.fullName.toLowerCase().contains(text) ||
        patient.email.toLowerCase().contains(text) ||
        (digits.isNotEmpty &&
            patient.mobileNumber.replaceAll(RegExp(r'[^0-9]'), '').contains(
              digits,
            ));
  }

  List<AppointmentModel> _historyOf(UserModel patient) {
    final history = widget.appointments
        .where((appointment) => appointment.patientId == patient.uid)
        .toList();

    return AppointmentFilters.sorted(history, soonestFirst: false);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        const StaffPageIntro(
          eyebrow: 'STAFF WORKSPACE',
          title: 'Patients',
          subtitle: 'Find a patient and review their appointment history.',
          caption: 'Reception team',
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: 'Search name, email or mobile number',
            hintStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
            filled: true,
            fillColor: AppColors.white,
            isDense: true,
            contentPadding: const EdgeInsets.all(14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        FutureBuilder<List<UserModel>>(
          future: _patients,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              );
            }

            if (snapshot.hasError) {
              return Column(
                children: [
                  const Text(
                    'Could not load patients.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  TextButton(onPressed: _reload, child: const Text('Try again')),
                ],
              );
            }

            final patients = snapshot.data!.where(_matches).toList();

            if (patients.isEmpty) {
              return const Text(
                'No patients found.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              );
            }

            return Column(
              children: [
                for (final patient in patients) ...[
                  ReceptionPatientCard(
                    patient: patient,
                    appointmentCount: _historyOf(patient).length,
                    onViewRecord: () => PatientRecordSheet.show(
                      context,
                      patient: patient,
                      appointments: _historyOf(patient),
                      onOpenBooking: widget.onOpenBooking,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
