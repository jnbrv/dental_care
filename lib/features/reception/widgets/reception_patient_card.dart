import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/user.dart';
import 'reception_button.dart';

/// One patient in the Patients tab: name, contact details and a button that
/// opens the patient's record.
class ReceptionPatientCard extends StatelessWidget {
  final UserModel patient;
  final int appointmentCount;
  final VoidCallback onViewRecord;

  const ReceptionPatientCard({
    super.key,
    required this.patient,
    required this.appointmentCount,
    required this.onViewRecord,
  });

  @override
  Widget build(BuildContext context) {
    final name = patient.fullName.isEmpty ? 'Unnamed patient' : patient.fullName;
    final bookings = appointmentCount == 1
        ? '1 booking'
        : '$appointmentCount bookings';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 17,
              height: 1.35,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            patient.email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            patient.mobileNumber.isEmpty ? 'No mobile number' : patient.mobileNumber,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            bookings,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.deepCyan,
            ),
          ),
          const SizedBox(height: 16),
          ReceptionButton(
            label: 'View patient record',
            variant: ReceptionButtonVariant.outlined,
            onPressed: onViewRecord,
          ),
        ],
      ),
    );
  }
}
