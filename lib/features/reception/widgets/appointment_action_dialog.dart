import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/appointment.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../shared/widgets/app_alert.dart';
import '../utils/appointment_formatters.dart';
import 'reception_button.dart';

/// What Reception Staff can do to an appointment.
enum AppointmentAction {
  confirm(
    title: 'Confirm appointment',
    question: 'Confirm this appointment for the patient?',
    submitLabel: 'Confirm appointment',
    successMessage: 'The appointment is now confirmed.',
    newStatus: AppointmentStatus.confirmed,
    isDestructive: false,
  ),
  complete(
    title: 'Mark as completed',
    question: 'Mark this visit as completed?',
    submitLabel: 'Mark as completed',
    successMessage: 'The appointment is marked as completed.',
    newStatus: AppointmentStatus.completed,
    isDestructive: false,
  ),
  cancel(
    title: 'Cancel booking',
    question:
        'Cancel this booking? The time slot is released and the patient '
        'will see the appointment as canceled.',
    submitLabel: 'Cancel booking',
    successMessage: 'The booking has been canceled.',
    newStatus: AppointmentStatus.cancelled,
    isDestructive: true,
  );

  final String title;
  final String question;
  final String submitLabel;
  final String successMessage;
  final AppointmentStatus newStatus;
  final bool isDestructive;

  const AppointmentAction({
    required this.title,
    required this.question,
    required this.submitLabel,
    required this.successMessage,
    required this.newStatus,
    required this.isDestructive,
  });
}

/// Confirmation dialog for confirming, completing or canceling a booking.
///
/// It also lets staff add a note for the patient's record. The existing note
/// is pre-filled because the repository replaces the stored note with
/// whatever is sent.
class AppointmentActionDialog extends StatefulWidget {
  final AppointmentModel appointment;
  final AppointmentAction action;

  const AppointmentActionDialog({
    super.key,
    required this.appointment,
    required this.action,
  });

  /// Returns true when the status was changed.
  static Future<bool> show(
    BuildContext context, {
    required AppointmentModel appointment,
    required AppointmentAction action,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.dialogOverlay,
      builder: (_) =>
          AppointmentActionDialog(appointment: appointment, action: action),
    );

    return result ?? false;
  }

  @override
  State<AppointmentActionDialog> createState() =>
      _AppointmentActionDialogState();
}

class _AppointmentActionDialogState extends State<AppointmentActionDialog> {
  static const int _maxNoteLength = 1000;

  final AppointmentRepository _repository = AppointmentRepository();
  late final TextEditingController _noteController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(
      text: widget.appointment.staffNote ?? '',
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    final action = widget.action;
    final navigator = Navigator.of(context);
    final alertContext = navigator.context;

    setState(() => _isSaving = true);

    try {
      await _repository.updateAppointmentStatus(
        appointmentId: widget.appointment.id,
        status: action.newStatus,
        staffNote: _noteController.text.trim(),
      );

      if (!mounted) return;

      navigator.pop(true);

      if (alertContext.mounted) {
        AppAlert.success(
          alertContext,
          title: action.title,
          message: action.successMessage,
        );
      }
    } catch (error) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      AppAlert.error(
        context,
        title: 'Could not update booking',
        message: _readableError(error),
      );
    }
  }

  String _readableError(Object error) {
    if (error is StateError) return error.message;
    if (error is ArgumentError) return error.message.toString();

    return 'Something went wrong. Please check your connection and try again.';
  }

  @override
  Widget build(BuildContext context) {
    final action = widget.action;
    final appointment = widget.appointment;

    return Dialog(
      backgroundColor: AppColors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                action.title,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 22,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                action.question,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),

              // Booking summary
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.patientName,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppointmentFormatters.serviceSummary(appointment),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppointmentFormatters.shortSchedule(appointment),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Staff note
              const Text(
                'Staff note (optional)',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                enabled: !_isSaving,
                maxLines: 3,
                maxLength: _maxNoteLength,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Add a note about this booking',
                  hintStyle: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              ReceptionButton(
                label: action.submitLabel,
                variant: action.isDestructive
                    ? ReceptionButtonVariant.destructive
                    : ReceptionButtonVariant.primary,
                isLoading: _isSaving,
                onPressed: _submit,
              ),
              const SizedBox(height: 10),
              ReceptionButton(
                label: action.isDestructive ? 'Keep booking' : 'Not now',
                variant: ReceptionButtonVariant.outlined,
                onPressed: _isSaving
                    ? null
                    : () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
